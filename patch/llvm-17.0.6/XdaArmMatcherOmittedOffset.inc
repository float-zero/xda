// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
void emitArmOmittedOffset(raw_ostream &OS, const CodeGenInstruction &Source,
                          ArrayRef<const CodeGenInstruction *> Instructions) {
  const Record &Pseudo=*Source.TheDef;
  if (!Pseudo.isSubClassOf("ARMAsmPseudo")) return;
  unsigned Address, Register;
  if (Source.Operands.size()!=3 ||
      !Source.Operands.hasOperandNamed("Rt",Register) ||
      !Source.Operands.hasOperandNamed("addr",Address) ||
      Source.Operands[Address].Rec->getName()!="addr_offset_none")
    return;
  const auto Stem=Pseudo.getValueAsString("AsmString").split('$').first;
  const auto &Base=Source.Operands[Address];
  const CodeGenInstruction *Physical=nullptr;
  unsigned PhysicalUID=0, PhysicalOffset=0;
  for (const auto [UID,Candidate]:llvm::enumerate(Instructions)) {
    const auto &R=*Candidate->TheDef;
    if ((!R.isSubClassOf("AI2ldstidx") && !R.isSubClassOf("AI3ldstidxT")) ||
        R.getValueAsString("AsmString").split('$').first!=Stem ||
        R.getValueAsBit("isPseudo") || R.getValueAsInt("Size")!=4)
      continue;
    unsigned Offset, CandidateAddress;
    if (!Candidate->Operands.hasOperandNamed("offset",Offset) ||
        !Candidate->Operands.hasOperandNamed("addr",CandidateAddress) ||
        Candidate->Operands[CandidateAddress].Rec!=Base.Rec)
      continue;
    const auto Shape=Candidate->Operands[Offset].Rec->getName();
    if (Shape!="am2offset_imm" && Shape!="postidx_imm8") continue;
    if (Physical) PrintFatalError(Pseudo.getLoc(),"xda ARM: ambiguous implied post-index offset");
    Physical=Candidate;
    PhysicalUID=UID;
    PhysicalOffset=Offset;
  }
  if (!Physical) return;
  const auto &Ops=Physical->Operands;
  unsigned CandidateAddress;
  if (!Ops.hasOperandNamed("addr",CandidateAddress))
    PrintFatalError(Pseudo.getLoc(),"xda ARM: implied post-index requires a base");
  const auto &PhysicalBase=Ops[CandidateAddress];
  const auto &Tie=PhysicalBase.Constraints.front();
  if (PhysicalBase.MINumOperands!=1 || !Tie.isTied())
    PrintFatalError(Pseudo.getLoc(),"xda ARM: implied post-index base lacks writeback tie");
  OS << "let original = mi.operands;\nmi.operands = Dsa[op.Value; 16u];\nmi.clear();\n"
     << "mi.opcode = " << PhysicalUID << "u;\n";
  for (const auto [Index,Op]:llvm::enumerate(Ops)) {
    if (Index==PhysicalOffset) {
      if (Op.Rec->getName()=="am2offset_imm" && Op.MINumOperands==2) {
        OS << "mi.push_reg(0u);\nmi.push_imm(0u64);\n";
      } else if (Op.Rec->getName()=="postidx_imm8" && Op.MINumOperands==1) {
        OS << "mi.push_imm(" << ARM_AM::getAM3Opc(ARM_AM::sub,0) << "u64);\n";
      } else PrintFatalError(Pseudo.getLoc(),"xda ARM: unsupported implied offset layout");
      continue;
    }
    unsigned Original;
    const bool Writeback=Op.MIOperandNo==Tie.getTiedOperand();
    if (Writeback) {
      Original=Address;
    } else if (!Source.Operands.hasOperandNamed(Op.Name,Original)) {
      const auto Match=llvm::find_if(Source.Operands,[&](const auto &Input) {
        return Input.Rec==Op.Rec;
      });
      if (Match==Source.Operands.end())
        PrintFatalError(Pseudo.getLoc(),"xda ARM: missing implied post-index operand");
      Original=std::distance(Source.Operands.begin(),Match);
    }
    const auto &Old=Source.Operands[Original];
    const bool Registers=Old.Rec->isSubClassOf("RegisterClass") &&
                            Op.Rec->isSubClassOf("RegisterClass");
    if (Old.MINumOperands!=Op.MINumOperands ||
        (Old.Rec!=Op.Rec && !Writeback && !Registers))
      PrintFatalError(Pseudo.getLoc(),"xda ARM: incompatible implied post-index operand");
    for (unsigned I=0;I<Op.MINumOperands;++I)
      OS << "mi.push(original[" << Old.MIOperandNo+I << "u]);\n";
  }
}
} // namespace
