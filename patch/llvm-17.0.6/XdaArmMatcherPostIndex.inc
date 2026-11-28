// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Numeric post-index renderers from ARMAsmParser.cpp.
namespace {
enum class ArmPostIndex { Imm8, Imm8Scaled4, Mode2Immediate, Mode2Register, Mode3, Register };

std::optional<ArmPostIndex> armPostIndexClass(const xda::MatcherClass &C) {
  if (C.Optional) return {};
  using Form=ArmPostIndex;
  if (C.Parser.empty()) {
    if (C.Predicate=="isPostIdxImm8" && C.Render=="addPostIdxImm8Operands")
      return Form::Imm8;
    if (C.Predicate=="isPostIdxImm8s4" && C.Render=="addPostIdxImm8s4Operands")
      return Form::Imm8Scaled4;
    if (C.Predicate=="isAM2OffsetImm" && C.Render=="addAM2OffsetImmOperands")
      return Form::Mode2Immediate;
  }
  if (C.Parser=="parsePostIdxReg") {
    if (C.Predicate=="isPostIdxRegShifted" && C.Render=="addPostIdxRegShiftedOperands")
      return Form::Mode2Register;
    if (C.Predicate=="isPostIdxReg" && C.Render=="addPostIdxRegOperands")
      return Form::Register;
  }
  if (C.Parser=="parseAM3Offset" && C.Predicate=="isAM3Offset" && C.Render=="addAM3OffsetOperands")
    return Form::Mode3;
  return {};
}

void emitArmPostIndexMatch(raw_ostream &OS, ArmPostIndex Form, StringRef Slot, StringRef Token) {
  const auto Var="arg"+Slot.drop_back().str();
  const bool RegisterOnly=Form==ArmPostIndex::Register || Form==ArmPostIndex::Mode2Register;
  const bool ImmediateOnly=!RegisterOnly && Form!=ArmPostIndex::Mode3;
  OS << "let " << Var << "_parsed = operand_tokens.post_index(t, " << Token << ", "
     << (Form==ArmPostIndex::Mode2Register ? "true" : "false") << ");\n"
     << "if not " << Var << "_parsed.ok then { return MatchStatus.OperandMismatch; };\n";
  if (RegisterOnly)
    OS << "if " << Var << "_parsed.register == 0u then { return MatchStatus.OperandMismatch; };\n";
  if (ImmediateOnly)
    OS << "if " << Var << "_parsed.register != 0u then { return MatchStatus.OperandMismatch; };\n";
  const unsigned Scale=Form==ArmPostIndex::Imm8Scaled4 ? 2 : 0;
  const unsigned Maximum=(Form==ArmPostIndex::Mode2Immediate?4095u:255u)<<Scale;
  OS << "if " << Var << "_parsed.magnitude > " << Maximum << "u64";
  if (Scale) OS << " or (" << Var << "_parsed.magnitude & 3u64) != 0u64";
  OS << " then { return MatchStatus.OperandMismatch; };\n";
}

bool emitArmPostIndexConversion(raw_ostream &OS, ArmPostIndex Form, unsigned Slot, unsigned Count) {
  const bool Compact=Form==ArmPostIndex::Imm8 || Form==ArmPostIndex::Imm8Scaled4;
  if (Count!=(Compact?1u:2u)) return false;
  const auto Value="arg"+utostr(Slot)+"_parsed";
  if (!Compact) OS << "mi.push_reg(" << Value << ".register);\n";
  if (Compact) {
    const unsigned Scale=Form==ArmPostIndex::Imm8Scaled4 ? 2 : 0;
    OS << "mi.push_imm((" << Value << ".magnitude >> " << Scale << "u64) | (if "
       << Value << ".negative then { 0u64 } else { 256u64 }));\n";
  } else if (Form==ArmPostIndex::Register) {
    OS << "mi.push_imm(if " << Value << ".negative then { 0u64 } else { 1u64 });\n";
  } else {
    const unsigned Sign=Form==ArmPostIndex::Mode3 ? ARM_AM::getAM3Opc(ARM_AM::sub,0)
                                                  : ARM_AM::getAM2Opc(ARM_AM::sub,0,ARM_AM::no_shift);
    OS << "mi.push_imm((if " << Value << ".negative then { " << Sign
       << "u64 } else { 0u64 }) | ";
    if (Form==ArmPostIndex::Mode2Register)
      OS << "(arm_address_shift(" << Value << ".shift) as U64) | memory.shift_amount(" << Value << ".shift)";
    else
      OS << Value << ".magnitude";
    OS << ");\n";
  }
  return true;
}
} // namespace
