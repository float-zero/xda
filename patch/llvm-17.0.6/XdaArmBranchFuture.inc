// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#pragma once

namespace {
struct ArmFutureBranchOperand {
  unsigned Slot;
  unsigned EncodedWidth;
  bool Signed;
  bool Zero;
};

// DecodeBFLabelOperand expresses both the encoded width and the byte scaling.
std::optional<ArmFutureBranchOperand> armFutureBranchOperand(
    const CGIOperandList::OperandInfo &Operand) {
  const auto *Record=Operand.Rec;
  if (!Record->getValue("DecoderMethod")) return {};
  auto Method=Record->getValueAsString("DecoderMethod");
  if (!Method.consume_front("DecodeBFLabelOperand<") || !Method.consume_back(">"))
    return {};
  SmallVector<StringRef,4> Args;
  Method.split(Args,',');
  unsigned Width;
  if (Args.size()!=4 || (Args[0].trim()!="true" && Args[0].trim()!="false") ||
      Args[1].trim()!="false" || (Args[2].trim()!="true" && Args[2].trim()!="false") ||
      Args[3].trim().getAsInteger(10,Width) || Width==0 || Width>=31)
    PrintFatalError(Record->getLoc(),"xda ARM: invalid branch-future operand schema");
  return ArmFutureBranchOperand{Operand.MIOperandNo,Width,Args[0].trim()=="true",
                               Args[2].trim()=="true"};
}

void emitArmFutureBranchValidation(raw_ostream &OS,const CodeGenInstruction &Instruction,
                                   StringRef Failure) {
  const auto Else=llvm::find_if(Instruction.Operands,[](const auto &Operand) {
    return llvm::is_contained(Operand.EncoderMethodNames,"getBFAfterTargetOpValue");
  });
  if (Else==Instruction.Operands.end()) return;
  bool HasLocation=false;
  for (const auto &Operand:Instruction.Operands) {
    const auto Shape=armFutureBranchOperand(Operand);
    if (!Shape) continue;
    const auto Slot=utostr(Shape->Slot)+"u";
    const auto Value="mi.val("+Slot+")";
    const uint64_t Bound=uint64_t(1)<<(Shape->EncodedWidth+(Shape->Signed?0:1));
    HasLocation|=Shape->Slot==0 && !Shape->Signed && !Shape->Zero;
    OS << "if not mi.is_imm(" << Slot << ") or (" << Value << " & 1u64) != 0u64";
    if (!Shape->Zero) OS << " or " << Value << " == 0u64";
    if (Shape->Signed)
      OS << " or (" << Value << " >= " << Bound << "u64 and " << Value
         << " < (0u64 - " << Bound << "u64))";
    else OS << " or " << Value << " >= " << Bound << "u64";
    OS << " then { " << Failure << " };\n";
  }
  if (!HasLocation) PrintFatalError(Instruction.TheDef->getLoc(),"xda ARM: branch-future location missing");
  const auto After=utostr(Else->MIOperandNo)+"u";
  OS << "let else_delta = mi.val(" << After << ") - mi.val(0u);\n"
     << "if not mi.is_imm(" << After
     << ") or (else_delta != 2u64 and else_delta != 4u64) then { " << Failure << " };\n";
}
} // namespace
