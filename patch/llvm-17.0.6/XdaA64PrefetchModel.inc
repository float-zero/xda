// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
enum class A64PrefetchDomain { Unknown, Scalar, SVE, Range };

struct A64PrefetchDomainSpec {
  A64PrefetchDomain Domain;
  StringLiteral Variant, RecordClass, Parser, Printer;
  unsigned Bits;
};
const A64PrefetchDomainSpec A64PrefetchDomains[] = {
  {A64PrefetchDomain::Scalar,"Scalar","PRFM","tryParsePrefetch","printPrefetchOp",5},
  {A64PrefetchDomain::SVE,"SVE","SVEPRFM","tryParsePrefetch<true>","printPrefetchOp<true>",4},
  {A64PrefetchDomain::Range,"Range","RPRFM","tryParseRPRFMOperand","printRPRFMOperand",6},
};
const A64PrefetchDomainSpec *a64PrefetchParser(StringRef Method) {
  for (const auto &Spec:A64PrefetchDomains)
    if (Method==Spec.Parser) return &Spec;
  return nullptr;
}
const A64PrefetchDomainSpec *a64PrefetchPrinter(StringRef Method) {
  for (const auto &Spec:A64PrefetchDomains)
    if (Method==Spec.Printer) return &Spec;
  return nullptr;
}
}
