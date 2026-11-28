// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

struct A64SystemRegister {
  std::string Name, Alternative;
  unsigned Encoding;
  bool Readable, Writeable;
  std::vector<unsigned> Features;
};

std::vector<unsigned> a64OperandFeatures(
    const Record &R, const std::map<std::string, unsigned> &FeatureIDs) {
  StringRef Requires=R.getValueAsString("Requires").trim();
  if (!Requires.consume_front("{") || !Requires.consume_back("}"))
    PrintFatalError(R.getLoc(),"xda: invalid system register requirements");
  Requires=Requires.trim();
  std::vector<unsigned> Result;
  while (!Requires.empty()) {
    auto [Name, Rest]=Requires.split(',');
    Name=Name.trim();
    if (!Name.consume_front("AArch64::"))
      PrintFatalError(R.getLoc(),"xda: invalid system register feature requirement");
    auto ID=FeatureIDs.find(Name.str());
    if (ID==FeatureIDs.end())
      PrintFatalError(R.getLoc(),"xda: unknown system register feature requirement: "+Name);
    Result.push_back(ID->second);
    Requires=Rest.trim();
  }
  llvm::sort(Result);
  Result.erase(std::unique(Result.begin(),Result.end()),Result.end());
  return Result;
}

std::map<std::string,unsigned> a64OperandFeatureIDs(RecordKeeper &RK) {
  // The legacy feature bits use the same LLVM enum ordering as the bridge.
  auto Features=RK.getAllDerivedDefinitions("SubtargetFeature");
  llvm::sort(Features,LessRecord());
  std::map<std::string,unsigned> FeatureIDs;
  for (unsigned I=0;I<Features.size();++I)
    FeatureIDs.emplace(Features[I]->getName().str(),I);
  return FeatureIDs;
}
// AArch64SysReg::SysReg and SysAlias both accept LLVM's FeatureAll.
void emitA64HaveFeatures(raw_ostream &OS,ArrayRef<unsigned> Required,unsigned All,
                         StringRef Flags="feats") {
  if (Required.empty()) { OS<<"true"; return; }
  OS<<"(("<<All<<"u < "<<Flags<<".len and "<<Flags<<"["<<All<<"u] != 0ub) or (true";
  for (unsigned F:Required)
    OS<<" and "<<F<<"u < "<<Flags<<".len and "<<Flags<<"["<<F<<"u] != 0ub";
  OS<<"))";
}
void emitA64SystemRegisters(RecordKeeper &RK, raw_ostream &OS) {
  const auto FeatureIDs=a64OperandFeatureIDs(RK);
  std::map<unsigned,std::vector<A64SystemRegister>> ByEncoding;
  std::map<std::string,A64SystemRegister> ByName;
  for (const auto *R:RK.getAllDerivedDefinitions("SysReg")) {
    auto *Bits=R->getValueAsBitsInit("Encoding");
    if (Bits->getNumBits()!=16)
      PrintFatalError(R->getLoc(),"xda: unexpected system register encoding width");
    unsigned Encoding=0;
    for (unsigned I=0;I<Bits->getNumBits();++I) {
      auto *Bit=dyn_cast<BitInit>(Bits->getBit(I));
      if (!Bit) PrintFatalError(R->getLoc(),"xda: unresolved system register encoding");
      if (Bit->getValue()) Encoding|=1u<<I;
    }
    A64SystemRegister Reg{R->getValueAsString("Name").str(),
                         R->getValueAsString("AltName").str(),Encoding,
                         R->getValueAsBit("Readable"),R->getValueAsBit("Writeable"),
                         a64OperandFeatures(*R,FeatureIDs)};
    if (Reg.Name.empty() || (!Reg.Readable && !Reg.Writeable) ||
        !ByName.emplace(Reg.Name,Reg).second)
      PrintFatalError(R->getLoc(),"xda: invalid or duplicate system register identity");
    ByEncoding[Encoding].push_back(std::move(Reg));
  }
  auto EnumName=[](const A64SystemRegister &R) { return "SystemRegister."+xsIdentifier(R.Name); };
  std::vector<std::string> Names;
  std::set<std::string> Symbols, InputNames;
  for (const auto &[Name,R]:ByName) {
    if (!Symbols.insert(xsIdentifier(Name)).second || !InputNames.insert(StringRef(Name).lower()).second)
      PrintFatalError("xda: system register identity collision: "+Twine(Name));
    Names.push_back(Name);
    auto Alternative=ByName.find(R.Alternative);
    if (Alternative==ByName.end() || Alternative->second.Encoding!=R.Encoding)
      PrintFatalError("xda: invalid system register alternative: "+Twine(Name));
  }
  emitNamedEnum(OS,"SystemRegister",Names);

  // Use the first LLVM name-index entry, with its explicitly related alternate.
  // Opposite direction rows sharing one encoding fill only their own direction.
  std::map<unsigned,std::vector<std::pair<unsigned,std::vector<A64SystemRegister>>>> EncPages;
  for (auto &[Encoding,Regs]:ByEncoding) {
    llvm::sort(Regs,[](const auto &A,const auto &B) { return A.Name<B.Name; });
    const auto &Primary=Regs.front();
    std::vector<A64SystemRegister> Candidates{Primary};
    for (const auto &R:Regs) {
      if (R.Name==Primary.Name) continue;
      if (R.Name==Primary.Alternative ||
          ((!Primary.Readable || !R.Readable) && (!Primary.Writeable || !R.Writeable))) {
        Candidates.push_back(R);
      } else if (R.Readable!=Primary.Readable || R.Writeable!=Primary.Writeable ||
                 !std::includes(R.Features.begin(),R.Features.end(),
                                Primary.Features.begin(),Primary.Features.end())) {
        PrintFatalError("xda: ambiguous system register encoding: "+Twine(Encoding));
      }
    }
    EncPages[Encoding>>7].push_back({Encoding,std::move(Candidates)});
  }
  std::map<unsigned,std::vector<std::string>> ParsePages;
  for (const auto &Name:Names)
    ParsePages[uint8_t(StringRef(Name).lower().front())].push_back(Name);
  for (const auto &[Char,Page]:ParsePages) {
    for (unsigned Start=0;Start<Page.size();Start+=64) {
      OS<<"func system_register_parse_"<<Char<<"_"<<Start
        <<"(text:StrView):SystemRegister {\n";
      for (unsigned I=Start;I<Page.size()&&I<Start+64;++I) {
        const auto &R=ByName.at(Page[I]);
        OS<<"if text == "; xsText(OS,StringRef(R.Name).lower());
        OS<<"[..] then { return "<<EnumName(R)<<"; };\n";
      }
      if (Start+64<Page.size()) OS<<"system_register_parse_"<<Char<<"_"<<Start+64<<"(text)";
      else OS<<"SystemRegister.Unknown";
      OS<<" };\n";
    }
  }
  OS<<"func parse_system_register(text:StrView):SystemRegister {\n"
      "if text.len == 0u then { return SystemRegister.Unknown; };\nmatch text[0u] do {\n";
  for (const auto &[Char,Page]:ParsePages)
    OS<<Char<<"ub => { system_register_parse_"<<Char<<"_0(text) },\n";
  OS<<"_ => { SystemRegister.Unknown }, } };\n";

  auto CanAccess=[&](const A64SystemRegister &R) {
    if (!R.Readable) OS<<"direction == sem.SystemDirection.Write";
    else if (!R.Writeable) OS<<"direction == sem.SystemDirection.Read";
    else OS<<"true";
    OS<<" and ";
    emitA64HaveFeatures(OS,R.Features,FeatureIDs.at("FeatureAll"));
  };
  const StringLiteral Arguments="reg:SystemRegister, direction:sem.SystemDirection, feats:Dsa[UByte]";
  for (unsigned Start=0;Start<Names.size();Start+=96) {
    OS<<"func system_register_encoding_"<<Start<<"("<<Arguments
      <<"):sem.SystemEncoding { match reg do {\n";
    for (unsigned I=Start;I<Names.size()&&I<Start+96;++I) {
      const auto &R=ByName.at(Names[I]);
      OS<<EnumName(R)<<" => { if "; CanAccess(R);
      OS<<" then { sem.SystemEncoding.Value("<<R.Encoding<<"u) } else { sem.SystemEncoding.Invalid } },\n";
    }
    OS<<"_ => { ";
    if (Start+96<Names.size()) OS<<"system_register_encoding_"<<Start+96<<"(reg, direction, feats)";
    else OS<<"sem.SystemEncoding.Invalid";
    OS<<" }, } };\n";
  }
  OS<<"func system_register_encoding("<<Arguments<<"):sem.SystemEncoding {\n"
      "system_register_encoding_0(reg, direction, feats) };\n";

  const StringLiteral PrintArgs="encoding:USize, direction:sem.SystemDirection, feats:Dsa[UByte]";
  for (const auto &[Page,Values]:EncPages) {
    OS<<"func system_register_spelling_"<<Page<<"("<<PrintArgs<<"):SystemRegister {\nmatch encoding do {\n";
    for (const auto &[Encoding,Regs]:Values) {
      OS<<Encoding<<"u => {\n";
      for (const auto &R:Regs) {
        OS<<"if "; CanAccess(R); OS<<" then { return "<<EnumName(R)<<"; };\n";
      }
      OS<<"SystemRegister.Unknown },\n";
    }
    OS<<"_ => { SystemRegister.Unknown }, } };\n";
  }
  OS<<"func system_register_spelling("<<PrintArgs<<"):SystemRegister {\nmatch encoding >> 7u do {\n";
  for (const auto &[Page,Values]:EncPages)
    OS<<Page<<"u => { system_register_spelling_"<<Page<<"(encoding, direction, feats) },\n";
  OS<<"_ => { SystemRegister.Unknown }, } };\n"
      "export { SystemRegister, parse_system_register, system_register_encoding, system_register_spelling };\n";
}

void emitA64StateOperands(RecordKeeper &RK,raw_ostream &OS) {
  const auto Features=a64OperandFeatureIDs(RK);
  std::set<std::string> Names;
  unsigned Domain=0;
  std::vector<std::pair<unsigned, std::vector<unsigned>>> Decode[2];
  for (StringRef Class:{"PStateImm0_15","PStateImm0_1"}) {
    OS<<"func pstate"<<Domain<<"(text:StrView, feats:Dsa[UByte]):sem.SystemEncoding {\n";
    for (const auto *R:RK.getAllDerivedDefinitions(Class)) {
      auto Name=R->getValueAsString("Name").lower();
      Names.insert(Name);
      OS<<"if text == "; xsText(OS,Name); OS<<"[..]";
      OS<<" and ";
      emitA64HaveFeatures(OS,a64OperandFeatures(*R,Features),Features.at("FeatureAll"));
      unsigned Encoding=0;
      const auto *Bits=R->getValueAsBitsInit("Encoding");
      for (unsigned I=0;I<Bits->getNumBits();++I) {
        const auto *B=dyn_cast<BitInit>(Bits->getBit(I));
        if (!B || I>=9) PrintFatalError("xda: unresolved PState encoding");
        if (B->getValue()) Encoding|=1u<<I;
      }
      Decode[Domain].emplace_back(Encoding,a64OperandFeatures(*R,Features));
      OS<<" then { return sem.SystemEncoding.Value("<<Encoding<<"u); };\n";
    }
    OS<<"sem.SystemEncoding.Invalid };\n";
    ++Domain;
  }
  OS<<"func pstate_encoding(text:StrView, narrow:Bool, feats:Dsa[UByte]):sem.SystemEncoding {\n"
      "if narrow then { pstate1(text, feats) } else { pstate0(text, feats) } };\n";
  OS<<"func is_pstate(text:StrView):Bool { false";
  for (const auto &Name:Names) {
    OS<<" or text == "; xsText(OS,Name); OS<<"[..]";
  }
  OS<<" };\n";
  // An unknown or disabled specialized PState field leaves generic MSR decoding available.
  OS<<"func valid_pstate(encoding:USize, narrow:Bool, feats:Dsa[UByte]):Bool {\nif narrow then { ";
  for (unsigned D:{1u,0u}) {
    OS<<"false";
    for (const auto &[Encoding,Requirements]:Decode[D]) {
      OS<<" or (encoding == "<<Encoding<<"u and ";
      emitA64HaveFeatures(OS,Requirements,Features.at("FeatureAll"));
      OS<<")";
    }
    OS<<(D?" } else { ":" } };\n");
  }
  OS<<"export { pstate_encoding, is_pstate, valid_pstate };\n";
}

void emitA64ExactFloats(RecordKeeper &RK,raw_ostream &OS) {
  std::vector<std::tuple<unsigned,std::string,std::string>> Rows;
  for (const auto *R:RK.getAllDerivedDefinitions("ExactFPImm")) {
    unsigned Encoding=0;
    const auto *Bits=R->getValueAsBitsInit("Enum");
    for (unsigned I=0;I<Bits->getNumBits();++I) {
      const auto *B=dyn_cast<BitInit>(Bits->getBit(I));
      if (!B || I>=4) PrintFatalError("xda: unresolved exact FP identity");
      if (B->getValue()) Encoding|=1u<<I;
    }
    Rows.emplace_back(Encoding,R->getValueAsString("Name").str(),R->getValueAsString("Repr").str());
  }
  llvm::sort(Rows);
  std::vector<std::string> Names, Spellings;
  for (const auto &[Encoding,Name,Text]:Rows) {
    if (Encoding!=Names.size()) PrintFatalError("xda: exact FP identity ordering changed");
    Names.push_back(Name); Spellings.push_back(Text);
  }
  emitNamedEnum(OS,"ExactFP",Spellings,"",&Names);
  OS<<"func exact_fp(text:StrView):ExactFP {\n";
  for (unsigned I=0;I<Names.size();++I) {
    auto Text=StringRef(Spellings[I]);
    if (Text.ends_with(".0")) Text=Text.drop_back(2);
    OS<<"if text == "; xsText(OS,Text); OS<<"[..] then { return ExactFP."
      <<xsIdentifier(Names[I])<<"; };\n";
  }
  OS<<"ExactFP.Unknown };\nexport { ExactFP, exact_fp };\n";
}
