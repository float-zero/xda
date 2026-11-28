// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Indexed A32 address mode 2 from LLVM 17 ARMDisassembler.cpp.
namespace {
template <typename EmitRegister>
void EmitArmMode2Index(CodeGenTarget &Target, unsigned Program, raw_ostream &OS,
                       EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto NoPC=xdaScalarRegisterDecoder(Target,"DecodeGPRnopcRegisterClass");
  auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  if (!GPR || !NoPC || !CPSR) PrintFatalError("xda ARM: missing indexed memory register bank");
  std::string Body;
  raw_string_ostream Out(Body);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let cond = (ctx.word >> 28u) & 15u;\nif cond == 15u then { return Outcome.Failure; };\n"
      << "let rn = (ctx.word >> 16u) & 15u;\nlet rt = (ctx.word >> 12u) & 15u;\n"
      << "let is_pre = (ctx.word & 16777216u) != 0u;\n"
      << "let writeback = not is_pre or (ctx.word & 2097152u) != 0u;\n"
      << "let mode = if not writeback then { 0u } else { if is_pre then { 1u } else { 2u } };\n"
      << "let soft_fail = writeback and (rn == 15u or rn == rt);\n"
      << "let store = (ctx.word & 1048576u) == 0u;\nif store then {\n";
  EmitReg(Out,*GPR,"rn","storeback","Outcome.Failure");
  Out << "};\n";
  EmitReg(Out,*GPR,"rt","target","Outcome.Failure");
  Out << "if not store then {\n";
  EmitReg(Out,*GPR,"rn","loadback","Outcome.Failure");
  Out << "};\n";
  EmitReg(Out,*GPR,"rn","base","Outcome.Failure");
  Out << "let negative = ((1u ^ ((ctx.word >> 23u) & 1u)) << 12u) | (mode << 16u);\n"
      << "if (ctx.word & 33554432u) != 0u then {\n";
  EmitReg(Out,*NoPC,"(ctx.word & 15u)","index","Outcome.Failure");
  Out << "let shift = arm_shift_opcode((ctx.word >> 5u) & 3u);\n"
      << "let amount = (ctx.word >> 7u) & 31u;\n"
      << "if shift == " << unsigned(ARM_AM::ror) << "u and amount == 0u then { shift = "
      << unsigned(ARM_AM::rrx) << "u; };\nmi.push_unsigned_field(negative | (shift << 13u) | amount);\n"
      << "} else {\nmi.push_reg(0u);\nmi.push_unsigned_field(negative | "
      << ARM_AM::getAM2Opc(ARM_AM::add,0,ARM_AM::lsl) << "u | (ctx.word & 4095u));\n};\n"
      << "mi.push_unsigned_field(cond);\nmi.push_reg(if cond == 14u then { 0u } else { "
      << CPSR->EnumValue << "u });\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace

namespace {
void EmitArmMode3Types(raw_ostream &OS) {
  OS << "enum Mode3Transfer { PairStore, HalfwordStore, PairLoad, HalfwordLoad, SignedLoad, Unprivileged };\n";
}

void EmitArmMode3Setup(const CodeGenInstruction &I, raw_ostream &OS) {
  if (I.TheDef->getValueAsString("DecoderMethod")!="DecodeAddrMode3Instruction") return;
  auto *Inst=I.TheDef->getValueAsBitsInit("Inst");
  auto Fixed=[&](unsigned Index) {
    auto *Bit=dyn_cast<BitInit>(Inst->getBit(Index));
    if (!Bit) PrintFatalError(I.TheDef->getLoc(),"xda ARM decoder: nonliteral mode 3 selector");
    return Bit->getValue();
  };
  const bool ExtraTransfer=Fixed(6);
  const bool Load=Fixed(20);
  const bool Pair=ExtraTransfer && !Load;
  const bool Store=!Load && (!Pair || Fixed(5));
  const bool Unprivileged=!Fixed(24) && Fixed(21);
  OS << "ctx.mode3 = Mode3Transfer."
     << (Unprivileged?"Unprivileged":Pair?(Store?"PairStore":"PairLoad"):
         Store?"HalfwordStore":ExtraTransfer?"SignedLoad":"HalfwordLoad") << "; ";
}

template <typename EmitRegister>
void EmitArmMode3(CodeGenTarget &Target, unsigned Program, raw_ostream &OS,
                  EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  if (!GPR || !CPSR) PrintFatalError("xda ARM: missing address mode 3 registers");
  std::string Body;
  raw_string_ostream Out(Body);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let cond = (ctx.word >> 28u) & 15u;\nif cond == 15u then { return Outcome.Failure; };\n"
      << "let rn = (ctx.word >> 16u) & 15u;\nlet rt = (ctx.word >> 12u) & 15u;\n"
      << "let rm = ctx.word & 15u;\nlet rt2 = rt + 1u;\n"
      << "let pre = (ctx.word & 16777216u) != 0u;\nlet w = (ctx.word & 2097152u) != 0u;\n"
      << "let wb = not pre or w;\nlet imm = (ctx.word & 4194304u) != 0u;\n"
      << "let high = (ctx.word >> 8u) & 15u;\nlet family = ctx.mode3;\n"
      << "let pair = family == Mode3Transfer.PairStore or family == Mode3Transfer.PairLoad;\n"
      << "let store = family == Mode3Transfer.PairStore or family == Mode3Transfer.HalfwordStore;\n"
      << "let invalid = match family do {\n"
      << "Mode3Transfer.PairStore => { (not pre and w) or (wb and (rn == 15u or rn == rt or rn == rt2)) or (imm and rm == 15u) or rt2 == 15u or (not imm and high != 0u) },\n"
      << "Mode3Transfer.HalfwordStore => { rt == 15u or (wb and (rn == 15u or rn == rt)) or (not imm and rm == 15u) },\n"
      << "Mode3Transfer.PairLoad => { if imm and rn == 15u then { rt2 == 15u } else { (not pre and w) or (not imm and (rt2 == 15u or rm == 15u or rm == rt or rm == rt2 or (wb and rn == 15u))) or (wb and (rn == rt or rn == rt2)) } },\n"
      << "Mode3Transfer.HalfwordLoad => { rt == 15u or (not imm and (rm == 15u or (wb and (rn == 15u or rn == rt)))) },\n"
      << "Mode3Transfer.SignedLoad => { rt == 15u or (imm and rn != 15u and wb and rn == rt) or (not imm and (rm == 15u or (wb and (rn == 15u or rn == rt)))) },\n"
      << "Mode3Transfer.Unprivileged => { false },\n};\n"
      << "let soft_fail = invalid or (pair and (rt & 1u) != 0u);\n"
      << "if wb and store then {\n";
  EmitReg(Out,*GPR,"rn","storeback","Outcome.Failure");
  Out << "};\n";
  EmitReg(Out,*GPR,"rt","target","Outcome.Failure");
  Out << "if pair then {\n";
  EmitReg(Out,*GPR,"rt2","pair","Outcome.Failure");
  Out << "};\nif wb and not store and family != Mode3Transfer.Unprivileged then {\n";
  EmitReg(Out,*GPR,"rn","loadback","Outcome.Failure");
  Out << "};\n";
  EmitReg(Out,*GPR,"rn","base","Outcome.Failure");
  Out << "let sign = ((1u ^ ((ctx.word >> 23u) & 1u)) << 8u);\n"
      << "let mode = if not wb then { 0u } else { if pre then { 1u } else { 2u } };\n"
      << "if imm then { mi.push_reg(0u); } else {\n";
  EmitReg(Out,*GPR,"rm","offset","Outcome.Failure");
  Out << "};\nmi.push_unsigned_field(sign | (mode << 9u) | (if imm then { (high << 4u) | rm } else { 0u }));\n"
      << "mi.push_unsigned_field(cond);\nmi.push_reg(if cond == 14u then { 0u } else { "
      << CPSR->EnumValue << "u });\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace

namespace {
template <typename EmitRegister>
void EmitThumbDoublePreIndex(CodeGenTarget &Target, unsigned Program, bool Load,
                              raw_ostream &OS, EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto Restricted=xdaScalarRegisterDecoder(Target,"DecoderGPRRegisterClass");
  if (!GPR || !Restricted) PrintFatalError("xda ARM: missing Thumb doubleword address registers");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let rn = (ctx.word >> 16u) & 15u;\nlet rt = (ctx.word >> 12u) & 15u;\n"
      << "let rt2 = (ctx.word >> 8u) & 15u;\n"
      << "let wb = (ctx.word & 16777216u) == 0u or (ctx.word & 2097152u) != 0u;\n"
      << "let soft_fail = wb and (rn == rt or rn == rt2)"
      << (Load?" or rt == rt2":"") << ";\n";
  if (!Load) EmitReg(Out,*Restricted,"rn","wb","Outcome.Failure");
  EmitReg(Out,*Restricted,"rt","rt","Outcome.Failure");
  EmitReg(Out,*Restricted,"rt2","rt2","Outcome.Failure");
  if (Load) EmitReg(Out,*Restricted,"rn","wb","Outcome.Failure");
  EmitReg(Out,*GPR,"rn","base","Outcome.Failure");
  Out << "let magnitude = (ctx.word & 255u) << 2u;\n"
      << "mi.push_imm(if (ctx.word & 8388608u) != 0u then { magnitude as U64 } else {"
         " if magnitude == 0u then { 0u64 - 2147483648u64 } else { 0u64 - (magnitude as U64) } });\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace

namespace {
template <typename EmitRegister>
void EmitArmPreIndex(CodeGenTarget &Target, unsigned Program, StringRef Helper,
                       raw_ostream &OS, EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto NoPC=xdaScalarRegisterDecoder(Target,"DecodeGPRnopcRegisterClass");
  const auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  if (!GPR || !NoPC || !CPSR) PrintFatalError("xda ARM: missing pre-index register domains");
  const bool Load=Helper.starts_with("DecodeLDR");
  const bool Unprivileged=Helper=="DecodeLDR";
  const bool Index=Helper.ends_with("Reg") || Unprivileged;
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let cond = (ctx.word >> 28u) & 15u;\nif cond == 15u then { return Outcome.Failure; };\n"
      << "let rn = (ctx.word >> 16u) & 15u;\nlet rt = (ctx.word >> 12u) & 15u;\n"
      << "let soft_fail = rn == rt"
      << (Unprivileged?" or ((ctx.word >> 8u) & 15u) != 0u":" or rn == 15u")
      << (Load && Index && !Unprivileged?" or (ctx.word & 15u) == 15u":"") << ";\n";
  if (!Load) EmitReg(Out,*GPR,"rn","storeback","Outcome.Failure");
  EmitReg(Out,Unprivileged?*NoPC:*GPR,"rt","target","Outcome.Failure");
  if (Load) EmitReg(Out,Unprivileged?*NoPC:*GPR,"rn","loadback","Outcome.Failure");
  EmitReg(Out,*GPR,"rn","base","Outcome.Failure");
  Out << "let add = (ctx.word >> 23u) & 1u;\n";
  if (Index) {
    EmitReg(Out,Unprivileged?*NoPC:*GPR,"(ctx.word & 15u)","offset","Outcome.Failure");
    if (Unprivileged) Out << "mi.push_unsigned_field(add);\n";
    else
      Out << "let shift = arm_shift_opcode((ctx.word >> 5u) & 3u);\n"
          << "let amount = (ctx.word >> 7u) & 31u;\n"
          << "if shift == " << unsigned(ARM_AM::ror) << "u and amount == 0u then { shift = "
          << unsigned(ARM_AM::rrx) << "u; };\n"
          << "mi.push_unsigned_field(((1u ^ add) << 12u) | (shift << 13u) | amount);\n";
  } else {
    Out << "let magnitude = ctx.word & 4095u;\n"
        << "mi.push_imm(if add != 0u then { magnitude as U64 } else {"
           " if magnitude == 0u then { 0u64 - 2147483648u64 } else { 0u64 - (magnitude as U64) } });\n";
  }
  Out << "mi.push_unsigned_field(cond); mi.push_reg(if cond == 14u then { 0u } else { "
      << CPSR->EnumValue << "u });\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace
