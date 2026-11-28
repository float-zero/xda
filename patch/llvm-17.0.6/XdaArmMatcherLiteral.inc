// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMAsmParser resolves bracketed PC-relative load pseudos to ordinary
// numeric literal records. Discover the siblings from the operand schemas.
namespace {
StringRef armLiteralMnemonic(const CodeGenInstruction &I) {
  auto Name=StringRef(I.AsmString).take_until([](char C) { return C==' ' || C=='\t'; });
  Name.consume_back(".w");
  return Name;
}

void emitArmLiteralLoad(raw_ostream &OS,CodeGenTarget &Target,
                        const CodeGenInstruction &Pseudo,bool WideQualifier,
                        const std::map<const Record *,unsigned> &IDs) {
  if (!Pseudo.isPseudo || Pseudo.Operands.size()!=3 ||
      Pseudo.Operands[1].Rec->getName()!="t2ldr_pcrel_imm12")
    return;
  const auto Mnemonic=armLiteralMnemonic(Pseudo);
  const CodeGenInstruction *Wide=nullptr, *Compact=nullptr;
  for (const auto *Candidate:Target.getInstructionsByEnumValue()) {
    if (Candidate->isPseudo || Candidate->Operands.size()!=3 ||
        armLiteralMnemonic(*Candidate)!=Mnemonic || Candidate->Operands[1].MINumOperands!=1)
      continue;
    const auto Method=Candidate->Operands[1].EncoderMethodNames.front();
    if (Method=="getAddrModeImm12OpValue" && Candidate->Operands[0].Rec==Pseudo.Operands[0].Rec)
      Wide=Candidate;
    if (Method=="getAddrModePCOpValue")
      Compact=Candidate;
  }
  if (!Wide) PrintFatalError(Pseudo.TheDef->getLoc(),"xda ARM literal load: real record is missing");
  OS << "mi.opcode = " << IDs.at(Wide->TheDef) << "u;\n";
  if (WideQualifier || !Compact) return;
  const auto *Regs=Target.getRegBank().getRegClass(Compact->Operands[0].Rec);
  if (!Regs) PrintFatalError(Pseudo.TheDef->getLoc(),"xda ARM literal load: invalid compact register class");
  const auto Offset=Pseudo.Operands[1].MIOperandNo;
  const auto Dest=Pseudo.Operands[0].MIOperandNo;
  OS << "let offset = mi.val(" << Offset << "u);\n"
     << "if offset > 0u64 and offset <= 255u64 and (offset & 3u64) == 0u64 and (";
  bool First=true;
  for (auto *Register:Regs->getOrder()) {
    if (!First) OS << " or ";
    First=false;
    OS << "mi.reg(" << Dest << "u) == " << Target.getRegBank().getReg(Register)->EnumValue << "u";
  }
  OS << ") then { mi.opcode = " << IDs.at(Compact->TheDef) << "u; };\n";
}
} // namespace
