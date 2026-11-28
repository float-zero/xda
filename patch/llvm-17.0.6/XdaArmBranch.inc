// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Relative branches use LLVM's bound target fields and MC operand helper semantics.
bool isArmBranchDecoder(StringRef Decoder) {
  return Decoder=="DecodeBranchImmInstruction" ||
         Decoder=="DecodeT2BInstruction" ||
         Decoder=="DecodeThumb2BCCInstruction";
}

bool armConditionalBranch(StringRef InstDecoder, StringRef Encoder) {
  // These Thumb condition fields reserve AL and NV for other encodings.
  return InstDecoder=="DecodeThumb2BCCInstruction" ||
         Encoder=="getThumbBCCTargetOpValue";
}

bool armBranchSource(RunSource Source) {
  return Source==RunSource::ArmBranch ||
         Source==RunSource::ThumbBranch ||
         Source==RunSource::ThumbLongBranch ||
         Source==RunSource::ThumbExchangeBranch;
}

bool lowerArmBranchOperand(StringRef Encoder, StringRef Decoder,
                           StringRef InstDecoder, RunOp &O) {
  unsigned FieldWidth = 0;
  unsigned Shift = 1;
  bool Signed = true;
  bool DropLowBit = false;
  bool FixedLowBit = false;
  auto Source = RunSource::ThumbBranch;
  if (InstDecoder=="DecodeBranchImmInstruction" && Decoder.empty() &&
      (Encoder=="getARMBranchTargetOpValue" || Encoder=="getARMBLTargetOpValue")) {
    FieldWidth = 24;
    Shift = 2;
    Source = RunSource::ArmBranch;
  } else if (InstDecoder.empty() && Decoder.empty() && Encoder=="getARMBLXTargetOpValue") {
    FieldWidth = 25;
    Source = RunSource::ArmBranch;
  } else if (InstDecoder.empty() && Decoder=="DecodeThumbBROperand" &&
             Encoder=="getThumbBRTargetOpValue") {
    FieldWidth = 11;
  } else if (InstDecoder.empty() && Decoder=="DecodeThumbBCCTargetOperand" &&
             Encoder=="getThumbBCCTargetOpValue") {
    FieldWidth = 8;
  } else if (InstDecoder.empty() && Decoder=="DecodeThumbCmpBROperand" &&
             Encoder=="getThumbCBTargetOpValue") {
    FieldWidth = 6;
    Signed = false;
  } else if (InstDecoder=="DecodeThumb2BCCInstruction" &&
             Decoder=="DecodeT2BROperand" && Encoder=="getBranchTargetOpValue") {
    FieldWidth = 20;
    // This operand's LLVM fields already use byte-offset indices (bits 20:1).
    DropLowBit = true;
  } else if ((InstDecoder=="DecodeT2BInstruction" && Decoder.empty() &&
              Encoder=="getThumbBranchTargetOpValue") ||
             (InstDecoder.empty() && Decoder=="DecodeThumbBLTargetOperand" &&
              Encoder=="getThumbBLTargetOpValue")) {
    FieldWidth = 24;
    Source = RunSource::ThumbLongBranch;
  } else if (InstDecoder.empty() && Decoder=="DecodeThumbBLXOffset" &&
             Encoder=="getThumbBLXTargetOpValue") {
    FieldWidth = 24;
    FixedLowBit = true;
    Source = RunSource::ThumbExchangeBranch;
  } else return false;

  unsigned Bound = 0;
  for (const auto &Bit : O.Bits) {
    if (Bit.second>FieldWidth || (DropLowBit && Bit.second==0)) return false;
    Bound |= 1u << Bit.second;
  }
  unsigned Expected = (1u << FieldWidth) - 1;
  if (DropLowBit) Expected <<= 1;
  if (FixedLowBit) Expected &= ~1u;
  if (Bound!=Expected || O.Bits.size()!=FieldWidth-FixedLowBit) return false;
  if (DropLowBit) for (auto &Bit : O.Bits) --Bit.second;

  O.Source = Source;
  O.Width = FieldWidth + Shift;
  O.Shift = Shift;
  O.Signed = Signed;
  return true;
}
