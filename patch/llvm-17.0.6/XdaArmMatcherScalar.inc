// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Scalar ARMAsmParser operand lowerings from LLVM 17.0.6.
namespace {
enum class ArmScalarClass { Rotate, SaturationShift, PackLsl, PackAsr, ModifiedImmediate, Bitfield, ImmOneTo16, ImmOneTo32 };

std::optional<ArmScalarClass> armScalarClass(const xda::MatcherClass &C) {
  if (C.Optional) return {};
  using Kind=ArmScalarClass;
  if (C.Parser=="parseRotImm" && C.Predicate=="isRotImm" && C.Render=="addRotImmOperands")
    return Kind::Rotate;
  if (C.Parser=="parseShifterImm" && C.Predicate=="isShifterImm" && C.Render=="addShifterImmOperands")
    return Kind::SaturationShift;
  if (C.Parser=="parsePKHLSLImm" && C.Predicate=="isImmediate<0,31>" && C.Render=="addImmOperands")
    return Kind::PackLsl;
  if (C.Parser=="parsePKHASRImm" && C.Predicate=="isPKHASRImm" && C.Render=="addPKHASRImmOperands")
    return Kind::PackAsr;
  if (C.Parser=="parseModImm" && C.Predicate=="isModImm" && C.Render=="addModImmOperands")
    return Kind::ModifiedImmediate;
  if (C.Parser=="parseBitfield" && C.Predicate=="isBitfield" && C.Render=="addBitfieldOperands")
    return Kind::Bitfield;
  if (C.Parser.empty() && C.Predicate=="isImmediate<1,16>" && C.Render=="addImm1_16Operands")
    return Kind::ImmOneTo16;
  if (C.Parser.empty() && C.Predicate=="isImmediate<1,32>" && C.Render=="addImm1_32Operands")
    return Kind::ImmOneTo32;
  return {};
}

void emitArmScalarTokens(raw_ostream &OS, ArmScalarClass Class, unsigned Slot,
                         unsigned Count) {
  using Kind=ArmScalarClass;
  if (Class==Kind::ModifiedImmediate || Class==Kind::Bitfield)
    OS << "tokens = scalar_operands.merge_pair(tokens, " << Slot << "u, " << Count << "u);\n";
  else if (Class==Kind::Rotate || Class==Kind::SaturationShift || Class==Kind::PackLsl || Class==Kind::PackAsr)
    OS << "tokens = scalar_operands.separate_shift(tokens, " << Slot << "u, " << Count << "u);\n";
}

void emitArmScalarMatch(raw_ostream &OS, ArmScalarClass Class, StringRef Name,
                        StringRef Token, StringRef Slot, unsigned ThumbMode) {
  using Kind=ArmScalarClass;
  if (Class==Kind::Bitfield) {
    OS << "match scalar_operands.bitfield(" << Token << ") do {\n"
       << "scalar_operands.Bitfield.Malformed => { return MatchStatus.OperandMismatch; },\n"
       << "scalar_operands.Bitfield.OutOfRange => { range_error = true; },\n"
       << "scalar_operands.Bitfield.Encoded(value) => { operands[" << Slot << "] = op.immediate(value as U64); },\n"
       << "};\n";
    return;
  }
  OS << "let " << Name << " = scalar_operands.";
  switch (Class) {
  case Kind::Rotate:
    OS << "rotate(" << Token << ")";
    break;
  case Kind::SaturationShift:
    OS << "saturation_shift(" << Token << ", " << "predicates.enabled(" << ThumbMode << "u))";
    break;
  case Kind::PackLsl:
  case Kind::PackAsr:
    OS << "pack_shift(" << Token << ", " << (Class==Kind::PackAsr?"true":"false") << ")";
    break;
  case Kind::ModifiedImmediate:
    OS << "modified(" << Token << ")";
    break;
  case Kind::Bitfield:
    llvm_unreachable("bitfield outcome was handled above");
  case Kind::ImmOneTo16:
  case Kind::ImmOneTo32:
    OS << "minus_one(" << Token << ", " << (Class==Kind::ImmOneTo16?16:32) << "u)";
    break;
  }
  OS << ";\nif not " << Name << ".ok then { return MatchStatus.OperandMismatch; };\n"
     << "operands[" << Slot << "] = op.immediate(" << Name << ".value);\n";
}
// ARMAsmParser::processInstruction selects a narrow sibling for unqualified
// zero-rotation extensions where both operands fit the sibling register class.
void emitArmNarrowRotate(raw_ostream &OS, CodeGenTarget &Target,
                         const CodeGenInstruction &Wide, bool WideQualifier,
                         const std::map<const Record *,unsigned> &IDs) {
  if (WideQualifier || !Wide.TheDef->isSubClassOf("T2I_ext_rrot")) return;
  const auto Mnemonic=[](const CodeGenInstruction &I) {
    return StringRef(I.AsmString).split('\t').first.split('$').first;
  };
  const CodeGenInstruction *Narrow=nullptr;
  for (const auto *I:Target.getInstructionsByEnumValue()) {
    if (!I->TheDef->isSubClassOf("T1pIMiscEncode") || Mnemonic(*I)!=Mnemonic(Wide) ||
        I->Operands.size()!=3 || I->Operands[2].Rec->getName()!="pred" ||
        I->Operands[0].Rec!=I->Operands[1].Rec)
      continue;
    if (Narrow) PrintFatalError(Wide.TheDef->getLoc(),"xda ARM: multiple narrow rotate siblings");
    Narrow=I;
  }
  if (!Narrow) return;
  const auto *Regs=Target.getRegBank().getRegClass(Narrow->Operands[0].Rec);
  if (!Regs || Wide.Operands.size()!=4 ||
      Wide.Operands[2].Rec->getName()!="rot_imm" || Wide.Operands[3].Rec->getName()!="pred")
    PrintFatalError(Wide.TheDef->getLoc(),"xda ARM: incompatible narrow rotate operand layout");
  const auto Dest=Wide.Operands[0].MIOperandNo, Src=Wide.Operands[1].MIOperandNo;
  const auto Rot=Wide.Operands[2].MIOperandNo, Pred=Wide.Operands[3].MIOperandNo;
  auto Member=[&](unsigned Slot) {
    OS << "(";
    bool First=true;
    for (auto *Reg:Regs->getOrder()) {
      if (!First) OS << " or ";
      First=false;
      OS << "mi.reg(" << Slot << "u) == " << Target.getRegBank().getReg(Reg)->EnumValue << "u";
    }
    OS << ")";
  };
  OS << "if mi.val(" << Rot << "u) == 0u64 and ";
  Member(Dest); OS << " and "; Member(Src);
  OS << " then { mi.opcode = " << IDs.at(Narrow->TheDef)
     << "u; mi.operands[" << Rot << "u] = mi.operands[" << Pred
     << "u]; mi.operands[" << Rot+1 << "u] = mi.operands[" << Pred+1
     << "u]; mi.used = mi.used - 1u; };\n";
}
} // namespace
