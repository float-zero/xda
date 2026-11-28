// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#pragma once
// Architectural PC bias and numeric offsets for ARM branch operand encoders.
namespace {
struct ArmBranchAddress {
  StringRef Source;
  unsigned Width, Alignment;
  bool Signed;
};

std::optional<ArmBranchAddress> fixedArmBranchAddress(StringRef Method) {
  if (Method=="getARMBranchTargetOpValue" || Method=="getARMBLTargetOpValue")
    return ArmBranchAddress{"ArmBranch",26,2,true};
  if (Method=="getARMBLXTargetOpValue")
    return ArmBranchAddress{"ArmBranch",26,1,true};
  if (Method=="getThumbBRTargetOpValue")
    return ArmBranchAddress{"ThumbBranch",12,1,true};
  if (Method=="getThumbBCCTargetOpValue")
    return ArmBranchAddress{"ThumbBranch",9,1,true};
  if (Method=="getThumbCBTargetOpValue")
    return ArmBranchAddress{"ThumbBranch",7,1,false};
  if (Method=="getBranchTargetOpValue")
    return ArmBranchAddress{"ThumbLongBranch",21,1,true};
  if (Method=="getThumbBranchTargetOpValue" || Method=="getThumbBLTargetOpValue")
    return ArmBranchAddress{"ThumbLongBranch",25,1,true};
  if (Method=="getThumbBLXTargetOpValue")
    return ArmBranchAddress{"ThumbExchangeBranch",25,2,true};
  return {};
}

std::optional<ArmBranchAddress> fixedArmBranchSlot(const CodeGenInstruction &I,unsigned Slot) {
  if (I.Operands.empty()) return {};
  const auto &Last=I.Operands[I.Operands.size()-1];
  if (Slot>=Last.MIOperandNo+Last.MINumOperands) return {};
  const auto [Index,Part]=I.Operands.getSubOperandNumber(Slot);
  return fixedArmBranchAddress(I.Operands[Index].EncoderMethodNames[Part]);
}
} // namespace
