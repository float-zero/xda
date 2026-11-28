// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Select LLVM aliases that only omit the width suffix and bind every operand unchanged.
std::vector<unsigned> armWidthAliasRequirements(const CodeGenInstruction &I,
                                               XdaFeatures &Features) {
  StringRef Asm = I.AsmString;
  size_t End = Asm.find_first_of(" \t");
  if (End==StringRef::npos || !Asm.take_front(End).ends_with(".w")) return {};
  std::string Expected = Asm.take_front(End-2).str();
  Expected += ' ';
  Expected += Asm.drop_front(End).ltrim(" \t");

  auto &RK = I.TheDef->getRecords();
  std::vector<unsigned> Requirements;
  for (auto *Alias : RK.getAllDerivedDefinitions("InstAlias")) {
    if (Alias->getValueAsString("AsmString")!=Expected) continue;
    auto *Result = Alias->getValueAsDag("ResultInst");
    auto *Inst = dyn_cast<DefInit>(Result->getOperator());
    if (!Inst || Inst->getDef()!=I.TheDef || Result->getNumArgs()!=I.Operands.size()) continue;
    bool Identity = true;
    for (unsigned N=0;N<Result->getNumArgs();++N) {
      auto *Type = dyn_cast<DefInit>(Result->getArg(N));
      const auto &Operand = I.Operands[N];
      if (!Type || Type->getDef()!=Operand.Rec || Result->getArgNameStr(N)!=Operand.Name) {
        Identity = false;
        break;
      }
    }
    if (!Identity) continue;
    std::vector<unsigned> Masks{0};
    if (Alias->getValue("Predicates")) for (auto *P : Alias->getValueAsListOfDefs("Predicates")) {
      StringRef Name = P->getName();
      if (Name=="IsThumb") continue;
      auto Part = Name=="IsThumb2" ? Features.require(RK.getDef("FeatureThumb2")) : Features.lower(P);
      Masks = Features.conjunction(Masks, Part);
    }
    Requirements.insert(Requirements.end(), Masks.begin(), Masks.end());
  }
  Features.simplify(Requirements);
  return Requirements;
}
