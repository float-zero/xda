// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Build ARMAsmParser's GPR pair token from TableGen register tuples.
namespace {
std::set<unsigned> armPairClasses(const xda::MatcherModel &Model, CodeGenTarget &Target,
                                  RecordKeeper &Records) {
  auto &Bank=Target.getRegBank();
  const auto *Class=Bank.getRegClass(Records.getDef("GPRPair"));
  if (!Class) PrintFatalError("xda ARM matcher: missing GPR pair class");
  std::set<unsigned> Tuples;
  for (auto *Record:Class->getOrder()) Tuples.insert(Bank.getReg(Record)->EnumValue);
  std::set<unsigned> Result;
  for (auto [ID,Rule]:llvm::enumerate(Model.Classes))
    if (Rule.Kind==xda::MatcherClassKind::Register && !Rule.Registers.empty() &&
        llvm::all_of(Rule.Registers,[&](unsigned Reg){ return Tuples.count(Reg); }))
      Result.insert(ID);
  return Result;
}

void emitArmPairToken(raw_ostream &OS,CodeGenTarget &Target) {
  const auto *Class=Target.getRegBank().getRegClass(Target.getTargetRecord()->getRecords().getDef("GPRPair"));
  if (!Class) PrintFatalError("xda ARM matcher: missing GPR pair class");
  OS << "func arm_pair_token(t:tables.Tables, text:StrView):USize {\n"
     << "let parts = operand_tokens.register_pair(t, text);\n"
     << "if parts.first == 0u or parts.second == 0u then { return 0u; };\n";
  for (auto *Record:Class->getOrder()) {
    const auto *Tuple=Target.getRegBank().getReg(Record);
    const auto &Children=Tuple->getSubRegs();
    auto Member=[&](StringRef Name) {
      const auto It=llvm::find_if(Children,[&](const auto &R) { return R.first->getName()==Name; });
      if (It==Children.end()) PrintFatalError(Record->getLoc(),"xda ARM matcher: incomplete GPR pair");
      return It->second->EnumValue;
    };
    OS << "if parts.first == " << Member("gsub_0") << "u and parts.second == " << Member("gsub_1")
       << "u then { return " << Tuple->EnumValue << "u; };\n";
  }
  OS << "0u\n};\n";
}
} // namespace
