// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// NEON structure loads/stores as described by ARMDisassembler.cpp.
// Operand classes and writeback plans are derived from each TableGen record.
namespace {
unsigned xdaNeonStructureCount(StringRef Helper) {
  if (!Helper.consume_front("DecodeVLDST") || !Helper.consume_back("Instruction")) return 0;
  unsigned Count;
  if (Helper.getAsInteger(10,Count) || Count<1 || Count>4) return 0;
  return Count;
}

unsigned xdaNeonDupCount(StringRef Helper) {
  if (!Helper.consume_front("DecodeVLD") || !Helper.consume_back("DupInstruction")) return 0;
  unsigned Count;
  if (Helper.getAsInteger(10,Count) || Count<1 || Count>4) return 0;
  return Count;
}

template <typename EmitRegister>
void EmitArmNeonModifiedImmediate(CodeGenTarget &Target, unsigned Program,
                                  raw_ostream &OS, EmitRegister EmitReg) {
  auto DPR=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
  auto QPR=xdaScalarRegisterDecoder(Target,"DecodeQPRRegisterClass");
  if (!DPR || !QPR) PrintFatalError("xda ARM decoder: missing NEON immediate register bank");
  std::string Body;
  raw_string_ostream Out(Body);
  auto Register=[&](StringRef Suffix) {
    Out << "if q then {\n";
    EmitReg(Out,*QPR,"rd",Suffix.str()+"q","Outcome.Failure");
    Out << "} else {\n";
    EmitReg(Out,*DPR,"rd",Suffix.str()+"d","Outcome.Failure");
    Out << "};\n";
  };
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let rd = ((ctx.word >> 12u) & 15u) | (((ctx.word >> 22u) & 1u) << 4u);\n"
      << "let q = (ctx.word & 64u) != 0u;\n";
  Register("dest");
  Out << "mi.push_unsigned_field((ctx.word & 15u) | (((ctx.word >> 16u) & 7u) << 4u) |"
         " (((ctx.word >> 24u) & 1u) << 7u) | (((ctx.word >> 8u) & 15u) << 8u) |"
         " (((ctx.word >> 5u) & 1u) << 12u));\n";
  Out << "if ctx.operand_tied then {\n";
  Register("tied");
  Out << "};\nOutcome.Success\n};\n";
  OS << Out.str();
}

void EmitArmNeonMemoryTypes(raw_ostream &OS) {
  OS << "enum NeonList { Single, Pair, SpacedPair };\n"
     << "enum NeonWriteback { Absent, Placeholder, Register };\n"
     << "enum NeonOffset { Absent, Register, OptionalRegister };\n"
     << "class NeonMemoryPlan { list:NeonList, writeback:NeonWriteback, offset:NeonOffset };\n"
     << "func no_neon_memory():NeonMemoryPlan { NeonMemoryPlan { list = NeonList.Single,"
        " writeback = NeonWriteback.Absent, offset = NeonOffset.Absent } };\n";
}

void EmitArmNeonMemorySetup(const CodeGenInstruction &I, raw_ostream &OS) {
  auto *D=I.TheDef;
  if (!D->getValue("DecoderMethod")) return;
  const auto Helper=D->getValueAsString("DecoderMethod");
  const unsigned Dup=xdaNeonDupCount(Helper);
  const unsigned Count=Dup?Dup:xdaNeonStructureCount(Helper);
  if (!Count) return;
  StringRef List="Single", WB="Absent", Offset="Absent";
  unsigned Members=0;
  bool Base=false;
  for (const auto &Operand:I.Operands) {
    const auto Kind=Operand.Rec->getName();
    if (Kind.starts_with("addrmode6")) {
      if (Base || Operand.MINumOperands!=2)
        PrintFatalError(D->getLoc(),"xda ARM decoder: unexpected structure memory base");
      Base=true;
    }
    if (Operand.Name=="wb") WB=Count>=3 ? "Register" : "Placeholder";
    if (Operand.Name=="Rm") Offset=Kind=="am6offset" ? "OptionalRegister" : "Register";
    if (Kind=="VecListDPair" || Kind=="VecListDPairAllLanes") List="Pair";
    if (Kind=="VecListDPairSpaced" || Kind=="VecListDPairSpacedAllLanes") List="SpacedPair";
    if (Kind=="DPR" || Kind.starts_with("VecList")) ++Members;
  }
  if (!Base || Members!=(Count>=3?Count:1))
    PrintFatalError(D->getLoc(),"xda ARM decoder: unexpected structure memory operand list");
  OS << "ctx.neon_memory = NeonMemoryPlan { list = NeonList." << List
     << ", writeback = NeonWriteback." << WB << ", offset = NeonOffset." << Offset << " }; ";
}

template <typename EmitRegister>
void EmitArmNeonMemoryProgram(CodeGenTarget &Target, unsigned Count, unsigned Program,
                             raw_ostream &OS, EmitRegister EmitReg, bool Dup=false) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto DPR=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
  auto Pair=xdaScalarRegisterDecoder(Target,"DecodeDPairRegisterClass");
  auto Spaced=xdaRegisterDecodeMap(Target,"DPairSpc",0,XdaRegisterProjection::FirstSubregister);
  if (!GPR || !DPR || !Pair || !Spaced)
    PrintFatalError("xda ARM decoder: missing structure register domain");
  std::string RegCode;
  raw_string_ostream Regs(RegCode);
  Regs << "func neon_registers" << Program << "(ctx:DecodeContext, mi:model.Mc, rd:USize):Outcome {\n"
       << "match ctx.neon_memory.list do {\nNeonList.Single => {\n";
  EmitReg(Regs,*DPR,"rd","initial","Outcome.Failure");
  Regs << "},\nNeonList.Pair => {\n";
  EmitReg(Regs,*Pair,"rd","pair","Outcome.Failure");
  Regs << "},\nNeonList.SpacedPair => {\n";
  EmitReg(Regs,*Spaced,"rd","spaced","Outcome.Failure");
  Regs << "},\n};\n";
  if (Count>=3) {
    Regs << "let stride = ((ctx.word >> " << (Dup?5:8) << "u) & 1u) + 1u;\n";
    for (unsigned Index=1;Index<Count;++Index)
      EmitReg(Regs,*DPR,"((rd + stride * "+utostr(Index)+"u) & 31u)",
              "member"+utostr(Index),"Outcome.Failure");
  }
  Regs << "Outcome.Success\n};\n";
  OS << Regs.str();

  std::string Body;
  raw_string_ostream Out(Body);
  if (Dup) {
    Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
        << "let rd = ((ctx.word >> 12u) & 15u) | (((ctx.word >> 22u) & 1u) << 4u);\n"
        << "let rn = (ctx.word >> 16u) & 15u;\nlet rm = ctx.word & 15u;\n";
    if (Count!=3)
      Out << "let size = (ctx.word >> 6u) & 3u;\nlet align_bit = (ctx.word >> 4u) & 1u;\n";
    switch (Count) {
    case 1:
      Out << "if size == 0u and align_bit != 0u then { return Outcome.Failure; };\n"
             "let align = align_bit << size;\n";
      break;
    case 2:
      Out << "let align = (align_bit * 2u) << size;\n";
      break;
    case 3:
      Out << "let align = 0u;\n";
      break;
    case 4:
      Out << "if size == 3u and align_bit == 0u then { return Outcome.Failure; };\n"
             "let align = if size == 3u then { 16u } else {"
             " if size == 2u then { align_bit * 8u } else { (align_bit * 4u) << size } };\n";
      break;
    }
    Out << "if neon_registers" << Program << "(ctx, mi, rd) != Outcome.Success then { return Outcome.Failure; };\n"
        << "if rm != 15u then {\n";
    if (Count==2) Out << "mi.push_unsigned_field(0u);\n";
    else EmitReg(Out,*GPR,"rn","dupwriteback","Outcome.Failure");
    Out << "};\n";
    EmitReg(Out,*GPR,"rn","dupbase","Outcome.Failure");
    Out << "mi.push_unsigned_field(align);\n";
    if (Count>=3) Out << "if rm == 13u then { mi.push_reg(0u); };\n";
    Out << "if rm != 13u and rm != 15u then {\n";
    EmitReg(Out,*GPR,"rm","dupindex","Outcome.Failure");
    Out << "};\nOutcome.Success\n};\n";
    OS << Out.str();
    return;
  }
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let kind = (ctx.word >> 8u) & 15u;\nlet align = (ctx.word >> 4u) & 3u;\n";
  if (Count==1)
    Out << "if ((kind == 6u or kind == 7u) and (align & 2u) != 0u)"
           " or (kind == 10u and align == 3u) then { return Outcome.Failure; };\n";
  else
    Out << "if ((ctx.word >> 6u) & 3u) == 3u then { return Outcome.Failure; };\n";
  if (Count==2)
    Out << "if (kind == 8u or kind == 9u) and align == 3u then { return Outcome.Failure; };\n";
  if (Count==3) Out << "if (align & 2u) != 0u then { return Outcome.Failure; };\n";
  Out << "let rd = ((ctx.word >> 12u) & 15u) | (((ctx.word >> 22u) & 1u) << 4u);\n"
      << "let rn = (ctx.word >> 16u) & 15u;\nlet rm = ctx.word & 15u;\n"
      << "let load = ((ctx.word >> 21u) & 1u) != 0u;\n"
      << "if load and neon_registers" << Program
      << "(ctx, mi, rd) != Outcome.Success then { return Outcome.Failure; };\n"
      << "match ctx.neon_memory.writeback do {\nNeonWriteback.Absent => { },\n"
      << "NeonWriteback.Placeholder => { if not load and rm == 15u then { return Outcome.Failure; }; mi.push_unsigned_field(0u); },\n"
      << "NeonWriteback.Register => {\n";
  EmitReg(Out,*GPR,"rn","writeback","Outcome.Failure");
  Out << "},\n};\n";
  EmitReg(Out,*GPR,"rn","base","Outcome.Failure");
  Out << "mi.push_unsigned_field(if align == 0u then { 0u } else { 4u << align });\n"
      << "if ctx.neon_memory.offset != NeonOffset.Absent then {\n"
      << "if rm == 13u and ctx.neon_memory.offset == NeonOffset.OptionalRegister then { mi.push_reg(0u); }\n"
      << "else if rm != 15u and rm != 13u then {\n";
  EmitReg(Out,*GPR,"rm","offset","Outcome.Failure");
  Out << "};\n};\n"
      << "if not load and neon_registers" << Program
      << "(ctx, mi, rd) != Outcome.Success then { return Outcome.Failure; };\n"
      << "Outcome.Success\n};\n";
  OS << Out.str();
}
} // namespace
