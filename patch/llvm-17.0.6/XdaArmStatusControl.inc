// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// CPS and SETPAN overlap rules from LLVM 17 ARMDisassembler.cpp.
namespace {
void EmitArmStateControlHelpers(CodeGenTarget &Target, XdaFeatures &Features,
                                 RecordKeeper &RK, raw_ostream &OS) {
  std::map<unsigned,unsigned> Arm, Thumb;
  std::optional<unsigned> Hint, SetPAN;
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    if (!I->TheDef->getValue("DecoderMethod")) continue;
    const auto Helper=I->TheDef->getValueAsString("DecoderMethod");
    if (Helper=="DecodeCPSInstruction" || Helper=="DecodeT2CPSInstruction") {
      auto &Options=Helper=="DecodeCPSInstruction"?Arm:Thumb;
      if (!Options.try_emplace(I->Operands.size(),ID).second)
        PrintFatalError(I->TheDef->getLoc(),"xda ARM: duplicate CPS operand shape");
    } else if (I->TheDef->isSubClassOf("AInoP") && I->Operands.size()==1 &&
               I->Operands[0].Rec->getName()=="imm0_1") {
      // DecodeTST delegates condition-1111 overlaps to DecodeSETPANInstruction.
      // The destination's own TD decoder is automatic, with exactly bit 9 variable.
      const auto *Bits=I->TheDef->getValueAsBitsInit("Inst");
      unsigned Mask=0,Word=0;
      if (Bits->getNumBits()!=32) continue;
      for (unsigned Bit=0;Bit<32;++Bit)
        if (const auto *Value=dyn_cast<BitInit>(Bits->getBit(Bit))) {
          Mask|=1u<<Bit;
          Word|=unsigned(Value->getValue())<<Bit;
        }
      if (Mask==0xfffffdffu && Word==0xf1100000u) {
        if (SetPAN) PrintFatalError(I->TheDef->getLoc(),"xda ARM: ambiguous processor-state overlap");
        SetPAN=ID;
      }
    } else if (Helper=="DecodeT2HintSpaceInstruction" && !I->TheDef->isSubClassOf("PACBTIHintSpaceInst")) {
      Hint=ID;
    }
  }
  if (Arm.size()!=3 || Thumb.size()!=3 || !Hint || !SetPAN)
    PrintFatalError("xda ARM: incomplete processor-state control records");
  for (bool T2:{false,true}) {
    const auto &IDs=T2?Thumb:Arm;
    OS << "func " << (T2?"decode_thumb_cps":"decode_arm_cps") << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n";
    if (!T2)
      OS << "if (ctx.word & 65568u) != 0u or ((ctx.word >> 20u) & 255u) != 16u then { return Outcome.Failure; };\n";
    OS << "let imod = (ctx.word >> " << (T2?9:18) << "u) & 3u;\n"
       << "if imod == 1u then { return Outcome.Failure; };\n"
       << "let change_mode = ((ctx.word >> " << (T2?8:17) << "u) & 1u) != 0u;\n"
       << "let flags = (ctx.word >> " << (T2?5:6) << "u) & 7u;\n"
       << "let mode = ctx.word & 31u;\n"
       << "if imod != 0u then {\n"
       << "mi.push_unsigned_field(imod); mi.push_unsigned_field(flags);\n"
       << "if change_mode then { mi.opcode = " << IDs.at(3) << "u; mi.push_unsigned_field(mode); return Outcome.Success; };\n"
       << "mi.opcode = " << IDs.at(2) << "u;\n"
       << "return if mode == 0u then { Outcome.Success } else { Outcome.SoftFail };\n};\n"
       << "if change_mode then {\nmi.opcode = " << IDs.at(1) << "u; mi.push_unsigned_field(mode);\n"
       << "return if flags == 0u then { Outcome.Success } else { Outcome.SoftFail };\n};\n";
    if (T2)
      OS << "let immediate = ctx.word & 255u;\nif immediate > 4u then { return Outcome.Failure; };\n"
         << "mi.opcode = " << *Hint << "u; mi.push_unsigned_field(immediate);\nOutcome.Success\n};\n";
    else
      OS << "mi.opcode = " << IDs.at(1) << "u; mi.push_unsigned_field(mode);\nOutcome.SoftFail\n};\n";
  }
  OS << "func decode_setpan(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
     << "if not ctx.predicates.enabled(" << fixedRequireFeature(Features,RK,"HasV8_1aOps")
     << "u) or not ctx.predicates.enabled(" << fixedRequireFeature(Features,RK,"HasV8Ops")
     << "u) then { return Outcome.Failure; };\n"
     << "if (ctx.word >> 20u) != 3857u or (ctx.word & 240u) != 0u then { return Outcome.Failure; };\n"
     << "mi.opcode = " << *SetPAN << "u;\nmi.push_unsigned_field((ctx.word >> 9u) & 1u);\n"
     << "if (ctx.word & 1047567u) != 0u then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
}

template <typename EmitRegister>
void EmitArmStatusOverlap(CodeGenTarget &Target, unsigned Program, StringRef Helper,
                           raw_ostream &OS, EmitRegister EmitReg) {
  const bool Test=Helper=="DecodeTSTInstruction";
  const bool Swap=Helper=="DecodeSwap";
  const bool Multiply=Helper=="DecodeSMLAInstruction";
  const auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  auto GPR=xdaScalarRegisterDecoder(Target,Test?"DecodeGPRRegisterClass":"DecodeGPRnopcRegisterClass");
  if (!GPR || !CPSR) PrintFatalError("xda ARM: missing status-overlap register class");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let condition = (ctx.word >> 28u) & 15u;\n"
      << "if condition == 15u then { return " << (Test?"decode_setpan":"decode_arm_cps") << "(ctx, mi); };\n"
      << "let soft_fail = false;\n";
  if (Swap)
    Out << "let base = (ctx.word >> 16u) & 15u;\n"
        << "soft_fail = base == ((ctx.word >> 12u) & 15u) or base == (ctx.word & 15u);\n";
  unsigned Index=0;
  if (!Test)
    EmitReg(Out,*GPR,Multiply?"((ctx.word >> 16u) & 15u)":"((ctx.word >> 12u) & 15u)",
            utostr(Index++),"Outcome.Failure");
  if (Test)
    EmitReg(Out,*GPR,"((ctx.word >> 16u) & 15u)",utostr(Index++),"Outcome.Failure");
  EmitReg(Out,*GPR,"(ctx.word & 15u)",utostr(Index++),"Outcome.Failure");
  if (!Test)
    EmitReg(Out,*GPR,Multiply?"((ctx.word >> 8u) & 15u)":"((ctx.word >> 16u) & 15u)",
            utostr(Index++),"Outcome.Failure");
  if (Multiply)
    EmitReg(Out,*GPR,"((ctx.word >> 12u) & 15u)",utostr(Index++),"Outcome.Failure");
  Out << "mi.push_unsigned_field(condition); mi.push_reg(if condition == 14u then { 0u } else { "
      << CPSR->EnumValue << "u });\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace
