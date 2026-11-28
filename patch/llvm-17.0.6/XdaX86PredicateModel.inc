// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// X86 codegen predicates often lack AssemblerCondDag. Convert exact
// SubtargetFeature getter expressions during generation, never in XS.
namespace {
class XdaX86PredicateModel {
  RecordKeeper &RK;
  std::map<std::string, Init *> Getters;
  std::set<std::string> Ambiguous;

  Init *operation(StringRef Name, ArrayRef<Init *> Operands) const {
    auto *Op = RK.getDef(Name);
    if (!Op) PrintFatalError(Twine("xda x86: missing predicate DAG operation: ") + Name);
    std::vector<StringInit *> Names(Operands.size(), nullptr);
    return DagInit::get(DefInit::get(Op), nullptr, Operands, Names);
  }
  Init *atom(StringRef Name) const {
    auto *R = RK.getDef(Name);
    if (!R || !R->isSubClassOf("SubtargetFeature"))
      PrintFatalError(Twine("xda x86: unknown feature atom: ") + Name);
    return DefInit::get(R);
  }
  void set(StringRef Getter, Init *Value) {
    auto [It, Added] = Getters.emplace(Getter.str(), Value);
    if (!Added && It->second != Value) Ambiguous.insert(Getter.str());
  }
  Init *primary(StringRef &Text, unsigned Depth) const {
    if (Depth > 64) return nullptr;
    Text = Text.ltrim();
    if (Text.consume_front("!")) {
      auto *Child = primary(Text, Depth+1);
      return Child ? operation("not", {Child}) : nullptr;
    }
    if (Text.consume_front("(")) {
      auto *Inner = boolean(Text, true, Depth+1);
      Text = Text.ltrim();
      return Inner && Text.consume_front(")") ? Inner : nullptr;
    }
    if (!Text.consume_front("Subtarget->"))
      return nullptr;
    size_t End = 0;
    while (End < Text.size() && (isAlnum(Text[End]) || Text[End] == '_')) ++End;
    auto Method = Text.take_front(End);
    Text = Text.drop_front(End);
    if (!Text.consume_front("()") || Ambiguous.count(Method.str()))
      return nullptr;
    auto It = Getters.find(Method.str());
    return It == Getters.end() ? nullptr : It->second;
  }
  Init *boolean(StringRef &Text, bool Or, unsigned Depth) const {
    auto Next = [&] { return Or ? boolean(Text, false, Depth) : primary(Text, Depth); };
    auto *First = Next();
    if (!First) return nullptr;
    std::vector<Init *> Nodes{First};
    Text = Text.ltrim();
    while (Text.consume_front(Or ? "||" : "&&")) {
      auto *Part = Next();
      if (!Part || Nodes.size() == 64) return nullptr;
      Nodes.push_back(Part);
      Text = Text.ltrim();
    }
    return Nodes.size() == 1 ? First : operation(Or ? "any_of" : "all_of", Nodes);
  }

public:
  explicit XdaX86PredicateModel(RecordKeeper &RK) : RK(RK) {
    std::set<const Record *> Tuning;
    for (auto *Processor : RK.getAllDerivedDefinitions("Processor"))
      for (auto *R : Processor->getValueAsListOfDefs("TuneFeatures")) Tuning.insert(R);
    for (auto *R : RK.getAllDerivedDefinitions("SubtargetFeature")) {
      auto Field = R->getValueAsString("FieldName");
      const auto Value = R->getValueAsString("Value");
      if (Tuning.count(R)) continue;
      if (Field.consume_front("Has") && Value == "true") {
        set((Twine("has") + Field).str(), DefInit::get(R));
      } else if (Field == "X86SSELevel" || Field == "X863DNowLevel") {
        set((Twine("has") + Value).str(), DefInit::get(R));
      }
    }
    set("is16Bit", atom("Is16Bit"));
    set("is32Bit", atom("Is32Bit"));
    set("is64Bit", atom("Is64Bit"));

    // These composite getters are defined in LLVM 17 X86Subtarget.h.
    // Model their feature/mode semantics without parsing arbitrary C++.
    set("hasPrefetchW", operation("any_of", {atom("Feature3DNow"), atom("FeaturePRFCHW"),
                                             atom("FeaturePREFETCHWT1")}));
    set("hasSSEPrefetch", operation("any_of", {atom("FeatureSSE1"),
        operation("all_of", {atom("FeaturePRFCHW"), operation("not", {atom("Feature3DNow")})}),
        atom("FeaturePREFETCHWT1"), atom("FeaturePREFETCHI")}));
    set("canUseLAHFSAHF", operation("any_of", {atom("FeatureLAHFSAHF64"),
                                               operation("not", {atom("Is64Bit")})}));
    auto *FenceAndClflush = operation("any_of", {atom("FeatureSSE2"), atom("Is64Bit")});
    set("hasMFence", FenceAndClflush);
    set("hasCLFLUSH", FenceAndClflush);
  }
  Init *get(const Record *R) const {
    if (R->getValue("AssemblerCondDag"))
      if (auto *Explicit = dyn_cast<DagInit>(R->getValueInit("AssemblerCondDag")))
        return Explicit;
    const auto Name = R->getName();
    StringRef Condition = R->getValueAsString("CondString");
    if (Name == "HasLAHFSAHF" && Condition == "Subtarget->hasLAHFSAHF()")
      Condition = "Subtarget->canUseLAHFSAHF()";
    if (Name == "UseAVX" && Condition == "Subtarget->hasAVX() && !Subtarget->hasAVX512()")
      Condition = "Subtarget->hasAVX()";
    if (Name == "UseAVX2" && Condition == "Subtarget->hasAVX2() && !Subtarget->hasAVX512()")
      Condition = "Subtarget->hasAVX2()";
    auto *Expr = boolean(Condition, true, 0);
    return Expr && Condition.empty() ? Expr : nullptr;
  }
  std::vector<unsigned> lower(XdaFeatures &Features, const Record *R, unsigned Encoding) const {
    auto Result = Features.lower(R);
    if (!Result.empty()) return Result;
    const auto Name = R->getName();
    const auto Condition = R->getValueAsString("CondString");
    if ((Name == "NotUseIndirectThunkCalls" && Condition == "!Subtarget->useIndirectThunkCalls()") ||
        (Name == "FavorMemIndirectCall" && Condition == "!Subtarget->slowTwoMemOps()") ||
        (Name == "TruePredicate" && Condition == "true") ||
        (Name == "OptForSize" && Condition == "shouldOptForSize(MF)") ||
        (Name == "UseIncDec" && Condition == "!Subtarget->slowIncDec() || shouldOptForSize(MF)") ||
        (Name == "NoSSE41_Or_OptForSize" &&
         Condition == "shouldOptForSize(MF) || !Subtarget->hasSSE41()"))
      return {0};
    // These exact LLVM predicates choose between encodings in instruction
    // selection. The presence of a newer encoding does not disable the
    // older encoding explicitly presented to the assembler/disassembler.
    struct Preference { StringLiteral Name, Condition; unsigned Encoding; };
    constexpr Preference EncodingPreferences[]{
      {"NoAVX", "!Subtarget->hasAVX()", 0},
      // The 3DNow PREFETCH row retains its positive Has3DNow requirement.
      // NoSSEPrefetch selects a compiler lowering, while its bytes remain valid.
      {"NoSSEPrefetch", "!Subtarget->hasSSEPrefetch()", 0},
      {"NoAVX512", "!Subtarget->hasAVX512()", X86Local::VEX},
      {"NoVLX", "!Subtarget->hasVLX()", X86Local::VEX},
      {"NoDQI", "!Subtarget->hasDQI()", X86Local::VEX},
      {"NoBWI", "!Subtarget->hasBWI()", X86Local::VEX},
      {"NoFMA4", "!Subtarget->hasFMA4()", X86Local::VEX},
      {"NoVLX_Or_NoBWI", "!Subtarget->hasVLX() || !Subtarget->hasBWI()", X86Local::VEX},
      {"NoVLX_Or_NoVAES", "!Subtarget->hasVLX() || !Subtarget->hasVAES()", X86Local::VEX},
      {"NoVLX_Or_NoVNNI", "!Subtarget->hasVLX() || !Subtarget->hasVNNI()", X86Local::VEX},
      {"NoVLX_Or_NoIFMA", "!Subtarget->hasVLX() || !Subtarget->hasIFMA()", X86Local::VEX},
      {"NoVLX_Or_NoVPCLMULQDQ", "!Subtarget->hasVLX() || !Subtarget->hasVPCLMULQDQ()", X86Local::VEX},
    };
    for (auto P:EncodingPreferences)
      if (P.Name == Name && P.Condition == Condition && P.Encoding == Encoding)
        return {0};
    const auto *Expr = get(R);
    return Expr ? Features.lowerExpression(Expr) : std::vector<unsigned>{};
  }
};
} // namespace

namespace {
void collectX86PredicateAtoms(const Init *V, std::set<Record *, LessRecord> &Out) {
  if (const auto *D = dyn_cast_or_null<DefInit>(V)) {
    if (auto *R = D->getDef(); R->isSubClassOf("SubtargetFeature"))
      Out.insert(R);
    return;
  }
  if (const auto *DAG = dyn_cast_or_null<DagInit>(V))
    for (const auto *A : DAG->getArgs())
      collectX86PredicateAtoms(A, Out);
}

struct XdaX86ExecutionPredicates {
  std::vector<Record *> Selectable;
  std::unique_ptr<XdaFeatures> Features;
  std::map<unsigned, unsigned> Known;
  std::map<unsigned, std::vector<std::string>> Unknown;

  XdaX86ExecutionPredicates(RecordKeeper &RK, CodeGenTarget &Target,
                            const XdaX86DecodeModel &Decoder) {
    const auto &Instructions = Target.getInstructionsByEnumValue();
    const auto UIDs = Decoder.executable();
    const XdaX86PredicateModel Resolver(RK);
    std::set<Record *, LessRecord> Atoms;
    std::map<unsigned, Record *> EncodingFloor;
    for (unsigned ID : UIDs) {
      using namespace X86Disassembler;
      const auto &Inst = *Instructions[ID];
      const auto Predicates = Inst.TheDef->getValueAsListOfDefs("Predicates");
      for (const auto *P : Predicates)
        collectX86PredicateAtoms(Resolver.get(P), Atoms);
      const RecognizableInstrBase Bits(Inst);
      const auto Vector = llvm::any_of(Decoder.Operands[ID], [](const auto &O) {
        return O.Type == TYPE_XMM || O.Type == TYPE_YMM || O.Type == TYPE_ZMM;
      });
      StringRef Required;
      if (Bits.Encoding == X86Local::EVEX) Required = "FeatureAVX512";
      if (Bits.Encoding == X86Local::XOP && Vector) Required = "FeatureXOP";
      if (Bits.Encoding == X86Local::VEX && Vector) {
        Required = "FeatureAVX";
        // LLVM's VEX packed-integer comparisons use TruePredicate on one
        // pattern set. The 256-bit packed integer operation still needs AVX2.
        if (Bits.HasVEX_L && Inst.TheDef->getValueAsDef("ExeDomain")->getName() == "SSEPackedInt" &&
            llvm::is_contained(Predicates, RK.getDef("TruePredicate")))
          Required = "FeatureAVX2";
      }
      if (!Required.empty()) {
        auto *Feature = RK.getDef(Required);
        if (!Feature) PrintFatalError("xda x86: missing architectural encoding requirement");
        Atoms.insert(Feature);
        EncodingFloor[ID] = Feature;
      }
    }
    std::set<Record *> Tuning;
    for (auto *Processor : RK.getAllDerivedDefinitions("Processor"))
      for (auto *Flag : Processor->getValueAsListOfDefs("TuneFeatures")) Tuning.insert(Flag);
    for (auto *Feature : Atoms) {
      const auto Name = Feature->getName();
      // Structural x86 mode facts and CPU tuning never enter all_features.
      if (!Name.starts_with("Feature") || Name == "FeatureX86_64" ||
          Tuning.count(Feature) || Feature->getValueAsString("Name").empty())
        continue;
      Selectable.push_back(Feature);
    }
    if (!RK.getClass("XdaBoundsPrefixPolicy"))
      PrintFatalError("xda x86: use the pinned X86Xda.td input");
    const auto Policies = RK.getAllDerivedDefinitions("XdaBoundsPrefixPolicy");
    if (Policies.size() != 1 || Policies[0]->getValueAsString("Name") != "bnd-prefix" ||
        Policies[0]->getValueAsString("FieldName") != "XdaInterpretBoundsPrefix" ||
        Policies[0]->getValueAsString("Value") != "true" ||
        Policies[0]->getValueAsString("XdaPolicySymbol") != "BND_PREFIX" ||
        !Policies[0]->getValueAsListOfDefs("Implies").empty())
      PrintFatalError("xda x86: invalid Intel bounds prefix policy");
    Features = std::make_unique<XdaFeatures>(RK, Target.getName(), Selectable, true,
        XdaFixedRegistry::Published, Policies);
    for (unsigned ID : UIDs) {
      const X86Disassembler::RecognizableInstrBase Encoding(*Instructions[ID]);
      std::vector<unsigned> Expression{0};
      if (auto Floor = EncodingFloor.find(ID); Floor != EncodingFloor.end())
        Expression = Features->conjunction(Expression, Features->require(Floor->second));
      for (const auto *P : Instructions[ID]->TheDef->getValueAsListOfDefs("Predicates")) {
        auto Parts = Resolver.lower(*Features, P, Encoding.Encoding);
        if (Parts.empty()) Unknown[ID].emplace_back(P->getName());
        else Expression = Features->conjunction(Expression, Parts);
      }
      if (Unknown.count(ID)) continue;
      Features->simplify(Expression);
      if (Expression.size() != 1)
        PrintFatalError("xda x86: invalid normalized execution predicate");
      Known[ID] = Expression.front();
    }
  }
};

void EmitXdaX86Features(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName() != "X86")
    PrintFatalError("xda: canonical X86 feature model requires X86 records");
  const XdaX86DecodeModel Decoder(T);
  const XdaX86ExecutionPredicates Pred(RK, T, Decoder);
  Pred.Features->emit(OS);
}

void EmitXdaX86Predicates(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName() != "X86") PrintFatalError("xda: canonical X86 predicate model requires X86 records");
  const XdaX86DecodeModel Decoder(T);
  const XdaX86ExecutionPredicates Pred(RK, T, Decoder);
  OS << "# Generated by LLVM 17.0.6 -gen-xda-x86-predicates. Do not edit.\n"
        "import local_features from \"./features\";\n"
        "import features from \"../../core/features\";\n";
  Pred.Features->emitCache(OS);
  std::map<unsigned, std::vector<std::pair<unsigned, unsigned>>> Groups;
  for (auto [UID, Predicate] : Pred.Known)
    Groups[UID / 48].emplace_back(UID, Predicate);
  for (const auto &[Group, Rows] : Groups) {
    OS << "func group" << Group << "(enabled:features.PredicateCache, uid:USize):Bool {\n"
          "match uid do {\n";
    for (const auto &[UID, ID] : Rows)
      OS << UID << "u => { enabled.enabled(" << ID << "u) },\n";
    OS << "_ => { false },\n}\n};\n";
  }
  std::map<unsigned, std::vector<unsigned>> Supergroups;
  for (const auto &[Group, Rows] : Groups)
    Supergroups[Group / 48].push_back(Group);
  for (const auto &[Super, Children] : Supergroups) {
    OS << "func super" << Super << "(enabled:features.PredicateCache, uid:USize):Bool {\nmatch uid / 48u do {\n";
    for (unsigned Group : Children)
      OS << Group << "u => { group" << Group << "(enabled, uid) },\n";
    OS << "_ => { false },\n}\n};\n";
  }
  OS << "func enabled(cache:features.PredicateCache, uid:USize):Bool {\nmatch uid / 2304u do {\n";
  for (const auto &[Super, Children] : Supergroups)
    OS << Super << "u => { super" << Super << "(cache, uid) },\n";
  OS << "_ => { false },\n}\n};\n"
        "func decode_enabled(cache:features.PredicateCache, uid:USize):Bool {\n"
        "if enabled(cache, uid) then { return true; };\nmatch uid do {\n";
  for (const auto &[Canonical, Alias] : Decoder.AdditionalDecodePredicates) {
    const auto P = Pred.Known.find(Alias);
    if (P == Pred.Known.end())
      PrintFatalError("xda x86: unknown predicate on a mode-specific decoder sibling");
    OS << Canonical << "u => { cache.enabled(" << P->second << "u) },\n";
  }
  OS << "_ => { false },\n}\n};\nexport { predicate_cache, enabled, decode_enabled };\n";
  for (const auto &[UID, Names] : Pred.Unknown) {
    OS << "# Unsupported predicate on " << T.getInstructionsByEnumValue()[UID]->TheDef->getName() << ':';
    for (const auto &Name : Names) OS << ' ' << Name;
    OS << '\n';
  }
}
static TableGen::Emitter::Opt X86FeaturesOpt(
    "gen-xda-x86-features", EmitFormattedXS<EmitXdaX86Features>,
    "Generate X86 execution feature identities and mode profiles");
static TableGen::Emitter::Opt X86PredicatesOpt(
    "gen-xda-x86-predicates", EmitFormattedXS<EmitXdaX86Predicates>,
    "Generate X86 execution feature and mode checks");
} // namespace
