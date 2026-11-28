// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMDisassembler.cpp: NEON fixed-point conversion and modified-immediate overlap.
namespace {
std::optional<unsigned> xdaArmNeonSelector(const Record &R,unsigned Start,unsigned Width) {
  const auto *Encoding=R.getValueAsBitsInit("Inst");
  unsigned Result=0;
  for (unsigned Bit=0;Bit<Width;++Bit) {
    const auto *Value=dyn_cast<BitInit>(Encoding->getBit(Start+Bit));
    if (!Value) return {};
    Result|=unsigned(Value->getValue())<<Bit;
  }
  return Result;
}

template <typename EmitRegister>
void EmitArmNeonConvert(CodeGenTarget &Target, unsigned Program, StringRef Helper,
                         unsigned FullFP16, raw_ostream &OS, EmitRegister EmitReg) {
  const bool Q=Helper=="DecodeVCVTQ";
  const bool Convert=Helper!="DecodeVMOVModImmInstruction";
  auto DReg=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
  auto QReg=xdaScalarRegisterDecoder(Target,"DecodeQPRRegisterClass");
  if (!DReg || !QReg) PrintFatalError("xda ARM: missing NEON register classes");

  enum Kind { Float, Bytes, FullWord, Words, InvertedWords };
  std::map<Kind,unsigned> Redirect;
  std::vector<unsigned> TiedDouble,TiedQuad;
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    const auto &R=*I->TheDef;
    if (!R.isSubClassOf("N1ModImm") || I->Operands.size()<2) continue;
    if (I->Operands.size()>2 &&
        I->Operands[2].getTiedRegister()==0) {
      const auto Selector=xdaArmNeonSelector(R,6,1);
      if (!Selector) PrintFatalError(R.getLoc(),"xda ARM: variable NEON tied-immediate register bank");
      (*Selector?TiedQuad:TiedDouble).push_back(ID);
    }
    if (!Convert || xdaArmNeonSelector(R,6,1)!=Q) continue;
    const auto Operand=I->Operands[1].Rec->getName();
    std::optional<Kind> K;
    if (Operand=="nImmVMOVF32") K=Float;
    if (Operand=="nImmSplatI8") K=Bytes;
    if (Operand=="nImmSplatI64") K=FullWord;
    if (Operand=="nImmVMOVI32" && xdaArmNeonSelector(R,5,1)==0) K=Words;
    if (Operand=="nImmVMOVI32" && xdaArmNeonSelector(R,5,1)==1) K=InvertedWords;
    if (K && !Redirect.try_emplace(*K,ID).second)
      PrintFatalError(R.getLoc(),"xda ARM: duplicate NEON modified-immediate selector");
  }

  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let soft_fail = false;\n"
      << "let vd = ((ctx.word >> 12u) & 15u) | ((ctx.word >> 18u) & 16u);\n";
  if (Convert) {
    if (Redirect.size()!=5) PrintFatalError("xda ARM: incomplete NEON modified-immediate overlaps");
    Out << "let conversion = (ctx.word >> 16u) & 63u;\n"
        << "if (conversion & 56u) != 0u then {\n"
        << "if (conversion & 32u) == 0u then { return Outcome.Failure; };\n";
    const auto &Bank=Q?*QReg:*DReg;
    EmitReg(Out,Bank,"vd","convert_result","Outcome.Failure");
    EmitReg(Out,Bank,"((ctx.word & 15u) | ((ctx.word >> 1u) & 16u))",
            "convert_source","Outcome.Failure");
    Out << "mi.push_unsigned_field(64u - conversion);\nreturn Outcome.Success;\n};\n"
        << "let cmode = (ctx.word >> 8u) & 15u;\n"
        << "let inverted = ((ctx.word >> 5u) & 1u) != 0u;\n"
        << "if cmode == 15u then {\nif inverted then { return Outcome.Failure; };\n"
        << "mi.opcode = " << Redirect.at(Float) << "u;\n"
        << "} else if ctx.predicates.enabled(" << FullFP16 << "u) then {\n"
        << "if cmode == 14u then { mi.opcode = if inverted then { "
        << Redirect.at(FullWord) << "u } else { " << Redirect.at(Bytes) << "u }; };\n"
        << "if cmode == 12u or cmode == 13u then { mi.opcode = if inverted then { "
        << Redirect.at(InvertedWords) << "u } else { " << Redirect.at(Words) << "u }; };\n};\n";
  }
  Out << "let quad = ((ctx.word >> 6u) & 1u) != 0u;\nif quad then {\n";
  EmitReg(Out,*QReg,"vd","quad_result","Outcome.Failure");
  Out << "} else {\n";
  EmitReg(Out,*DReg,"vd","double_result","Outcome.Failure");
  Out << "};\nmi.push_unsigned_field((ctx.word & 15u) | ((ctx.word >> 12u) & 112u) | "
      << "((ctx.word >> 17u) & 128u) | (ctx.word & 3840u) | ((ctx.word << 7u) & 4096u));\n";
  auto Tied=[&](const XdaDecodeRegister &Bank,const std::vector<unsigned> &IDs,StringRef Suffix) {
    for (auto ID:IDs) {
      Out << "if mi.opcode == " << ID << "u then {\n";
      EmitReg(Out,Bank,"vd",Suffix,"Outcome.Failure");
      Out << "};\n";
    }
  };
  Tied(*DReg,TiedDouble,"double_tied");
  Tied(*QReg,TiedQuad,"quad_tied");
  Out << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
  OS << Out.str();
}
} // namespace
