// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMAsmParser register-list match classes and physical register banks.
namespace {
enum class ArmListClass { General, GeneralStatus, Single, Double, SingleStatus, DoubleStatus };

std::optional<ArmListClass> armListClass(const xda::MatcherClass &C) {
  if (!C.Parser.empty() || C.Optional) return {};
  const std::pair<StringRef,ArmListClass> Classes[] = {
    {"RegList", ArmListClass::General}, {"RegListWithAPSR", ArmListClass::GeneralStatus},
    {"SPRRegList", ArmListClass::Single}, {"DPRRegList", ArmListClass::Double},
    {"FPSRegListWithVPR", ArmListClass::SingleStatus}, {"FPDRegListWithVPR", ArmListClass::DoubleStatus},
  };
  for (const auto &[Name,Kind]:Classes)
    if (C.Predicate=="is"+Name.str() && C.Render=="add"+Name.str()+"Operands") return Kind;
  return {};
}

bool armGeneralList(ArmListClass Kind) {
  return Kind==ArmListClass::General || Kind==ArmListClass::GeneralStatus;
}

uint64_t armListMask(const CodeGenInstruction &I, unsigned ListSlot) {
  const auto [Index,Sub]=I.Operands.getSubOperandNumber(ListSlot);
  const auto &Operand=I.Operands[Index];
  if (Sub || Operand.EncoderMethodNames[0]!="getRegisterListOpValue") return 0;
  uint64_t Mask=0;
  const auto *Bits=I.TheDef->getValueAsBitsInit("Inst");
  for (unsigned Bit=0;Bit<Bits->getNumBits();++Bit) {
    const auto *Source=dyn_cast<VarBitInit>(Bits->getBit(Bit));
    const auto *Variable=Source?dyn_cast<VarInit>(Source->getBitVar()):nullptr;
    if (Variable && Variable->getName()==Operand.Name && Source->getBitNum()<32)
      Mask |= uint64_t(1)<<Source->getBitNum();
  }
  return Mask;
}

void emitArmListBank(raw_ostream &OS, CodeGenTarget &Target, RecordKeeper &RK,
                     StringRef RecordName, StringRef Name, unsigned Size, bool Dense=true) {
  std::vector<unsigned> Members(Size);
  auto *Definition=RK.getDef(RecordName);
  if (!Definition) PrintFatalError("xda ARM: missing register-list bank "+RecordName);
  const auto *Class=Target.getRegBank().getRegClass(Definition);
  for (auto *Reg:Class->getOrder()) {
    const auto *Bits=Reg->getValueAsBitsInit("HWEncoding");
    const auto *Value=dyn_cast_or_null<IntInit>(Bits->convertInitializerTo(IntRecTy::get(RK)));
    if (!Value || Value->getValue()<0 || uint64_t(Value->getValue())>=Size || Members[Value->getValue()])
      PrintFatalError(Reg->getLoc(),"xda ARM: invalid LLVM register-list bank encoding");
    Members[Value->getValue()]=Target.getRegBank().getReg(Reg)->EnumValue;
  }
  if (Dense && llvm::is_contained(Members,0u)) PrintFatalError("xda ARM: incomplete register-list bank "+RecordName);
  OS << "const list_" << Name << ":Array[USize] = [";
  for (unsigned Reg:Members) OS << Reg << "u,";
  OS << "];\n";
}

void emitArmListBanks(raw_ostream &OS, CodeGenTarget &Target, RecordKeeper &RK) {
  emitArmListBank(OS,Target,RK,"GPR","general",16);
  emitArmListBank(OS,Target,RK,"GPRwithAPSRnosp","general_status",16,false);
  emitArmListBank(OS,Target,RK,"SPR","single",32);
  emitArmListBank(OS,Target,RK,"DPR","double",32);
  // Index Quad aliases by the physical encoding of their first D register.
  const auto HW=[&](const Record *R) {
    const auto *Bits=R->getValueAsBitsInit("HWEncoding");
    const auto *Value=dyn_cast_or_null<IntInit>(Bits->convertInitializerTo(IntRecTy::get(RK)));
    if (!Value || Value->getValue()<0 || Value->getValue()>=32)
      PrintFatalError(R->getLoc(),"xda ARM: invalid subregister encoding");
    return unsigned(Value->getValue());
  };
  std::array<unsigned,32> Quads{};
  for (auto *Reg:Target.getRegBank().getRegClass(RK.getDef("QPR"))->getOrder()) {
    const auto Subs=Reg->getValueAsListOfDefs("SubRegs");
    if (Subs.size()!=2 || HW(Subs[1])!=HW(Subs[0])+1 || Quads[HW(Subs[0])])
      PrintFatalError(Reg->getLoc(),"xda ARM: invalid quad register-list alias");
    Quads[HW(Subs[0])]=Target.getRegBank().getReg(Reg)->EnumValue;
  }
  OS << "const list_quad:Array[USize] = [";
  for (unsigned Reg:Quads) OS << Reg << "u,";
  OS << "];\n";
}

void emitArmListMatch(raw_ostream &OS, ArmListClass Kind, StringRef Arg,
                      StringRef Token, StringRef Slot, uint64_t Mask,
                      unsigned APSR, unsigned VPR) {
  using K=ArmListClass;
  const auto General=armGeneralList(Kind);
  const auto Double=Kind==K::Double || Kind==K::DoubleStatus;
  const bool HasVPR=Kind==K::SingleStatus || Kind==K::DoubleStatus;
  const unsigned Status=HasVPR?VPR:Kind==K::GeneralStatus?APSR:0;
  OS << "let " << Arg << " = reglist_operands.parse(t, " << Token << ", list_"
     << (Kind==K::GeneralStatus?"general_status":General?"general":Double?"double":"single") << "[..], list_"
     << (Double?"quad[..]":"quad[0u..0u]") << ", " << Status << "u, "
     << (HasVPR?"true":"false") << ", " << (General?"false":"true") << ", "
     << Mask << "u);\nif not " << Arg << ".ok then { return MatchStatus.OperandMismatch; };\n"
     << "operands[" << Slot << "] = op.immediate(" << Arg << ".mask as U64);\n";
}

void emitArmListConversion(raw_ostream &OS, unsigned AsmIndex) {
  const auto Regs="arg"+utostr(AsmIndex)+".regs";
  OS << "let list_at = 0u;\nwhile list_at < " << Regs
     << ".len do { mi.push_reg(" << Regs << "[list_at]); list_at = list_at + 1u; };\n";
}

void emitArmListConstraints(raw_ostream &OS, CodeGenTarget &Target, XdaFeatures &Features,
                            RecordKeeper &RK, const CodeGenInstruction &I,
                            const xda::MatcherRow &Row, unsigned ListSlot,
                            bool Writeback, bool WideQualifier) {
  unsigned Base, Tied;
  if (!I.Operands.hasOperandNamed("Rn",Base)) return;
  const bool HasTied=I.Operands.hasOperandNamed("wb",Tied);
  const unsigned BaseSlot=I.Operands[Base].MIOperandNo;
  const auto Size=I.TheDef->getValueAsInt("Size");
  if (Size==2 && I.mayLoad)
    OS << "if reglist_operands.contains(mi, " << ListSlot << "u, mi.reg(" << BaseSlot
       << "u)) == " << (Writeback?"true":"false")
       << " then { mi.clear(); return MatchStatus.OperandMismatch; };\n";
  if (Size!=4) return;
  const bool Thumb=I.TheDef->isSubClassOf("Thumb2I") || I.TheDef->isSubClassOf("Thumb2XI");
  std::string RejectOverlap;
  if (HasTied && Thumb) RejectOverlap="true";
  if (HasTied && !Thumb && I.mayLoad)
    RejectOverlap="predicates.enabled("+utostr(fixedRequireFeature(Features,RK,"HasV7Ops"))+"u)";
  if (Thumb && I.mayLoad) {
    const auto RequireReg=[&](StringRef Name) {
      const auto *Reg=fixedRegisterRecord(Target,Name);
      if (!Reg) PrintFatalError(I.TheDef->getLoc(),"xda ARM: missing multiple-transfer register "+Name);
      return Reg->EnumValue;
    };
    const auto SP=RequireReg("SP"), LR=RequireReg("LR"), PC=RequireReg("PC");
    // ARMAsmParser validates an unqualified narrow stack-pop spelling first,
    // then widens a high-register list. Its A/R-profile SP allowance survives
    // promotion. An explicitly wide alias uses the ordinary LDM constraint.
    const bool StackPromotion=HasTied && Row.Source!=Row.Result && !WideQualifier &&
        llvm::any_of(Row.Conversion,[&](const auto &Step) {
          return Step.Kind==xda::MatcherConversionKind::Register && Step.Register==SP;
        });
    std::string RejectStack="true";
    if (StackPromotion) {
      RejectStack="predicates.enabled("+utostr(fixedRequireFeature(Features,RK,"FeatureMClass"))+"u)";
      RejectOverlap=RejectStack;
    }
    const auto Contains=[&](unsigned Reg) {
      return "reglist_operands.contains(mi, "+utostr(ListSlot)+"u, "+utostr(Reg)+"u)";
    };
    OS << "if (" << RejectStack << " and " << Contains(SP) << ") or ("
       << Contains(PC) << " and " << Contains(LR)
       << ") then { mi.clear(); return MatchStatus.OperandMismatch; };\n";
  }
  if (!RejectOverlap.empty())
    OS << "if " << RejectOverlap << " and reglist_operands.contains(mi, " << ListSlot
       << "u, mi.reg(" << BaseSlot
       << "u)) then { mi.clear(); return MatchStatus.OperandMismatch; };\n";
}
// ARMAsmParser::processInstruction lowers singleton Thumb-2 multiple
// transfers and the corresponding A32 stack aliases to scalar forms.
void emitArmSingletonList(raw_ostream &OS,CodeGenTarget &Target, const CodeGenInstruction &I,
                          StringRef Spelling, unsigned ListSlot,
                          const std::map<const Record *,unsigned> &IDs) {
  unsigned Base, Writeback, Pred;
  if (I.TheDef->getValueAsInt("Size")!=4 || !I.Operands.hasOperandNamed("Rn",Base) ||
      !I.Operands.hasOperandNamed("wb",Writeback) || !I.Operands.hasOperandNamed("p",Pred))
    return;
  const bool Load=I.mayLoad;
  const auto Mnemonic=[](const CodeGenInstruction &Record) {
    const StringRef Assembly(Record.AsmString);
    return Assembly.take_front(Assembly.find_first_of("$ \t"));
  };
  if (Mnemonic(I)!=(Load?"ldm":"stmdb")) return;
  const bool Thumb=I.TheDef->isSubClassOf("Thumb2I") || I.TheDef->isSubClassOf("Thumb2XI");
  if (!Thumb && Spelling!=(Load?"pop":"push")) return;
  const CodeGenInstruction *Scalar=nullptr;
  for (const auto *Candidate:Target.getInstructionsByEnumValue()) {
    if (Candidate->isPseudo || Mnemonic(*Candidate)!=(Load?"ldr":"str") ||
        !Candidate->TheDef->getValue("Inst") ||
        Candidate->TheDef->getValueAsInt("Size")!=4)
      continue;
    unsigned Addr;
    if (!Candidate->Operands.hasOperandNamed(Load?"offset":"addr",Addr)) continue;
    const auto &O=Candidate->Operands[Addr];
    if (O.EncoderMethodNames.empty() || (Load && !Thumb && O.Rec->getName()!="am2offset_imm"))
      continue;
    const StringRef Method=O.EncoderMethodNames.front();
    const StringRef Needed=Load ? (Thumb?"getT2AddrModeImm8OffsetOpValue":"getAddrMode2OffsetOpValue")
                                : (Thumb?"getT2AddrModeImmOpValue<8,0>":"getAddrModeImm12OpValue");
    if (Method!=Needed || Candidate->Operands.size()!=(Load?5u:4u) ||
        O.MIOperandNo!=(Load?3u:2u) || (!Load && !StringRef(Candidate->AsmString).ends_with("!")))
      continue;
    if (Scalar) PrintFatalError(I.TheDef->getLoc(),"xda ARM singleton transfer: ambiguous scalar layout");
    Scalar=Candidate;
  }
  if (!Scalar) PrintFatalError(I.TheDef->getLoc(),"xda ARM singleton transfer: scalar record missing");
  const auto Address=I.Operands[Base].MIOperandNo, Flags=I.Operands[Pred].MIOperandNo;
  OS << "if mi.used == " << ListSlot+1 << "u then {\n"
     << "let register = mi.reg(" << ListSlot << "u);\n"
     << "let base = mi.reg(" << Address << "u);\n"
     << "let condition = mi.val(" << Flags << "u);\n"
     << "let status = mi.reg(" << Flags+1 << "u);\n"
     << "mi.clear(); mi.opcode = " << IDs.at(Scalar->TheDef) << "u;\n";
  if (Load)
    OS << "mi.push_reg(register); mi.push_reg(base); mi.push_reg(base);\n";
  else
    OS << "mi.push_reg(base); mi.push_reg(register); mi.push_reg(base);\n";
  if (Load && !Thumb) OS << "mi.push_reg(0u);\n";
  OS << "mi.push_imm(" << (Load?"4u64":"0u64 - 4u64") << ");\n"
     << "mi.push_imm(condition); mi.push_reg(status);\n};\n";
}

} // namespace
