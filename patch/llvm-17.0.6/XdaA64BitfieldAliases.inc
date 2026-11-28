// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// The numeric bitfield rewrites in AArch64AsmParser::MatchAndEmitInstruction
// run before AsmMatcherEmitter output. Bind each rewrite to the corresponding
// TableGen format and operand class. There are no fixed instruction IDs.
enum class A64BitfieldFamily { Signed, Inserting, Unsigned };

struct A64BitfieldFormat {
  unsigned Width;
  A64BitfieldFamily Family;
};

struct A64BitfieldRewrite { StringRef Spelling, Shape; };
ArrayRef<A64BitfieldRewrite> a64BitfieldRewrites(A64BitfieldFamily Family) {
  static const A64BitfieldRewrite Inserting[]={
    {"bfi","Insert"},{"bfxil","Extract"},{"bfc","Clear"},
  };
  static const A64BitfieldRewrite Unsigned[]={
    {"ubfiz","Insert"},{"ubfx","Extract"},{"lsl","LeftShift"},
  };
  static const A64BitfieldRewrite Signed[]={
    {"sbfiz","Insert"},{"sbfx","Extract"},
  };
  switch (Family) {
  case A64BitfieldFamily::Signed: return Signed;
  case A64BitfieldFamily::Inserting: return Inserting;
  case A64BitfieldFamily::Unsigned: return Unsigned;
  }
  llvm_unreachable("unknown bitfield family");
}

void emitA64BitfieldPrint(const CodeGenInstruction &I, A64BitfieldFormat Format,
                          unsigned ID, unsigned ClearFeature,raw_ostream &OS) {
  const auto *R=I.TheDef;
  std::map<std::string,std::string> Spelling;
  for (const auto &Rewrite:a64BitfieldRewrites(Format.Family))
    Spelling.emplace(Rewrite.Shape.str(),Rewrite.Spelling.str());
  for (const auto *Alias:R->getRecords().getAllDerivedDefinitions("InstAlias")) {
    const auto *DAG=Alias->getValueAsDag("ResultInst");
    auto *Target=dyn_cast<DefInit>(DAG->getOperator());
    if (DAG->getNumArgs()!=4 || !Target || Target->getDef()!=R) continue;
    auto *End=dyn_cast<IntInit>(DAG->getArg(3));
    if (!End) continue;
    StringRef Action;
    if (auto *Rotate=dyn_cast<IntInit>(DAG->getArg(2)); Rotate && Rotate->getValue()==0) {
      bool Signed=Format.Family==A64BitfieldFamily::Signed;
      if (Signed || Format.Width==32) {
        if (End->getValue()==7) Action="ExtendByte";
        if (End->getValue()==15) Action="ExtendHalf";
      }
      if (Signed && Format.Width==64 && End->getValue()==31) Action="ExtendWord";
    } else if (isa<DefInit>(DAG->getArg(2)) && End->getValue()==Format.Width-1u) {
      Action="RightShift";
    }
    if (Action.empty()) continue;
    auto Assembly=Alias->getValueAsString("AsmString");
    std::string Name=Assembly.take_front(Assembly.find_first_of(" \t")).lower();
    auto [Found,Fresh]=Spelling.emplace(Action.str(),Name);
    if (!Fresh && Found->second!=Name)
      PrintFatalError(Alias->getLoc(),"xda: conflicting bitfield alias spelling");
  }
  StringRef Kind=Format.Family==A64BitfieldFamily::Signed?"Signed":
               Format.Family==A64BitfieldFamily::Unsigned?"Unsigned":"Insert";
  OS<<"func bitfield_preferred"<<ID<<"(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool {\n"
      "let kind = sem.BitfieldAliasKind."<<Kind<<";\n"
      "let selected = engine.record_bitfield_case(w, mi, "<<Format.Width
    <<"u, kind, engine.feature_on(w, "<<ClearFeature<<"u));\n"
      "match selected do {\n";
  for (const auto &[Action,Name]:Spelling) {
    OS<<"sem.BitfieldPrintCase."<<Action<<" => { engine.record_print_bitfield(w, mi, b, ";
    xsText(OS,Name);
    OS<<"[..], "<<Format.Width<<"u, kind, selected) },\n";
  }
  OS<<"_ => { false }, } };\n";
}

std::optional<A64BitfieldFormat> a64BitfieldFormat(const CodeGenInstruction &I) {
  const auto *R=I.TheDef;
  bool Tied=R->isSubClassOf("BaseBitfieldImmWith2RegArgs");
  if (!Tied && !R->isSubClassOf("BaseBitfieldImm")) return std::nullopt;
  const auto *Bits=R->getValueAsBitsInit("Inst");
  if (Bits->getNumBits()!=32) PrintFatalError(R->getLoc(),"xda: invalid bitfield length");
  auto *Width=dyn_cast<BitInit>(Bits->getBit(31));
  auto *Unsigned=dyn_cast<BitInit>(Bits->getBit(30));
  auto *Insert=dyn_cast<BitInit>(Bits->getBit(29));
  if (!Width || !Unsigned || !Insert || Insert->getValue()!=Tied ||
      (Tied && Unsigned->getValue()))
    PrintFatalError(R->getLoc(),"xda: unresolved bitfield format identity");
  return A64BitfieldFormat{Width->getValue()?64u:32u,
          Tied?A64BitfieldFamily::Inserting:
            Unsigned->getValue()?A64BitfieldFamily::Unsigned:A64BitfieldFamily::Signed};
}

void emitA64BitfieldAliasMatcher(CodeGenTarget &T,raw_ostream &OS) {
  std::map<std::string,std::vector<std::tuple<unsigned,unsigned,unsigned,bool,StringRef>>> Rows;
  const auto &Instructions=T.getInstructionsByEnumValue();
  for (unsigned ID=0;ID<Instructions.size();++ID) {
    const auto &I=*Instructions[ID];
    auto Format=a64BitfieldFormat(I);
    if (!Format) continue;
    bool Tied=Format->Family==A64BitfieldFamily::Inserting;
    unsigned Source=Tied?2u:1u;
    if (I.Operands.size()!=Source+3 || I.Operands[0].MINumOperands!=1 ||
        I.Operands[Source].MINumOperands!=1 ||
        I.Operands[0].Rec!=I.Operands[Source].Rec)
      PrintFatalError(I.TheDef->getLoc(),"xda: invalid bitfield alias operand layout");
    unsigned Class=classIDByName(T,I.Operands[0].Rec->getName());
    for (const auto &Rewrite:a64BitfieldRewrites(Format->Family))
      Rows[Rewrite.Spelling.str()].emplace_back(ID,Format->Width,Class,Tied,Rewrite.Shape);
  }
  OS<<"func bitfield_alias(text:StrView, env:operands.MatchEnvironment,"
        " parsed:opnd.P, inst:model.Mc):USize {\n";
  for (const auto &[Spelling,Formats]:Rows) {
    OS<<"if text == "; xsText(OS,Spelling); OS<<"[..] then {\n";
    for (const auto &[Opcode,Width,Class,Tied,Shape]:Formats) {
      OS<<"if matcher.match_bitfield_alias(env, parsed, inst, "<<Opcode<<"u, "
        <<Width<<"u, "<<Class<<"u, "<<(Tied?"true":"false")
        <<", matcher.BitfieldAlias."<<Shape<<") then { return operands.MATCH_SUCCESS; };\n";
    }
    // Register LSL forms also use the ordinary matcher.
    OS<<"return operands.MATCH_MNEMONIC_FAIL; };\n";
  }
  OS<<"operands.MATCH_MNEMONIC_FAIL };\n";
}
