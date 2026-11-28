// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Table priority and whole-word transformations follow LLVM 17.0.6
// ARMDisassembler.cpp and RISCVDisassembler.cpp. Names identify decoder
// namespaces from the LLVM model, never individual opcodes.
namespace {
struct XdaNamespaceCandidate {
  StringRef Name;
  const char *Gate = nullptr;
  bool RV32Only = false;
};

unsigned xdaFixedTableIndex(const xda::DecoderModel &Decoder, StringRef Name, unsigned Width) {
  for (unsigned I = 0; I < Decoder.Tables.size(); ++I)
    if (Decoder.Tables[I].Namespace==Name && Decoder.Tables[I].Width==Width) return I;
  PrintFatalError("xda fixed decoder: missing namespace " + Name + "." + Twine(Width));
}

void emitNamespaceCandidate(raw_ostream &OS, unsigned ID, StringRef Condition, StringRef Word,
                            StringRef Feature={}) {
  const bool Conditional = !Condition.empty();
  if (Conditional) OS << "if " << Condition << " then {\n";
  OS << "ctx.word = " << Word << ";\n"
     << "ctx.namespace_disabled = " << (Feature.empty() ? "false" : "not ("+Feature.str()+")")
     << ";\n"
     << "let outcome" << ID << " = table" << ID << "(ctx, mi);\n"
     << "if outcome" << ID << " != Outcome.Failure then { return outcome" << ID << "; };\n";
  if (Conditional) OS << "};\n";
}

void EmitRiscVNamespaces(const xda::DecoderModel &Decoder, XdaFeatures &Features, RecordKeeper &RK,
                         raw_ostream &OS) {
  constexpr XdaNamespaceCandidate Wide[] = {
    {"RV32Zdinx", "FeatureStdExtZdinx", true},
    {"RVZfinx", "FeatureStdExtZfinx"},
    {"Ventana", "FeatureVendorXVentanaCondOps"},
    {"THeadBa", "FeatureVendorXTHeadBa"}, {"THeadBb", "FeatureVendorXTHeadBb"},
    {"THeadBs", "FeatureVendorXTHeadBs"}, {"THeadCondMov", "FeatureVendorXTHeadCondMov"},
    {"THeadCmo", "FeatureVendorXTHeadCmo"}, {"THeadFMemIdx", "FeatureVendorXTHeadFMemIdx"},
    {"THeadMac", "FeatureVendorXTHeadMac"}, {"THeadMemIdx", "FeatureVendorXTHeadMemIdx"},
    {"THeadMemPair", "FeatureVendorXTHeadMemPair"}, {"THeadSync", "FeatureVendorXTHeadSync"},
    {"THeadV", "FeatureVendorXTHeadVdot"}, {"XSfvcp", "FeatureVendorXSfvcp"},
    {"XSfcie", "FeatureVendorXSfcie"}, {"XCVbitmanip", "FeatureVendorXCVbitmanip"},
    {"XCVmac", "FeatureVendorXCVmac"}, {""},
  };
  constexpr XdaNamespaceCandidate Narrow[] = {
    {"RISCV32Only_", nullptr, true},
    {"RVZcmt", "FeatureStdExtZcmt"}, {"RVZcmp", "FeatureStdExtZcmp"}, {""},
  };
  unsigned RV64 = fixedRequireFeature(Features, RK, "Feature64Bit");
  auto Emit = [&](ArrayRef<XdaNamespaceCandidate> Entries, unsigned Width) {
    for (const auto &Candidate : Entries) {
      std::string Gate, Feature;
      if (Candidate.Gate) {
        Feature = "ctx.predicates.enabled(" + utostr(fixedRequireFeature(Features, RK, Candidate.Gate)) + "u)";
        Gate = "(ctx.diagnose or " + Feature + ")";
      }
      if (Candidate.RV32Only) {
        if (!Gate.empty()) Gate += " and ";
        Gate += "not ctx.predicates.enabled(" + utostr(RV64) + "u)";
      }
      emitNamespaceCandidate(OS, xdaFixedTableIndex(Decoder, Candidate.Name, Width), Gate, "word",Feature);
    }
  };
  OS << "func route(ctx:DecodeContext, mi:model.Mc, word:USize, length:USize, thumb:Bool):Outcome {\n"
     << "if length == 4u then {\n";
  Emit(Wide,32);
  OS << "} else { if length == 2u then {\n";
  Emit(Narrow,16);
  OS << "}; };\nOutcome.Failure\n};\n";
}

// Return the same table identities that can be called by the public route.
std::set<unsigned> EmitArmNamespaces(const xda::DecoderModel &Decoder, XdaFeatures &Features,
                                     RecordKeeper &RK, raw_ostream &OS) {
  std::set<unsigned> Routed;
  const auto Thumb=fixedRequireFeature(Features,RK,"HasV4TOps");
  const auto NoARM=fixedRequireFeature(Features,RK,"FeatureNoARM");
  auto Emit = [&](StringRef Name, unsigned Width, StringRef Condition = {}, StringRef Word = "word") {
    const auto ID=xdaFixedTableIndex(Decoder, Name, Width);
    Routed.insert(ID);
    emitNamespaceCandidate(OS, ID, Condition, Word);
  };
  OS << "func route(ctx:DecodeContext, mi:model.Mc, word:USize, length:USize, thumb:Bool):Outcome {\n"
     << "if not thumb then {\n"
     << "if length != 4u or ctx.predicates.enabled(" << NoARM << "u) then { return Outcome.Failure; };\n";
  for (StringRef Name : {"ARM", "VFP", "VFPV8", "NEONData", "NEONLoadStore", "NEONDup",
                        "v8NEON", "v8Crypto", "CoProc"})
    Emit(Name,32);
  OS << "return Outcome.Failure;\n};\nif not ctx.predicates.enabled(" << Thumb
     << "u) then { return Outcome.Failure; };\nif length == 2u then {\n";
  for (StringRef Name : {"Thumb", "ThumbSBit", "Thumb2"}) Emit(Name,16);
  OS << "return Outcome.Failure;\n};\nif length != 4u then { return Outcome.Failure; };\n";
  for (StringRef Name : {"MVE", "Thumb", "Thumb2"}) Emit(Name,32);
  Emit("VFP",32,"((word >> 28u) & 15u) == 14u");
  Emit("VFPV8",32);
  Emit("NEONDup",32,"((word >> 28u) & 15u) == 14u");
  Emit("NEONLoadStore",32,"((word >> 24u) & 255u) == 249u","(word & 0xf0ffffffu) | 0x04000000u");
  for (StringRef Name : {"NEONData","v8Crypto"})
    Emit(Name,32,"((word >> 24u) & 15u) == 15u",
         "(word & 0xf0ffffffu) | ((word & 0x10000000u) >> 4u) | 0x12000000u");
  Emit("v8NEON",32,"((word >> 24u) & 15u) == 15u","word & 0xf3ffffffu");
  OS << "let coproc = (word >> 8u) & 15u;\nlet cde = match coproc do {\n";
  for (unsigned N = 0; N < 8; ++N) {
    auto ID = fixedRequireFeature(Features, RK, ("FeatureCoprocCDE" + Twine(N)).str());
    OS << N << "u => { ctx.predicates.enabled(" << ID << "u) },\n";
  }
  OS << "_ => { false },\n};\n";
  const auto CDE=xdaFixedTableIndex(Decoder,"Thumb2CDE",32);
  // The active CDE bank takes the same route as the disabled-feature replay.
  Routed.insert(CDE);
  emitNamespaceCandidate(OS, CDE,
                         "cde or (ctx.diagnose and coproc < 8u)", "word", "cde");
  Emit("Thumb2CoProc",32,"not cde");
  OS << "Outcome.Failure\n};\n";
  return Routed;
}
} // namespace
