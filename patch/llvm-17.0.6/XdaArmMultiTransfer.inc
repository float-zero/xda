// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMDisassembler.cpp: register-list writeback and RFE/SRS overlap.
namespace {
template <typename EmitRegister>
void EmitArmMultiTransfer(CodeGenTarget &Target, unsigned Program, raw_ostream &OS,
                          EmitRegister EmitReg) {
  const auto *CPSR=fixedRegisterRecord(Target,"CPSR");
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  if (!CPSR || !GPR) PrintFatalError("xda ARM: missing multi-transfer register banks");
  const auto Selector=[](const Record &R,unsigned Start,unsigned Width) {
    const auto *Encoding=R.getValueAsBitsInit("Inst");
    unsigned Result=0;
    for (unsigned Bit=0;Bit<Width;++Bit) {
      const auto *Value=dyn_cast<BitInit>(Encoding->getBit(Start+Bit));
      if (!Value) PrintFatalError(R.getLoc(),"xda ARM: variable multi-transfer selector");
      Result|=unsigned(Value->getValue())<<Bit;
    }
    return Result;
  };
  std::map<unsigned,unsigned> Redirect;
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    const auto &R=*I->TheDef;
    if (!R.isSubClassOf("RFEI")) continue;
    if (!Selector(R,21,1)) continue;
    const unsigned Key=Selector(R,23,2);
    if (!Redirect.try_emplace(Key,ID).second)
      PrintFatalError(R.getLoc(),"xda ARM: duplicate exception transfer selector");
  }
  if (Redirect.size()!=4) PrintFatalError("xda ARM: incomplete exception transfer selectors");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let soft_fail = false;\nlet base = (ctx.word >> 16u) & 15u;\n"
      << "let predicate = (ctx.word >> 28u) & 15u;\n"
      << "let user_bank = ((ctx.word >> 22u) & 1u) != 0u;\n"
      << "let load = ((ctx.word >> 20u) & 1u) != 0u;\n"
      << "if predicate == 15u then {\n"
      << "if user_bank or not load then { return Outcome.Failure; };\n"
      << "let indexing = (ctx.word >> 23u) & 3u;\n"
      << "match indexing do {\n";
  const std::array<ARM_AM::AMSubMode,4> Modes{ARM_AM::da,ARM_AM::ia,ARM_AM::db,ARM_AM::ib};
  for (unsigned Index=0;Index<Modes.size();++Index)
    Out << Index << "u => { mi.opcode = " << Redirect.at(Index)
        << "u; mi.push_unsigned_field(" << unsigned(Modes[Index]) << "u); },\n";
  Out << "_ => { return Outcome.Failure; },\n};\n";
  EmitReg(Out,*GPR,"base","exception","Outcome.Failure");
  Out << "return Outcome.Success;\n};\n"
      << "let registers = ctx.word & 65535u;\nif registers == 0u then { return Outcome.Failure; };\n";
  EmitReg(Out,*GPR,"base","writeback","Outcome.Failure");
  Out << "mi.push_reg(regwriteback);\nmi.push_unsigned_field(predicate);\nmi.push_reg(if predicate == 14u then { 0u } else { "
      << CPSR->EnumValue << "u });\n"
      << "soft_fail = load and not user_bank and ((registers >> base) & 1u) != 0u;\n"
      << "let raw = 0u;\nwhile raw < 16u do {\n"
      << "if ((registers >> raw) & 1u) != 0u then {\n";
  EmitReg(Out,*GPR,"raw","member","Outcome.Failure");
  Out << "};\nraw = raw + 1u;\n};\n"
      << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace
