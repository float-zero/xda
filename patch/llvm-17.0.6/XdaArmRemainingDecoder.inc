// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// LLVM ARM disassembler roles for trace synchronization and vector operands.
namespace {
template <typename EmitRegister>
void EmitArmRemainingProgram(CodeGenTarget &Target,unsigned Program,StringRef Helper,
                             raw_ostream &OS,EmitRegister EmitReg) {
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let soft_fail = false;\n";
  if (Helper=="DecodeTSBInstruction") {
    // TSB's singleton CSYNC option has no encoding bits.
    Out << "mi.push_unsigned_field(0u);\nOutcome.Success\n};\n";
  } else if (Helper=="DecodeMVEVCVTt1fp") {
    auto MQPR=xdaScalarRegisterDecoder(Target,"DecodeMQPRRegisterClass");
    if (!MQPR) PrintFatalError("xda ARM: missing MVE VCVT vector bank");
    Out << "let amount = 64u - ((ctx.word >> 16u) & 63u);\n"
        << "let limit = if ((ctx.word >> 9u) & 1u) != 0u then { 32u } else { 16u };\n"
        << "if amount > limit then { return Outcome.Failure; };\n";
    EmitReg(Out,*MQPR,"(((ctx.word >> 19u) & 8u) | ((ctx.word >> 13u) & 7u))","vconvert_dest","Outcome.Failure");
    EmitReg(Out,*MQPR,"(((ctx.word >> 2u) & 8u) | ((ctx.word >> 1u) & 7u))","vconvert_source","Outcome.Failure");
    Out << "mi.push_unsigned_field(amount);\nOutcome.Success\n};\n";
  } else if (Helper=="DecodeVSCCLRM") {
    auto Double=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
    auto Single=xdaScalarRegisterDecoder(Target,"DecodeSPRRegisterClass");
    const auto *VPR=fixedRegisterRecord(Target,"VPR");
    if (!Double || !Single || !VPR) PrintFatalError("xda ARM: missing clear-multiple register banks");
    Out << "mi.push_unsigned_field(14u);\nmi.push_reg(0u);\n"
        << "let wide = ((ctx.word >> 8u) & 1u) != 0u;\n"
        << "let pos = if wide then { ((ctx.word >> 18u) & 16u) | ((ctx.word >> 12u) & 15u) } "
           "else { ((ctx.word >> 22u) & 1u) | ((ctx.word >> 11u) & 30u) };\n"
        << "let count = if wide then { (ctx.word >> 1u) & 127u } else { ctx.word & 255u };\n"
        << "if count == 0u then { count = 1u; soft_fail = true; };\n"
        << "if wide and count > 16u then { count = 16u; soft_fail = true; };\n"
        << "if pos + count > 32u then { count = 32u - pos; soft_fail = true; };\n"
        << "let end = pos + count;\nwhile pos < end do {\nif wide then {\n";
    EmitReg(Out,*Double,"pos","clear_double","Outcome.Failure");
    Out << "} else {\n";
    EmitReg(Out,*Single,"pos","clear_single","Outcome.Failure");
    Out << "};\npos = pos + 1u;\n};\nmi.push_reg(" << VPR->EnumValue << "u);\n"
        << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  } else {
    auto Double=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
    auto Quad=xdaScalarRegisterDecoder(Target,"DecodeQPRRegisterClass");
    if (!Double || !Quad) PrintFatalError("xda ARM: missing complex SIMD register banks");
    Out << "let vd = ((ctx.word >> 12u) & 15u) | ((ctx.word >> 18u) & 16u);\n"
        << "let vn = ((ctx.word >> 16u) & 15u) | ((ctx.word >> 3u) & 16u);\n"
        << "if ((ctx.word >> 6u) & 1u) != 0u then {\n";
    EmitReg(Out,*Quad,"vd","quad_dest","Outcome.Failure");
    Out << "mi.push_reg(regquad_dest);\n";
    EmitReg(Out,*Quad,"vn","quad_source","Outcome.Failure");
    Out << "} else {\n";
    EmitReg(Out,*Double,"vd","double_dest","Outcome.Failure");
    Out << "mi.push_reg(regdouble_dest);\n";
    EmitReg(Out,*Double,"vn","double_source","Outcome.Failure");
    Out << "};\n";
    EmitReg(Out,*Double,"((ctx.word & 15u) | ((ctx.word >> 1u) & 16u))","lane_source","Outcome.Failure");
    Out << "mi.push_unsigned_field(0u);\nmi.push_unsigned_field((ctx.word >> 20u) & 3u);\nOutcome.Success\n};\n";
  }
  OS << Out.str();
}
} // namespace
