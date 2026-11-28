// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Normalize ARMAsmParser shift aliases to the MOV operand layouts.
namespace {
bool emitArmShiftAlias(raw_ostream &OS, const CodeGenInstruction &Instruction,
                       RecordKeeper &RK, const std::map<const Record *,unsigned> &IDs) {
  const auto &R=*Instruction.TheDef;
  if (!R.isSubClassOf("ARMAsmPseudo"))
    return false;
  const auto Mnemonic=R.getValueAsString("AsmString").split('$').first;
  const auto Modes={ARM_AM::lsl,ARM_AM::lsr,ARM_AM::asr,ARM_AM::ror,ARM_AM::rrx};
  const auto Mode=llvm::find_if(Modes,[&](auto Shift) {
    return Mnemonic==ARM_AM::getShiftOpcStr(Shift);
  });
  if (Mode==Modes.end()) return false;

  unsigned Dest, Cond, Flags, Input;
  if (!Instruction.Operands.hasOperandNamed("Rd",Dest) ||
      !Instruction.Operands.hasOperandNamed("p",Cond) ||
      !Instruction.Operands.hasOperandNamed("s",Flags))
    return false;
  unsigned ByRegister;
  const bool Register=Instruction.Operands.hasOperandNamed("Rn",Input) &&
                      Instruction.Operands.hasOperandNamed("Rm",ByRegister);
  if (!Register && !Instruction.Operands.hasOperandNamed("Rm",Input)) return false;
  unsigned Amount;
  const bool Immediate=Instruction.Operands.hasOperandNamed("imm",Amount);
  if (!Register && !Immediate && *Mode!=ARM_AM::rrx) return false;

  const auto Plain=IDs.at(RK.getDef("MOVr")), ShiftImm=IDs.at(RK.getDef("MOVsi")),
             ShiftReg=IDs.at(RK.getDef("MOVsr"));
  const auto Slot=[&](unsigned Number) { return utostr(Instruction.Operands[Number].MIOperandNo)+"u"; };
  const auto Value=[&](unsigned Number) { return "original["+Slot(Number)+"]"; };
  OS << "let original = mi.operands;\nmi.operands = Dsa[op.Value; 16u];\nmi.clear();\n";
  if (Immediate)
    OS << "let amount = op.scalar(" << Value(Amount) << ");\n"
       << "mi.opcode = if amount == 0u64 then { " << Plain << "u } else { " << ShiftImm << "u };\n";
  else OS << "mi.opcode = " << (Register?ShiftReg:ShiftImm) << "u;\n";
  OS << "mi.push(" << Value(Dest) << ");\nmi.push(" << Value(Input) << ");\n";
  if (Register) OS << "mi.push(" << Value(ByRegister) << ");\n";
  if (Immediate)
    OS << "if amount != 0u64 then { mi.push_imm(((amount & 31u64) << 3u64) | "
       << ARM_AM::getSORegOpc(*Mode,0) << "u64); };\n";
  else OS << "mi.push_imm(" << ARM_AM::getSORegOpc(*Mode,0) << "u64);\n";
  OS << "mi.push(" << Value(Cond) << ");\n"
     << "mi.push(original[" << Instruction.Operands[Cond].MIOperandNo+1 << "u]);\n"
     << "mi.push(" << Value(Flags) << ");\n";
  return true;
}
} // namespace
