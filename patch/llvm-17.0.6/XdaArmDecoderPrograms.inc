// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Whole-instruction operand sequences from LLVM 17 ARMDisassembler.cpp.
namespace {
std::optional<std::vector<xda::DecoderOperand>> xdaArmInstructionProgram(StringRef Helper) {
  if (Helper=="DecodeThumbTableBranch")
    return std::vector<xda::DecoderOperand>{
        {"DecodeGPRRegisterClass", true, 0, {{16, 4, 0}}},
        {"DecoderGPRRegisterClass", true, 0, {{0, 4, 0}}}};
  if (Helper=="DecodeThumbAddSPImm") {
    const xda::DecoderOperand Stack{"DecodeGPRRegisterClass", true, 13, {}};
    return std::vector<xda::DecoderOperand>{Stack, Stack, {"", true, 0, {{0, 7, 0}}}};
  }
  if (Helper=="DecodeThumbCPS")
    return std::vector<xda::DecoderOperand>{
        {"", true, 2, {{4, 1, 0}}}, {"", true, 0, {{0, 3, 0}}}};
  if (Helper=="DecodeT2BInstruction")
    return std::vector<xda::DecoderOperand>{
        {"DecodeThumbBLTargetOperand", true, 0,
         {{0, 11, 0}, {16, 10, 11}, {11, 1, 21}, {13, 1, 22}, {26, 1, 23}}}};
  return {};
}
} // namespace

namespace {
template <typename EmitRegister>
void EmitArmSpecialIntegerTransfer(CodeGenTarget &Target, unsigned Program, StringRef Helper,
                                    raw_ostream &OS, EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto ThumbLow=xdaScalarRegisterDecoder(Target,"DecodetGPRRegisterClass");
  auto Restricted=xdaScalarRegisterDecoder(Target,Helper=="DecodeT2MOVTWInstruction"?
      "DecoderGPRRegisterClass":"DecodeGPRnopcRegisterClass");
  const auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  const auto *SP=fixedRegisterRecord(Target,"SP");
  if (!GPR || !ThumbLow || !Restricted || !SP || !CPSR)
    PrintFatalError("xda ARM: missing core registers");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n";
  if (Helper=="DecodeThumbAddSPReg") {
    Out << "if ctx.arm_fixed_sp then {\nmi.push_reg(" << SP->EnumValue << "u);\nmi.push_reg("
        << SP->EnumValue << "u);\n";
    EmitReg(Out,*GPR,"((ctx.word >> 3u) & 15u)","source","Outcome.Failure");
    Out << "} else {\nlet dest = (ctx.word & 7u) | ((ctx.word >> 4u) & 8u);\n";
    EmitReg(Out,*GPR,"dest","variable","Outcome.Failure");
    Out << "mi.push_reg(" << SP->EnumValue << "u);\n";
    EmitReg(Out,*GPR,"dest","tied","Outcome.Failure");
    Out << "};\nOutcome.Success\n};\n";
  } else if (Helper=="DecodeThumbAddSpecialReg") {
    EmitReg(Out,*ThumbLow,"((ctx.word >> 8u) & 7u)","dest","Outcome.Failure");
    Out << "if ctx.arm_fixed_sp then { mi.push_reg(" << SP->EnumValue << "u); };\n"
         << "mi.push_unsigned_field(ctx.word & 255u);\nOutcome.Success\n};\n";
  } else {
    const bool T2=Helper=="DecodeT2MOVTWInstruction";
    Out << "let dest = (ctx.word >> " << (T2?8:12) << "u) & 15u;\n"
        << "let soft_fail = false;\n"
        << "let value = (((ctx.word >> 16u) & 15u) << 12u) | "
        << (T2?"(ctx.word & 255u) | (((ctx.word >> 12u) & 7u) << 8u) | (((ctx.word >> 26u) & 1u) << 11u)"
              :"(ctx.word & 4095u)") << ";\n";
    EmitReg(Out,*Restricted,"dest","dest","Outcome.Failure");
    Out << "if ctx.operand_tied then {\n";
    EmitReg(Out,*Restricted,"dest","tied","Outcome.Failure");
    Out << "};\nmi.push_unsigned_field(value);\n";
    if (!T2)
      Out << "let condition = (ctx.word >> 28u) & 15u;\n"
          << "if condition == 15u then { return Outcome.Failure; };\nmi.push_unsigned_field(condition);\n"
          << "mi.push_reg(if condition == 14u then { 0u } else { " << CPSR->EnumValue << "u });\n";
    Out << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  }
  OS << Out.str();
}
} // namespace
