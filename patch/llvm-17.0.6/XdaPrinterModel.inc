// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Shared build-time printer model. Target adapters lower LLVM helper semantics;
// collection, binding identity, conflict checking and parameter parsing are common.
enum class XdaPrinterKind {
  VectorIndex, PostIncrement, ScaledImmediate, SignedImmediate, UnsignedOffset,
  RelativeLabel, PageLabel, Operand, Memory, Condition, Fence, Rounding,
  IndirectRegister, UnsignedByte, SystemRegister, ArmFlags
};
struct XdaPrinterOperation {
  XdaPrinterKind Kind;
  uint64_t Operand = 0;
  uint64_t Parameter = 0;
};
using XdaPrinterKey = std::pair<XdaPrinterKind, uint64_t>;
using XdaInstructionPrinters = std::map<XdaPrinterKey, XdaPrinterOperation>;
using XdaPrinterModel = std::map<unsigned, XdaInstructionPrinters>;
struct XdaNumericPrinterRule {
  const char *Name;
  XdaPrinterKind Kind;
  int64_t Default;
  uint64_t Minimum, Maximum;
};

bool LowerNumericPrinter(StringRef Method, ArrayRef<XdaNumericPrinterRule> Rules,
                         XdaPrinterOperation &Out) {
  StringRef Base = Method.take_front(Method.find('<'));
  for (const auto &Rule : Rules) {
    if (Base != Rule.Name) continue;
    uint64_t Value = 0;
    if (Method == Base) {
      if (Rule.Default < 0)
        PrintFatalError("xda: missing required printer parameter");
      Value = Rule.Default;
    } else {
      StringRef Args = Method.drop_front(Base.size());
      if (!Args.consume_front("<") || !Args.consume_back(">") ||
          Args.trim().getAsInteger(10, Value))
        PrintFatalError("xda: invalid numeric printer parameter");
    }
    if (Value < Rule.Minimum || Value > Rule.Maximum)
      PrintFatalError("xda: printer parameter out of range");
    Out.Kind = Rule.Kind;
    Out.Parameter = Value;
    return true;
  }
  return false;
}

using XdaLowerPrinter = bool (*)(const AsmWriterOperand &,
                                const CodeGenInstruction &,
                                XdaPrinterOperation &);
struct XdaPrinterCommand {
  bool IsOperand = false;
  std::string Literal;
  XdaPrinterOperation Operation{};
};
struct XdaCollectedPrinter {
  XdaInstructionPrinters Bindings;
  std::vector<XdaPrinterCommand> Commands;
  bool Complete = true;
};
// AsmWriterInst stores C++-escaped literal fragments, not runtime text.
std::string PrinterLiteral(StringRef Text) {
  std::string Result;
  for (size_t I = 0; I < Text.size(); ++I) {
    char C = Text[I];
    if (C == '\\') {
      if (++I == Text.size()) PrintFatalError("xda: truncated printer literal");
      switch (Text[I]) {
      case 't': C = '\t'; break;
      case 'n': C = '\n'; break;
      case '"': C = '"'; break;
      case '\\': C = '\\'; break;
      default: PrintFatalError("xda: unsupported printer literal escape");
      }
    }
    Result += C;
  }
  return Result;
}
XdaCollectedPrinter CollectPrinter(const CodeGenInstruction &Inst, unsigned Opcode,
                                   unsigned Variant, XdaLowerPrinter Lower,
                                   bool StrictModifiers = true) {
  XdaCollectedPrinter Result;
  if (Inst.AsmString.empty()) { Result.Complete = false; return Result; }
  AsmWriterInst Writer(Inst, Opcode, Variant);
  for (const auto &Op : Writer.Operands) {
    if (Op.OperandType == AsmWriterOperand::isLiteralTextOperand) {
      Result.Commands.push_back({false, PrinterLiteral(Op.Str), {}});
      continue;
    }
    // LLVM appends a return statement; it is not an emitted printer command.
    if (Op.OperandType == AsmWriterOperand::isLiteralStatementOperand) {
      if (Op.Str != "return;") Result.Complete = false;
      continue;
    }
    XdaPrinterOperation Normalized{};
    if (!Lower(Op, Inst, Normalized)) { Result.Complete = false; continue; }
    if (!Op.MiModifier.empty()) {
      if (StrictModifiers) PrintFatalError("xda: unsupported normalized printer modifier");
      Result.Complete = false; continue;
    }
    Normalized.Operand = Op.MIOpNo;
    auto Key = XdaPrinterKey{Normalized.Kind, Normalized.Operand};
    auto Inserted = Result.Bindings.emplace(Key, Normalized);
    if (!Inserted.second && Inserted.first->second.Parameter != Normalized.Parameter)
      PrintFatalError("xda: conflicting printer operand semantics");
    Result.Commands.push_back({true, {}, Normalized});
  }
  return Result;
}
XdaPrinterModel BuildPrinterModel(CodeGenTarget &Target, XdaLowerPrinter Lower) {
  XdaPrinterModel Model;
  const auto &Insts = Target.getInstructionsByEnumValue();
  unsigned Variant = Target.getAsmWriter()->getValueAsInt("Variant");
  for (unsigned Opcode = 0; Opcode < Insts.size(); ++Opcode) {
    auto Printer = CollectPrinter(*Insts[Opcode], Opcode, Variant, Lower);
    if (!Printer.Bindings.empty()) Model.emplace(Opcode, std::move(Printer.Bindings));
  }
  return Model;
}
