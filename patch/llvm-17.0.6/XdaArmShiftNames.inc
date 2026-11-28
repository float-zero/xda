// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Export ARM_AM's generic shifter names and two-bit encodings, even for
// clients that import only ARM target metadata. No instruction rows live here.
void emitArmShiftNames(raw_ostream &OS) {
  struct Kind { ARM_AM::ShiftOpc Op; const char *Symbol; };
  constexpr Kind Kinds[]={{ARM_AM::lsl,"Lsl"},{ARM_AM::lsr,"Lsr"},
                          {ARM_AM::asr,"Asr"},{ARM_AM::ror,"Ror"}};
  OS<<"# ARM shifter identities from LLVM ARMAddressingModes.h.\n"
      "enum ArmShiftKind { Lsl, Lsr, Asr, Ror, Unknown };\n"
      "impl ArmShiftKind { func name(self):Str { match self do {\n";
  for (const auto &K:Kinds) {
    OS<<"ArmShiftKind."<<K.Symbol<<" => { Str(";
    xsText(OS,ARM_AM::getShiftOpcStr(K.Op));
    OS<<") },\n";
  }
  OS<<"ArmShiftKind.Unknown => { Str(\"?\") },\n} };\n"
      "func encoding(self):USize { match self do {\n";
  for (const auto &K:Kinds)
    OS<<"ArmShiftKind."<<K.Symbol<<" => { "<<ARM_AM::getShiftOpcEncoding(K.Op)<<"u },\n";
  OS<<"ArmShiftKind.Unknown => { 4u },\n} }; };\n"
      "func arm_shift_kind_from_bits(bits:USize):ArmShiftKind { match bits do {\n";
  for (const auto &K:Kinds)
    OS<<ARM_AM::getShiftOpcEncoding(K.Op)<<"u => { ArmShiftKind."<<K.Symbol<<" },\n";
  OS<<"_ => { ArmShiftKind.Unknown },\n} };\n"
      "func arm_shift_kind_by_name(text:StrView):ArmShiftKind {\n";
  for (const auto &K:Kinds) {
    OS<<"if text == "; xsText(OS,ARM_AM::getShiftOpcStr(K.Op));
    OS<<"[..] then { return ArmShiftKind."<<K.Symbol<<"; };\n";
  }
  // ARMAsmParser::tryParseShiftRegister accepts ASL as an alias of LSL.
  OS<<"if text == \"asl\"[..] then { return ArmShiftKind.Lsl; };\n"
      "ArmShiftKind.Unknown };\nfunc arm_rrx():Str { Str(";
  xsText(OS,ARM_AM::getShiftOpcStr(ARM_AM::rrx));
  OS<<") };\nexport { ArmShiftKind, arm_shift_kind_from_bits, arm_shift_kind_by_name, arm_rrx };\n";
}
