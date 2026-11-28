// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
StringRef riscvObjectOperand(const CodeGenInstruction &Instruction) {
  if (Instruction.Namespace != "RISCV" || !Instruction.TheDef->getValueAsBit("isPseudo") ||
      Instruction.TheDef->getValueAsBit("isCodeGenOnly") || Instruction.AsmString.empty())
    return {};
  StringRef Symbol;
  for (const auto &Operand : Instruction.Operands) {
    auto Name = Operand.Rec->getName();
    if (Name != "bare_symbol" && Name != "call_symbol" &&
        Name != "pseudo_jump_symbol" && Name != "tprel_add_symbol")
      continue;
    if (!Symbol.empty())
      PrintFatalError(Instruction.TheDef->getLoc(), "xda RISC-V: multiple symbolic MC operands");
    Symbol = Name;
  }
  return Symbol;
}
}
