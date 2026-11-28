// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Whole-instruction register transfers from LLVM 17 ARMDisassembler.cpp.
namespace {
template <typename EmitRegister>
void EmitArmRegisterTransfer(CodeGenTarget &Target,unsigned Program,StringRef Helper,
                              raw_ostream &OS, EmitRegister EmitReg) {
  const bool DoubleLoad=Helper=="DecodeDoubleRegLoad";
  const bool Double=DoubleLoad || Helper=="DecodeDoubleRegStore";
  const bool Coprocessor=Helper=="DecoderForMRRC2AndMCRR2";
  const bool VectorRead=Helper=="DecodeMVEVMOVQtoDReg";
  const bool Vector=VectorRead || Helper=="DecodeMVEVMOVDRegtoQ";
  const bool SingleRead=Helper=="DecodeVMOVRRS";
  auto General=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto NoPC=xdaScalarRegisterDecoder(Target,"DecodeGPRnopcRegisterClass");
  auto Float=xdaScalarRegisterDecoder(Target,"DecodeSPRRegisterClass");
  auto Pair=xdaScalarRegisterDecoder(Target,"DecodeGPRPairRegisterClass");
  auto Quad=xdaScalarRegisterDecoder(Target,"DecodeMQPRRegisterClass");
  auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  if (!General || !NoPC || !Float || !Pair || !Quad || !CPSR)
    PrintFatalError("xda ARM: missing register transfer banks");
  std::string Body;
  raw_string_ostream Out(Body);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let hi = (ctx.word >> 16u) & 15u;\nlet lo = (ctx.word >> "
      << (Vector?0:12) << "u) & 15u;\nlet soft_fail = false;\n";
  if (Double) {
    Out << "let pair = (ctx.word >> " << (DoubleLoad?12:0) << "u) & 15u;\n"
        << "soft_fail = hi == 15u" << (DoubleLoad?"":" or lo == hi or lo == pair or lo == pair + 1u") << ";\n";
    if (!DoubleLoad) EmitReg(Out,*NoPC,"lo","status","Outcome.Failure");
    EmitReg(Out,*Pair,"pair","pair","Outcome.Failure");
    EmitReg(Out,*General,"hi","base","Outcome.Failure");
  } else if (Coprocessor) {
    Out << "let cp = (ctx.word >> 8u) & 15u;\n"
        << "if (cp & 14u) == 10u then { return Outcome.Failure; };\n"
        << "soft_fail = lo == hi;\n"
        << "let incoming = ((ctx.word >> 20u) & 1u) != 0u;\n"
        << "if incoming then {\n";
    EmitReg(Out,*NoPC,"lo","incoming_lo","Outcome.Failure");
    EmitReg(Out,*NoPC,"hi","incoming_hi","Outcome.Failure");
    Out << "};\nmi.push_unsigned_field(cp);\nmi.push_unsigned_field((ctx.word >> 4u) & 15u);\n"
        << "if not incoming then {\n";
    EmitReg(Out,*NoPC,"lo","outgoing_lo","Outcome.Failure");
    EmitReg(Out,*NoPC,"hi","outgoing_hi","Outcome.Failure");
    Out << "};\nmi.push_unsigned_field(ctx.word & 15u);\n";
  } else {
    if (Vector) {
      Out << "let bank = ((ctx.word >> 19u) & 8u) | ((ctx.word >> 13u) & 7u);\n";
    } else {
      Out << "let bank = ((ctx.word & 15u) << 1u) | ((ctx.word >> 5u) & 1u);\n"
          << "soft_fail = lo == 15u or hi == 15u or bank == 31u;\n";
    }
    auto EmitBank=[&] {
      if (Vector) {
        EmitReg(Out,*Quad,"bank","vector","Outcome.Failure");
        if (!VectorRead) Out << "mi.push_reg(regvector);\n";
      } else {
        EmitReg(Out,*Float,"bank","single_first","Outcome.Failure");
        EmitReg(Out,*Float,"(bank + 1u)","single_next","Outcome.Failure");
      }
    };
    if (!SingleRead && !VectorRead) EmitBank();
    EmitReg(Out,*General,"lo","low","Outcome.Failure");
    EmitReg(Out,*General,"hi","high","Outcome.Failure");
    if (SingleRead || VectorRead) EmitBank();
    if (Vector)
      Out << "let index = (ctx.word >> 4u) & 1u;\nmi.push_unsigned_field(index + 2u);\nmi.push_unsigned_field(index);\n";
  }
  if (!Coprocessor && !Vector)
    Out << "if not ctx.thumb then {\nlet predicate = ctx.word >> 28u;\n"
        << "if predicate == 15u then { return Outcome.Failure; };\n"
        << "mi.push_unsigned_field(predicate);\nmi.push_reg(if predicate == 14u then { 0u } else { "
        << CPSR->EnumValue << "u });\n};\n";
  Out << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace
