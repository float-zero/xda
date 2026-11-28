// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Stable local feature identities and predicate expressions for execution.
#include "llvm/Support/SHA256.h"
#include "llvm/TargetParser/AArch64TargetParser.h"
#include "llvm/Support/RISCVISAInfo.h"
#include <optional>
#include "XdaArmShiftNames.inc"
enum class XdaFeatureRole : unsigned { ISA, DecoderPolicy };
enum class XdaFixedRegistry { Published, Full };
struct XdaFeatureSpec {
  const char *Target, *Symbol, *RecordName, *Predicate, *IsaCondition, *Preference;
  XdaFeatureRole Role;
};
constexpr XdaFeatureSpec FeatureSpecs[] = {
#define XDA_FEATURE(Target, Symbol, Record, Predicate, Condition, Preference) \
  {#Target, #Symbol, #Record, Predicate, Condition, Preference, XdaFeatureRole::ISA},
#define XDA_FEATURE_POLICY(Target, Symbol, Record) \
  {#Target, #Symbol, #Record, "", "", "", XdaFeatureRole::DecoderPolicy},
#include "xs/features.def"
#undef XDA_FEATURE_POLICY
#undef XDA_FEATURE
};
struct XdaProfileSpec {
  const char *Target, *Symbol, *Display, *Root;
};
constexpr XdaProfileSpec ProfileSpecs[] = {
  {"ARM", "V4T", "armv4t", "ARMv4t"},
  {"ARM", "V5T", "armv5t", "ARMv5t"},
  {"ARM", "V5TE", "armv5te", "ARMv5te"},
  {"ARM", "V6", "armv6", "ARMv6"},
  {"ARM", "V6K", "armv6k", "ARMv6k"},
  {"ARM", "V6T2", "armv6t2", "ARMv6t2"},
  {"ARM", "V7A", "armv7-a", "ARMv7a"},
  {"X86", "Baseline32", "baseline32", "Is32Bit"},
  {"X86", "Baseline64", "baseline64", "Is64Bit"},
  {"AArch64", "Baseline", "aarch64", ""},
  {"RISCV", "RV32I", "rv32i", "Feature32Bit"},
  {"RISCV", "RV64I", "rv64i", "Feature64Bit"},
};
constexpr XdaProfileSpec X86RealModeProfile{"X86", "Baseline16", "baseline16", "Is16Bit"};
constexpr XdaProfileSpec X86ISAProfiles[] = {
  {"X86", "X86_64V2", "x86-64-v2", "Is64Bit"},
  {"X86", "X86_64V3", "x86-64-v3", "Is64Bit"},
  {"X86", "X86_64V4", "x86-64-v4", "Is64Bit"},
};

enum class XdaPredicateKind : unsigned { Always=0, Atom=1, Not=2, All=3, Any=4 };
struct XdaPredicateNode {
  XdaPredicateKind Kind;
  unsigned Atom=0;
  std::vector<unsigned> Children;
};
class XdaFeatures {
  StringRef Target;
  std::vector<const Record *> Atoms;
  std::map<const Record *, unsigned> AtomIDs;
  std::vector<std::pair<const XdaFeatureSpec *, const Record *>> Extensions;
  std::deque<std::string> DerivedSymbols;
  std::deque<XdaFeatureSpec> DerivedFeatures;
  std::deque<XdaProfileSpec> DerivedProfiles;
  std::vector<std::pair<const XdaProfileSpec *, const Record *>> Profiles;
  std::map<const XdaProfileSpec *,const Record *> ProfileAux;
  std::map<const Record *, unsigned> ISAPredicates;
  std::vector<const Record *> A64Baseline;
  std::vector<const Record *> A64All;
  std::map<const XdaProfileSpec *,std::vector<const Record *>> ProfileRoots;
  std::map<std::string,const XdaFeatureSpec *> A64ExtensionAliases;
  std::vector<XdaPredicateNode> Nodes{{XdaPredicateKind::Always,0,{}}};
  using Key=std::tuple<XdaPredicateKind,unsigned,std::vector<unsigned>>;
  std::map<Key,unsigned> NodeIDs{{Key{XdaPredicateKind::Always,0,{}},0}};

  unsigned atomID(const Record *R) const {
    auto It=AtomIDs.find(R);
    if (It==AtomIDs.end()) PrintFatalError("xda: missing execution feature atom");
    return It->second;
  }
  void closure(const Record *R,std::set<unsigned> &Seen) const {
    if (!R || !Seen.insert(atomID(R)).second) return;
    for (auto *Implied:R->getValueAsListOfDefs("Implies")) closure(Implied,Seen);
  }
  void bindX86Predicate(RecordKeeper &RK,StringRef Name,StringRef Condition,unsigned Atom) {
    if (Name.empty()) return;
    auto *P=RK.getDef(Name);
    if (!P || !P->isSubClassOf("Predicate") || P->getValueAsString("CondString")!=Condition)
      PrintFatalError("xda: stale LLVM X86 ISA predicate mapping: "+Name);
    ISAPredicates.emplace(P,Atom);
  }
  unsigned intern(XdaPredicateKind Kind,unsigned Atom,std::vector<unsigned> Children={}) {
    auto Existing=NodeIDs.find(Key{Kind,Atom,Children});
    if (Existing!=NodeIDs.end()) return Existing->second;
    if (Nodes.size()>=65536) PrintFatalError("xda: too many execution predicate nodes");
    unsigned ID=Nodes.size();
    NodeIDs.emplace(Key{Kind,Atom,Children},ID);
    Nodes.push_back({Kind,Atom,std::move(Children)});
    return ID;
  }
  unsigned combine(XdaPredicateKind Kind,ArrayRef<unsigned> Operands) {
    std::vector<unsigned> Children;
    for (auto ID:Operands) {
      if (ID==0) {
        if (Kind==XdaPredicateKind::Any) return 0;
        continue;
      }
      const auto &Node=Nodes[ID];
      if (Node.Kind==Kind) Children.insert(Children.end(),Node.Children.begin(),Node.Children.end());
      else Children.push_back(ID);
    }
    llvm::sort(Children);
    Children.erase(std::unique(Children.begin(),Children.end()),Children.end());
    if (Children.empty()) return Kind==XdaPredicateKind::All?0:intern(XdaPredicateKind::Not,0,{0});
    if (Children.size()==1) return Children.front();
    if (Children.size()>64) PrintFatalError("xda: execution predicate arity exceeds limit");
    return intern(Kind,0,std::move(Children));
  }
  void buildA64Profile(RecordKeeper &RK) {
    // AArch64MCTargetDesc::createAArch64MCSubtargetInfo chooses generic and +v8a.
    const Record *Generic=nullptr;
    for (const auto *CPU:RK.getAllDerivedDefinitions("Processor")) {
      if (CPU->getValueAsString("Name")!="generic") continue;
      if (Generic) PrintFatalError("xda: ambiguous AArch64 generic CPU");
      Generic=CPU;
    }
    const Record *V8=RK.getDef("HasV8_0aOps");
    const auto *Override=RK.getDef("FeatureAll");
    if (!Generic || !V8 || V8->getValueAsString("Name")!="v8a" ||
        !Override || Override->getValueAsString("Name")!="all")
      PrintFatalError("xda: missing AArch64 default feature source");
    A64Baseline.push_back(V8);
    for (const auto *Feature:Generic->getValueAsListOfDefs("Features"))
      A64Baseline.push_back(Feature);
    std::set<unsigned> Baseline;
    for (const auto *Root:A64Baseline) closure(Root,Baseline);
    if (Baseline.count(atomID(Override)))
      PrintFatalError("xda: default AArch64 profile enables FeatureAll");

    // Architecture profile and extension roots are chosen by LLVM's target
    // parser taxonomy. An extension may spell the same feature as an alias.
    std::map<StringRef,const Record *> ByFlag;
    for (const auto *Feature:RK.getAllDerivedDefinitions("SubtargetFeature")) {
      auto Flag=Feature->getValueAsString("Name");
      if (!Flag.empty() && !ByFlag.emplace(Flag,Feature).second)
        PrintFatalError("xda: ambiguous AArch64 SubtargetFeature flag "+Flag);
    }
    auto ResolveFlag=[&](StringRef Flag) {
      if (!Flag.consume_front("+")) PrintFatalError("xda: invalid AArch64 architecture extension flag");
      auto I=ByFlag.find(Flag);
      if (I==ByFlag.end()) PrintFatalError("xda: missing AArch64 SubtargetFeature for +"+Flag);
      return I->second;
    };
    auto AddFlag=[&](StringRef Flag) { A64All.push_back(ResolveFlag(Flag)); };
    for (const auto *Arch:llvm::AArch64::ArchInfos)
      if (Arch->Profile==llvm::AArch64::AProfile) AddFlag(Arch->ArchFeature);
    for (const auto &Extension:llvm::AArch64::Extensions)
      if (!Extension.Feature.empty()) AddFlag(Extension.Feature);
    A64All.push_back(Override);
    llvm::sort(A64All,LessRecord());
    A64All.erase(std::unique(A64All.begin(),A64All.end()),A64All.end());

    std::set<StringRef> VerifiedExtensions{
#define XDA_A64_EXTENSION(Name) Name,
#define XDA_A64_PROFILE(Name)
#include "xs/a64_verified_names.def"
#undef XDA_A64_PROFILE
#undef XDA_A64_EXTENSION
    };
    std::set<StringRef> VerifiedProfiles{
#define XDA_A64_EXTENSION(Name)
#define XDA_A64_PROFILE(Name) Name,
#include "xs/a64_verified_names.def"
#undef XDA_A64_PROFILE
#undef XDA_A64_EXTENSION
    };
    std::vector<const Record *> ExtensionRoots;
    for (const auto &Extension:llvm::AArch64::Extensions) {
      if (!VerifiedExtensions.erase(Extension.Name)) continue;
      if (Extension.Feature.empty())
        PrintFatalError("xda A64: verified extension lacks an LLVM enable flag: "+Extension.Name);
      ExtensionRoots.push_back(ResolveFlag(Extension.Feature));
    }
    if (!VerifiedExtensions.empty())
      PrintFatalError("xda A64: unknown verified extension: "+*VerifiedExtensions.begin());
    appendExtensions(ExtensionRoots);
    for (const auto &Extension:llvm::AArch64::Extensions) {
      if (Extension.Feature.empty()) continue;
      const auto *Root=ResolveFlag(Extension.Feature);
      auto Published=llvm::find_if(Extensions,[&](const auto &Item) { return Item.second==Root; });
      if (Published!=Extensions.end() && Extension.Name!=Root->getValueAsString("Name"))
        A64ExtensionAliases.emplace(Extension.Name.str(),Published->first);
    }
    for (const auto *Arch:llvm::AArch64::ArchInfos) {
      if (!VerifiedProfiles.erase(Arch->Name)) continue;
      const auto *Root=ResolveFlag(Arch->ArchFeature);
      DerivedSymbols.push_back(xsIdentifier(Arch->ArchFeature.drop_front().upper()));
      const auto *Symbol=DerivedSymbols.back().c_str();
      DerivedSymbols.push_back(Arch->Name.str());
      DerivedProfiles.push_back({"AArch64",Symbol,DerivedSymbols.back().c_str(),""});
      const auto *Profile=&DerivedProfiles.back();
      Profiles.emplace_back(Profile,Root);
      auto &Defaults=ProfileRoots[Profile];
      for (const auto *Feature:Generic->getValueAsListOfDefs("Features")) Defaults.push_back(Feature);
      for (const auto &Extension:llvm::AArch64::Extensions)
        if ((Arch->DefaultExts & Extension.ID)!=0 && !Extension.Feature.empty())
          Defaults.push_back(ResolveFlag(Extension.Feature));
      llvm::sort(Defaults,LessRecord());
      Defaults.erase(std::unique(Defaults.begin(),Defaults.end()),Defaults.end());
    }
    if (!VerifiedProfiles.empty())
      PrintFatalError("xda A64: unknown verified profile: "+*VerifiedProfiles.begin());
  }
  void buildX86Profiles(RecordKeeper &RK) {
    const auto Processors=RK.getAllDerivedDefinitions("Processor");
    for (const auto &Profile:X86ISAProfiles) {
      const Record *CPU=nullptr;
      for (const auto *Processor:Processors) {
        if (Processor->getValueAsString("Name")!=Profile.Display) continue;
        if (CPU) PrintFatalError("xda X86: ambiguous ISA level "+StringRef(Profile.Display));
        CPU=Processor;
      }
      const auto *Mode=RK.getDef(Profile.Root);
      if (!CPU || !Mode)
        PrintFatalError("xda X86: missing ISA level source for "+StringRef(Profile.Display));
      const auto Features=CPU->getValueAsListOfDefs("Features");
      if (Features.empty())
        PrintFatalError(CPU->getLoc(),"xda X86: empty ISA level feature list");
      Profiles.emplace_back(&Profile,Mode);
      auto &Roots=ProfileRoots[&Profile];
      Roots.assign(Features.begin(),Features.end());
      llvm::sort(Roots,LessRecord());
      Roots.erase(std::unique(Roots.begin(),Roots.end()),Roots.end());
    }
  }
  static void featureText(Bytes &Out,StringRef Text) {
    var(Out,Text.size());
    Out.insert(Out.end(),Text.begin(),Text.end());
  }
  std::array<uint8_t,32> modelHash() const {
    Bytes Model;
    featureText(Model,Target);
    var(Model,Atoms.size()-1);
    for (unsigned ID=1;ID<Atoms.size();++ID) {
      const auto *R=Atoms[ID];
      featureText(Model,R->getName());
      featureText(Model,R->getValueAsString("Name"));
      featureText(Model,R->getValueAsString("FieldName"));
      featureText(Model,R->getValueAsString("Value"));
      std::vector<unsigned> Dependencies;
      for (auto *D:R->getValueAsListOfDefs("Implies")) Dependencies.push_back(atomID(D));
      llvm::sort(Dependencies);
      var(Model,Dependencies.size());
      for (auto Dep:Dependencies) var(Model,Dep);
    }
    // Decoder-policy selections remain false until explicitly selected.
    var(Model,Extensions.size());
    for (const auto &[F,R]:Extensions) {
      var(Model,atomID(R));
      featureText(Model,F->Symbol);
      featureText(Model,F->Predicate);
      featureText(Model,F->IsaCondition);
      featureText(Model,F->Preference);
      var(Model,static_cast<unsigned>(F->Role));
      var(Model,0); // Selector default before profile/explicit activation.
    }
    var(Model,Profiles.size());
    for (const auto &[P,R]:Profiles) {
      featureText(Model,P->Symbol);
      featureText(Model,P->Display);
      var(Model,R?atomID(R):0u);
    }
    if (!ProfileAux.empty()) {
      var(Model,ProfileAux.size());
      for (const auto &[P,_]:Profiles)
        if (auto Extra=ProfileAux.find(P); Extra!=ProfileAux.end()) {
          featureText(Model,P->Symbol);
          var(Model,atomID(Extra->second));
        }
    }
    var(Model,A64Baseline.size());
    for (const auto *R:A64Baseline) var(Model,atomID(R));
    if (!A64All.empty()) {
      var(Model,A64All.size());
      for (const auto *R:A64All) var(Model,atomID(R));
    }
    if (!ProfileRoots.empty() || !A64ExtensionAliases.empty()) {
      var(Model,ProfileRoots.size());
      for (const auto &[P,_]:Profiles)
        if (auto Extra=ProfileRoots.find(P); Extra!=ProfileRoots.end()) {
          featureText(Model,P->Symbol);
          var(Model,Extra->second.size());
          for (const auto *Root:Extra->second) var(Model,atomID(Root));
        }
      var(Model,A64ExtensionAliases.size());
      for (const auto &[Name,Spec]:A64ExtensionAliases) {
        featureText(Model,Name);
        featureText(Model,Spec->Symbol);
      }
    }
    return SHA256::hash(Model);
  }
  std::optional<unsigned> expression(const Init *V,unsigned Depth=0) {
    if (Depth>64) PrintFatalError("xda: execution predicate nesting exceeds limit");
    if (auto *D=dyn_cast<DefInit>(V)) {
      auto It=AtomIDs.find(D->getDef());
      // Every declared atom has a value, even when no public selection sets it.
      // Defaults and unselected extension features are represented by false.
      if (It==AtomIDs.end()) return std::nullopt;
      return intern(XdaPredicateKind::Atom,It->second);
    }
    auto *D=dyn_cast<DagInit>(V);
    if (!D) return std::nullopt;
    auto *Op=dyn_cast<DefInit>(D->getOperator());
    if (!Op) return std::nullopt;
    auto Name=Op->getDef()->getName();
    if (Name=="not") {
      if (D->getNumArgs()!=1) return std::nullopt;
      auto Item=expression(D->getArg(0),Depth+1);
      if (!Item) return std::nullopt;
      if (Nodes[*Item].Kind==XdaPredicateKind::Not) return Nodes[*Item].Children.front();
      return intern(XdaPredicateKind::Not,0,{*Item});
    }
    if (Name!="all_of" && Name!="any_of") return std::nullopt;
    const bool Any=Name=="any_of";
    std::vector<unsigned> Parts;
    for (auto *Item:D->getArgs()) {
      auto Part=expression(Item,Depth+1);
      if (!Part) return std::nullopt;
      Parts.push_back(*Part);
    }
    if (Any && Parts.empty()) return std::nullopt;
    return combine(Any?XdaPredicateKind::Any:XdaPredicateKind::All,Parts);
  }
  void emitActivate(raw_ostream &OS,const Record *R) const {
    std::set<unsigned> Active;
    closure(R,Active);
    for (auto ID:Active) OS<<"flags["<<ID<<"u] = 1ub;\n";
  }
  template <typename Range>
  void appendExtensions(const Range &Roots, XdaFeatureRole Role=XdaFeatureRole::ISA) {
    std::set<const Record *> Selected;
    std::set<std::string> Symbols, Spellings;
    for (const auto &[F,R]:Extensions) {
      Selected.insert(R);
      Symbols.insert(F->Symbol);
      Spellings.insert(R->getValueAsString("Name").str());
    }
    for (auto *R:Roots) {
      if (!Selected.insert(R).second) continue;
      const auto Name=R->getValueAsString("Name");
      if (Name.empty() || !Spellings.insert(Name.str()).second)
        PrintFatalError("xda: invalid execution extension spelling: "+R->getName());
      const auto Symbol=Role==XdaFeatureRole::DecoderPolicy
          ? xsIdentifier(R->getValueAsString("XdaPolicySymbol")) : xsIdentifier(Name.upper());
      if (!Symbols.insert(Symbol).second)
        PrintFatalError("xda: duplicate execution extension identity: "+R->getName());
      DerivedSymbols.push_back(Symbol);
      DerivedFeatures.push_back({nullptr,DerivedSymbols.back().c_str(),"","","","",Role});
      Extensions.emplace_back(&DerivedFeatures.back(),R);
    }
  }
  void appendFixedRoots(RecordKeeper &RK) {
    std::vector<const Record *> Roots;
    if (Target=="RISCV") {
      const auto *Embedded=RK.getDef("FeatureRVE");
      if (!Embedded) PrintFatalError("xda RISC-V registry: missing embedded base ISA");
      for (const auto *R:ArrayRef(Atoms).drop_front())
        if (R!=Embedded && RISCVISAInfo::isSupportedExtensionFeature(R->getValueAsString("Name")))
          Roots.push_back(R);
      for (const auto &Profile : {XdaProfileSpec{"RISCV","RV32E","rv32e","Feature32Bit"},
                                  XdaProfileSpec{"RISCV","RV64E","rv64e","Feature64Bit"}}) {
        const auto *XLen=RK.getDef(Profile.Root);
        if (!XLen) PrintFatalError("xda RISC-V registry: missing embedded XLEN");
        DerivedProfiles.push_back(Profile);
        Profiles.emplace_back(&DerivedProfiles.back(),XLen);
        ProfileAux.emplace(&DerivedProfiles.back(),Embedded);
      }
    } else if (Target=="ARM") {
      const StringRef TargetParserFeatures[] = {
#define ARM_ARCH_EXT_NAME(NAME, ID, FEATURE, NEGFEATURE) FEATURE,
#include "llvm/TargetParser/ARMTargetParser.def"
#undef ARM_ARCH_EXT_NAME
      };
      std::set<StringRef> Names;
      for (StringRef Name:TargetParserFeatures)
        if (Name.consume_front("+")) Names.insert(Name);
      // ARM.td exposes the actual -mattr roots for FP register-file variants.
      // The ARMTargetParser extension list has no positive spelling for "fp"
      // and "-mfpu" names describe a bundle, not an individual feature.
      for (StringRef Name:{"vfp2","vfp2sp","vfp3","vfp3d16","vfp3sp","vfp3d16sp",
                            "vfp4","vfp4d16","vfp4sp","vfp4d16sp","fp-armv8",
                            "fp-armv8d16","fp-armv8sp","fp-armv8d16sp","neon","fp16",
                            "hwdiv","hwdiv-arm","mp","trustzone","virtualization"})
        Names.insert(Name);
      std::set<StringRef> Found;
      for (const auto *R:ArrayRef(Atoms).drop_front()) {
        auto Name=R->getValueAsString("Name");
        if (!Names.count(Name)) continue;
        if (!Found.insert(Name).second)
          PrintFatalError(R->getLoc(), "xda ARM feature registry: ambiguous target parser feature "+Name);
        Roots.push_back(R);
      }
      for (StringRef Name:Found) Names.erase(Name);
      if (!Names.empty())
        PrintFatalError("xda ARM feature registry: target parser feature has no subtarget record: "+*Names.begin());
    } else {
      PrintFatalError("xda full fixed registry requires ARM/RISCV");
    }
    llvm::sort(Roots,[](const Record *A,const Record *B) { return A->getName()<B->getName(); });
    appendExtensions(Roots);

    if (Target!="ARM") return;
    auto Architectures=RK.getAllDerivedDefinitions("Architecture");
    llvm::sort(Architectures,[](const Record *A,const Record *B) { return A->getName()<B->getName(); });
    for (const auto *R:Architectures) {
      if (llvm::any_of(Profiles,[&](const auto &P){return P.second==R;})) continue;
      auto Name=R->getName();
      Name.consume_front("ARM");
      if (Name.empty())
        PrintFatalError("xda ARM feature registry: unexpected architecture identity");
      DerivedSymbols.push_back(xsIdentifier(Name.upper()));
      const auto Symbol=DerivedSymbols.back().c_str();
      DerivedSymbols.push_back(R->getValueAsString("Name").str());
      DerivedProfiles.push_back({"ARM",Symbol,DerivedSymbols.back().c_str(),""});
      Profiles.emplace_back(&DerivedProfiles.back(),R);
    }
  }
  void emitRiscVConfiguration(raw_ostream &OS) const {
    const auto Atom = [&](StringRef Name) {
      const auto It = llvm::find_if(Atoms, [&](const Record *R) {
        return R && R->getValueAsString("Name")==Name;
      });
      if (It==Atoms.end())
        PrintFatalError("xda RISC-V: missing configuration feature: "+Name);
      return atomID(*It);
    };
    const auto Valid = [](unsigned XLEN, std::initializer_list<StringRef> Names) {
      std::vector<std::string> Args;
      for (StringRef Name:Names) Args.push_back(("+"+Name).str());
      auto Result=RISCVISAInfo::parseFeatures(XLEN,Args);
      if (Result) return true;
      consumeError(Result.takeError());
      return false;
    };
    // The LLVM MC validator calls RISCVISAInfo::parseFeatures. Its inferred
    // dependency sets are for validation only: the matcher still tests the
    // original MCSubtargetInfo feature bits (for example, with Zvkn bundles).
    constexpr StringRef Vector32="zve32x", Vector64="zve64x";
    const auto HasAtom = [&](StringRef Name) { return "active.flags["+utostr(Atom(Name))+"u] != 0ub"; };
    OS<<"func explicit_configuration_valid(selected:Dsa[Feature], bits:USize):Bool {\n"
        "if selected.len == 0u then { return true; };\n"
        "let active = initialize(selected, Profile.Unknown, false);\n"
        "let vector32 = "<<HasAtom(Vector32)<<";\n"
        "let vector64 = "<<HasAtom(Vector64)<<";\n";
    for (unsigned XLEN:{32u,64u}) {
      if (Valid(XLEN,{"f","zfinx"}) || !Valid(XLEN,{"f"}) || !Valid(XLEN,{"zfinx"}))
        PrintFatalError("xda RISC-V: LLVM floating register-file conflict changed");
      for (StringRef A:{"zcmt","zcmp"})
        for (StringRef B:{"c","zcd"})
          if (Valid(XLEN,{A,B,"d"}) || !Valid(XLEN,{A,B}) ||
              !Valid(XLEN,{A,"d"}) || !Valid(XLEN,{B,"d"}))
            PrintFatalError("xda RISC-V: LLVM compressed register-list conflict changed");
      OS<<"if bits == "<<XLEN<<"u then {\n";
      for (const auto &[Feature,R]:Extensions) {
        if (Feature->Role!=XdaFeatureRole::ISA) continue;
        const auto Name=R->getValueAsString("Name");
        if (Valid(XLEN,{Name})) continue;
        OS<<"if active.flags["<<atomID(R)<<"u] != 0ub";
        if (Valid(XLEN,{Name,Vector32}))
          OS<<" and not vector32";
        else if (Valid(XLEN,{Name,Vector64}))
          OS<<" and not vector64";
        else if (Valid(XLEN==32?64:32,{Name,Vector64})==false)
          PrintFatalError(R->getLoc(),"xda RISC-V: unknown LLVM extension configuration restriction");
        OS<<" then { return false; };\n";
      }
      OS<<"};\n";
    }
    OS<<"if ("<<HasAtom("f")<<") and ("<<HasAtom("zfinx")<<") then { return false; };\n"
      "if ("<<HasAtom("zcmt")<<" or "<<HasAtom("zcmp")<<") and ("<<HasAtom("d")
      <<") and ("<<HasAtom("c")<<" or "<<HasAtom("zcd")<<") then { return false; };\n"
      "true\n};\nexport { explicit_configuration_valid };\n";
  }
public:
  XdaFeatures(RecordKeeper &RK,StringRef Target,
              ArrayRef<Record *> X86Extensions={}, bool X86RealMode=false,
              XdaFixedRegistry FixedRegistry=XdaFixedRegistry::Published,
              ArrayRef<Record *> X86Policies={}):Target(Target) {
    auto Records=RK.getAllDerivedDefinitions("SubtargetFeature");
    llvm::sort(Records,[](const Record *L,const Record *R) { return L->getName()<R->getName(); });
    Atoms.push_back(nullptr); // Zero is reserved and never a usable feature.
    for (auto *Record:Records) {
      AtomIDs.emplace(Record,Atoms.size());
      Atoms.push_back(Record);
    }
    for (const auto &F:FeatureSpecs) if (Target==F.Target) {
      auto *R=RK.getDef(F.RecordName);
      if (!R) PrintFatalError("xda: missing execution extension record: "+StringRef(F.RecordName));
      auto ID=atomID(R);
      Extensions.emplace_back(&F,R);
      if (Target=="X86") {
        bindX86Predicate(RK,F.Predicate,F.IsaCondition,ID);
        if (StringRef(F.Preference).size())
          bindX86Predicate(RK,F.Preference,
                          (Twine(F.IsaCondition)+" && !Subtarget->hasAVX()").str(),ID);
      }
    }
    if (Target=="X86") {
      appendExtensions(X86Extensions);
      appendExtensions(X86Policies,XdaFeatureRole::DecoderPolicy);
      if (X86RealMode) {
        const auto *Mode=RK.getDef(X86RealModeProfile.Root);
        if (!Mode) PrintFatalError("xda: missing X86 real-mode profile root");
        Profiles.emplace_back(&X86RealModeProfile,Mode);
      }
    } else if (!X86Extensions.empty() || !X86Policies.empty() || X86RealMode) {
      PrintFatalError("xda: X86 feature model requested for another target");
    }
    for (const auto &P:ProfileSpecs) if (Target==P.Target) {
      const Record *R=nullptr;
      if (StringRef(P.Root).size()) {
        R=RK.getDef(P.Root);
        if (!R) PrintFatalError("xda: missing execution profile root: "+StringRef(P.Root));
        }
      Profiles.emplace_back(&P,R);
    }
    if (FixedRegistry==XdaFixedRegistry::Full) appendFixedRoots(RK);
    if (Target=="AArch64") buildA64Profile(RK);
    if (Target=="X86") buildX86Profiles(RK);
    // An explicit decoder-policy selection may never be activated by an ISA
    // selection or profile implication, including when all_features is set.
    std::set<unsigned> Automatic;
    for (const auto &[F,R]:Extensions)
      if (F->Role==XdaFeatureRole::ISA) closure(R,Automatic);
    for (const auto &[P,R]:Profiles) closure(R,Automatic);
    for (const auto &[P,R]:ProfileAux) closure(R,Automatic);
    for (const auto &[P,Roots]:ProfileRoots)
      for (const auto *Root:Roots) closure(Root,Automatic);
    for (const auto &[F,R]:Extensions)
      if (F->Role==XdaFeatureRole::DecoderPolicy && Automatic.count(atomID(R)))
        PrintFatalError("xda: decoder policy implied by an automatic selection: "+R->getName());

  }
  std::vector<unsigned> require(Record *F) {
    if (!F) PrintFatalError("xda: missing execution feature predicate atom");
    auto Atom=expression(DefInit::get(F));
    return Atom?std::vector<unsigned>{*Atom}:std::vector<unsigned>{};
  }
  std::vector<unsigned> lowerExpression(const Init *E) {
    auto ID=expression(E);
    return ID?std::vector<unsigned>{*ID}:std::vector<unsigned>{};
  }
  std::vector<unsigned> lower(const Record *P) {
    auto It=ISAPredicates.find(P);
    if (It!=ISAPredicates.end()) return {intern(XdaPredicateKind::Atom,It->second)};
    if (!P->getValue("AssemblerCondDag")) return {};
    return lowerExpression(P->getValueInit("AssemblerCondDag"));
  }
  std::vector<unsigned> conjunction(ArrayRef<unsigned> A,ArrayRef<unsigned> B) {
    if (A.empty() || B.empty()) return {};
    return {combine(XdaPredicateKind::All,{combine(XdaPredicateKind::Any,A),combine(XdaPredicateKind::Any,B)})};
  }
  void simplify(std::vector<unsigned> &Values) {
    if (!Values.empty()) Values={combine(XdaPredicateKind::Any,Values)};
  }
  void emit(raw_ostream &OS) const {
    OS<<"# GENERATED target-local feature identities and LLVM implication closure.\n";
    OS<<"const FEATURE_COUNT:USize = "<<Atoms.size()-1<<"u;\nconst MODEL_SHA256:Array[USize] = [";
    auto Digest=modelHash();
    for (unsigned I=0;I<Digest.size();I+=4) {
      uint32_t Word=0;
      for (unsigned J=0;J<4;++J) Word|=uint32_t(Digest[I+J])<<(8*J);
      if (I) OS<<", ";
      OS<<Word<<"u";
    }
    OS<<"];\n";
    std::vector<std::string> Names{""},Symbols{"Reserved"};
    for (unsigned I=1;I<Atoms.size();++I) {
      Names.push_back(Atoms[I]->getName().str());
      Symbols.push_back(Names.back());
    }
    emitNamedEnum(OS,"FeatureAtom",Names,"",&Symbols);
    OS<<"impl FeatureAtom { func record_name(self):Str { self.name() }; func id(self):USize { self as USize }; };\n"
       "func atom_from_id(value:USize):FeatureAtom { featureatom_from_id(value) };\n";
    Names.clear();
    Symbols.clear();
    for (const auto &[F,R]:Extensions) {
      Names.push_back(R->getValueAsString("Name").str());
      Symbols.push_back(F->Symbol);
    }
    emitNamedEnum(OS,"Feature",Names,"",&Symbols);
    OS<<"func by_name(text:StrView):Feature {\n";
    for (const auto &[F,R]:Extensions) {
      OS<<"if text == "; xsText(OS,R->getValueAsString("Name")); OS<<"[..] then { return Feature."<<F->Symbol<<"; };\n";
    }
    for (const auto &[Name,Spec]:A64ExtensionAliases) {
      OS<<"if text == "; xsText(OS,Name); OS<<"[..] then { return Feature."<<Spec->Symbol<<"; };\n";
    }
    OS<<"Feature.Unknown };\n";
    Names.clear(); Symbols.clear();
    for (const auto &[P,R]:Profiles) { Names.push_back(P->Display); Symbols.push_back(P->Symbol); }
    emitNamedEnum(OS,"Profile",Names,"",&Symbols);
    OS<<"func profile_by_name(text:StrView):Profile {\n";
    for (const auto &[P,R]:Profiles) {
      OS<<"if text == "; xsText(OS,P->Display); OS<<"[..] then { return Profile."<<P->Symbol<<"; };\n";
    }
    OS<<"Profile.Unknown };\n";
    if (Target=="X86") {
      OS<<"func profile_supports_mode(profile:Profile, bits:USize):Bool {\nmatch profile do {\n";
      for (const auto &[P,R]:Profiles) {
        const auto Mode=R->getName();
        unsigned Bits=0;
        if (Mode=="Is16Bit") Bits=16;
        else if (Mode=="Is32Bit") Bits=32;
        else if (Mode=="Is64Bit") Bits=64;
        else PrintFatalError(R->getLoc(),"xda X86: unsupported profile mode root");
        OS<<"Profile."<<P->Symbol<<" => { bits == "<<Bits<<"u },\n";
      }
      OS<<"Profile.Unknown => { false },\n}\n};\nexport { profile_supports_mode };\n";
    }
    if (Target=="ARM") {
      const auto Atom = [&](StringRef Name) {
        const auto It = llvm::find_if(Atoms, [&](const Record *R) { return R && R->getName()==Name; });
        if (It==Atoms.end()) PrintFatalError("xda ARM: missing profile mode feature: "+Name);
        return atomID(*It);
      };
      const auto Thumb=Atom("HasV4TOps"), NoARM=Atom("FeatureNoARM");
      OS<<"func profile_supports_mode(profile:Profile, thumb:Bool):Bool {\nmatch profile do {\n";
      for (const auto &[P,R]:Profiles) {
        std::set<unsigned> Implied;
        closure(R,Implied);
        const bool SupportsThumb=Implied.count(Thumb), SupportsA32=!Implied.count(NoARM);
        if (!SupportsThumb && !SupportsA32)
          PrintFatalError(R->getLoc(),"xda ARM: selectable profile supports no instruction mode");
        OS<<"Profile."<<P->Symbol<<" => { "
          <<(SupportsThumb && SupportsA32 ? "true" : SupportsThumb ? "thumb" : "not thumb")
          <<" },\n";
      }
      OS<<"Profile.Unknown => { false },\n}\n};\nexport { profile_supports_mode };\n";
    }
    OS<<"class Active { flags:Dsa[UByte], };\nimpl Active {\n"
        "func has(self, feature:Feature):Bool {\nmatch feature do {\n";
    for (const auto &[F,R]:Extensions)
      OS<<"Feature."<<F->Symbol<<" => { self.flags["<<atomID(R)<<"u] != 0ub },\n";
    OS<<"Feature.Unknown => { false },\n} };\n";
    if (Target=="ARM") {
      auto It=llvm::find_if(Atoms,[](const Record *R) { return R && R->getName()=="FeatureThumb2"; });
      if (It==Atoms.end()) PrintFatalError("xda: missing Thumb-2 feature record");
      OS<<"func thumb2(self):Bool { self.flags["<<atomID(*It)<<"u] != 0ub };\n";
    }
    if (Target=="AArch64") {
      // The pinned IR uses LLVM's numeric-name sort and zero-based indices.
      std::vector<const Record *> Legacy(Atoms.begin()+1,Atoms.end());
      llvm::sort(Legacy,LessRecord());
      OS<<"func legacy_bits(self):Dsa[UByte] {\nlet bits = Dsa[UByte; "<<Atoms.size()<<"u];\n";
      for (unsigned I=0;I<Legacy.size();++I)
        OS<<"bits["<<I<<"u] = self.flags["<<atomID(Legacy[I])<<"u];\n";
      OS<<"bits };\n";
    }
    OS<<"};\n";
    OS<<"func enable(flags:Dsa[UByte], feature:Feature) {\nmatch feature do {\n";
    for (const auto &[F,R]:Extensions) {
      OS<<"Feature."<<F->Symbol<<" => {\n";
      emitActivate(OS,R);
      OS<<"},\n";
    }
    OS<<"Feature.Unknown => { },\n} };\n";
    OS<<"func initialize(selected:Dsa[Feature], profile:Profile, all_features:Bool):Active {\n"
      "let flags = Dsa[UByte; "<<Atoms.size()<<"u];\nmatch profile do {\n";
    for (const auto &[P,R]:Profiles) {
      OS<<"Profile."<<P->Symbol<<" => {\n";
      emitActivate(OS,R);
      if (const auto Defaults=ProfileRoots.find(P); Defaults!=ProfileRoots.end())
        for (const auto *Root:Defaults->second) emitActivate(OS,Root);
      else if (Target=="AArch64")
        for (const auto *Root:A64Baseline) emitActivate(OS,Root);
      if (auto Extra=ProfileAux.find(P); Extra!=ProfileAux.end())
        emitActivate(OS,Extra->second);
      OS<<"},\n";
    }
    OS<<"Profile.Unknown => { },\n};\n"
      "let i = 0u; while i < selected.len do { enable(flags, selected[i]); i = i + 1u; };\n"
      "if all_features then {\n";
    for (const auto &[F,R]:Extensions) if (F->Role==XdaFeatureRole::ISA)
      OS<<"enable(flags, Feature."<<F->Symbol<<");\n";
    std::set<unsigned> All;
    for (const auto *Root:A64All) closure(Root,All);
    for (unsigned ID:All) OS<<"flags["<<ID<<"u] = 1u as UByte;\n";
    OS<<"};\nActive { flags = flags } };\nexport { Feature, Profile, by_name, profile_by_name, Active, initialize, FeatureAtom, FEATURE_COUNT, MODEL_SHA256, atom_from_id };\n";
    if (Target=="ARM") emitArmShiftNames(OS);
    if (Target=="RISCV") emitRiscVConfiguration(OS);
  }
  bool satisfiable(unsigned Root, ArrayRef<std::pair<StringRef,bool>> Fixed) const {
    std::map<unsigned,bool> Values;
    for (unsigned ID=1; ID<Atoms.size(); ++ID)
      for (const auto &[Name,Value] : Fixed)
        if (Atoms[ID]->getName()==Name) Values.emplace(ID,Value);
    auto Search=[&](auto &&Self) -> bool {
      unsigned Unresolved=0;
      auto Evaluate=[&](auto &&Eval,unsigned ID) -> std::optional<bool> {
        const auto &Node=Nodes[ID];
        switch (Node.Kind) {
        case XdaPredicateKind::Always: return true;
        case XdaPredicateKind::Atom: {
          const auto It=Values.find(Node.Atom);
          if (It!=Values.end()) return It->second;
          Unresolved=Node.Atom;
          return std::nullopt;
        }
        case XdaPredicateKind::Not:
          if (auto Value=Eval(Eval,Node.Children.front())) return !*Value;
          return std::nullopt;
        case XdaPredicateKind::All:
        case XdaPredicateKind::Any: {
          const bool All=Node.Kind==XdaPredicateKind::All;
          bool Complete=true;
          for (unsigned Child:Node.Children) {
            const auto Value=Eval(Eval,Child);
            if (Value && *Value!=All) return !All;
            Complete &= Value.has_value();
          }
          if (Complete) return All;
          return std::nullopt;
        }
        }
        llvm_unreachable("unknown execution predicate");
      };
      if (const auto Value=Evaluate(Evaluate,Root)) return *Value;
      assert(Unresolved);
      const unsigned Atom=Unresolved;
      Values[Atom]=true;
      if (Self(Self)) return true;
      Values[Atom]=false;
      if (Self(Self)) return true;
      Values.erase(Atom);
      return false;
    };
    return Search(Search);
  }
  void emitCache(raw_ostream &OS,StringRef ThumbModeAtom={}) const {
    OS<<"func predicate_cache(active:local_features.Active";
    if (!ThumbModeAtom.empty()) OS<<", thumb:Bool";
    OS<<"):features.PredicateCache {\n"
       "let data = Dsa[UByte; "<<Nodes.size()<<"u];\n";
    for (unsigned I=0;I<Nodes.size();++I) {
      const auto &N=Nodes[I];
      OS<<"data["<<I<<"u] = ";
      if (N.Kind==XdaPredicateKind::Always) OS<<"1ub";
      else if (N.Kind==XdaPredicateKind::Atom) {
        if (!ThumbModeAtom.empty() && Atoms[N.Atom]->getName()==ThumbModeAtom)
          OS<<"if thumb then { 1ub } else { 0ub }";
        else
          OS<<"active.flags["<<N.Atom<<"u]";
      }
      else {
        OS<<"if ";
        if (N.Kind==XdaPredicateKind::Not) OS<<"data["<<N.Children.front()<<"u] == 0ub";
        else for (unsigned K=0;K<N.Children.size();++K) {
          if (K) OS<<(N.Kind==XdaPredicateKind::All?" and ":" or ");
          OS<<"(data["<<N.Children[K]<<"u] != 0ub)";
        }
        OS<<" then { 1ub } else { 0ub }";
      }
      OS<<";\n";
    }
    OS<<"features.PredicateCache { values = data } };\n";
  }
  void emitWire(Bytes &Payload) const {
    var(Payload,Atoms.size()-1); // Slot 0 is implicit.
    auto Digest=modelHash();
    Payload.insert(Payload.end(),Digest.begin(),Digest.end());
    for (unsigned I=1;I<Atoms.size();++I) featureText(Payload,Atoms[I]->getName());
    var(Payload,Nodes.size());
    for (const auto &N:Nodes) {
      var(Payload,static_cast<unsigned>(N.Kind));
      if (N.Kind==XdaPredicateKind::Atom) var(Payload,N.Atom);
      else if (N.Kind==XdaPredicateKind::Not) var(Payload,N.Children.front());
      else if (N.Kind==XdaPredicateKind::All || N.Kind==XdaPredicateKind::Any) {
        var(Payload,N.Children.size());
        for (auto Child:N.Children) var(Payload,Child);
      }
    }
  }
};

void EmitXdaFeatureRegistry(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName()!="X86" && T.getName()!="RISCV" && T.getName()!="ARM" && T.getName()!="AArch64")
    PrintFatalError("xda: execution features require X86, RISCV or ARM");
  XdaFeatures(RK,T.getName()).emit(OS);
}
static TableGen::Emitter::Opt XdaFeaturesXS(
  "gen-xda-features-xs",EmitFormattedXS<EmitXdaFeatureRegistry>,
  "Generate local XS feature identities and LLVM dependencies");
void EmitXdaFixedFeatureRegistry(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget T(RK);
  XdaFeatures(RK,T.getName(),{},false,XdaFixedRegistry::Full).emit(OS);
}
static TableGen::Emitter::Opt XdaFixedFeaturesXS(
  "gen-xda-fixed-features-xs",EmitFormattedXS<EmitXdaFixedFeatureRegistry>,
  "Stage full fixed-target architecture and ISA feature identities");
