// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compound ARM MC operand construction from LLVM 17 ARMDisassembler.cpp.
// Implicit registers, table lists and loop forms use their RecordKeeper roles.
namespace {
void EmitArmWholeTransferTypes(raw_ostream &OS) {
  OS << "enum LoopForm { Counter, End, EndUpdate, While, Do };\n"
     << "class VfpRegisterTransfer { before:USize, after:USize, core:Bool };\n"
     << "func empty_vfp_transfer():VfpRegisterTransfer {\n"
     << "VfpRegisterTransfer { before = 0u, after = 0u, core = false }\n};\n";
}

void EmitArmWholeTransferSetup(CodeGenTarget &Target, const CodeGenInstruction &I,
                               raw_ostream &OS) {
  auto Helper=I.TheDef->getValueAsString("DecoderMethod");
  if (Helper=="DecodeTBLInstruction") {
    auto Pair=llvm::any_of(I.Operands,[](const auto &Op) { return Op.Rec->getName()=="VecListDPair"; });
    OS << "ctx.table_pair = " << (Pair?"true":"false") << "; ";
  } else if (Helper=="DecodeLOLoop") {
    unsigned Link=0;
    bool Backward=false, Forward=false;
    for (const auto &Op:I.Operands) {
      Link+=Op.Rec->getName()=="GPRlr";
      Backward |= Op.Rec->getName()=="lelabel_u11";
      Forward |= Op.Rec->getName()=="wlslabel_u11";
    }
    OS << "ctx.loop = LoopForm." << (Backward?(Link?"EndUpdate":"End"):Forward?"While":Link?"Do":"Counter")
       << "; ";
  } else if (Helper=="DecodeForVMRSandVMSR") {
    auto *FPSCR=fixedRegisterRecord(Target,"FPSCR_NZCV");
    auto *VPR=fixedRegisterRecord(Target,"VPR");
    if (!FPSCR || !VPR) PrintFatalError("xda ARM decoder: missing VFP register transfer identities");
    unsigned Before=0, After=0;
    bool Core=false;
    for (const auto &Op:I.Operands) {
      if (Op.Name=="Rt") Core=true;
      unsigned System=Op.Rec->getName()=="cl_FPSCR_NZCV"?FPSCR->EnumValue:
                      Op.Rec->getName()=="VCCR"?VPR->EnumValue:0;
      if (System) (Core?After:Before)=System;
    }
    OS << "ctx.vfp_transfer = VfpRegisterTransfer { before = " << Before << "u, after = " << After
       << "u, core = " << (Core?"true":"false") << " }; ";
  }
}

template <typename EmitRegister>
void EmitArmVfpRegisterTransfer(CodeGenTarget &Target, unsigned Program, unsigned V8,
                                 raw_ostream &OS, EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto NoPC=xdaScalarRegisterDecoder(Target,"DecodeGPRnopcRegisterClass");
  auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  if (!GPR || !NoPC || !CPSR) PrintFatalError("xda ARM decoder: missing VFP transfer register domain");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let soft_fail = false;\n"
      << "if ctx.vfp_transfer.before != 0u then { mi.push_reg(ctx.vfp_transfer.before); };\n"
      << "if ctx.vfp_transfer.core then {\nlet rt = (ctx.word >> 12u) & 15u;\n"
      << "if ctx.thumb and not ctx.predicates.enabled(" << V8 << "u) then {\n"
      << "if rt == 13u or rt == 15u then { soft_fail = true; };\n";
  EmitReg(Out,*GPR,"rt","legacy","Outcome.Failure");
  Out << "} else {\n";
  EmitReg(Out,*NoPC,"rt","core","Outcome.Failure");
  Out << "};\n};\n"
      << "if ctx.vfp_transfer.after != 0u then { mi.push_reg(ctx.vfp_transfer.after); };\n"
      << "let cond = if ctx.thumb then { 14u } else { (ctx.word >> 28u) & 15u };\n"
      << "if cond == 15u then { return Outcome.Failure; };\n"
      << "mi.push_unsigned_field(cond); mi.push_reg(if cond == 14u then { 0u } else { "
      << CPSR->EnumValue << "u });\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}

template <typename EmitRegister>
void EmitArmVectorTable(CodeGenTarget &Target, unsigned Program, raw_ostream &OS,
                        EmitRegister EmitReg) {
  auto DPR=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
  auto Pair=xdaScalarRegisterDecoder(Target,"DecodeDPairRegisterClass");
  if (!DPR || !Pair) PrintFatalError("xda ARM decoder: missing vector table register classes");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let rd = ((ctx.word >> 12u) & 15u) | ((ctx.word >> 18u) & 16u);\n"
      << "let rn = ((ctx.word >> 16u) & 15u) | ((ctx.word >> 3u) & 16u);\n"
      << "let rm = (ctx.word & 15u) | ((ctx.word >> 1u) & 16u);\n";
  EmitReg(Out,*DPR,"rd","dest","Outcome.Failure");
  Out << "if (ctx.word & 64u) != 0u then {\n";
  EmitReg(Out,*DPR,"rd","old","Outcome.Failure");
  Out << "};\nif ctx.table_pair then {\n";
  EmitReg(Out,*Pair,"rn","tuple","Outcome.Failure");
  Out << "} else {\n";
  EmitReg(Out,*DPR,"rn","table","Outcome.Failure");
  Out << "};\n";
  EmitReg(Out,*DPR,"rm","index","Outcome.Failure");
  Out << "Outcome.Success\n};\n";
  OS << Out.str();
}

template <typename EmitRegister>
void EmitArmLowOverheadLoop(CodeGenTarget &Target, unsigned Program, raw_ostream &OS,
                             EmitRegister EmitReg) {
  const auto *LR=fixedRegisterRecord(Target,"LR");
  auto GPR=xdaScalarRegisterDecoder(Target,"DecoderGPRRegisterClass");
  if (!LR || !GPR) PrintFatalError("xda ARM decoder: missing loop register class");
  std::optional<unsigned> Counter;
  uint32_t FixedWord=0, Ignore=0;
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    if (!I->TheDef->getValue("DecoderMethod") ||
        I->TheDef->getValueAsString("DecoderMethod")!="DecodeLOLoop" || I->Operands.size()!=1 ||
        !I->Operands[0].Rec->isSubClassOf("PredicateOperand")) continue;
    if (Counter) PrintFatalError(I->TheDef->getLoc(),"xda ARM decoder: ambiguous loop counter record");
    Counter=ID;
    const auto *Word=I->TheDef->getValueAsBitsInit("Inst");
    const auto *Optional=I->TheDef->getValueAsBitsInit("SoftFail");
    for (unsigned Bit=0;Bit<32;++Bit) {
      const auto *Value=dyn_cast<BitInit>(Word->getBit(Bit));
      const auto *Soft=dyn_cast<BitInit>(Optional->getBit(Bit));
      if (!Value || !Soft) PrintFatalError(I->TheDef->getLoc(),"xda ARM decoder: variable loop counter encoding");
      FixedWord|=uint32_t(Value->getValue())<<Bit;
      Ignore|=uint32_t(Soft->getValue())<<Bit;
    }
  }
  if (!Counter) PrintFatalError("xda ARM decoder: missing loop counter");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "if ctx.loop == LoopForm.Counter then { return Outcome.Success; };\n"
      << "let offset = (((ctx.word >> 11u) & 1u) | (ctx.word & 2046u)) << 1u;\n"
      << "if ctx.loop == LoopForm.EndUpdate then { mi.push_reg(" << LR->EnumValue
      << "u); mi.push_reg(" << LR->EnumValue << "u); };\n"
      << "if ctx.loop == LoopForm.EndUpdate or ctx.loop == LoopForm.End then {"
         " mi.push_imm(0u64 - (offset as U64)); return Outcome.Success; };\n"
      << "let rn = (ctx.word >> 16u) & 15u;\n"
      << "if ctx.loop == LoopForm.Do and rn == 15u then {\n"
      << "if (ctx.word & " << ~Ignore << "u) != " << (FixedWord & ~Ignore)
      << "u then { return Outcome.Failure; };\n"
      << "mi.opcode = " << *Counter << "u; ctx.loop = LoopForm.Counter;\n"
      << "return if ctx.word == " << FixedWord << "u then { Outcome.Success } else { Outcome.SoftFail };\n};\n"
      << "let soft_fail = false;\nmi.push_reg(" << LR->EnumValue << "u);\n";
  EmitReg(Out,*GPR,"rn","core","Outcome.Failure");
  Out << "if ctx.loop == LoopForm.While then { mi.push_unsigned_field(offset); };\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace

namespace {
template <typename EmitRegister>
void EmitArmMveMisc(CodeGenTarget &Target, unsigned Program, StringRef Helper,
                      raw_ostream &OS, EmitRegister EmitReg) {
  const auto *VPR=fixedRegisterRecord(Target,"VPR");
  const auto *FPSCR=fixedRegisterRecord(Target,"FPSCR_NZCV");
  auto MQPR=xdaScalarRegisterDecoder(Target,"DecodeMQPRRegisterClass");
  auto QPR=xdaScalarRegisterDecoder(Target,"DecodeQPRRegisterClass");
  auto DPR=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
  auto GPR=xdaScalarRegisterDecoder(Target,"DecoderGPRRegisterClass");
  if (!VPR || !FPSCR || !MQPR || !QPR || !DPR || !GPR)
    PrintFatalError("xda ARM: missing vector helper register domains");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n";
  if (Helper=="DecodeMVEVPNOT") {
    Out << "mi.push_reg(" << VPR->EnumValue << "u); mi.push_reg(" << VPR->EnumValue << "u);\n";
  } else if (Helper=="DecodeMveVCTP") {
    Out << "let soft_fail = false;\nmi.push_reg(" << VPR->EnumValue << "u);\n";
    EmitReg(Out,*GPR,"((ctx.word >> 16u) & 15u)","count","Outcome.Failure");
    Out << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
    OS << Out.str();
    return;
  } else if (Helper=="DecodeVSHLMaxInstruction") {
    EmitReg(Out,*QPR,"(((ctx.word >> 12u) & 15u) | ((ctx.word >> 18u) & 16u))","result","Outcome.Failure");
    EmitReg(Out,*DPR,"((ctx.word & 15u) | ((ctx.word >> 1u) & 16u))","input","Outcome.Failure");
    Out << "mi.push_unsigned_field(8u << ((ctx.word >> 18u) & 3u));\n";
  } else if (Helper=="DecodeMVEVADCInstruction") {
    Out << "let qd = ((ctx.word >> 13u) & 7u) | ((ctx.word >> 19u) & 8u);\n";
    EmitReg(Out,*MQPR,"qd","destination","Outcome.Failure");
    Out << "mi.push_reg(" << FPSCR->EnumValue << "u);\n";
    EmitReg(Out,*MQPR,"(((ctx.word >> 17u) & 7u) | ((ctx.word >> 4u) & 8u))","left","Outcome.Failure");
    EmitReg(Out,*MQPR,"(((ctx.word >> 1u) & 7u) | ((ctx.word >> 2u) & 8u))","right","Outcome.Failure");
    Out << "if (ctx.word & 4096u) == 0u then { mi.push_reg(" << FPSCR->EnumValue << "u); };\n"
        << "mi.push_unsigned_field(qd);\n";
  } else if (Helper=="DecodeMVEModImmInstruction") {
    Out << "let mode = (ctx.word >> 8u) & 15u;\n"
        << "if mode == 15u and (ctx.word & 32u) != 0u then { return Outcome.Failure; };\n";
    EmitReg(Out,*MQPR,"(((ctx.word >> 13u) & 7u) | ((ctx.word >> 19u) & 8u))","dest","Outcome.Failure");
    Out << "mi.push_unsigned_field((ctx.word & 15u) | ((ctx.word >> 12u) & 112u) | ((ctx.word >> 21u) & 128u)"
           " | (mode << 8u) | ((ctx.word & 32u) << 7u));\n";
  }
  Out << "Outcome.Success\n};\n";
  OS << Out.str();
}
} // namespace
