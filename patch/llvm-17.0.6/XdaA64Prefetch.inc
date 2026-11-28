// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
struct A64PrefetchHint {
  std::string Name;
  unsigned Encoding;
  std::vector<unsigned> Features;
};

void emitA64PrefetchHints(RecordKeeper &RK,raw_ostream &OS) {
  const auto FeatureIDs=a64OperandFeatureIDs(RK);
  std::map<A64PrefetchDomain,std::vector<A64PrefetchHint>> Hints;
  std::set<std::string> UniqueNames;
  for (const auto &Spec:A64PrefetchDomains) {
    std::set<std::string> Names;
    std::set<unsigned> Encodings;
    for (const auto *R:RK.getAllDerivedDefinitions(Spec.RecordClass)) {
      auto *Bits=R->getValueAsBitsInit("Encoding");
      if (Bits->getNumBits()!=Spec.Bits)
        PrintFatalError(R->getLoc(),"xda: unexpected prefetch encoding width");
      unsigned Encoding=0;
      for (unsigned I=0;I<Bits->getNumBits();++I) {
        auto *Bit=dyn_cast<BitInit>(Bits->getBit(I));
        if (!Bit) PrintFatalError(R->getLoc(),"xda: unresolved prefetch encoding");
        if (Bit->getValue()) Encoding|=1u<<I;
      }
      std::string Name=R->getValueAsString("Name").lower();
      if (Name.empty() || !Names.insert(Name).second || !Encodings.insert(Encoding).second)
        PrintFatalError(R->getLoc(),"xda: invalid or duplicate prefetch hint");
      UniqueNames.insert(Name);
      Hints[Spec.Domain].push_back({std::move(Name),Encoding,a64OperandFeatures(*R,FeatureIDs)});
    }
    if (Hints[Spec.Domain].empty()) PrintFatalError("xda: empty prefetch domain");
    llvm::sort(Hints[Spec.Domain],[](const auto &A,const auto &B) { return A.Encoding<B.Encoding; });
  }
  const std::vector<std::string> Names(UniqueNames.begin(),UniqueNames.end());
  emitNamedEnum(OS,"PrefetchHint",Names);
  OS<<"func parse_prefetch_hint(text:StrView):PrefetchHint {\n";
  for (const auto &Name:Names) {
    OS<<"if text == "; xsText(OS,Name);
    OS<<"[..] then { return PrefetchHint."<<xsIdentifier(Name)<<"; };\n";
  }
  OS<<"PrefetchHint.Unknown };\n"
    "func prefetch_encoding(domain:sem.PrefetchDomain, hint:PrefetchHint):sem.PrefetchEncoding {\n"
    "match domain do {\n";
  for (const auto &Spec:A64PrefetchDomains) {
    OS<<"sem.PrefetchDomain."<<Spec.Variant<<" => { match hint do {\n";
    for (const auto &Hint:Hints[Spec.Domain])
      OS<<"PrefetchHint."<<xsIdentifier(Hint.Name)<<" => { sem.PrefetchEncoding.Value("
        <<Hint.Encoding<<"u) },\n";
    OS<<"_ => { sem.PrefetchEncoding.Invalid }, } },\n";
  }
  OS<<"sem.PrefetchDomain.Unknown => { sem.PrefetchEncoding.Invalid }, } };\n"
      "func prefetch_width(domain:sem.PrefetchDomain):USize {\nmatch domain do {\n";
  for (const auto &Spec:A64PrefetchDomains)
    OS<<"sem.PrefetchDomain."<<Spec.Variant<<" => { "<<Spec.Bits<<"u },\n";
  OS<<"sem.PrefetchDomain.Unknown => { 0u }, } };\n"
    "func prefetch_spelling(domain:sem.PrefetchDomain, encoding:USize, feats:Dsa[UByte]):PrefetchHint {\n"
    "match domain do {\n";
  for (const auto &Spec:A64PrefetchDomains) {
    OS<<"sem.PrefetchDomain."<<Spec.Variant<<" => { match encoding do {\n";
    for (const auto &Hint:Hints[Spec.Domain]) {
      OS<<Hint.Encoding<<"u => { ";
      // LLVM checks features for scalar spelling. SVE and range printers use
      // their domain lookup directly, where the instruction gates the domain.
      bool Check=Spec.Domain==A64PrefetchDomain::Scalar && !Hint.Features.empty();
      if (Check) {
        OS<<"if ";
        emitA64HaveFeatures(OS,Hint.Features,FeatureIDs.at("FeatureAll"));
        OS<<" then { ";
      }
      OS<<"PrefetchHint."<<xsIdentifier(Hint.Name);
      if (Check) OS<<" } else { PrefetchHint.Unknown }";
      OS<<" },\n";
    }
    OS<<"_ => { PrefetchHint.Unknown }, } },\n";
  }
  OS<<"sem.PrefetchDomain.Unknown => { PrefetchHint.Unknown }, } };\n"
    "export { PrefetchHint, parse_prefetch_hint, prefetch_encoding, prefetch_spelling, prefetch_width };\n";
}
