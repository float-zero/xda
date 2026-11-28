// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Shared lane transfer geometry from LLVM 17 ARMDisassembler.cpp.
namespace {
struct XdaNeonLane {
  unsigned Members;
  bool Load;
};
std::optional<XdaNeonLane> xdaNeonLane(StringRef Helper) {
  const bool Load=Helper.consume_front("DecodeVLD");
  if ((!Load && !Helper.consume_front("DecodeVST")) || !Helper.consume_back("LN"))
    return {};
  unsigned Members;
  if (Helper.getAsInteger(10,Members) || Members<1 || Members>4) return {};
  return XdaNeonLane{Members,Load};
}
template <typename EmitRegister>
void EmitArmNeonLane(CodeGenTarget &Target, XdaNeonLane Lane, unsigned Program,
                     raw_ostream &OS, EmitRegister EmitReg) {
  auto GPR=xdaScalarRegisterDecoder(Target,"DecodeGPRRegisterClass");
  auto DPR=xdaScalarRegisterDecoder(Target,"DecodeDPRRegisterClass");
  if (!GPR || !DPR) PrintFatalError("xda ARM decoder: missing lane register bank");
  std::string Body;
  raw_string_ostream Out(Body);
  Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
      << "let size = (ctx.word >> 10u) & 3u;\nif size == 3u then { return Outcome.Failure; };\n"
      << "let rd = ((ctx.word >> 12u) & 15u) | (((ctx.word >> 22u) & 1u) << 4u);\n"
      << "let rn = (ctx.word >> 16u) & 15u;\nlet rm = ctx.word & 15u;\n"
      << "let flags = (ctx.word >> 4u) & 15u;\nlet index = flags >> (size + 1u);\n"
      << "let stride = if size != 0u then { 1u + ((flags >> size) & 1u) } else { 1u };\n";
  switch (Lane.Members) {
  case 1:
    Out << "if (size == 0u and (flags & 1u) != 0u) or (size == 1u and (flags & 2u) != 0u)"
           " or (size == 2u and ((flags & 4u) != 0u or ((flags & 3u) != 0u and (flags & 3u) != 3u)))"
           " then { return Outcome.Failure; };\n"
           "let align = if (flags & 1u) != 0u then { 1u << size } else { 0u };\n";
    break;
  case 2:
    Out << "if size == 2u and (flags & 2u) != 0u then { return Outcome.Failure; };\n"
           "let align = (flags & 1u) << (size + 1u);\n";
    break;
  case 3:
    Out << "if (flags & 1u) != 0u or (size == 2u and (flags & 2u) != 0u)"
           " then { return Outcome.Failure; };\nlet align = 0u;\n";
    break;
  case 4:
    Out << "let mode = flags & 3u;\n"
           "if size == 2u and mode == 3u then { return Outcome.Failure; };\n"
           "let align = if size == 2u then { if mode == 0u then { 0u } else { 4u << mode } }"
           " else { (flags & 1u) << (size + 2u) };\n";
    break;
  }
  auto EmitMembers=[&](StringRef Role) {
    for (unsigned Member=0; Member<Lane.Members; ++Member) {
      const auto Delta=Member ? "rd + "+utostr(Member)+"u * stride" : "rd";
      EmitReg(Out,*DPR,Delta,Role.str()+utostr(Member),"Outcome.Failure");
    }
  };
  if (Lane.Load) EmitMembers("write");
  Out << "if rm != 15u then {\n";
  EmitReg(Out,*GPR,"rn","writeback","Outcome.Failure");
  Out << "};\n";
  EmitReg(Out,*GPR,"rn","base","Outcome.Failure");
  Out << "mi.push_unsigned_field(align);\nif rm == 13u then { mi.push_reg(0u); } else if rm != 15u then {\n";
  EmitReg(Out,*GPR,"rm","indexreg","Outcome.Failure");
  Out << "};\n";
  EmitMembers("read");
  Out << "mi.push_unsigned_field(index);\nOutcome.Success\n};\n";
  OS << Out.str();
}
} // namespace
