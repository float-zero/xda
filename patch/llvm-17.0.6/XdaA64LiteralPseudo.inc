// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Numeric MOVZ expansion of the '=' operand in AArch64AsmParser::parseOperand.
// The other branch uses a constant-pool relocation and needs a block API.
void emitA64LiteralPseudoMatcher(CodeGenTarget &T,raw_ostream &OS) {
  const auto &Instructions=T.getInstructionsByEnumValue();
  std::map<unsigned,std::pair<unsigned,unsigned>> Move;
  for (unsigned ID=0;ID<Instructions.size();++ID) {
    const auto &I=*Instructions[ID];
    if (!I.TheDef->isSubClassOf("BaseMoveImmediate")) continue;
    const auto *Fields=I.TheDef->getValueAsBitsInit("Inst");
    auto *High=dyn_cast<BitInit>(Fields->getBit(30));
    auto *Low=dyn_cast<BitInit>(Fields->getBit(29));
    auto *Width=dyn_cast<BitInit>(Fields->getBit(31));
    if (!High || !Low || !Width)
      PrintFatalError(I.TheDef->getLoc(),"xda: unresolved move-wide format");
    if (!High->getValue() || Low->getValue()) continue;
    if (I.Operands.size()!=3)
      PrintFatalError(I.TheDef->getLoc(),"xda: invalid zero-wide move layout");
    if (!Move.emplace(Width->getValue()?64u:32u,
                     std::make_pair(ID,classIDByName(T,I.Operands[0].Rec->getName()))).second)
      PrintFatalError(I.TheDef->getLoc(),"xda: ambiguous zero-wide move layout");
  }
  std::map<std::string,std::set<unsigned>> Names;
  for (const auto *I:Instructions) {
    if (!I->TheDef->isSubClassOf("LoadLiteral")) continue;
    const auto *Fields=I->TheDef->getValueAsBitsInit("Inst");
    auto *Vector=dyn_cast<BitInit>(Fields->getBit(26));
    auto *High=dyn_cast<BitInit>(Fields->getBit(31));
    auto *Width=dyn_cast<BitInit>(Fields->getBit(30));
    if (!Vector || !High || !Width)
      PrintFatalError(I->TheDef->getLoc(),"xda: unresolved literal load format");
    if (Vector->getValue() || High->getValue()) continue;
    auto Name=StringRef(I->AsmString).split('\t').first;
    Names[Name.str()].insert(Width->getValue()?64u:32u);
  }
  OS<<"func literal_pseudo(text:StrView, env:operands.MatchEnvironment,"
        " parsed:opnd.P, inst:model.Mc):USize {\n"
      "if parsed.ops.used != 3u or parsed.ops.get(2u).kind != opnd.K_LITERAL then {"
      " return operands.MATCH_MNEMONIC_FAIL; };\n";
  for (const auto &[Name,Widths]:Names) {
    OS<<"if text == "; xsText(OS,Name); OS<<"[..] then {\n";
    for (unsigned Width:Widths) {
      const auto &[Opcode,Class]=Move.at(Width);
      OS<<"let result"<<Width<<" = matcher.match_literal_pseudo(env, parsed, inst, "
        <<Opcode<<"u, "<<Class<<"u, "<<Width<<"u);\n"
        "if result"<<Width<<" != operands.MATCH_MNEMONIC_FAIL then { return result"<<Width<<"; };\n";
    }
    OS<<"};\n";
  }
  OS<<"operands.MATCH_MNEMONIC_FAIL };\n";
}
