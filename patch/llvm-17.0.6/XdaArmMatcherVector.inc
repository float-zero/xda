// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMAsmParser vector-list predicate contracts and TableGen tuple projection.
namespace {
enum class XdaArmListLane { None, All, Indexed };
struct XdaArmVectorList {
  unsigned Count;
  unsigned Spacing;
  XdaArmListLane Lane;
  unsigned LaneLimit;
  bool MVE;
};
std::optional<XdaArmVectorList> xdaArmVectorListClass(const xda::MatcherClass &C) {
  if (C.Parser!="parseVectorList" || C.Optional) return {};
  const auto Render=StringRef(C.Render);
  auto Name=StringRef(C.Predicate);
  if (!Name.consume_front("isVecList")) return {};
  if (Render=="addMVEVecListOperands") {
    if (Name=="TwoMQ") return XdaArmVectorList{2,1,XdaArmListLane::None,0,true};
    if (Name=="FourMQ") return XdaArmVectorList{4,1,XdaArmListLane::None,0,true};
    return {};
  }
  XdaArmListLane Lane=XdaArmListLane::None;
  unsigned Limit=0;
  if (Render=="addVecListOperands") {
    if (Name.consume_back("AllLanes")) Lane=XdaArmListLane::All;
  } else if (Render=="addVecListIndexedOperands") {
    Lane=XdaArmListLane::Indexed;
    if (Name.consume_back("ByteIndexed")) Limit=8;
    else if (Name.consume_back("HWordIndexed")) Limit=4;
    else if (Name.consume_back("WordIndexed")) Limit=2;
    else return {};
  } else return {};
  unsigned Count, Spacing;
  if (Name=="DPair" || Name=="DPairSpaced") {
    Count=2;
    Spacing=Name=="DPair"?1:2;
  } else {
    if (Name.consume_front("One")) Count=1;
    else if (Name.consume_front("Two")) Count=2;
    else if (Name.consume_front("Three")) Count=3;
    else if (Name.consume_front("Four")) Count=4;
    else return {};
    if (Name=="D") Spacing=1;
    else if (Name=="Q") Spacing=2;
    else return {};
  }
  return XdaArmVectorList{Count,Spacing,Lane,Limit,false};
}

std::optional<uint64_t> xdaArmAlignmentClass(const xda::MatcherClass &C) {
  if (C.Optional || !C.Parser.empty()) return {};
  auto Name=StringRef(C.Predicate);
  if (!Name.consume_front("is") || C.Render!="add"+Name.str()+"Operands") return {};
  Name.consume_front("Dup");
  if (!Name.consume_front("AlignedMemory")) return {};
  if (Name.empty()) return uint64_t(1)|(uint64_t(1)<<2)|(uint64_t(1)<<4)|(uint64_t(1)<<8)|
                          (uint64_t(1)<<16)|(uint64_t(1)<<32);
  if (Name=="None") return 1;
  uint64_t Result=1;
  SmallVector<StringRef,4> Parts;
  Name.split(Parts,"or", -1, false);
  for (const auto Part:Parts) {
    unsigned Bits;
    if (Part.getAsInteger(10,Bits) || (Bits!=16 && Bits!=32 && Bits!=64 && Bits!=128 && Bits!=256))
      return {};
    Result|=uint64_t(1)<<(Bits/8);
  }
  return Result;
}

void EmitArmVectorListMatcher(CodeGenTarget &Target,raw_ostream &OS) {
  struct Bank { const char *Class,*Name; XdaRegisterProjection Projection; };
  const std::array<Bank,5> Banks{{
    {"DPR","neon_single",XdaRegisterProjection::Whole},
    {"DPair","neon_pair",XdaRegisterProjection::FirstSubregister},
    {"DPairSpc","neon_spaced_pair",XdaRegisterProjection::FirstSubregister},
    {"MQQPR","mve_pair",XdaRegisterProjection::AllocationIndex},
    {"MQQQQPR","mve_quad",XdaRegisterProjection::AllocationIndex}}};
  for (const auto &Spec:Banks) {
    const auto Map=xdaRegisterDecodeMap(Target,Spec.Class,0,Spec.Projection);
    if (!Map) PrintFatalError("xda ARM matcher: invalid tuple bank "+Twine(Spec.Class));
    OS << "const " << Spec.Name << ":Array[USize] = [";
    for (const auto Reg:Map->Entries) OS << Reg << "u,";
    OS << "];\n";
  }
}
} // namespace
