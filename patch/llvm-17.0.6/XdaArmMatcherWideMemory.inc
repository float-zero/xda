// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
struct ArmWideMemoryRedirect {
  unsigned Opcode;
  std::vector<unsigned> SourceSlots;
};

std::optional<ArmWideMemoryRedirect>
armWideMemoryRedirect(const CodeGenInstruction &Source,
                      ArrayRef<const CodeGenInstruction *> Instructions) {
  const Record &Pseudo=*Source.TheDef;
  if (!Pseudo.isSubClassOf("t2AsmPseudo")) return {};
  const auto Asm=Pseudo.getValueAsString("AsmString");
  if (!Asm.contains(".w ")) return {};
  const auto Syntax=Asm.split('$').first;
  unsigned Memory;
  StringRef TargetClass;
  if (Source.Operands.hasOperandNamed("addr",Memory)) {
    const auto Class=Source.Operands[Memory].Rec->getName();
    if (Class=="t2addrmode_negimm8") TargetClass="T2Ii8n";
    else if (Class=="t2addrmode_imm8_pre") TargetClass="T2Ipreldst";
  } else if (Source.Operands.hasOperandNamed("imm",Memory) &&
             Source.Operands[Memory].Rec->getName()=="t2am_imm8_offset") {
    TargetClass="T2Ipostldst";
  }
  if (TargetClass.empty()) return {};
  std::optional<ArmWideMemoryRedirect> Match;
  for (const auto [UID,Target]:llvm::enumerate(Instructions)) {
    const Record &Record=*Target->TheDef;
    if (!Record.isSubClassOf(TargetClass) ||
        Record.getValueAsBit("isPseudo") || Record.getValueAsInt("Size")!=4 ||
        Record.getValueAsString("AsmString").split('$').first!=Syntax)
      continue;
    unsigned Size=0;
    for (const auto &Op:Target->Operands) Size+=Op.MINumOperands;
    const unsigned Unbound=std::numeric_limits<unsigned>::max();
    std::vector<unsigned> Bound(Size,Unbound);
    SmallVector<unsigned,8> PendingTies;
    for (const auto &Op:Target->Operands) {
      unsigned SourceOperand;
      if (!Source.Operands.hasOperandNamed(Op.Name,SourceOperand)) {
        if (Op.Rec!=Source.Operands[Memory].Rec) {
          for (unsigned I=0;I<Op.MINumOperands;++I)
            PendingTies.push_back(Op.MIOperandNo+I);
          continue;
        }
        SourceOperand=Memory;
      }
      const auto &Original=Source.Operands[SourceOperand];
      const bool Register=Original.Rec->isSubClassOf("RegisterClass") &&
                          Op.Rec->isSubClassOf("RegisterClass");
      if (Original.MINumOperands!=Op.MINumOperands ||
          (Original.Rec!=Op.Rec && !Register))
        break;
      for (unsigned I=0;I<Op.MINumOperands;++I)
        Bound[Op.MIOperandNo+I]=Original.MIOperandNo+I;
    }
    for (unsigned Slot:PendingTies) {
      for (const auto &Op:Target->Operands) {
        for (unsigned I=0;I<Op.MINumOperands;++I) {
          const auto &Constraint=Op.Constraints[I];
          if (Constraint.isTied() && Constraint.getTiedOperand()==Slot)
            Bound[Slot]=Bound[Op.MIOperandNo+I];
        }
      }
    }
    if (llvm::is_contained(Bound,Unbound)) continue;
    if (Match) PrintFatalError(Pseudo.getLoc(),"xda ARM: ambiguous wide transfer encoding");
    Match=ArmWideMemoryRedirect{static_cast<unsigned>(UID),std::move(Bound)};
  }
  if (!Match) PrintFatalError(Pseudo.getLoc(),"xda ARM: missing wide transfer encoding");
  return Match;
}

bool emitArmWideMemoryRedirect(raw_ostream &OS, const CodeGenInstruction &Source,
                               ArrayRef<const CodeGenInstruction *> Instructions) {
  const auto Redirect=armWideMemoryRedirect(Source,Instructions);
  if (!Redirect) return false;
  OS << "let original = mi.operands;\nmi.operands = Dsa[op.Value; 16u];\nmi.clear();\n"
     << "mi.opcode = " << Redirect->Opcode << "u;\n";
  for (const unsigned Slot:Redirect->SourceSlots)
    OS << "mi.push(original[" << Slot << "u]);\n";
  return true;
}
} // namespace
