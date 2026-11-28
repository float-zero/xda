// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMAsmParser.cpp: primitive system and coprocessor token rules.
namespace {
void EmitArmNamedSystemTokens(raw_ostream &OS,unsigned V8,unsigned V81M) {
  // ARMBaseInfo.h memory barrier option enum and ARMAsmParser spelling aliases.
  constexpr std::array<const char *,16> Names{
    "", "oshld", "oshst", "osh", "", "nshld", "nshst", "nsh",
    "", "ishld", "ishst", "ish", "", "ld", "st", "sy"};
  const auto Return=[&](unsigned Value) {
    OS << " then { return asm.Number { ok = true, value = " << Value << "u64 }; };\n";
  };
  OS << "func arm_memory_barrier_token(text:StrView, predicates:features.PredicateCache):asm.Number {\n";
  for (unsigned Id=0;Id<Names.size();++Id) {
    if (!*Names[Id]) continue;
    OS << "if asm.equal(text, "; xsText(OS,Names[Id]); OS << "[..])";
    if (Id==1 || Id==5 || Id==9 || Id==13) OS << " and predicates.enabled(" << V8 << "u)";
    Return(Id);
  }
  for (auto [Name,Value]:{std::pair<StringRef,unsigned>{"sh",11},{"shst",10},{"un",7},{"unst",6}}) {
    OS << "if asm.equal(text, "; xsText(OS,Name); OS << "[..])";
    Return(Value);
  }
  OS << "operand_tokens.small_option(text, 15u)\n};\n"
     << "func arm_instruction_barrier_token(text:StrView):asm.Number {\n"
     << "if asm.equal(text, \"sy\"[..])";
  Return(15);
  OS << "operand_tokens.small_option(text, 15u)\n};\n"
     << "func arm_trace_barrier_token(text:StrView):asm.Number {\n"
     << "asm.Number { ok = asm.equal(text, \"csync\"[..]), value = 0u64 }\n};\n"
     << "func arm_coprocessor_token(text:StrView, predicates:features.PredicateCache):asm.Number {\n"
     << "let num = operand_tokens.coprocessor(text, 112ub);\n"
     << "let group = num.value & 14u64;\n"
     << "if predicates.enabled(" << V8 << "u) and group != 14u64 then { num.ok = false; };\n"
     << "if predicates.enabled(" << V81M << "u) and (group == 8u64 or group == 14u64) then { num.ok = false; };\n"
     << "num\n};\n";
}
// The bank feature is separate from the overall CDE extension predicate.
void EmitArmMatcherCdeBankPolicy(RecordKeeper &Records,XdaFeatures &Features,raw_ostream &OS) {
  OS << "func arm_cde_bank(index:USize, predicates:features.PredicateCache):Bool {\n"
     << "match index do {\n";
  for (unsigned Bank=0;Bank<8;++Bank) {
    const auto Feature=fixedRequireFeature(Features,Records,("FeatureCoprocCDE"+Twine(Bank)).str());
    OS << Bank << "u => { predicates.enabled(" << Feature << "u) },\n";
  }
  OS << "_ => { false },\n}\n};\n";
}
} // namespace
