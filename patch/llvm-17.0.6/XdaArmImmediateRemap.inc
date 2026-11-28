// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Thumb2 PC/SP immediate forms and MVE overlapping scalar shifts.
namespace {
template <typename EmitRegister>
void EmitArmThumbImmediateRemap(CodeGenTarget &Target,unsigned Program,StringRef Helper,
                                raw_ostream &OS,EmitRegister EmitReg) {
  const bool Adr=Helper=="DecodeT2Adr";
  const auto Bank=xdaScalarRegisterDecoder(Target,Adr?"DecoderGPRRegisterClass":"DecodeGPRspRegisterClass");
  const auto *PC=fixedRegisterRecord(Target,"PC");
  const auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  if (!Bank || !PC || !CPSR) PrintFatalError("xda ARM: missing Thumb immediate register roles");
  std::map<unsigned,unsigned> Rows;
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    const auto &R=*I->TheDef;
    if (!R.isSubClassOf("T2I") && !R.isSubClassOf("T2sI")) continue;
    const auto Width=xdaArmNeonSelector(R,25,1);
    const auto Sign=xdaArmNeonSelector(R,23,1);
    if (!Width || !Sign) continue;
    if (Adr) {
      // ADR with subtract-zero decodes as the wide subtraction with Rn=PC.
      if (*Width!=1 || *Sign!=1 || xdaArmNeonSelector(R,21,2)!=1 ||
          I->Operands.size()!=4 || I->Operands[0].Rec->getName()!="rGPR" ||
          I->Operands[1].Rec->getName()!="GPR" || I->Operands[2].Rec->getName()!="imm0_4095") continue;
    } else if (R.getValueAsString("DecoderMethod")!="DecodeT2AddSubSPImm") continue;
    if (!Rows.try_emplace((*Width<<1)|*Sign,ID).second)
      PrintFatalError(R.getLoc(),"xda ARM: ambiguous Thumb immediate remap");
  }
  if (Rows.size()!=(Adr?1u:4u))
    PrintFatalError("xda ARM: incomplete Thumb immediate remap");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let sign = (ctx.word >> 21u) & 1u;\n"
      << "if sign != ((ctx.word >> 23u) & 1u) then { return Outcome.Failure; };\n"
      << "let value = (ctx.word & 255u) | ((ctx.word >> 4u) & 1792u) | ((ctx.word >> 15u) & 2048u);\n"
      << "let soft_fail = false;\n";
  EmitReg(Out,*Bank,"((ctx.word >> 8u) & 15u)","dst","Outcome.Failure");
  if (Adr) {
    Out << "if sign != 0u then {\nif value == 0u then { mi.opcode = " << Rows.at(3)
        << "u; mi.push_reg(" << PC->EnumValue << "u); } else { value = 0u - value; };\n};\n"
        << "mi.push_unsigned_field(value);\n";
  } else {
    EmitReg(Out,*Bank,"((ctx.word >> 16u) & 15u)","src","Outcome.Failure");
    Out << "let plain = ((ctx.word >> 25u) & 1u) != 0u;\n"
        << "if plain then {\nmi.opcode = if sign == 0u then { " << Rows.at(2)
        << "u } else { " << Rows.at(3) << "u };\nmi.push_unsigned_field(value);\n"
        << "} else {\nmi.opcode = if sign == 0u then { " << Rows.at(0)
        << "u } else { " << Rows.at(1) << "u };\n"
        << "mi.push_imm(arm_immediate.decode_thumb(value as U64));\n"
        << "mi.push_reg(if ((ctx.word >> 20u) & 1u) == 0u then { 0u } else { "
        << CPSR->EnumValue << "u });\n};\n";
  }
  Out << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}

template <typename EmitRegister>
void EmitArmMveLongShift(CodeGenTarget &Target,unsigned Program,raw_ostream &OS,EmitRegister EmitReg) {
  const auto Even=xdaScalarRegisterDecoder(Target,"DecodetGPREvenRegisterClass");
  const auto Odd=xdaScalarRegisterDecoder(Target,"DecodetGPROddRegisterClass");
  const auto General=xdaScalarRegisterDecoder(Target,"DecoderGPRRegisterClass");
  if (!Even || !Odd || !General) PrintFatalError("xda ARM: missing scalar vector shift banks");
  std::map<unsigned,unsigned> Singles;
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    if (!I->TheDef->isSubClassOf("MVE_ScalarShiftSRegReg")) continue;
    auto Signed=xdaArmNeonSelector(*I->TheDef,5,1);
    if (!Signed || !Singles.try_emplace(*Signed,ID).second)
      PrintFatalError(I->TheDef->getLoc(),"xda ARM: invalid MVE scalar shift selector");
  }
  if (Singles.size()!=2) PrintFatalError("xda ARM: incomplete MVE overlapping shifts");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let soft_fail = false;\n"
      << "let high = (ctx.word >> 8u) & 14u;\nlet amount = (ctx.word >> 12u) & 15u;\n"
      << "if high == 14u then {\n"
      << "let dest = (ctx.word >> 16u) & 15u;\n"
      << "mi.opcode = if ((ctx.word >> 5u) & 1u) == 0u then { "
      << Singles.at(0) << "u } else { " << Singles.at(1) << "u };\n";
  EmitReg(Out,*General,"dest","scalar","Outcome.Failure");
  Out << "mi.push_reg(regscalar);\n";
  EmitReg(Out,*General,"amount","scalar_amount","Outcome.Failure");
  Out << "return if soft_fail or ((ctx.word >> 6u) & 7u) != 4u or dest == amount then { Outcome.SoftFail } "
      << "else { Outcome.Success };\n};\n";
  EmitReg(Out,*Even,"((ctx.word >> 16u) & 14u)","dst_lo","Outcome.Failure");
  EmitReg(Out,*Odd,"high","dst_hi","Outcome.Failure");
  Out << "mi.push_reg(regdst_lo);\nmi.push_reg(regdst_hi);\n";
  EmitReg(Out,*General,"amount","pair_amount","Outcome.Failure");
  Out << "if ((ctx.word >> 16u) & 1u) != 0u then { mi.push_unsigned_field((ctx.word >> 7u) & 1u); };\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace
