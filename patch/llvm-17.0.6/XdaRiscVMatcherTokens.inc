// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compile RISC-V token validators whose spelling is supplied by LLVM records.
namespace {
void EmitRiscVMatcherCSR(RecordKeeper &RK, XdaFeatures &Features, unsigned RV64,
                        raw_ostream &OS) {
  struct Choice { const Record *Vendor=nullptr, *Standard=nullptr, *Deprecated=nullptr; };
  std::map<std::string,Choice> Entries;
  for (bool Vendor:{true,false}) {
    auto Records=RK.getAllDerivedDefinitions(Vendor?"SiFiveReg":"SysReg");
    llvm::stable_sort(Records,[](Record *A,Record *B) {
      return runBits(A,"Encoding")<runBits(B,"Encoding");
    });
    for (const auto *R:Records) {
      auto &Name=Entries[R->getValueAsString("Name").lower()];
      if (Vendor) {
        if (!Name.Vendor) Name.Vendor=R;
      } else {
        if (!Name.Standard) Name.Standard=R;
        auto Old=R->getValueAsString("DeprecatedName");
        if (!Old.empty())
          if (auto &Deprecated=Entries[Old.lower()].Deprecated; !Deprecated) Deprecated=R;
      }
    }
  }
  auto Emit=[&](const Record &Record, bool Vendor) {
    unsigned Gate=RiscVCSRRequiredFeature(Record,RK,Features);
    if (Vendor && !Gate) return;
    OS << "if predicates.enabled(" << Gate << "u)";
    if (Record.getValueAsBit("isRV32Only"))
      OS << " and not predicates.enabled(" << RV64 << "u)";
    OS << " then { return Csr.Encoded(" << runBits(const_cast<llvm::Record *>(&Record),"Encoding")
       << "u); };\n";
  };
  OS << "union Csr { Unknown, Disabled, Encoded(USize) };\n";
  constexpr unsigned Page=64;
  unsigned Counter=0;
  for (const auto &[Name,Rule]:Entries) {
    if (Counter%Page==0)
      OS << "func csr_token_page" << Counter/Page
         << "(text:StrView, predicates:features.PredicateCache):Csr {\n";
    OS << "if asm.equal(text, ";
    xsText(OS,Name);
    OS << "[..]) then {\n";
    if (Rule.Vendor) Emit(*Rule.Vendor,true);
    if (Rule.Standard) Emit(*Rule.Standard,false);
    else if (!Rule.Vendor && Rule.Deprecated) Emit(*Rule.Deprecated,false);
    OS << "return Csr.Disabled;\n};\n";
    if (++Counter%Page==0 || Counter==Entries.size()) OS << "Csr.Unknown\n};\n";
  }
  OS << "func csr_token(text:StrView, predicates:features.PredicateCache):Csr {\n"
     << "let immediate = asm.number(text);\n"
     << "if immediate.ok then { return if immediate.value < 4096u64"
        " then { Csr.Encoded(immediate.value as USize) } else { Csr.Unknown }; };\n";
  for (unsigned PageIndex=0;PageIndex<(Entries.size()+Page-1)/Page;++PageIndex)
    OS << "match csr_token_page" << PageIndex << "(text, predicates) do {\n"
       << "Csr.Encoded(value) => { return Csr.Encoded(value); },\n"
       << "Csr.Disabled => { return Csr.Disabled; },\nCsr.Unknown => { },\n};\n";
  OS << "Csr.Unknown\n};\n";
}
void EmitRiscVMatcherRegisterList(CodeGenTarget &Target, ArrayRef<unsigned> GPR,
                                unsigned RVE, raw_ostream &OS) {
  OS << "func canonical_gpr(text:StrView):USize {\n";
  for (unsigned HW=0;HW<GPR.size();++HW) {
    auto *Reg=fixedRegisterRecord(Target,"X"+utostr(HW));
    if (!Reg || Reg->EnumValue!=GPR[HW])
      PrintFatalError("xda RISC-V matcher: unexpected canonical register numbering");
    OS << "if text == ";
    xsText(OS,Reg->TheDef->getValueAsString("AsmName"));
    OS << "[..] then { return " << GPR[HW] << "u; };\n";
  }
  OS << "0u\n};\n"
     << "func register_list_token(text:StrView, predicates:features.PredicateCache):asm.Number {\n"
     << "let parts = operand_tokens.register_list(text);\nlet bad = asm.Number { ok = false, value = 0u64 };\n"
     << "if not parts.ok or register_tokenMCK_GPR(parts.initial[..]) != " << GPR[1]
     << "u then { return bad; };\nlet final = " << GPR[1] << "u;\n"
     << "if parts.low.len != 0u then {\n"
     << "if register_tokenMCK_GPR(parts.low[..]) != " << GPR[8]
     << "u then { return bad; };\nfinal = " << GPR[8] << "u;\n};\n"
     << "if parts.low_end.len != 0u then {\nfinal = register_tokenMCK_GPR(parts.low_end[..]);\n"
     << "if final == 0u or (predicates.enabled(" << RVE << "u) and final != " << GPR[9]
     << "u) then { return bad; };\n};\n"
     << "if parts.high.len != 0u then {\nif predicates.enabled(" << RVE
     << "u) or final != " << GPR[9] << "u or canonical_gpr(parts.high[..]) != " << GPR[18]
     << "u then { return bad; };\n"
     << "final = if parts.high_end.len == 0u then { " << GPR[18]
     << "u } else { canonical_gpr(parts.high_end[..]) };\n};\n"
     << "let code = match final do {\n";
  OS << GPR[1] << "u => { 4u },\n" << GPR[8] << "u => { 5u },\n" << GPR[9] << "u => { 6u },\n";
  for (unsigned N=18;N<=25;++N) OS << GPR[N] << "u => { " << N-11 << "u },\n";
  OS << GPR[27] << "u => { 15u },\n_ => { 16u },\n};\n"
     << "asm.Number { ok = code != 16u, value = code as U64 }\n};\n";
}
} // namespace
