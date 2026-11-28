// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
struct ThumbAddSubForm {
  enum class Kind { Modified, Wide, Narrow8, Narrow3, NarrowStack };
  Kind Role;
  bool Stack;
  std::string Mnemonic;
};

std::optional<ThumbAddSubForm> thumbAddSubForm(const CodeGenInstruction &I) {
  using Kind=ThumbAddSubForm::Kind;
  const auto &R=*I.TheDef;
  if (R.getValueAsBit("isPseudo") || R.getValueAsBit("isCodeGenOnly")) return {};
  auto Mnemonic=StringRef(I.AsmString).split('$').first;
  const bool Wide=Mnemonic.consume_back("w");
  if (Mnemonic!="add" && Mnemonic!="sub") return {};
  const auto Space=R.getValueAsString("DecoderNamespace");
  const auto Method=R.getValueAsString("DecoderMethod");
  if (Space=="Thumb2" && I.Operands.size()==(Wide?4u:5u) &&
      I.Operands[2].Rec->getName()==(Wide?"imm0_4095":"t2_so_imm"))
    return ThumbAddSubForm{Wide?Kind::Wide:Kind::Modified,
                          Method=="DecodeT2AddSubSPImm",Mnemonic.str()};
  unsigned Slot;
  if (!Wide && Space=="ThumbSBit" && I.Operands.hasOperandNamed("imm8",Slot) &&
      (I.Operands[Slot].Rec->getName()=="imm0_255" ||
       I.Operands[Slot].Rec->getName()=="imm0_255_expr"))
    return ThumbAddSubForm{Kind::Narrow8,false,Mnemonic.str()};
  if (!Wide && Space=="ThumbSBit" && I.Operands.hasOperandNamed("imm3",Slot) &&
      I.Operands[Slot].Rec->getName()=="imm0_7")
    return ThumbAddSubForm{Kind::Narrow3,false,Mnemonic.str()};
  if (!Wide && Space=="Thumb" && Method=="DecodeThumbAddSPImm")
    return ThumbAddSubForm{Kind::NarrowStack,true,Mnemonic.str()};
  return {};
}

void emitArmThumbAddSub(raw_ostream &OS, CodeGenTarget &Target,
                        const CodeGenInstruction &I, StringRef WrittenMnemonic,
                        bool WideQualifier, bool ExplicitBase, unsigned CPSR,
                        const std::map<const Record *,unsigned> &IDs) {
  using Kind=ThumbAddSubForm::Kind;
  const auto Source=thumbAddSubForm(I);
  if (!Source || (Source->Role!=Kind::Modified && Source->Role!=Kind::Wide) ||
      (WrittenMnemonic!="add" && WrittenMnemonic!="sub"))
    return;
  const auto Find=[&](Kind Role) {
    const CodeGenInstruction *Result=nullptr;
    for (const auto *Candidate:Target.getInstructionsByEnumValue()) {
      const auto Form=thumbAddSubForm(*Candidate);
      if (!Form || Form->Role!=Role || Form->Stack!=Source->Stack ||
          Form->Mnemonic!=Source->Mnemonic) continue;
      if (Result) PrintFatalError(I.TheDef->getLoc(),"xda ARM: ambiguous Thumb immediate equivalent");
      Result=Candidate;
    }
    if (!Result) PrintFatalError(I.TheDef->getLoc(),"xda ARM: missing Thumb immediate equivalent");
    return Result;
  };
  // ARMAsmParser::processInstruction first normalizes a generic 12-bit
  // immediate spelling to the modified mode when representable.
  if (Source->Role==Kind::Wide) {
    const auto *Modified=Find(Kind::Modified);
    OS << "if arm_imm.encode_thumb(mi.val(2u)) < 4096u64 then {\n"
       << "mi.opcode = " << IDs.at(Modified->TheDef) << "u;\nmi.push_reg(0u);\n";
  }
  if (!WideQualifier && Source->Stack) {
    const auto *Narrow=Find(Kind::NarrowStack);
    OS << "if mi.reg(5u) == 0u and mi.val(2u) <= 508u64 and (mi.val(2u) & 3u64) == 0u64 then {\n"
       << "mi.opcode = " << IDs.at(Narrow->TheDef) << "u;\n"
       << "mi.operands[2u] = op.immediate(mi.val(2u) / 4u64);\nmi.used = 5u;\n};\n";
  } else if (!WideQualifier && Source->Role==Kind::Modified) {
    const auto *Narrow=Find(Kind::Narrow8);
    const auto *Narrow3=ExplicitBase?Find(Kind::Narrow3):Narrow;
    const auto *Regs=Target.getRegBank().getRegClass(Narrow->Operands[0].Rec);
    if (!Regs || I.Operands[2].MIOperandNo!=2 || I.Operands[3].MIOperandNo!=3 ||
        I.Operands[4].MIOperandNo!=5)
      PrintFatalError(I.TheDef->getLoc(),"xda ARM: incompatible Thumb immediate operands");
    // Single-instruction assembly is outside IT. The compact encoding
    // writes CPSR in that context.
    OS << "if mi.reg(0u) == mi.reg(1u) and mi.reg(5u) == " << CPSR
       << "u and mi.val(2u) <= 255u64 and (";
    bool First=true;
    for (auto *Reg:Regs->getOrder()) {
      if (!First) OS << " or ";
      First=false;
      OS << "mi.reg(0u) == " << Target.getRegBank().getReg(Reg)->EnumValue << "u";
    }
    OS << ") then {\n"
       << "let flags = mi.operands[5u];\n"
       << "let imm = mi.operands[2u];\n"
       << "let small = mi.val(2u) < 8u64;\n"
       << "mi.operands[1u] = flags;\nmi.operands[2u] = mi.operands[0u];\n"
       << "mi.operands[5u] = mi.operands[4u];\nmi.operands[4u] = mi.operands[3u];\n"
       << "mi.operands[3u] = imm;\n"
       << "mi.opcode = if small then { " << IDs.at(Narrow3->TheDef) << "u } else { "
       << IDs.at(Narrow->TheDef) << "u };\n};\n";
  }
  if (Source->Role==Kind::Wide) OS << "};\n";
}
} // namespace
