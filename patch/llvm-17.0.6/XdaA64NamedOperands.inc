// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Record-derived named domains consumed by the AArch64 parser and printer.
struct A64NamedDomainSpec {
  StringLiteral Variant, Class;
  int XorMask;
};
const A64NamedDomainSpec A64NamedDomains[]={
  {"DataBarrier","DB",0},{"InstructionBarrier","ISB",0},{"TraceBarrier","TSB",0},
  {"BarrierXS","DBnXS",0},{"BTI","BTI",32},{"PSB","PSB",0},{"SVCR","SVCR",0},
  {"VectorLength","SVEVECLENSPECIFIER",0},
};

unsigned a64NamedEncoding(const Record &R,StringRef Field) {
  auto *Bits=R.getValueAsBitsInit(Field);
  unsigned Encoding=0;
  for (unsigned I=0;I<Bits->getNumBits();++I) {
    const auto *B=dyn_cast<BitInit>(Bits->getBit(I));
    if (!B || I>=16) PrintFatalError("xda: unresolved named operand encoding");
    if (B->getValue()) Encoding|=1u<<I;
  }
  return Encoding;
}

void EmitA64NamedOperands(RecordKeeper &RK,raw_ostream &OS) {
  OS<<"func named_operand(text:StrView, domain:sem.NamedDomain, feats:Dsa[UByte]):sem.SystemEncoding { match domain do {\n";
  const auto FeatureIDs=a64OperandFeatureIDs(RK);
  for (const auto &Spec:A64NamedDomains) {
    OS<<"sem.NamedDomain."<<Spec.Variant<<" => {\n";
    for (const auto *R:RK.getAllDerivedDefinitions(Spec.Class)) {
      OS<<"if text == "; xsText(OS,R->getValueAsString("Name").lower()); OS<<"[..]";
      if (Spec.Variant=="SVCR") {
        OS<<" and ";
        emitA64HaveFeatures(OS,a64OperandFeatures(*R,FeatureIDs),FeatureIDs.at("FeatureAll"));
      }
      OS<<" then { return sem.SystemEncoding.Value("
        <<(a64NamedEncoding(*R,"Encoding")^Spec.XorMask)<<"u); };\n";
    }
    OS<<"sem.SystemEncoding.Invalid },\n";
  }
  OS<<"} };\nfunc named_operand_text(value:USize, domain:sem.NamedDomain):Str { match domain do {\n";
  for (const auto &Spec:A64NamedDomains) {
    OS<<"sem.NamedDomain."<<Spec.Variant<<" => { match value do {\n";
    for (const auto *R:RK.getAllDerivedDefinitions(Spec.Class)) {
      OS<<(a64NamedEncoding(*R,"Encoding")^Spec.XorMask)<<"u => { Str(";
      xsText(OS,R->getValueAsString("Name")); OS<<") },\n";
    }
    OS<<"_ => { Str(\"\") }, } },\n";
  }
  OS<<"} };\nfunc barrier_xs_imm(value:USize):sem.SystemEncoding { match value do {\n";
  for (const auto *R:RK.getAllDerivedDefinitions("DBnXS"))
    OS<<a64NamedEncoding(*R,"ImmValue")<<"u => { sem.SystemEncoding.Value("
      <<a64NamedEncoding(*R,"Encoding")<<"u) },\n";
  OS<<"_ => { sem.SystemEncoding.Invalid }, } };\n"
      "export { named_operand, named_operand_text, barrier_xs_imm };\n";
}
