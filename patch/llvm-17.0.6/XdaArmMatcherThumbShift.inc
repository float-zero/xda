// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
StringRef armShiftMnemonic(const CodeGenInstruction &I) {
  const auto Asm=I.TheDef->getValueAsString("AsmString");
  return Asm.take_front(Asm.find_first_of("$ \t"));
}

void emitArmThumbShiftAlias(raw_ostream &OS, CodeGenTarget &Target,
                           const CodeGenInstruction &Source, unsigned ShiftArg,
                           bool WideQualifier, unsigned CPSR) {
  if (!Source.TheDef->isSubClassOf("t2AsmPseudo")) return;
  const auto Mnemonic=armShiftMnemonic(Source);
  if (Mnemonic!="mov" && Mnemonic!="movs") return;
  unsigned Dest, Shift, Pred;
  if (!Source.Operands.hasOperandNamed("Rd",Dest) ||
      !Source.Operands.hasOperandNamed("shift",Shift) ||
      !Source.Operands.hasOperandNamed("p",Pred)) return;
  const auto ShiftClass=Source.Operands[Shift].Rec->getName();
  const bool ByRegister=ShiftClass=="so_reg_reg";
  if (!ByRegister && ShiftClass!="t2_so_reg") return;

  const auto &Instructions=Target.getInstructionsByEnumValue();
  auto Select=[&](StringRef Name, unsigned Size, bool Amount, bool Register) {
    std::optional<unsigned> Selected;
    for (const auto [UID,Instruction]:llvm::enumerate(Instructions)) {
      const auto &Record=*Instruction->TheDef;
      const auto Namespace=Record.getValueAsString("DecoderNamespace");
      if (Record.getValueAsBit("isPseudo") || Record.getValueAsBit("isCodeGenOnly") ||
          Record.getValueAsInt("Size")!=Size || !Namespace.starts_with("Thumb") ||
          armShiftMnemonic(*Instruction)!=Name) continue;
      const auto &Ops=Instruction->Operands;
      unsigned Operand;
      if (!Ops.hasOperandNamed("Rm",Operand) ||
          (!Ops.hasOperandNamed("Rd",Operand) && !Ops.hasOperandNamed("Rdn",Operand)) ||
          (Ops.hasOperandNamed("imm",Operand) || Ops.hasOperandNamed("imm5",Operand))!=Amount ||
          Ops.hasOperandNamed("Rn",Operand)!=Register)
        continue;
      if (Selected) PrintFatalError(Source.TheDef->getLoc(),"xda ARM: ambiguous Thumb shift encoding");
      Selected=UID;
    }
    if (!Selected) PrintFatalError(Source.TheDef->getLoc(),"xda ARM: missing Thumb shift encoding");
    return *Selected;
  };

  const bool Flags=Mnemonic=="movs";
  const auto DestSlot=Source.Operands[Dest].MIOperandNo;
  const auto SrcSlot=Source.Operands[Shift].MIOperandNo;
  const auto PredSlot=Source.Operands[Pred].MIOperandNo;
  const auto *Low=Target.getRegBank().getRegClass(Source.TheDef->getRecords().getDef("tGPR"));
  OS << "if mi.val(" << PredSlot << "u) != " << unsigned(ArmCondition::AL)
     << "u64 then { mi.clear(); return MatchStatus.OperandMismatch; };\n";
  if (Flags && !WideQualifier) {
    OS << "let low_shift = ";
    bool FirstSlot=true;
    for (unsigned Slot:{DestSlot,SrcSlot,SrcSlot+1}) {
      if (!ByRegister && Slot==SrcSlot+1) continue;
      if (!FirstSlot) OS << " and ";
      FirstSlot=false;
      OS << "(";
      bool FirstReg=true;
      for (auto *Reg:Low->getOrder()) {
        if (!FirstReg) OS << " or ";
        FirstReg=false;
        OS << "mi.reg(" << Slot << "u) == " << Target.getRegBank().getReg(Reg)->EnumValue << "u";
      }
      OS << ")";
    }
    if (ByRegister) OS << " and mi.reg(" << DestSlot << "u) == mi.reg(" << SrcSlot << "u)";
    OS << ";\n";
  }
  OS << "let source_operands = mi.operands;\nmi.operands = Dsa[op.Value; 16u];\nmi.clear();\n";
  auto Emit=[&](unsigned UID) {
    OS << "mi.opcode = " << UID << "u;\n";
    for (const auto &Op:Instructions[UID]->Operands) {
      unsigned Input;
      const StringRef Name=Op.Name;
      if (Name=="s") {
        OS << "mi.push_reg(" << (Flags?CPSR:0) << "u);\n";
        continue;
      }
      if (Name=="imm" || Name=="imm5") {
        OS << "mi.push_imm(shift.amount & 31u64);\n";
        continue;
      }
      if (Name=="Rd" || Name=="Rdn") Input=DestSlot;
      else if (Name=="Rn") Input=SrcSlot;
      else if (Name=="Rm") Input=SrcSlot+(ByRegister?1:0);
      else if (Name=="p") Input=PredSlot;
      else PrintFatalError(Source.TheDef->getLoc(),"xda ARM: unknown Thumb shift operand layout");
      for (unsigned I=0;I<Op.MINumOperands;++I)
        OS << "mi.push(source_operands[" << Input+I << "u]);\n";
    }
  };
  auto EmitChoice=[&](StringRef Name, StringRef Narrow, bool Amount) {
    if (Flags && !WideQualifier && !Narrow.empty()) {
      OS << "if low_shift then {\n";
      Emit(Select(Narrow,2,Amount,ByRegister));
      OS << "} else {\n";
      Emit(Select(Name,4,Amount,ByRegister));
      OS << "};\n";
    } else Emit(Select(Name,4,Amount,ByRegister));
  };
  OS << "match arg" << ShiftArg << ".value.shift do {\n";
  if (ByRegister) OS << "op.ArmShift.ByRegister(shift) => {\n";
  else {
    OS << "op.ArmShift.Unshifted => {\n";
    EmitChoice("mov","movs",false);
    OS << "},\nop.ArmShift.RotateThroughCarry => {\n";
    EmitChoice("rrx","",false);
    OS << "},\nop.ArmShift.Immediate(shift) => {\n";
  }
  OS << "match shift.kind do {\n";
  for (const auto &[Name,XS]:std::initializer_list<std::pair<StringRef,StringRef>>{
           {"lsl","Lsl"},{"lsr","Lsr"},{"asr","Asr"},{"ror","Ror"}}) {
    OS << "op.ArmShiftKind." << XS << " => {\n";
    if (!ByRegister && Name=="lsl") {
      OS << "if shift.amount == 0u64 then {\n";
      EmitChoice("mov","movs",false);
      OS << "} else {\n";
      EmitChoice(Name,Name,true);
      OS << "};\n";
    } else EmitChoice(Name,Name=="ror"&&!ByRegister?StringRef():Name,!ByRegister);
    OS << "},\n";
  }
  OS << "_ => { return MatchStatus.OperandMismatch; },\n};\n},\n"
     << "_ => { return MatchStatus.OperandMismatch; },\n};\n";
}
} // namespace
