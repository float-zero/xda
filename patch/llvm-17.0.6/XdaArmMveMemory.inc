// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// MVE pre-index memory decoders from LLVM 17 ARMDisassembler.cpp.
namespace {
enum class XdaMveMemoryBase { LowGPR, GPR, Vector };
struct XdaMveMemory { XdaMveMemoryBase Base; unsigned Shift; };
std::optional<XdaMveMemory> xdaMveMemory(StringRef Helper) {
  if (!Helper.consume_front("DecodeMVE_MEM_")) return {};
  const auto [Mode,Suffix]=Helper.split("_pre<");
  auto Argument=Suffix;
  unsigned Shift;
  if (!Argument.consume_back(">") || Argument.getAsInteger(10,Shift) || Shift>3) return {};
  if (Mode=="1") return XdaMveMemory{XdaMveMemoryBase::LowGPR,Shift};
  if (Mode=="2") return XdaMveMemory{XdaMveMemoryBase::GPR,Shift};
  if (Mode=="3") return XdaMveMemory{XdaMveMemoryBase::Vector,Shift};
  return {};
}

template <typename EmitRegister>
void EmitArmMveMemory(CodeGenTarget &Target, XdaMveMemory Plan, unsigned Program,
                       raw_ostream &OS, EmitRegister EmitReg) {
  auto QPR=xdaScalarRegisterDecoder(Target,"DecodeMQPRRegisterClass");
  auto Base=xdaScalarRegisterDecoder(Target, Plan.Base==XdaMveMemoryBase::LowGPR ?
      "DecodetGPRRegisterClass" : Plan.Base==XdaMveMemoryBase::GPR ?
      "DecoderGPRRegisterClass" : "DecodeMQPRRegisterClass");
  if (!QPR || !Base) PrintFatalError("xda ARM decoder: missing MVE address register bank");
  std::string Body;
  raw_string_ostream Out(Body);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let soft_fail = false;\n"
      << "let base = (ctx.word >> " << (Plan.Base==XdaMveMemoryBase::Vector?17:16) << "u) & "
      << (Plan.Base==XdaMveMemoryBase::GPR?15:7) << "u;\n";
  EmitReg(Out,*Base,"base","wb","Outcome.Failure");
  EmitReg(Out,*QPR,"((ctx.word >> 13u) & 7u)","value","Outcome.Failure");
  EmitReg(Out,*Base,"base","addr","Outcome.Failure");
  Out << "let magnitude = (ctx.word & 127u) << " << Plan.Shift << "u;\n"
      << "mi.push_imm(if (ctx.word & 8388608u) != 0u then { magnitude as U64 } else {"
         " if magnitude == 0u then { 0u64 - 2147483648u64 } else { 0u64 - (magnitude as U64) } });\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace
