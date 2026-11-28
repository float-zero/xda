// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// The LLVM MC uses flattened operands. Keep address and shift groups typed
// at the public boundary while the generated native writer sees those slots.
namespace {
enum class ArmPublicKind { ShiftImmediate, ShiftRegister, SignedMemory, ScaledMemory, Mode5Memory };
struct ArmPublicOperand {
  unsigned Slot;
  ArmPublicKind Kind;
  unsigned Scale;
  bool operator<(const ArmPublicOperand &Other) const {
    return std::tie(Slot,Kind,Scale)<std::tie(Other.Slot,Other.Kind,Other.Scale);
  }
};

std::optional<ArmPublicOperand> armPublicOperand(const CGIOperandList::OperandInfo &O) {
  const StringRef Encoder=O.EncoderMethodNames.front();
  const StringRef Record=O.Rec->getName();
  const auto Make=[&](ArmPublicKind Kind,unsigned Scale=0) {
    return ArmPublicOperand{O.MIOperandNo,Kind,Scale};
  };
  if (O.MINumOperands==3 && Encoder=="getSORegRegOpValue")
    return Make(ArmPublicKind::ShiftRegister);
  if (O.MINumOperands!=2) return {};
  if (Encoder=="getSORegImmOpValue" || Encoder=="getT2SORegOpValue")
    return Make(ArmPublicKind::ShiftImmediate);
  if (Encoder=="getAddrModeImm12OpValue" || Encoder=="getT2AddrModeImm8s4OpValue" ||
      Encoder=="getT2AddrModeImm7s4OpValue" || Encoder.starts_with("getT2AddrModeImmOpValue<"))
    return Make(ArmPublicKind::SignedMemory);
  if (Encoder=="getAddrMode5OpValue" || Encoder=="getAddrMode5FP16OpValue")
    return Make(ArmPublicKind::Mode5Memory,Encoder=="getAddrMode5OpValue"?2:1);
  if (Encoder=="getAddrModeISOpValue") {
    auto Unit=Record;
    if (!Unit.consume_front("t_addrmode_is")) return {};
    unsigned Scale;
    if (Unit.getAsInteger(10,Scale) || (Scale!=1 && Scale!=2 && Scale!=4))
      return {};
    return Make(ArmPublicKind::ScaledMemory,llvm::countr_zero(Scale));
  }
  if (Encoder=="getAddrModeThumbSPOpValue" || Encoder=="getT2AddrModeImm0_1020s4OpValue")
    return Make(ArmPublicKind::ScaledMemory,2);
  return {};
}

void emitArmPublicOperandMaps(CodeGenTarget &Target,raw_ostream &OS) {
  using Plan=std::vector<ArmPublicOperand>;
  const auto &Instructions=Target.getInstructionsByEnumValue();
  std::map<Plan,unsigned> Plans;
  std::vector<std::pair<unsigned,unsigned>> Rows;
  for (unsigned ID=0;ID<Instructions.size();++ID) {
    const auto &I=*Instructions[ID];
    if (I.TheDef->getValueAsString("Namespace")!=Target.getName() || I.isPseudo)
      continue;
    Plan Operands;
    for (const auto &O:I.Operands)
      if (!O.EncoderMethodNames.empty())
        if (auto Projection=armPublicOperand(O)) Operands.push_back(*Projection);
    if (Operands.empty()) continue;
    auto [P,New]=Plans.try_emplace(Operands,Plans.size()+1);
    Rows.push_back({ID,P->second});
  }
  OS << "func shift_kind(raw:USize):op.ArmShiftKind {\nmatch raw do {\n";
  for (auto Kind:{ARM_AM::lsl,ARM_AM::lsr,ARM_AM::asr,ARM_AM::ror})
    OS << unsigned(Kind) << "u => { local_features.arm_shift_kind_from_bits("
       << ARM_AM::getShiftOpcEncoding(Kind) << "u) },\n";
  OS << "_ => { op.ArmShiftKind.Unknown },\n}\n};\n";
  OS << "func packed_shift(kind:op.ArmShiftKind):U64 {\nmatch kind do {\n";
  for (auto [Name,Kind]:{std::pair<const char *,ARM_AM::ShiftOpc>{"Lsl",ARM_AM::lsl},
       {"Lsr",ARM_AM::lsr},{"Asr",ARM_AM::asr},{"Ror",ARM_AM::ror}})
    OS << "op.ArmShiftKind." << Name << " => { " << unsigned(Kind) << "u64 },\n";
  OS << "op.ArmShiftKind.Unknown => { 0u64 },\n}\n};\n";
  OS << "func project_shift(out:model.Mc, raw:model.Mc, at:USize, by_register:Bool) {\n"
     << "let packed = raw.val(at + (if by_register then { 2u } else { 1u }));\n"
     << "let kind = shift_kind((packed & 7u64) as USize);\nlet amount = packed >> 3u64;\n"
     << "let shift = if by_register then { op.ArmShift.ByRegister(op.ArmRegisterShift { kind = kind, register = raw.reg(at + 1u) }) }\n"
     << "else if (packed & 7u64) == " << unsigned(ARM_AM::rrx) << "u64 then { op.ArmShift.RotateThroughCarry }\n"
     << "else if kind == op.ArmShiftKind.Unknown or (kind == op.ArmShiftKind.Lsl and amount == 0u64) then { op.ArmShift.Unshifted }\n"
     << "else { op.ArmShift.Immediate(op.ArmImmediateShift { kind = kind, amount = if amount == 0u64 then { 32u64 } else { amount } }) };\n"
     << "out.push(op.Value.ArmShiftedRegister(op.ArmShiftedRegister { register = raw.reg(at), shift = shift }));\n};\n"
     << "func expand_shift(out:model.Mc, value:op.Value, by_register:Bool):Bool {\n"
     << "match value do {\nop.Value.ArmShiftedRegister(shifted) => {\n"
     << "out.push_reg(shifted.register);\nmatch shifted.shift do {\n"
     << "op.ArmShift.ByRegister(shift) => { if not by_register then { return false; }; out.push_reg(shift.register); out.push_imm(packed_shift(shift.kind)); },\n"
     << "op.ArmShift.Immediate(shift) => { if by_register then { return false; }; out.push_imm(((shift.amount & 31u64) << 3u64) | packed_shift(shift.kind)); },\n"
     << "op.ArmShift.Unshifted => { if by_register then { return false; }; out.push_imm(" << unsigned(ARM_AM::lsl) << "u64); },\n"
     << "op.ArmShift.RotateThroughCarry => { if by_register then { return false; }; out.push_imm(" << unsigned(ARM_AM::rrx) << "u64); },\n"
     << "}; true\n},\n_ => { false },\n}\n};\n";
  OS << "enum Group { Scalar, ShiftImmediate, ShiftRegister, Signed, Scaled, Mode5 };\n"
     << "class OperandPlan { group:Group, scale:USize };\n";
  constexpr unsigned Page=64;
  for (unsigned Start=0;Start<Rows.size();Start+=Page) {
    OS << "func layout_page" << Start << "(opcode:USize):USize {\nmatch opcode do {\n";
    for (unsigned I=Start;I<Rows.size() && I<Start+Page;++I)
      OS << Rows[I].first << "u => { " << Rows[I].second << "u },\n";
    OS << "_ => { 0u },\n}\n};\n";
  }
  OS << "func layout(opcode:USize):USize {\n";
  for (unsigned Start=0;Start<Rows.size();Start+=Page)
    OS << "if opcode <= " << Rows[std::min<size_t>(Rows.size(),Start+Page)-1].first
       << "u then { return layout_page" << Start << "(opcode); };\n";
  OS << "0u\n};\n";
  OS << "func operand_plan(layout:USize, slot:USize):OperandPlan {\nmatch layout do {\n";
  for (const auto &[Plan,ID]:Plans) {
    OS << ID << "u => {\n";
    for (const auto &Entry:Plan) {
      const char *Group=nullptr;
      switch (Entry.Kind) {
      case ArmPublicKind::ShiftImmediate: Group="ShiftImmediate"; break;
      case ArmPublicKind::ShiftRegister: Group="ShiftRegister"; break;
      case ArmPublicKind::SignedMemory: Group="Signed"; break;
      case ArmPublicKind::ScaledMemory: Group="Scaled"; break;
      case ArmPublicKind::Mode5Memory: Group="Mode5"; break;
      }
      OS << "if slot == " << Entry.Slot << "u then { return OperandPlan { group = Group."
         << Group << ", scale = " << Entry.Scale << "u }; };\n";
    }
    OS << "},\n";
  }
  OS << "_ => { },\n};\nOperandPlan { group = Group.Scalar, scale = 0u }\n};\n"
     << "func group_width(group:Group):USize {\nmatch group do {\n"
     << "Group.Scalar => { 1u },\nGroup.ShiftRegister => { 3u },\n_ => { 2u },\n}\n};\n";
  OS << "func push_memory(out:model.Mc, base:USize, raw:U64, plan:OperandPlan) {\n"
     << "let displacement = match plan.group do {\n"
     << "Group.Signed => { let signed = raw & 0xffffffffu64; if signed == 2147483648u64 then { op.arm_subtract(0u64) } else if signed >> 31u64 != 0u64 then { op.arm_subtract(0x100000000u64 - signed) } else { op.arm_add(signed) } },\n"
     << "Group.Mode5 => { let magnitude = (raw & 255u64) << (plan.scale as U64); if raw & "
     << ARM_AM::getAM5Opc(ARM_AM::sub,0) << "u64 != 0u64 then { op.arm_subtract(magnitude) } else { op.arm_add(magnitude) } },\n"
     << "_ => { op.arm_add(raw << (plan.scale as U64)) },\n};\n"
     << "out.push(op.Value.ArmMemory(op.ArmMemory { base = base, displacement = displacement }));\n};\n"
     << "func expand_memory(out:model.Mc, value:op.Value, plan:OperandPlan):Bool {\n"
     << "match value do {\nop.Value.ArmMemory(address) => {\n"
     << "out.push_reg(address.base);\nmatch address.displacement do {\n"
     << "op.ArmDisplacement.Add(amount) => { out.push_imm(amount.bits >> (plan.scale as U64)); },\n"
     << "op.ArmDisplacement.Subtract(payload) => {\nlet amount = payload.bits;\n"
     << "if plan.group == Group.Scaled then { return false; };\n"
     << "if plan.group == Group.Mode5 then { out.push_imm((amount >> (plan.scale as U64)) | "
     << ARM_AM::getAM5Opc(ARM_AM::sub,0) << "u64); }\n"
     << "else { out.push_imm(if amount == 0u64 then { 2147483648u64 } else { 0u64 - amount }); };\n"
     << "},\n}; true\n},\n_ => { false },\n}\n};\n";
  OS << "func public_operands(raw:model.Mc):model.Mc {\nlet id = layout(raw.opcode);\nif id == 0u then { return raw; };\n"
     << "let out = model.mc(); out.opcode = raw.opcode; out.attributes = raw.attributes;\n"
     << "let at = 0u;\nwhile at < raw.used do {\nlet plan = operand_plan(id,at);\n"
     << "let width = group_width(plan.group);\n"
     << "if raw.used - at < width then { return model.mc(); };\n"
     << "match plan.group do {\nGroup.Scalar => { out.push(raw.operands[at]); },\n"
     << "Group.ShiftImmediate => { project_shift(out,raw,at,false); },\n"
     << "Group.ShiftRegister => { project_shift(out,raw,at,true); },\n"
     << "_ => { push_memory(out,raw.reg(at),raw.val(at + 1u),plan); },\n};\n"
     << "at = at + width;\n};\nout\n};\n"
     << "func physical_operands(value:model.Mc):model.Mc {\nlet id = layout(value.opcode);\nif id == 0u then { return value; };\n"
     << "let out = model.mc(); out.opcode = value.opcode; out.attributes = value.attributes;\n"
     << "let at = 0u;\nwhile at < value.used do {\nlet plan = operand_plan(id,out.used);\n"
     << "let parsed = match plan.group do {\nGroup.Scalar => { out.push(value.operands[at]); true },\n"
     << "Group.ShiftImmediate => { expand_shift(out,value.operands[at],false) },\n"
     << "Group.ShiftRegister => { expand_shift(out,value.operands[at],true) },\n"
     << "_ => { expand_memory(out,value.operands[at],plan) },\n};\n"
     << "if not parsed then { return model.mc(); };\nat = at + 1u;\n};\nout\n};\n"
     << "export { public_operands, physical_operands };\n";
  // The original Thumb long branch-with-link uses a signed 23-bit byte
  // displacement. Thumb2 and M baseline profiles extend the displacement.
  OS << "func classic_link_in_range(mi:model.Mc):Bool {\nmatch mi.opcode do {\n";
  for (auto [Opcode,Instruction]:llvm::enumerate(Target.getInstructionsByEnumValue()))
    for (const auto &Operand:Instruction->Operands)
      if (llvm::is_contained(Operand.EncoderMethodNames,"getThumbBLTargetOpValue") ||
          llvm::is_contained(Operand.EncoderMethodNames,"getThumbBLXTargetOpValue"))
        OS << Opcode << "u => { mi.is_imm(" << Operand.MIOperandNo
           << "u) and tables.sign(mi.val(" << Operand.MIOperandNo
           << "u) & 0x7fffffu64, 23u) == mi.val(" << Operand.MIOperandNo << "u) },\n";
  OS << "_ => { true },\n}\n};\nexport { classic_link_in_range };\n";
}
} // namespace
