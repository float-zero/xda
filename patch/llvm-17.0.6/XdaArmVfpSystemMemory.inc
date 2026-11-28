// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// DecodeVSTRVLDR_SYSREG from LLVM 17 ARMDisassembler.cpp.
namespace {
// Selector values are the LLVM vfp_vstrldr TableGen SysReg encoding.
// Register dependencies on the enclosing multiclass do not name this operand.
enum class VfpSystemSelector : unsigned {
  FPStatus=1, FPStatusFlags=2, VectorPredicate=12, Predicate=13,
  FPContextNonSecure=14, FPContextSecure=15,
};

VfpSystemSelector vfpSystemSelector(const Record &Record) {
  if (!Record.isSubClassOf("vfp_vstrldr"))
    PrintFatalError(Record.getLoc(),"xda ARM: unknown VFP system-memory encoding schema");
  const auto *Bits=Record.getValueAsBitsInit("Inst");
  constexpr unsigned Positions[]={13,14,15,22};
  if (Bits->getNumBits()<=Positions[3])
    PrintFatalError(Record.getLoc(),"xda ARM: VFP system-memory encoding too short");
  unsigned Selector=0;
  for (auto [Index,Position]:llvm::enumerate(Positions)) {
    const auto *Bit=dyn_cast<BitInit>(Bits->getBit(Position));
    if (!Bit) PrintFatalError(Record.getLoc(),"xda ARM: VFP system-register selector is not fixed");
    Selector |= unsigned(Bit->getValue())<<Index;
  }
  return static_cast<VfpSystemSelector>(Selector);
}

void EmitArmVfpSystemMemorySetup(const CodeGenInstruction &I, raw_ostream &OS) {
  if (!I.TheDef->getValueAsString("DecoderMethod").starts_with("DecodeVSTRVLDR_SYSREG<")) return;
  StringRef Role;
  switch (vfpSystemSelector(*I.TheDef)) {
  case VfpSystemSelector::FPStatus:
  case VfpSystemSelector::FPStatusFlags: Role="FPStatus"; break;
  case VfpSystemSelector::Predicate: Role="Predicate"; break;
  case VfpSystemSelector::VectorPredicate:
  case VfpSystemSelector::FPContextNonSecure:
  case VfpSystemSelector::FPContextSecure: Role="Ordinary"; break;
  default: PrintFatalError(I.TheDef->getLoc(),"xda ARM: unknown fixed VFP system-register selector");
  }
  OS << "ctx.system_memory = VfpSystemMemory." << Role << "; ";
}

template <typename EmitRegister>
void EmitArmVfpSystemMemory(CodeGenTarget &Target, unsigned Program, bool Writeback,
                              unsigned MVE, unsigned VFP, raw_ostream &OS, EmitRegister EmitReg) {
  auto Base=xdaScalarRegisterDecoder(Target,"DecodeGPRnopcRegisterClass");
  auto *P0=fixedRegisterRecord(Target,"P0");
  if (!Base || !P0) PrintFatalError("xda ARM: missing VFP system registers");
  std::string Text;
  raw_string_ostream Out(Text);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "if not ctx.diagnose and ctx.system_memory == VfpSystemMemory.FPStatus and not ctx.predicates.enabled(" << MVE
      << "u) and not ctx.predicates.enabled(" << VFP << "u) then { return Outcome.Failure; };\n"
      << "if ctx.system_memory == VfpSystemMemory.Predicate then { mi.push_reg(" << P0->EnumValue << "u); };\n"
      << "let rn = (ctx.word >> 16u) & 15u;\n";
  if (Writeback) EmitReg(Out,*Base,"rn","writeback","Outcome.Failure");
  EmitReg(Out,*Base,"rn","address","Outcome.Failure");
  Out << "let magnitude = (ctx.word & 127u) << 2u;\n"
      << "mi.push_imm(if (ctx.word & 8388608u) != 0u then { magnitude as U64 } else {"
         " if magnitude == 0u then { 0u64 - 2147483648u64 } else { 0u64 - (magnitude as U64) } });\n"
      << "mi.push_unsigned_field(14u);\nmi.push_reg(0u);\nOutcome.Success\n};\n";
  OS << Out.str();
}
} // namespace
