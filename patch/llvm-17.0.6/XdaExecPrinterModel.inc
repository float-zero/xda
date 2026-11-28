// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Target helper ABI adapters. Syntax and MC bindings come from the shared model.
bool LowerX86Printer(const AsmWriterOperand &Op, const CodeGenInstruction &,
                     XdaPrinterOperation &Out) {
  if (Op.Str == "printOperand") Out.Kind = XdaPrinterKind::Operand;
  else if (Op.Str == "printMemReference") Out.Kind = XdaPrinterKind::Memory;
  else if (Op.Str == "printPCRelImm") Out.Kind = XdaPrinterKind::RelativeLabel;
  else if (Op.Str == "printCondCode") Out.Kind = XdaPrinterKind::Condition;
  else if (Op.Str == "printU8Imm") Out.Kind = XdaPrinterKind::UnsignedByte;
  else {
    static const std::pair<StringRef, unsigned> MemoryPrinters[] = {
      {"printbytemem", 8}, {"printwordmem", 16}, {"printdwordmem", 32},
      {"printqwordmem", 64}, {"printtbytemem", 80}, {"printxmmwordmem", 128}
    };
    for (const auto &Entry : MemoryPrinters) if (Op.Str == Entry.first) {
      Out.Kind = XdaPrinterKind::Memory; Out.Parameter = Entry.second;
      return true;
    }
    return false;
  }
  return true;
}
bool LowerRiscVPrinter(const AsmWriterOperand &Op, const CodeGenInstruction &,
                       XdaPrinterOperation &Out) {
  if (Op.Str == "printOperand") Out.Kind = XdaPrinterKind::Operand;
  else if (Op.Str == "printBranchOperand") Out.Kind = XdaPrinterKind::RelativeLabel;
  else if (Op.Str == "printFenceArg") Out.Kind = XdaPrinterKind::Fence;
  else if (Op.Str == "printCSRSystemRegister") Out.Kind = XdaPrinterKind::SystemRegister;
  else if (Op.Str == "printFRMArg") Out.Kind = XdaPrinterKind::Rounding;
  else if (Op.Str == "printZeroOffsetMemOp") Out.Kind = XdaPrinterKind::IndirectRegister;
  else return false;
  return true;
}
bool LowerExecPrinter(const CodeGenInstruction &I, RunInst &D, bool X86) {
  auto Printer = CollectPrinter(I, D.UID, X86 ? 1 : 0,
                               X86 ? LowerX86Printer : LowerRiscVPrinter, false);
  if (!Printer.Complete) return false;
  for (const auto &Command : Printer.Commands) {
    if (!Command.IsOperand) {
      std::string Text = Command.Literal;
      std::replace(Text.begin(), Text.end(), '\t', ' ');
      D.Syntax.push_back({false, 0, std::move(Text)});
      continue;
    }
    const auto &Print = Command.Operation;
    // Exec operands group a whole memory address; LLVM MC indices count its
    // components. Resolve through CodeGen's binding, never use MC index as J.
    auto Sub = I.Operands.getSubOperandNumber(Print.Operand);
    unsigned J = Sub.first;
    if (Sub.second || J >= D.Ops.size()) return false;
    auto &O = D.Ops[J];
    switch (Print.Kind) {
    case XdaPrinterKind::Operand: break;
    case XdaPrinterKind::Memory:
      if (O.Kind != RunKind::Memory || (Print.Parameter && O.Width && O.Width != Print.Parameter)) return false;
      if (Print.Parameter) O.Width = Print.Parameter;
      break;
    case XdaPrinterKind::RelativeLabel:
      if (O.Kind != RunKind::Immediate) return false;
      // RV branch operands already carry byte offsets; X86 displacements
      // require the end-of-instruction address supplied by its runtime.
      if (X86 && !O.Relative) return false;
      break;
    case XdaPrinterKind::Condition:
      if (O.Source != RunSource::Condition) return false;
      break;
    case XdaPrinterKind::UnsignedByte:
      if (O.Kind != RunKind::Immediate || O.Width != 8 || O.Signed) return false;
      break;
    case XdaPrinterKind::SystemRegister:
      // Keep the supported numeric CSR spelling; named CSR aliases are a
      // separate capability and are not implied by accepting this helper.
      if (O.Kind != RunKind::Immediate || O.Width != 12 || O.Signed) return false;
      break;
    case XdaPrinterKind::Fence:
      if (O.Kind != RunKind::Immediate || O.Source != RunSource::FixedBits) return false;
      O.Source = RunSource::Fence;
      break;
    case XdaPrinterKind::Rounding:
      if (O.Source != RunSource::Rounding) return false;
      D.Syntax.push_back({false, 0, ", "});
      break;
    case XdaPrinterKind::IndirectRegister:
      if (O.Kind != RunKind::Register || O.Source != RunSource::FixedBits) return false;
      O.Source = RunSource::IndirectRegister;
      break;
    default: return false;
    }
    D.Syntax.push_back({true, J, {}});
  }
  return !D.Syntax.empty();
}
