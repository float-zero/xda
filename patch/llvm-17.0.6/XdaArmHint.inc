// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Hint-space rules from LLVM 17 ARMDisassembler.cpp. Alternate opcode identities
// come from the fixed selector bits on PACBTIHintSpaceInst records.
namespace {
void EmitArmHint(CodeGenTarget &Target, unsigned Program, bool Thumb, unsigned RAS,
                 raw_ostream &OS) {
  OS << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
     << "let value = ctx.word & 255u;\n";
  if (Thumb) {
    OS << "match value do {\n";
    std::optional<unsigned> Default;
    for (auto [Id,I] : llvm::enumerate(Target.getInstructionsByEnumValue())) {
      const auto *Record=I->TheDef;
      if (!Record->getValue("DecoderMethod") ||
          Record->getValueAsString("DecoderMethod")!="DecodeT2HintSpaceInstruction") continue;
      if (!Record->isSubClassOf("PACBTIHintSpaceInst")) {
        if (Default) PrintFatalError(Record->getLoc(),"xda ARM: duplicate default hint");
        Default=Id;
        continue;
      }
      const auto *Word=Record->getValueAsBitsInit("Inst");
      unsigned Bits=0;
      for (unsigned Index=0;Index<8;++Index) {
        const auto *Bit=dyn_cast<BitInit>(Word->getBit(Index));
        if (!Bit) PrintFatalError(Record->getLoc(),"xda ARM: variable hint selector");
        Bits|=unsigned(Bit->getValue())<<Index;
      }
      OS << Bits << "u => { mi.opcode = " << Id << "u; },\n";
    }
    if (!Default) PrintFatalError("xda ARM: missing default Thumb hint");
    OS << "_ => { mi.opcode = " << *Default << "u; mi.push_unsigned_field(value); },\n"
       << "};\nOutcome.Success\n};\n";
    return;
  }
  const auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  if (!CPSR) PrintFatalError("xda ARM: missing hint predicate register");
  OS << "let cond = (ctx.word >> 28u) & 15u;\n"
     << "if cond == 15u then { return Outcome.Failure; };\n"
     << "mi.push_unsigned_field(value);\nmi.push_unsigned_field(cond);\n"
     << "mi.push_reg(if cond == 14u then { 0u } else { " << CPSR->EnumValue << "u });\n"
     << "if value == 16u and cond != 14u and ctx.predicates.enabled(" << RAS
     << "u) then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
}
} // namespace
