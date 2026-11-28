// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Canonical X86 print command specialization, paired with the decoder slot map.
#include "XdaTableGenHooks.h"
namespace {
StringRef xdaX86SlotFieldName(XdaX86SlotField Field) {
  switch (Field) {
  case XdaX86SlotField::Whole: return "Whole";
  case XdaX86SlotField::Base: return "Base";
  case XdaX86SlotField::Scale: return "Scale";
  case XdaX86SlotField::Index: return "Index";
  case XdaX86SlotField::Displacement: return "Displacement";
  case XdaX86SlotField::Segment: return "Segment";
  }
  llvm_unreachable("invalid X86 slot field");
}
bool emitXdaX86PrintCommand(raw_ostream &OS, StringRef Helper, XdaX86Slot Slot,
                           bool CompareExchangeAdd) {
  const auto Full = "inst.operands[" + std::to_string(Slot.Index) + "u]";
  const auto Component = Slot.Field == XdaX86SlotField::Whole ? Full :
      (Twine("p.component(") + Full + ", p.Component." + xdaX86SlotFieldName(Slot.Field) + ")").str();
  if (Helper == "printOperand") {
    OS << "p.scalar(out, " << Component << ");\n";
    return true;
  }
  if (Helper == "printPCRelImm") {
    OS << "p.relative(out, " << Component << ");\n";
    return true;
  }
  if (Helper == "printU8Imm") {
    OS << "p.unsigned_byte(out, " << Component << ");\n";
    return true;
  }
  if (Helper == "printRoundingControl") {
    OS << "p.rounding(out, " << Component << ");\n";
    return true;
  }
  if (Helper == "printSTiRegOperand") {
    OS << "print_fp(out, " << Component << ");\n";
    return true;
  }
  if (Helper == "printVKPair") {
    OS << "write_mask_pair(out, " << Component << ");\n";
    return true;
  }
  if (Helper == "printCondCode") {
    OS << "print_condition(out, " << Component << ", ConditionFlavor."
       << (CompareExchangeAdd ? "CompareExchangeAdd" : "Standard") << ");\n";
    return true;
  }

  if (Helper == "printMemReference") {
    OS << "p.memory(out, " << Full << ", p.MemorySize.None);\n";
    return true;
  }
  struct MemoryPrinter { StringLiteral Method, Size; };
  constexpr MemoryPrinter Ordinary[] = {
      {"printbytemem","Byte"}, {"printwordmem","Word"}, {"printdwordmem","DWord"},
      {"printqwordmem","QWord"}, {"printtbytemem","TByte"}, {"printxmmwordmem","XmmWord"},
      {"printymmwordmem","YmmWord"}, {"printzmmwordmem","ZmmWord"},
  };
  const auto M = llvm::find_if(Ordinary, [&](const auto &P) { return P.Method == Helper; });
  if (M != std::end(Ordinary)) {
    OS << "p.memory(out, " << Full << ", p.MemorySize." << M->Size << ");\n";
    return true;
  }
  StringRef Selector = Helper;
  bool Destination = Selector.consume_front("printDstIdx");
  if (!Destination && !Selector.consume_front("printSrcIdx") &&
      !Selector.consume_front("printMemOffs"))
    return false;
  StringRef Size = StringSwitch<StringRef>(Selector)
      .Case("8", "Byte").Case("16", "Word").Case("32", "DWord").Case("64", "QWord").Default("");
  if (Size.empty())
    return false;
  OS << "p." << (Destination ? "destination" : "memory") << "(out, " << Full
     << ", p.MemorySize." << Size << ");\n";
  return true;
}

void emitX86RegisterParser(CodeGenRegBank &Bank, raw_ostream &OS) {
  std::map<unsigned, std::map<std::string, unsigned>> FirstBytes;
  for (const auto &R : Bank.getRegisters()) {
    auto Add = [&](StringRef Name) {
      if (Name.empty()) return;
      auto Text = Name.lower();
      FirstBytes[static_cast<unsigned char>(Text.front())].emplace(Text, R.EnumValue);
    };
    Add(R.TheDef->getValueAsString("AsmName"));
    if (R.TheDef->getValue("AltNames"))
      for (auto Name : R.TheDef->getValueAsListOfStrings("AltNames")) Add(Name);
    // LLVM's x87 parser accepts an explicit stack index zero as well as st.
    if (R.getName() == "ST0") Add("st(0)");
  }
  for (const auto &[Head, Options] : FirstBytes) {
    std::map<unsigned, std::vector<std::pair<std::string, unsigned>>> Lengths;
    for (const auto &[Text, ID] : Options) Lengths[Text.size()].emplace_back(Text, ID);
    for (const auto &[Size, Names] : Lengths) {
      OS << "func reg_head" << Head << "_len" << Size << "(spelling:StrView):USize {\n";
      for (const auto &[Text, ID] : Names) {
        OS << "if asm.equal(spelling, ";
        xsText(OS, Text);
        OS << ") then { return " << ID << "u; };\n";
      }
      OS << "0u\n};\n";
    }
    OS << "func reg_head" << Head << "(spelling:StrView):USize {\nmatch spelling.len do {\n";
    for (const auto &[Size, Names] : Lengths)
      OS << Size << "u => { reg_head" << Head << "_len" << Size << "(spelling) },\n";
    OS << "_ => { 0u },\n}\n};\n";
  }
  OS << "func register_by_name(spelling:StrView):USize {\n"
        "if spelling.len == 0u then { return 0u; };\n"
        "let head = spelling[0u];\n"
        "if head >= 65ub and head <= 90ub then { head = head + 32ub; };\n"
        "match head do {\n";
  for (const auto &[Head, Options] : FirstBytes)
    OS << Head << "ub => { reg_head" << Head << "(spelling) },\n";
  OS << "_ => { 0u },\n}\n};\n";
}

void emitX86WriterRegisterMetadata(CodeGenTarget &T, raw_ostream &OS) {
  auto &Bank = T.getRegBank();
  std::vector<std::string> Names{""}, Symbols{"NoRegister"};
  unsigned ST0 = 0;
  std::vector<std::pair<unsigned, unsigned>> MaskPairs;
  const auto Pairs = llvm::find_if(Bank.getRegClasses(), [&](const auto &Class) {
    return Class.getName() == "VK1PAIR";
  });
  if (Pairs == Bank.getRegClasses().end())
    PrintFatalError("xda x86: missing LLVM mask-pair class");
  for (const auto &R : Bank.getRegisters()) {
    if (R.EnumValue != Names.size())
      PrintFatalError("xda x86: decoder and writer disagree about register IDs");
    Names.push_back(R.TheDef->getValueAsString("AsmName").str());
    Symbols.push_back(R.getName().str());
    if (R.getName() == "ST0")
      ST0 = R.EnumValue;
    if (llvm::is_contained(Pairs->getOrder(), R.TheDef)) {
      auto SubRegs = R.TheDef->getValueAsListOfDefs("SubRegs");
      if (SubRegs.size() != 2)
        PrintFatalError("xda x86: invalid mask-pair subregisters");
      MaskPairs.emplace_back(R.EnumValue, Bank.getReg(SubRegs.front())->EnumValue);
    }
  }
  emitNamedEnum(OS, "X86Register", Names, "register_names", &Symbols);
  OS << "func print_fp(out:p.Output, value:op.Value) {\n"
        "match value do {\nop.Value.Register(id) => {\nif id == " << ST0 << "u then {\n"
        "if out.flavor == p.Flavor.Att then { out.text.push_str(\"%\"); };\n"
        "out.text.push_str(\"st(0)\");\n} else { p.scalar(out, value); };\n"
        "},\n_ => { out.valid = false; },\n}\n};\n"
        "func write_mask_pair(out:p.Output, value:op.Value) {\n"
        "match value do {\nop.Value.Register(id) => {\nmatch id do {\n";
  for (auto [Pair, First] : MaskPairs)
    OS << Pair << "u => { p.scalar(out, op.Value.Register(" << First << "u)); },\n";
  OS << "_ => { out.valid = false; },\n}\n},\n_ => { out.valid = false; },\n}\n};\n";
}

void emitX86ConditionNames(raw_ostream &OS) {
  // Port of LLVM 17 X86InstPrinterCommon::printCondCode. These are spellings
  // of the architectural condition value, not a mnemonic selection table.
  const std::vector<std::string> Symbols{
      "Overflow", "NoOverflow", "Below", "AboveEqual", "Equal", "NotEqual",
      "BelowEqual", "Above", "Sign", "NoSign", "Parity", "NoParity",
      "Less", "GreaterEqual", "LessEqual", "Greater"};
  const std::vector<std::string> Standard{
      "o", "no", "b", "ae", "e", "ne", "be", "a",
      "s", "ns", "p", "np", "l", "ge", "le", "g"};
  const std::vector<std::string> CompareExchange{
      "o", "no", "b", "nb", "z", "nz", "be", "nbe",
      "s", "ns", "p", "np", "l", "nl", "le", "nle"};
  emitNamedEnum(OS, "StandardCondition", Standard, "", &Symbols);
  emitNamedEnum(OS, "CompareExchangeCondition", CompareExchange, "", &Symbols);
  OS << "enum ConditionFlavor { Standard, CompareExchangeAdd };\n"
        "func print_condition(out:p.Output, value:op.Value, flavor:ConditionFlavor) {\n"
        "match value do {\nop.Value.Immediate(payload) => {\nlet condition = payload.bits;\n"
        "if condition >= 16u64 then { out.valid = false; return; };\n"
        "match flavor do {\n"
        "ConditionFlavor.Standard => { out.text.push_str(standardcondition_from_id(condition as USize).name()[..]); },\n"
        "ConditionFlavor.CompareExchangeAdd => { out.text.push_str(compareexchangecondition_from_id(condition as USize).name()[..]); },\n"
        "}\n},\n_ => { out.valid = false; },\n}\n};\n";
}

std::string xdaX86AliasValue(XdaX86Slot Slot) {
  return (Twine("p.component(inst.operands[") + utostr(Slot.Index) + "u], p.Component." +
          xdaX86SlotFieldName(Slot.Field) + ")").str();
}
void emitXdaX86PrintAlias(raw_ostream &OS, const xda::WriterAlias &Alias, ArrayRef<XdaX86Slot> Slots,
                          bool CompareExchangeAdd) {
  if (!Alias.Features.empty() || Alias.OperandCount != Slots.size())
    PrintFatalError(Twine("xda x86: unlowered alias constraints ") + Alias.Source->getName());
  OS << "if true";
  for (const auto &Cond : Alias.Conditions) {
    if (Cond.Operand >= Slots.size()) PrintFatalError("xda x86: unbound alias operand");
    const auto Value = xdaX86AliasValue(Slots[Cond.Operand]);
    switch (Cond.Kind) {
    case xda::AliasConditionKind::Immediate:
      OS << " and p.has_immediate(" << Value << ", " << uint64_t(Cond.Value) << "u64)";
      break;
    default:
      PrintFatalError(Twine("xda x86: unlowered alias operand condition ") + Alias.Source->getName());
    }
  }
  OS << " then {\n";
  for (const auto &Command : Alias.Program) {
    if (Command.Kind == xda::AliasPrintKind::Text) {
      auto Text = Command.Text;
      std::replace(Text.begin(), Text.end(), '\t', ' ');
      OS << "out.text.push_str(";
      xsText(OS, Text);
      OS << ");\n";
    } else if (Command.Operand >= Slots.size() ||
               !emitXdaX86PrintCommand(OS, Command.Helper, Slots[Command.Operand], CompareExchangeAdd)) {
      PrintFatalError(Twine("xda x86: unlowered alias operand printer ") + Alias.Source->getName());
    }
  }
  OS << "return;\n};\n";
}

enum class XdaX86CompareGrammar { SSE, AVX, XOP, AVX512Integer };

struct XdaX86CompareName {
  StringRef Stem, Suffix;
  XdaX86CompareGrammar Grammar;
};

// LLVM's Intel and AT&T printVecCompareInstr share these condition grammars.
// The mnemonic and operand order below come from each selected AsmWriterInst.
std::optional<XdaX86CompareName> xdaX86CompareName(StringRef Mnemonic) {
  for (auto [Stem, Grammar] : {std::pair{StringRef("cmp"), XdaX86CompareGrammar::SSE},
                               std::pair{StringRef("vcmp"), XdaX86CompareGrammar::AVX},
                               std::pair{StringRef("vpcom"), XdaX86CompareGrammar::XOP},
                               std::pair{StringRef("vpcmp"), XdaX86CompareGrammar::AVX512Integer}}) {
    StringRef Suffix = Mnemonic;
    if (!Suffix.consume_front(Stem)) continue;
    if (Grammar == XdaX86CompareGrammar::SSE || Grammar == XdaX86CompareGrammar::AVX) {
      if (Suffix == "ps" || Suffix == "pd" || Suffix == "ss" || Suffix == "sd" ||
          (Grammar == XdaX86CompareGrammar::AVX && (Suffix == "ph" || Suffix == "sh")))
        return XdaX86CompareName{Stem, Suffix, Grammar};
    } else {
      Suffix.consume_front("u");
      if (Suffix.size() == 1 && StringRef("bwdq").contains(Suffix))
        return XdaX86CompareName{Stem, Mnemonic.drop_front(Stem.size()), Grammar};
    }
  }
  return std::nullopt;
}

bool emitXdaX86CompareAlias(raw_ostream &OS, ArrayRef<xda::WriterCommand> Commands,
    ArrayRef<XdaX86Slot> Slots, ArrayRef<XdaX86DecodeModel::Operand> Operands,
    bool CompareExchangeAdd) {
  if (Commands.size() < 4 || Slots.empty() || Operands.empty() ||
      Operands.back().Encoding != X86Disassembler::ENCODING_IB ||
      Commands.front().Kind != xda::WriterCommandKind::Text)
    return false;
  const std::string First = PrinterLiteral(Commands.front().Text);
  const auto [Mnemonic, Tail] = StringRef(First).ltrim().split('\t');
  const auto Name = xdaX86CompareName(Mnemonic);
  if (!Name) return false;

  unsigned Immediate = 1;
  for (; Immediate < Commands.size(); ++Immediate)
    if (Commands[Immediate].Kind == xda::WriterCommandKind::Operand &&
        Commands[Immediate].Operand == Slots.size() - 1)
      break;
  if (Immediate == Commands.size()) return false;
  // LLVM orders the compare immediate first in AT&T and last in Intel.
  // Only discard the adjacent comma. Retain masks, rounding and broadcasts.
  const bool Leading = Immediate == 1;
  const unsigned Separator = Leading ? Immediate + 1 : Immediate - 1;
  if (Separator >= Commands.size() || Separator == 0 ||
      Commands[Separator].Kind != xda::WriterCommandKind::Text)
    return false;
  const auto SeparatorText = PrinterLiteral(Commands[Separator].Text);
  auto Remaining = StringRef(SeparatorText).trim();
  if (!(Leading ? Remaining.consume_front(",") : Remaining.consume_back(",")))
    return false;
  Remaining = Leading ? Remaining.ltrim() : Remaining.rtrim();
  StringRef Grammar;
  switch (Name->Grammar) {
  case XdaX86CompareGrammar::SSE: Grammar = "SSE"; break;
  case XdaX86CompareGrammar::AVX: Grammar = "AVX"; break;
  case XdaX86CompareGrammar::XOP: Grammar = "XOP"; break;
  case XdaX86CompareGrammar::AVX512Integer: Grammar = "AVX512Integer"; break;
  }
  OS << "let condition = p.comparison_suffix(inst.operands[" << Slots.back().Index
     << "u], p.Comparison." << Grammar << ");\n"
        "if condition.len != 0u then {\nout.text.push_str(";
  xsText(OS, Name->Stem); OS << ");\nout.text.push_str(condition[..]);\nout.text.push_str(";
  xsText(OS, Name->Suffix); OS << ");\nout.text.push_str(\" \");\n";
  if (!Tail.empty()) {
    OS << "out.text.push_str(";
    xsText(OS, Tail);
    OS << ");\n";
  }
  for (unsigned I = 1; I < Commands.size(); ++I) {
    if (I == Immediate) continue;
    const auto &Command = Commands[I];
    if (Command.Kind == xda::WriterCommandKind::Text) {
      auto Text = I == Separator ? Remaining.str() : PrinterLiteral(Command.Text);
      if (Text.empty()) continue;
      std::replace(Text.begin(), Text.end(), '\t', ' ');
      OS << "out.text.push_str(";
      xsText(OS, Text);
      OS << ");\n";
    } else if (Command.Kind == xda::WriterCommandKind::Operand &&
               (Command.Operand >= Slots.size() ||
                !emitXdaX86PrintCommand(OS, Command.Helper, Slots[Command.Operand], CompareExchangeAdd))) {
      PrintFatalError("xda x86: vector compare writer has an unlowered operand");
    }
  }
  OS << "return;\n};\n";
  return true;
}

void EmitXdaX86Writer(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  if (Target.getName() != "X86")
    PrintFatalError("xda: X86 writer requires X86 records");
  XdaX86DecodeModel Model(Target);
  OS << "# Generated by LLVM 17.0.6 -gen-xda-x86-writer. Do not edit.\n"
        "import p from \"../../isa/x86/printing\";\n"
        "import names from \"../../core/names\";\n"
        "import mc from \"../../core/mc\";\n"
        "import op from \"../../core/operand\";\n"
        "import asm from \"../../core/asm\";\n";
  emitX86WriterRegisterMetadata(Target, OS);
  emitX86RegisterParser(Target.getRegBank(), OS);
  emitX86ConditionNames(OS);

  const auto Needed = Model.writerRecords();
  const auto &Insts = Target.getInstructionsByEnumValue();
  for (unsigned Variant : {0u, 1u}) {
    const auto WriterModel = xda::collectWriterModel(RK, Variant, xda::WriterContents::Complete);
    std::map<const Record *, std::vector<const xda::WriterAlias *>> AliasesByResult;
    for (const auto &Alias : WriterModel.Aliases)
      AliasesByResult[Alias.Result].push_back(&Alias);
    std::map<std::string, unsigned> Shapes;
    std::map<unsigned, std::vector<std::pair<unsigned, unsigned>>> Groups;
    for (unsigned UID : Needed) {
      const auto &Inst = *Insts[UID];
      if (Inst.AsmString.empty())
        continue;
      const auto Slots = xdaX86Slots(Model.Operands[UID]);
      const bool CompareExchangeAdd = llvm::is_contained(
          Inst.TheDef->getValueAsListOfDefs("Predicates"), RK.getDef("HasCMPCCXADD"));
      const auto &Commands = WriterModel.Canonical.at(UID);
      std::string Code;
      raw_string_ostream Body(Code);
      Body << "if inst.used != " << Model.Operands[UID].size() << "u then { out.valid = false; return; };\n";
      const X86Disassembler::RecognizableInstrBase Bits(Inst);
      Body << "p.flags(out, inst, " << (Inst.TheDef->getValueAsBit("hasLockPrefix") ? "true" : "false")
           << ", " << (Inst.TheDef->getValueAsBit("hasNoTrackPrefix") ? "true" : "false")
           << ", " << (Bits.AdSize ? "true" : "false") << ");\n";
      if (Inst.TheDef->getValueAsBit("ExplicitVEXPrefix"))
        Body << "out.text.push_str(\"{vex} \");\n";
      auto Alias = AliasesByResult.find(Inst.TheDef);
      if (Alias != AliasesByResult.end())
        for (const auto *Candidate : Alias->second)
          emitXdaX86PrintAlias(Body, *Candidate, Slots, CompareExchangeAdd);
      emitXdaX86CompareAlias(Body, Commands, Slots, Model.Operands[UID], CompareExchangeAdd);
      bool Complete = true;
      for (const auto &Op : Commands) {
        if (Op.Kind == xda::WriterCommandKind::Statement) {
          Complete &= Op.Text == "return;";
          continue;
        }
        if (Op.Kind == xda::WriterCommandKind::Text) {
          auto Text = PrinterLiteral(Op.Text);
          std::replace(Text.begin(), Text.end(), '\t', ' ');
          Body << "out.text.push_str(";
          xsText(Body, Text);
          Body << ");\n";
          continue;
        }
        if (Op.Operand >= Slots.size() || !Op.Modifier.empty() ||
            !emitXdaX86PrintCommand(Body, Op.Helper, Slots[Op.Operand], CompareExchangeAdd)) {
          Complete = false;
          break;
        }
      }
      if (!Complete)
        continue;
      auto [Found, Added] = Shapes.try_emplace(Code, Shapes.size());
      if (Added)
        OS << "func print_v" << Variant << "s" << Found->second << "(out:p.Output, inst:mc.Mc) {\n"
           << Code << "};\n";
      Groups[UID / 32].emplace_back(UID, Found->second);
    }
    std::map<unsigned, std::vector<unsigned>> Supergroups;
    for (const auto &[Group, R] : Groups) {
      OS << "func print_v" << Variant << "g" << Group << "(out:p.Output, inst:mc.Mc) {\n"
            "match inst.opcode do {\n";
      for (auto [UID, Shape] : R)
        OS << UID << "u => { print_v" << Variant << "s" << Shape << "(out, inst); },\n";
      OS << "_ => { out.valid = false; },\n}\n};\n";
      Supergroups[Group / 32].push_back(Group);
    }
    for (const auto &[Super, Children] : Supergroups) {
      OS << "func print_v" << Variant << "p" << Super << "(out:p.Output, inst:mc.Mc) {\n"
            "match inst.opcode / 32u do {\n";
      for (unsigned N : Children)
        OS << N << "u => { print_v" << Variant << "g" << N << "(out, inst); },\n";
      OS << "_ => { out.valid = false; },\n}\n};\n";
    }
    OS << "func print_variant" << Variant << "(out:p.Output, inst:mc.Mc) {\n"
          "match inst.opcode / 1024u do {\n";
    for (const auto &[Super, Children] : Supergroups)
      OS << Super << "u => { print_v" << Variant << "p" << Super << "(out, inst); },\n";
    OS << "_ => { out.valid = false; },\n}\n};\n";
  }
  OS << "func format(inst:mc.Mc, flavor:p.Flavor, regs:names.Catalog):Str {\n"
        "let out = p.create(regs, flavor);\n"
        "if flavor == p.Flavor.Intel then { print_variant1(out, inst); }\n"
        "else { print_variant0(out, inst); };\n"
        "p.finish(out)\n};\nexport { format, register_names, register_by_name };\n";
}
static TableGen::Emitter::Opt XdaX86WriterRun(
    "gen-xda-x86-writer", EmitFormattedXS<EmitXdaX86Writer>,
    "Generate direct typed canonical LLVM X86 printer programs");
} // namespace
