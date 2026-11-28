// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// The whole-instruction compressed helpers in RISCVDisassembler.cpp produce
// scalar operand sequences. Expand them before ordinary program lowering.
namespace {
std::optional<std::vector<xda::DecoderOperand>> xdaRiscVInstructionProgram(StringRef Helper) {
  auto Reg = [](unsigned Base, StringRef Method = "DecodeGPRRegisterClass") {
    return xda::DecoderOperand{Method.str(), true, 0, {{Base, 5, 0}}};
  };
  if (Helper=="decodeXTHeadMemPair")
    return std::vector<xda::DecoderOperand>{Reg(7), Reg(20), Reg(15),
                                           {"decodeUImmOperand<2>", true, 0, {{25, 2, 0}}}};
  const xda::DecoderOperand ZeroReg{"DecodeGPRRegisterClass", true, 0, {}};
  const xda::DecoderOperand ZeroImm{"", true, 0, {}};
  auto Immediate = [](StringRef Method) {
    return xda::DecoderOperand{Method.str(), true, 0, {{2, 5, 0}, {12, 1, 5}}};
  };
  switch (rvcBindings(Helper)) {
  case RVCBinding::RdRs1ImmZero:
    return std::vector<xda::DecoderOperand>{Reg(7,"DecodeGPRNoX0RegisterClass"),
                                            Reg(7,"DecodeGPRNoX0RegisterClass"), ZeroImm};
  case RVCBinding::FixedRdSImm:
    return std::vector<xda::DecoderOperand>{ZeroReg, Immediate("decodeSImmOperand<6>")};
  case RVCBinding::FixedRdRs1UImm:
    return std::vector<xda::DecoderOperand>{ZeroReg, ZeroReg, Immediate("decodeUImmOperand<6>")};
  case RVCBinding::FixedRdRs2:
    return std::vector<xda::DecoderOperand>{Reg(7), Reg(2)};
  case RVCBinding::FixedRdRs1Rs2:
    return std::vector<xda::DecoderOperand>{Reg(7), Reg(7), Reg(2)};
  case RVCBinding::Plain:
  case RVCBinding::Missing:
    return {};
  }
  llvm_unreachable("invalid compressed decoder program");
}
} // namespace
