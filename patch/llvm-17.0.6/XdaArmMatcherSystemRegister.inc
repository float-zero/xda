// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMAsmParser.cpp system-register and processor interrupt-mask operand rules.
namespace {
enum class XdaArmSystemClass { Mask, BankedRegister, InterruptFlags };
std::optional<XdaArmSystemClass> xdaArmSystemClass(const xda::MatcherClass &C) {
  if (C.Optional) return std::nullopt;
  if (C.Parser=="parseMSRMaskOperand" && C.Predicate=="isMSRMask" &&
      C.Render=="addMSRMaskOperands") return XdaArmSystemClass::Mask;
  if (C.Parser=="parseBankedRegOperand" && C.Predicate=="isBankedReg" &&
      C.Render=="addBankedRegOperands") return XdaArmSystemClass::BankedRegister;
  if (C.Parser=="parseProcIFlagsOperand" && C.Predicate=="isProcIFlags" &&
      C.Render=="addProcIFlagsOperands") return XdaArmSystemClass::InterruptFlags;
  return std::nullopt;
}

std::vector<unsigned> armSystemRequirements(const Record &R,XdaFeatures &Features) {
  StringRef Source=R.getValueAsString("Requires").trim();
  if (!Source.consume_front("{") || !Source.consume_back("}"))
    PrintFatalError(R.getLoc(),"xda ARM: unsupported M-profile register feature list");
  SmallVector<StringRef,4> Refs;
  Source.split(Refs,',',-1,false);
  std::vector<unsigned> Checks;
  for (auto Ref:Refs) {
    Ref=Ref.trim();
    if (Ref.empty()) continue;
    if (!Ref.consume_front("ARM::") || Ref.empty())
      PrintFatalError(R.getLoc(),"xda ARM: unsupported M-profile register feature reference");
    Checks.push_back(fixedRequireFeature(Features,R.getRecords(),Ref));
  }
  return Checks;
}

void EmitArmSystemRegisterMatcher(RecordKeeper &RK, XdaFeatures &Features, raw_ostream &OS) {
  const auto MClass=fixedRequireFeature(Features,RK,"FeatureMClass");
  OS<<"func arm_msr_mask_token(text:StrView, predicates:features.PredicateCache):asm.Number {\n"
    <<"let numeric = system_operands.unsigned_selector(text);\nif numeric.ok then { return numeric; };\n"
    <<"if not predicates.enabled("<<MClass<<"u) then { return system_operands.status_mask(text); };\n";
  for (const auto *R:RK.getAllDerivedDefinitions("MClassSysReg")) {
    OS<<"if asm.equal(text, "; xsText(OS,R->getValueAsString("Name"));
    OS<<"[..])";
    for (auto Check:armSystemRequirements(*R,Features)) OS<<" and predicates.enabled("<<Check<<"u)";
    OS<<" then { return asm.Number { ok = true, value = "
      <<armSystemEncoding(*R,"Encoding")<<"u64 }; };\n";
  }
  OS<<"asm.Number { ok = false, value = 0u64 }\n};\n"
    <<"func arm_banked_register_token(text:StrView):asm.Number {\n";
  for (const auto *R:RK.getAllDerivedDefinitions("BankedReg")) {
    OS<<"if asm.equal(text, "; xsText(OS,R->getValueAsString("Name")); OS<<"[..]) then {\n"
      <<"return asm.Number { ok = true, value = "<<armSystemEncoding(*R,"Encoding")<<"u64 }; };\n";
  }
  OS<<"asm.Number { ok = false, value = 0u64 }\n};\n";
}

void EmitArmInterruptMnemonic(raw_ostream &OS,StringRef Stem) {
  // ARMAsmParser::splitMnemonic, ARMBaseInfo.h::ARM_PROC::IMod.
  for (const auto &[Suffix,Value]:{std::pair<StringRef,unsigned>{"ie",2},{"id",3}}) {
    OS<<"if asm.equal(line.base[..], "; xsText(OS,(Stem+Suffix).str()); OS<<"[..]) then {\n"
      <<"let tokens = system_operands.interrupt_operands(Str(\""<<Value<<"\"), line.types, line.operands, thumb);\n"
      <<"return match_dispatch(t, mi, ";
    xsText(OS,Stem);
    OS<<"[..], tokens, predicates, variant, options, true);\n};\n";
  }
}
} // namespace
