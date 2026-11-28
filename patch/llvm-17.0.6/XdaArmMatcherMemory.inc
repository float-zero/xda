// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Numeric ARM address match classes from ARMAsmParser.cpp, with render
// actions lowered from the corresponding LLVM AsmMatcher names.
namespace {
enum class XdaArmMemoryOutput { Base, Bytes, LiteralPC, LiteralPCMemory, Scaled, BaseIndex, BaseIndexShift, Mode2, Mode3, Mode5, MveVectorIndex };
struct XdaArmMatcherMemory {
  const char *Base;
  const char *Offset;
  unsigned Maximum;
  unsigned Scale;
  XdaArmMemoryOutput Output;
  const char *Index=nullptr;
};
std::optional<XdaArmMatcherMemory> xdaArmMatcherMemory(const xda::MatcherClass &C) {
  if (!C.Parser.empty() || C.Optional) return {};
  const auto Pred=StringRef(C.Predicate);
  const auto Render=StringRef(C.Render);
  if (Pred=="isMemNoOffset" && Render=="addMemNoOffsetOperands")
    return XdaArmMatcherMemory{"Any","Missing",0,0,XdaArmMemoryOutput::Base};
  if (Pred=="isMemNoOffsetT" && Render=="addMemNoOffsetTOperands")
    return XdaArmMatcherMemory{"Low","Missing",0,0,XdaArmMemoryOutput::Base};
  if (Pred=="isMemNoOffsetT2" && Render=="addMemNoOffsetT2Operands")
    return XdaArmMatcherMemory{"NoPC","Missing",0,0,XdaArmMemoryOutput::Base};
  if (Pred=="isMemNoOffsetT2NoSp" && Render=="addMemNoOffsetT2NoSpOperands")
    return XdaArmMatcherMemory{"NoSPOrPC","Missing",0,0,XdaArmMemoryOutput::Base};
  if (Pred=="isMemImm12Offset" && Render=="addMemImm12OffsetOperands")
    return XdaArmMatcherMemory{"Any","Signed",4095,0,XdaArmMemoryOutput::Bytes};
  if (Pred=="isMemUImm12Offset" && Render=="addMemUImm12OffsetOperands")
    return XdaArmMatcherMemory{"NoPC","Unsigned",4095,0,XdaArmMemoryOutput::Bytes};
  if (Pred=="isThumbMemPC" && Render=="addThumbMemPCOperands")
    return XdaArmMatcherMemory{"PCOnly","Unsigned",1020,2,XdaArmMemoryOutput::LiteralPC};
  if (Pred=="isMemPCRelImm12" && Render=="addMemPCRelImm12Operands")
    return XdaArmMatcherMemory{"PCOnly","Signed",4095,0,XdaArmMemoryOutput::LiteralPCMemory};
  if (Pred=="isMemRegOffset" && Render=="addMemRegOffsetOperands")
    return XdaArmMatcherMemory{"Any","Index",0,0,XdaArmMemoryOutput::Mode2,"Any"};
  if (Pred=="isT2MemRegOffset" && Render=="addT2MemRegOffsetOperands")
    return XdaArmMatcherMemory{"NoPC","Index",0,0,XdaArmMemoryOutput::BaseIndexShift,"Wide"};
  if (Pred=="isMemThumbRR" && Render=="addMemThumbRROperands")
    return XdaArmMatcherMemory{"Low","Index",0,0,XdaArmMemoryOutput::BaseIndex,"Low"};
  if (Pred=="isMemTBB" && Render=="addMemTBBOperands")
    return XdaArmMatcherMemory{"Any","Index",0,0,XdaArmMemoryOutput::BaseIndex,"ByteTable"};
  if (Pred=="isMemTBH" && Render=="addMemTBHOperands")
    return XdaArmMatcherMemory{"Any","Index",0,0,XdaArmMemoryOutput::BaseIndex,"HalfTable"};
  if (Pred=="isAddrMode2" && Render=="addAddrMode2Operands")
    return XdaArmMatcherMemory{"Any","Mixed",4095,0,XdaArmMemoryOutput::Mode2,"Any"};
  if (Pred=="isAddrMode3" && Render=="addAddrMode3Operands")
    return XdaArmMatcherMemory{"Any","Mixed",255,0,XdaArmMemoryOutput::Mode3,"NoShift"};
  if (Pred=="isAddrMode5" && Render=="addAddrMode5Operands")
    return XdaArmMatcherMemory{"Any","Signed",1020,2,XdaArmMemoryOutput::Mode5,"NoShift"};
  if (Pred=="isAddrMode5FP16" && Render=="addAddrMode5FP16Operands")
    return XdaArmMatcherMemory{"Any","Signed",510,1,XdaArmMemoryOutput::Mode5,"NoShift"};
  if (Pred=="isMemPosImm8Offset" && Render=="addMemImmOffsetOperands")
    return XdaArmMatcherMemory{"Any","Unsigned",255,0,XdaArmMemoryOutput::Bytes};
  if (Pred=="isMemNegImm8Offset" && Render=="addMemImmOffsetOperands")
    return XdaArmMatcherMemory{"NoPC","Negative",255,0,XdaArmMemoryOutput::Bytes};
  if (Pred=="isMemImm8Offset" && Render=="addMemImmOffsetOperands")
    return XdaArmMatcherMemory{"NoPC","Signed",255,0,XdaArmMemoryOutput::Bytes};
  if (Pred=="isMemImm8s4Offset" && Render=="addMemImm8s4OffsetOperands")
    return XdaArmMatcherMemory{"Any","Signed",1020,2,XdaArmMemoryOutput::Bytes};
  if (Pred=="isMemImm7s4Offset" && Render=="addMemImm7s4OffsetOperands")
    return XdaArmMatcherMemory{"NoPC","Signed",508,2,XdaArmMemoryOutput::Bytes};
  if (Pred=="isMemImm0_1020s4Offset" && Render=="addMemImm0_1020s4OffsetOperands")
    return XdaArmMatcherMemory{"Any","Unsigned",1020,2,XdaArmMemoryOutput::Scaled};
  if (Pred=="isMemThumbRIs1" && Render=="addMemThumbRIs1Operands")
    return XdaArmMatcherMemory{"Low","Unsigned",31,0,XdaArmMemoryOutput::Bytes};
  if (Pred=="isMemThumbRIs2" && Render=="addMemThumbRIs2Operands")
    return XdaArmMatcherMemory{"Low","Unsigned",62,1,XdaArmMemoryOutput::Scaled};
  if (Pred=="isMemThumbRIs4" && Render=="addMemThumbRIs4Operands")
    return XdaArmMatcherMemory{"Low","Unsigned",124,2,XdaArmMemoryOutput::Scaled};
  if (Pred=="isMemThumbSPI" && Render=="addMemThumbSPIOperands")
    return XdaArmMatcherMemory{"SPOnly","Unsigned",1020,2,XdaArmMemoryOutput::Scaled};
  if (Render=="addMemRegRQOffsetOperands") {
    auto Template=Pred;
    unsigned Shift;
    if (Template.consume_front("isMemRegRQOffset<") && Template.consume_back(">") &&
        !Template.getAsInteger(10,Shift) && Shift<=3)
      return XdaArmMatcherMemory{"NoPC","Index",0,Shift,XdaArmMemoryOutput::MveVectorIndex};
  }
  if (Render=="addMemImmOffsetOperands") {
    auto Vector=Pred;
    unsigned Scale;
    if (Vector.consume_front("isMemRegQOffset<") && Vector.consume_back(">") &&
        !Vector.getAsInteger(10,Scale) && Scale>=2 && Scale<=3)
      return XdaArmMatcherMemory{"MveVector","Signed",127u<<Scale,Scale,XdaArmMemoryOutput::Bytes};
    auto Template=Pred;
    if (Template.consume_front("isMemImm7ShiftedOffset<") && Template.consume_back(">")) {
      auto [ShiftText,ClassText]=Template.split(',');
      unsigned Shift;
      const auto Class=ClassText.trim();
      if (ShiftText.trim().getAsInteger(10,Shift) || Shift>3) return {};
      if (Class=="ARM::tGPRRegClassID")
        return XdaArmMatcherMemory{"Low","Signed",127u<<Shift,Shift,XdaArmMemoryOutput::Bytes};
      if (Class=="ARM::GPRnopcRegClassID")
        return XdaArmMatcherMemory{"NoPC","Signed",127u<<Shift,Shift,XdaArmMemoryOutput::Bytes};
      if (Class=="ARM::rGPRRegClassID")
        return XdaArmMatcherMemory{"NoSPOrPC","Signed",127u<<Shift,Shift,XdaArmMemoryOutput::Bytes};
    }
  }
  return {};
}
} // namespace

namespace {
void EmitArmMatcherAddressShift(raw_ostream &OS) {
  OS << "func arm_shift_kind(kind:op.ArmShiftKind):USize {\nmatch kind do {\n";
  for (auto [Spelling,Kind]:{std::pair<StringRef,ARM_AM::ShiftOpc>{"Lsl",ARM_AM::lsl},
       {"Lsr",ARM_AM::lsr},{"Asr",ARM_AM::asr},{"Ror",ARM_AM::ror}})
    OS << "op.ArmShiftKind." << Spelling << " => { " << unsigned(Kind) << "u },\n";
  OS << "op.ArmShiftKind.Unknown => { assert(false, 49); 0u },\n}\n};\n"
     << "func arm_address_shift(shift:op.ArmShift):USize {\nmatch shift do {\n"
     << "op.ArmShift.Unshifted => { 0u },\n"
     << "op.ArmShift.RotateThroughCarry => { "
     << ARM_AM::getAM2Opc(ARM_AM::add,0,ARM_AM::rrx) << "u },\n"
     << "op.ArmShift.Immediate(value) => { arm_shift_kind(value.kind) << 13u },\n"
     << "op.ArmShift.ByRegister(_) => { assert(false, 49); 0u },\n}\n};\n"
     << "func push_arm_shifted_register(mi:model.Mc, arg:op.ArmShiftedRegister) {\n"
     << "mi.push_reg(arg.register);\n"
     << "match arg.shift do {\n"
     << "op.ArmShift.Unshifted => { mi.push_imm(" << ARM_AM::getSORegOpc(ARM_AM::lsl,0) << "u64); },\n"
     << "op.ArmShift.RotateThroughCarry => { mi.push_imm(" << ARM_AM::getSORegOpc(ARM_AM::rrx,0) << "u64); },\n"
     << "op.ArmShift.Immediate(value) => { mi.push_imm(((value.amount & 31u64) << 3u64) | (arm_shift_kind(value.kind) as U64)); },\n"
     << "op.ArmShift.ByRegister(value) => { mi.push_reg(value.register); mi.push_unsigned_field(arm_shift_kind(value.kind)); },\n"
     << "};\n};\n";
}
} // namespace
