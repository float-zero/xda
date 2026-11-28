// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Generic ARM coprocessor operand restrictions and memory forms from LLVM 17
// ARMDisassembler.cpp and ARMBaseInstrInfo.h.
namespace {
void EmitArmCoprocessorTypes(raw_ostream &OS) {
  OS << "enum CoprocessorAddress { Offset, PostIndex, Option };\n"
     << "class CoprocessorMemory { address:CoprocessorAddress, reserve:Bool };\n"
     << "func no_coprocessor_memory():CoprocessorMemory {\n"
     << "CoprocessorMemory { address = CoprocessorAddress.Offset, reserve = true }\n};\n";
}
void EmitArmCoprocessorSetup(const CodeGenInstruction &I, raw_ostream &OS) {
  const auto *R=I.TheDef;
  if (R->getValueAsString("DecoderMethod")!="DecodeCopMemInstruction") return;
  bool Option=false, Post=false;
  for (const auto &Operand:I.Operands) {
    Option |= Operand.Rec->getName()=="coproc_option_imm";
    Post |= Operand.Rec->getName()=="postidx_imm8s4";
  }
  auto *Inst=R->getValueAsBitsInit("Inst");
  auto *Prefix=dyn_cast<BitInit>(Inst->getBit(28));
  auto *Long=dyn_cast<BitInit>(Inst->getBit(22));
  const bool Thumb=R->getValueAsString("DecoderNamespace")=="Thumb2CoProc";
  const bool Secondary=Prefix && Prefix->getValue();
  if (!Long) PrintFatalError(R->getLoc(),"xda ARM decoder: invalid coprocessor width encoding");
  const bool Reserve=!Option || !Secondary || (Thumb && !Long->getValue());
  OS << "ctx.coprocessor_memory = CoprocessorMemory { address = CoprocessorAddress."
     << (Option?"Option":Post?"PostIndex":"Offset") << ", reserve = " << (Reserve?"true":"false") << " }; ";
}

template <typename EmitRegister>
void EmitArmCoprocessorMemory(CodeGenTarget &Target, unsigned Program, unsigned V8,
                             unsigned V81M, unsigned CPSR, raw_ostream &OS,
                             EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  if (!GPR) PrintFatalError("xda ARM decoder: missing coprocessor base registers");
  std::string Body;
  raw_string_ostream Out(Body);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let cp = (ctx.word >> 8u) & 15u;\n"
      << "if ctx.coprocessor_memory.reserve and ((cp & 14u) == 10u or "
         "(ctx.predicates.enabled(" << V81M << "u) and ((cp & 14u) == 8u or (cp & 14u) == 14u)))"
         " then { return Outcome.Failure; };\n"
      << "if ctx.predicates.enabled(" << V8 << "u) and cp != 14u then { return Outcome.Failure; };\n"
      << "mi.push_unsigned_field(cp);\nmi.push_unsigned_field((ctx.word >> 12u) & 15u);\n";
  EmitReg(Out,*GPR,"((ctx.word >> 16u) & 15u)","base","Outcome.Failure");
  Out << "let amount = ctx.word & 255u;\nlet u = (ctx.word >> 23u) & 1u;\n"
      << "mi.push_unsigned_field(match ctx.coprocessor_memory.address do {\n"
      << "CoprocessorAddress.Offset => { amount | ((1u ^ u) << 8u) },\n"
      << "CoprocessorAddress.PostIndex => { amount | (u << 8u) },\n"
      << "CoprocessorAddress.Option => { amount },\n});\n"
      << "if not ctx.thumb and ctx.condition == ArmConditionRule.Predicable then {\n"
      << "let condition = (ctx.word >> 28u) & 15u;\n"
      << "if condition == 15u then { return Outcome.Failure; };\n"
      << "mi.push_unsigned_field(condition);\nmi.push_reg(if condition == 14u then { 0u } else { "
      << CPSR << "u });\n};\nOutcome.Success\n};\n";
  OS << Out.str();
}
} // namespace
