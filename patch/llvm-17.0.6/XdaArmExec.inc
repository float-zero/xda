// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARM adapter for the shared execution model. All encodings/bindings are LLVM records.
// The condition spelling is the generic ARMCC helper ABI from ARMBaseInfo.h.
enum class ArmCondition { EQ, NE, HS, LO, MI, PL, VS, VC, HI, LS, GE, LT, GT, LE, AL };
StringRef armConditionName(ArmCondition C) {
  switch (C) {
  case ArmCondition::EQ: return "eq"; case ArmCondition::NE: return "ne";
  case ArmCondition::HS: return "hs"; case ArmCondition::LO: return "lo";
  case ArmCondition::MI: return "mi"; case ArmCondition::PL: return "pl";
  case ArmCondition::VS: return "vs"; case ArmCondition::VC: return "vc";
  case ArmCondition::HI: return "hi"; case ArmCondition::LS: return "ls";
  case ArmCondition::GE: return "ge"; case ArmCondition::LT: return "lt";
  case ArmCondition::GT: return "gt"; case ArmCondition::LE: return "le";
  case ArmCondition::AL: return "";
  }
  llvm_unreachable("invalid ARM condition");
}
// Alternative spellings accepted by the LLVM ARM condition lexer.
StringRef armConditionAlias(ArmCondition C) {
  switch (C) {
  case ArmCondition::HS: return "cs";
  case ArmCondition::LO: return "cc";
  case ArmCondition::AL: return "al";
  default: return "";
  }
}
bool armMemoryPrinter(StringRef Method);
bool armShiftPrinter(StringRef Method);
bool LowerArmPrinter(const AsmWriterOperand &P, const CodeGenInstruction &, XdaPrinterOperation &Out) {
  if (P.Str == "printOperand" || P.Str == "printModImmOperand" || armMemoryPrinter(P.Str) || armShiftPrinter(P.Str)) Out.Kind = XdaPrinterKind::Operand;
  else if (P.Str == "printPredicateOperand") Out.Kind = XdaPrinterKind::Condition;
  else if (P.Str == "printSBitModifierOperand") Out.Kind = XdaPrinterKind::ArmFlags;
  else return false;
  return true;
}
bool armBindingWidth(const RunOp &O,unsigned Width) {
  if (O.Bits.size()!=Width) return false;
  uint64_t Bound=0;
  for (auto Bit:O.Bits) {
    if (Bit.second>=Width) return false;
    Bound|=uint64_t(1)<<Bit.second;
  }
  return Bound==(uint64_t(1)<<Width)-1;
}
// Validate the shapes of instruction-level LLVM helpers lowered as ordinary
// bit bindings. Predicate 15 is reserved for another instruction by TST.
bool armInstructionHelper(StringRef Method,const RunInst &D,
                          ArrayRef<unsigned> Conditions,ArrayRef<unsigned> Flags) {
  if (Method.empty()) return true;
  if (D.Size!=4 || !Flags.empty() || Conditions.size()!=1 ||
      Conditions.front()+1!=D.Ops.size()) return false;
  bool Thumb=Method=="DecodeT2MOVTWInstruction";
  if (D.Modes!=(Thumb?2u:1u)) return false;
  if (Thumb ? !D.Ops.back().Bits.empty() : !armBindingWidth(D.Ops.back(),4)) return false;
  if (D.Ops.front().Kind!=RunKind::Register || !armBindingWidth(D.Ops.front(),4)) return false;
  if (Method=="DecodeTSTInstruction") {
    return D.Ops.size()==3 && D.Ops[1].Kind==RunKind::Register &&
           armBindingWidth(D.Ops[1],4);
  }
  if (D.Ops.size()!=3 && D.Ops.size()!=4) return false;
  const auto &Imm=D.Ops[D.Ops.size()-2];
  return Imm.Source==RunSource::FixedBits && Imm.Kind==RunKind::Immediate &&
         armBindingWidth(Imm,16) &&
         (D.Ops.size()==3 || (D.Ops[1].Source==RunSource::Tied && D.Ops[1].Width==0));
}
#include "XdaArmBranch.inc"
#include "XdaArmMemory.inc"
#include "XdaArmShift.inc"
bool LowerArmOperands(const CodeGenInstruction &I, RunInst &D, CodeGenTarget &T,
                      std::vector<unsigned> &Conditions, std::vector<unsigned> &Flags,
                      bool &ExcludeAL) {
  auto *R = I.TheDef;
  StringRef Method=R->getValueAsString("DecoderMethod");
  // Other instruction-level decoders must be lowered before admitting their records.
  bool MoveWide=Method=="DecodeArmMOVTWInstruction" || Method=="DecodeT2MOVTWInstruction";
  if (!Method.empty() && !MoveWide && Method!="DecodeTSTInstruction" && !isArmBranchDecoder(Method) && Method!="DecodeT2LoadImm12") return false;
  auto *B = R->getValueAsBitsInit("Inst");
  D.Size = R->getValueAsInt("Size"); if (D.Size != 2 && D.Size != 4) return false;
  const FixedFields Fields(*B,D.Size*8,D);
  for (const auto &Operand : I.Operands) {
    RunOp O; auto *OR=Operand.Rec;
    StringRef Printer=OR->getValue("PrintMethod")?OR->getValueAsString("PrintMethod"):StringRef();
    StringRef Encoder=OR->getValue("EncoderMethod")?OR->getValueAsString("EncoderMethod"):StringRef();
    StringRef Decoder=OR->getValue("DecoderMethod")?OR->getValueAsString("DecoderMethod"):StringRef();
    Fields.bind(Operand.Name,O);
    if (Printer=="printPredicateOperand" || Printer=="printSBitModifierOperand") {
      O.Kind=RunKind::Immediate; O.Source=RunSource::Condition;
      (Printer=="printPredicateOperand"?Conditions:Flags).push_back(D.Ops.size());
      // A standalone Thumb instruction has AL predicate; IT state is not inferred.
      O.Width=Printer=="printPredicateOperand"?14:0;
      if (Printer=="printSBitModifierOperand" && O.Bits.empty()) {
        auto *Default=OR->getValueAsDag("DefaultOps");
        if (Default->getNumArgs()!=1) return false;
        auto *Value=dyn_cast<DagInit>(Default->getArg(0));
        auto *Reg=Value && Value->getNumArgs()==1?dyn_cast<DefInit>(Value->getArg(0)):nullptr;
        if (!Reg) return false;
        if (Reg->getDef()->getName()=="CPSR") O.Width=1;
        else if (Reg->getDef()->getName()!="zero_reg") return false;
      }
    } else {
      Record *RC=OR->isSubClassOf("RegisterClass")?OR:OR->isSubClassOf("RegisterOperand")?OR->getValueAsDef("RegClass"):nullptr;
      if (armMemoryPrinter(Printer)) {
        if (!lowerArmMemoryOperand(Operand,D,O,T,Encoder,Decoder,Printer)) return false;
      } else if (armShiftPrinter(Printer)) {
        if (!lowerArmShiftOperand(Operand,D,O,T,Encoder,Decoder,Printer)) return false;
      } else if (RC) {
        if (!Decoder.empty() || !Encoder.empty()) return false;
        O.Kind=RunKind::Register; O.Bank=5; O.Width=32; O.Allowed=0;
        auto *GPR=T.getRegBank().getRegClass(R->getRecords().getDef("GPR"));
        for (auto *Reg:T.getRegBank().getRegClass(RC)->getOrder()) {
          if (!llvm::is_contained(GPR->getOrder(),Reg)) return false;
          unsigned E=runBits(Reg,"HWEncoding"); if (E>=16) return false;
          O.Allowed |= 1u<<E;
        }
        if (MoveWide) O.Allowed &= ~(1u<<15);
      } else {
        if (Operand.MINumOperands!=1) return false;
        O.Kind=RunKind::Immediate;
        for (auto Bit:O.Bits) O.Width=std::max(O.Width,Bit.second+1);
        if (!O.Width || O.Width>32) return false;
        if (Printer=="printOperand" && lowerArmBranchOperand(Encoder,Decoder,Method,O)) {
          if (D.Modes!=(O.Source==RunSource::ArmBranch?1u:2u)) return false;
          ExcludeAL=armConditionalBranch(Method,Encoder);
        } else if (Encoder=="getModImmOpValue" && Decoder.empty() && Printer=="printModImmOperand") {
          if (D.Size!=4 || D.Modes!=1) return false;
          O.Source=RunSource::ArmModifiedImmediate;
        } else if (Encoder=="getT2SOImmOpValue" && Decoder=="DecodeT2SOImm" && Printer=="printOperand") {
          if (D.Size!=4 || D.Modes!=2) return false;
          O.Source=RunSource::ThumbModifiedImmediate;
        } else if (!Decoder.empty() || Printer!="printOperand" ||
                   (!Encoder.empty() && Encoder!="getHiLoImmOpValue")) return false;
        if (O.Source==RunSource::ArmModifiedImmediate || O.Source==RunSource::ThumbModifiedImmediate) {
          if (!armBindingWidth(O,12)) return false;
          O.Width=32;
        }
      }
      if (O.Bits.empty()) {
        if (Operand.getTiedRegister()>=0) {
          auto Bound=I.Operands.getSubOperandNumber(Operand.getTiedRegister());
          if (Bound.second) return false;
          O.Source=RunSource::Tied; O.Kind=RunKind::Tied; O.Width=Bound.first;
        } else return false;
      }
    }
    D.Ops.push_back(O);
  }
  for (const auto &O:D.Ops) {
    if (O.Source!=RunSource::Tied) continue;
    if (O.Width>=D.Ops.size() || D.Ops[O.Width].Kind!=RunKind::Register ||
        D.Ops[O.Width].Bits.empty()) return false;
  }
  if (isArmBranchDecoder(Method)) {
    unsigned Targets=0;
    for (const auto &O:D.Ops) if (armBranchSource(O.Source)) ++Targets;
    if (Targets!=1 || !Flags.empty()) return false;
  } else if (Method=="DecodeT2LoadImm12") {
    if (!lowerArmMemoryDecoder(I,Method,D,Conditions,Flags)) return false;
  } else if (!armInstructionHelper(Method,D,Conditions,Flags)) return false;
  // Reject unbound variables. Accept only zero in unset bits until their
  // alternate meanings are explicitly supported.
  return Fields.complete(D,FixedUnsetBits::LegacyRequireZero);
}
bool ArmSyntax(const CodeGenInstruction &I, RunInst &D, const XdaCollectedPrinter &Printer,
               bool ConditionAlias=false) {
  for (const auto &Command:Printer.Commands) {
    if (!Command.IsOperand) {
      auto S=Command.Literal; std::replace(S.begin(),S.end(),'\t',' ');
      D.Syntax.push_back({false,0,std::move(S)}); continue;
    }
    auto Sub=I.Operands.getSubOperandNumber(Command.Operation.Operand);
    if (Sub.second || Sub.first>=D.Ops.size()) return false;
    const auto &O=D.Ops[Sub.first];
    if (Command.Operation.Kind==XdaPrinterKind::Condition) {
      auto C=static_cast<ArmCondition>(O.Width);
      D.Syntax.push_back({false,0,(ConditionAlias?armConditionAlias(C):armConditionName(C)).str()});
    } else if (Command.Operation.Kind==XdaPrinterKind::ArmFlags) {
      D.Syntax.push_back({false,0,O.Width?"s":""});
    } else {
      if (O.Kind==RunKind::Immediate && !armBranchSource(O.Source)) D.Syntax.push_back({false,0,"#"});
      D.Syntax.push_back({true,Sub.first,{}});
    }
  }
  // Coalesce adjacent literals, including mnemonic suffixes, for the shared lexer.
  std::vector<RunSyntax> Out;
  for (auto &S:D.Syntax) {
    if (!S.IsOperand && !Out.empty() && !Out.back().IsOperand) Out.back().Literal+=S.Literal;
    else Out.push_back(std::move(S));
  }
  D.Syntax=std::move(Out); return !D.Syntax.empty();
}
#include "XdaArmAliases.inc"
void addArmWidthAlias(const RunInst &Base,ArrayRef<unsigned> Requirements,std::vector<RunInst> &Rows) {
  if (Requirements.empty() || Base.Syntax.empty() || Base.Syntax.front().IsOperand) return;
  auto First=StringRef(Base.Syntax.front().Literal).split(' ').first;
  if (!First.ends_with(".w")) return;
  auto Row=Base;
  Row.Syntax.front().Literal.erase(First.size()-2,2);
  for (auto Predicate:Requirements) {
    Row.Predicate=Predicate;
    Rows.push_back(Row);
  }
}
void ExpandArm(const CodeGenInstruction &I, const RunInst &Base,
               const std::vector<unsigned> &Conditions, const std::vector<unsigned> &Flags, bool ExcludeAL,
               const std::vector<unsigned> &Requirements, const std::vector<unsigned> &WidthAliasRequirements,
               XdaFeatures &Features, std::vector<RunInst> &Rows, std::vector<RunInst> &AliasRows) {
  auto Printer=CollectPrinter(I,Base.UID,0,LowerArmPrinter,false);
  if (!Printer.Complete) return;
  std::vector<RunInst> Expanded{Base};
  for (unsigned Index:Conditions) {
    std::vector<RunInst> Next;
    for (const auto &Row:Expanded) {
      const auto &O=Row.Ops[Index];
      unsigned First=O.Bits.empty()?14:0;
      for (unsigned C=First;C<=(ExcludeAL?13u:14u);++C) {
        auto E=Row; E.Ops[Index].Width=C;
        for (auto Bit:O.Bits) { E.Mask|=uint64_t(1)<<Bit.first; if ((C>>Bit.second)&1) E.Value|=uint64_t(1)<<Bit.first; }
        E.Ops[Index].Bits.clear(); Next.push_back(std::move(E));
      }
    } Expanded=std::move(Next);
  }
  for (unsigned Index:Flags) {
    std::vector<RunInst> Next;
    for (const auto &Row:Expanded) {
      const auto &O=Row.Ops[Index];
      for (unsigned S=O.Bits.empty()?O.Width:0;S<=(O.Bits.empty()?O.Width:1);++S) {
        auto E=Row; E.Ops[Index].Width=S;
        for (auto Bit:O.Bits) { E.Mask|=uint64_t(1)<<Bit.first; if ((S>>Bit.second)&1) E.Value|=uint64_t(1)<<Bit.first; }
        E.Ops[Index].Bits.clear(); Next.push_back(std::move(E));
      }
    } Expanded=std::move(Next);
  }
  auto WidthRequirements=Features.conjunction(Requirements,WidthAliasRequirements);
  // The upstream branch converter selects the longer direct form when
  // the narrower form cannot hold the displacement. Keep the unqualified
  // wide spelling assembly-only and after every native candidate.
  if (Base.Modes==2 && Base.Size==4 &&
      I.TheDef->getValueAsString("AsmMatchConverter")=="cvtThumbBranches" &&
      llvm::any_of(Base.Ops,[](const RunOp &Op) {
        return Op.Source==RunSource::ThumbBranch || Op.Source==RunSource::ThumbLongBranch;
      })) WidthRequirements=Requirements;
  for (auto &E:Expanded) if (ArmSyntax(I,E,Printer)) {
    for (auto Predicate:Requirements) {
      auto Row=E; Row.Predicate=Predicate; Rows.push_back(std::move(Row));
    }
    addArmWidthAlias(E,WidthRequirements,AliasRows);
    if (Conditions.size()!=1) continue;
    auto Index=Conditions.front();
    if (Base.Ops[Index].Bits.empty() ||
        armConditionAlias(static_cast<ArmCondition>(E.Ops[Index].Width)).empty()) continue;
    E.Syntax.clear();
    if (!ArmSyntax(I,E,Printer,true)) continue;
    for (auto Predicate:Requirements) {
      auto Row=E; Row.Predicate=Predicate; AliasRows.push_back(std::move(Row));
    }
    addArmWidthAlias(E,WidthRequirements,AliasRows);
  }
}
