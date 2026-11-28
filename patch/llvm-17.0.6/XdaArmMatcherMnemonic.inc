// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// LLVM applies these aliases to the full ARM spelling and to mnemonic tokens
// after it separates the condition, flags and type qualifiers.
namespace {
void emitArmVptBreakpoints(raw_ostream &OS, RecordKeeper &RK, CodeGenTarget &Target) {
  // This parser exception has no TableGen flag in LLVM 17. Read the upstream
  // predicate and accept only its opcode-comparison grammar.
  SmallString<256> Path(RK.getInputFilename());
  sys::path::remove_filename(Path);
  sys::path::append(Path, "AsmParser", "ARMAsmParser.cpp");
  auto Source = MemoryBuffer::getFile(Path);
  if (!Source) PrintFatalError("xda ARM matcher: cannot read upstream ARMAsmParser.cpp");
  const auto Text = (*Source)->getBuffer();
  const StringRef Signature = "static bool instIsBreakpoint(const MCInst &Inst) {";
  auto Body = Text.split(Signature).second.split('}').first.trim();
  if (Text.count(Signature) != 1 ||
      !Text.contains("if (inVPTBlock() && !instIsBreakpoint(Inst))") ||
      !Body.consume_front("return ") || !Body.consume_back(";"))
    PrintFatalError("xda ARM matcher: upstream VPT breakpoint rule has changed");

  SmallVector<StringRef> Tests;
  Body.split(Tests, "||");
  std::set<StringRef> Names;
  for (auto Test : Tests) {
    Test = Test.trim();
    if (!Test.consume_front("Inst.getOpcode() == ARM::") || Test.empty() ||
        !llvm::all_of(Test, [](char C) { return llvm::isAlnum(C) || C == '_'; }) ||
        !Names.insert(Test).second)
      PrintFatalError("xda ARM matcher: invalid upstream breakpoint opcode test");
  }

  std::set<std::string> Mnemonics;
  std::vector<unsigned> Opcodes;
  const auto &Instructions = Target.getInstructionsByEnumValue();
  for (unsigned ID = 0; ID < Instructions.size(); ++ID) {
    const auto &I = *Instructions[ID];
    if (!Names.erase(I.TheDef->getName())) continue;
    if (I.TheDef->getValueAsBit("isPseudo") || I.isPredicable ||
        !I.TheDef->getValueAsInt("Size") || I.AsmString.empty())
      PrintFatalError(I.TheDef->getLoc(), "xda ARM matcher: breakpoint must be a physical unpredicated opcode");
    Mnemonics.insert(StringRef(I.AsmString).split('\t').first.lower());
    Opcodes.push_back(ID);
  }
  if (!Names.empty() || Opcodes.size() != Tests.size() || Opcodes.empty())
    PrintFatalError("xda ARM matcher: upstream breakpoint list lacks unique physical records");
  OS << "func vpt_breakpoint_mnemonic(text:StrView):Bool {\n";
  for (const auto &Name : Mnemonics) {
    OS << "if text == ";
    xsText(OS, Name);
    OS << "[..] then { return true; };\n";
  }
  OS << "false\n};\n"
     << "func vpt_breakpoint_opcode(opcode:USize):Bool {\nmatch opcode do {\n";
  for (unsigned ID : Opcodes) OS << ID << "u => { true },\n";
  OS << "_ => { false },\n}\n};\n";
}

void emitArmVectorPredication(raw_ostream &OS, CodeGenTarget &Target) {
  std::map<unsigned, unsigned> Masks;
  std::map<unsigned, std::pair<unsigned, std::optional<unsigned>>> Predicates;
  const auto *P0 = fixedRegisterRecord(Target, "P0");
  if (!P0) PrintFatalError("xda ARM matcher: missing vector predicate register");
  const auto &Instructions = Target.getInstructionsByEnumValue();
  for (unsigned ID = 0; ID < Instructions.size(); ++ID) {
    const auto &I = *Instructions[ID];
    if (I.TheDef->getValueAsBit("isPseudo")) continue;
    for (const auto &Operand : I.Operands) {
      if (Operand.Rec->getName() == "vpt_mask")
        Masks.emplace(ID, Operand.MIOperandNo);
      if (!Operand.Rec->getValue("OperandType")) continue;
      const auto Type = Operand.Rec->getValueAsString("OperandType");
      if (Type != "OPERAND_VPRED_N" && Type != "OPERAND_VPRED_R") continue;
      std::optional<unsigned> Inactive;
      if (Type == "OPERAND_VPRED_R") {
        if (Operand.Constraints.size() < 4 || !Operand.Constraints[3].isTied())
          PrintFatalError(I.TheDef->getLoc(), "xda ARM matcher: missing inactive vector tie");
        Inactive = Operand.Constraints[3].getTiedOperand();
      }
      Predicates.emplace(ID, std::make_pair(Operand.MIOperandNo, Inactive));
    }
  }
  OS << "func vpt_mask(mi:model.Mc):USize {\nmatch mi.opcode do {\n";
  for (const auto &[ID, Slot] : Masks)
    OS << ID << "u => { mi.val(" << Slot << "u) as USize },\n";
  OS << "_ => { 0u },\n}\n};\n";
  OS << "union VptLayout { Unavailable, Plain(USize), Tied(VptTie) };\n"
     << "class VptTie { slot:USize, inactive:USize };\n";
  constexpr unsigned PageSize = 128;
  for (auto It = Predicates.begin(); It != Predicates.end();) {
    const unsigned Page = It->first / PageSize;
    OS << "func vpt_layout" << Page << "(opcode:USize):VptLayout {\nmatch opcode do {\n";
    for (; It != Predicates.end() && It->first / PageSize == Page; ++It) {
      const auto &[Slot, Inactive] = It->second;
      OS << It->first << "u => { ";
      if (Inactive)
        OS << "VptLayout.Tied(VptTie { slot = " << Slot << "u, inactive = " << *Inactive << "u })";
      else
        OS << "VptLayout.Plain(" << Slot << "u)";
      OS << " },\n";
    }
    OS << "_ => { VptLayout.Unavailable },\n}\n};\n";
  }
  OS << "func vpt_layout(opcode:USize):VptLayout {\nmatch opcode / " << PageSize << "u do {\n";
  std::set<unsigned> Pages;
  for (const auto &Entry : Predicates)
    if (Pages.insert(Entry.first / PageSize).second)
      OS << Entry.first / PageSize << "u => { vpt_layout" << Entry.first / PageSize << "(opcode) },\n";
  OS << "_ => { VptLayout.Unavailable },\n}\n};\n";
  OS << "func apply_vpt(mi:model.Mc, condition:thumb_stream.VectorPredicate):Bool {\n"
     << "let value = match condition do { thumb_stream.VectorPredicate.Then => { 1u64 }, thumb_stream.VectorPredicate.Else => { 2u64 }, };\n"
     << "let slot = match vpt_layout(mi.opcode) do {\n"
     << "VptLayout.Unavailable => { return false; },\n"
     << "VptLayout.Plain(slot) => { if mi.used < slot + 3u then { return false; }; slot },\n"
     << "VptLayout.Tied(tie) => {\n"
     << "if mi.used < tie.slot + 4u or not mi.is_reg(tie.inactive) then { return false; };\n"
     << "mi.operands[tie.slot + 3u] = mi.operands[tie.inactive];\n"
     << "tie.slot\n},\n};\n"
     << "mi.operands[slot] = op.immediate(value);\n"
     << "mi.operands[slot + 1u] = op.Value.Register(" << P0->EnumValue << "u);\n"
     << "true\n};\n";
}

void emitArmMnemonicAliases(raw_ostream &OS, RecordKeeper &RK, XdaFeatures &Features,
                            const std::map<std::string, std::vector<unsigned>> &Choices) {
  struct Rule {
    std::string To;
    unsigned Predicate;
  };
  std::map<std::string, std::vector<Rule>> Rules;
  for (const auto *Alias : RK.getAllDerivedDefinitions("MnemonicAlias")) {
    if (!Alias->getValueAsString("AsmVariantName").empty()) continue;
    const auto From = Alias->getValueAsString("FromMnemonic").lower();
    const auto To = Alias->getValueAsString("ToMnemonic").lower();
    auto Gate = std::vector<unsigned>{0};
    for (const auto *Predicate : Alias->getValueAsListOfDefs("Predicates")) {
      if (!Predicate->getValueAsBit("AssemblerMatcherPredicate")) continue;
      Gate = Features.conjunction(Gate, Features.lower(Predicate));
    }
    if (Gate.size() != 1)
      PrintFatalError(Alias->getLoc(), "xda ARM: cannot lower mnemonic alias predicate");
    Rules[From].push_back({To, Gate.front()});
  }

  OS << "func arm_mnemonic_alias(mnemonic:StrView, predicates:features.PredicateCache, stem:Bool, split_suffix:Bool):StrView {\n"
     << "if not split_suffix and arm_alias_condition_collision(mnemonic) then { return mnemonic; };\n";
  for (auto &[From, Aliases] : Rules) {
    // LLVM keeps record order among predicated aliases and tries a default last.
    std::stable_partition(Aliases.begin(), Aliases.end(),
                          [](const Rule &Alias) { return Alias.Predicate != 0; });
    OS << "if mnemonic == "; xsText(OS, From); OS << "[..] then {\n";
    for (const auto &Alias : Aliases) {
      OS << "if predicates.enabled(" << Alias.Predicate << "u)";
      if (StringRef(From).contains('.') || StringRef(Alias.To).contains('.'))
        OS << " and not stem";
      OS << " then { return "; xsText(OS, Alias.To); OS << "[..]; };\n";
    }
    OS << "return mnemonic;\n};\n";
  }
  OS << "mnemonic\n};\n";
  // Honor condition splitting for alias-only stems when the full spelling
  // did not already match an alias.
  OS << "func arm_alias_condition_collision(mnemonic:StrView):Bool {\n";
  for (const auto &[From, Aliases] : Rules) {
    if (From.size() <= 2 || StringRef(From).contains('.') || Choices.count(From))
      continue;
    const StringRef Tail = StringRef(From).take_back(2);
    for (unsigned C = 0; C <= unsigned(ArmCondition::AL); ++C) {
      const auto Condition = static_cast<ArmCondition>(C);
      if (Tail != armConditionName(Condition) && Tail != armConditionAlias(Condition))
        continue;
      OS << "if mnemonic == "; xsText(OS, From); OS << "[..] then { return true; };\n";
      break;
    }
  }
  OS << "false\n};\n";
}

using ArmTokenAliases = std::map<std::string, std::set<std::string>>;

ArmTokenAliases armTokenAliases(RecordKeeper &RK) {
  ArmTokenAliases Aliases;
  for (const auto *Record : RK.getAllDerivedDefinitions("TokenAlias"))
    Aliases[Record->getValueAsString("ToToken").str()].insert(
        Record->getValueAsString("FromToken").str());
  for (auto &[To, Sources] : Aliases) {
    auto Closure = Sources;
    SmallVector<std::string> Pending(Sources.begin(), Sources.end());
    while (!Pending.empty()) {
      const auto From = Pending.pop_back_val();
      auto It = Aliases.find(From);
      if (It == Aliases.end()) continue;
      for (const auto &Source : It->second)
        if (Closure.insert(Source).second) Pending.push_back(Source);
    }
    Sources = std::move(Closure);
  }
  return Aliases;
}
} // namespace
