// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#pragma once

namespace {
bool isArmPublicNumeric(const CodeGenInstruction &Instruction) {
  const auto Size=Instruction.TheDef->getValueAsInt("Size");
  return Instruction.Namespace=="ARM" && !Instruction.isPseudo &&
         !Instruction.isCodeGenOnly && !Instruction.AsmString.empty() &&
         (Size==2 || Size==4);
}

enum class ArmUserListWriteback { Ordinary, LoadRequiresPC, StoreReserved };

// ARMAsmParser::validateInstruction applies these constraints to the A32
// user-register variants of the load/store-multiple writeback decoder.
ArmUserListWriteback armUserListWriteback(const CodeGenInstruction &I) {
  if (I.Namespace!="ARM" || !StringRef(I.AsmString).ends_with(" ^"))
    return ArmUserListWriteback::Ordinary;
  if (I.TheDef->getValueAsString("DecoderMethod")!="DecodeMemMultipleWritebackInstruction")
    return ArmUserListWriteback::Ordinary;
  unsigned Base, Writeback, List;
  if (!I.Operands.hasOperandNamed("Rn",Base) ||
      !I.Operands.hasOperandNamed("wb",Writeback) ||
      !I.Operands.hasOperandNamed("regs",List) ||
      I.Operands[List].EncoderMethodNames.empty() ||
      I.Operands[List].EncoderMethodNames.front()!="getRegisterListOpValue" ||
      I.mayLoad==I.mayStore)
    PrintFatalError(I.TheDef->getLoc(),"xda ARM: unexpected user register-list writeback schema");
  return I.mayLoad?ArmUserListWriteback::LoadRequiresPC:ArmUserListWriteback::StoreReserved;
}


bool armRequiresWindowsEnvironment(const Record &R) {
  return llvm::any_of(R.getValueAsListOfDefs("Predicates"),[](const Record *P) {
    return P->getName()=="IsWindows";
  });
}

enum class ArmNumericStage { Matcher, Encoder, Decoder, CanonicalPrinter };

void requireArmNumericCoverage(CodeGenTarget &Target,const std::set<unsigned> &Lowered,
                               ArmNumericStage Stage) {
  StringRef StageName;
  switch (Stage) {
  case ArmNumericStage::Matcher: StageName="matcher"; break;
  case ArmNumericStage::Encoder: StageName="encoder"; break;
  case ArmNumericStage::Decoder: StageName="decoder"; break;
  case ArmNumericStage::CanonicalPrinter: StageName="canonical printer"; break;
  }
  unsigned Missing=0;
  for (auto [Opcode,Instruction]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    if (!isArmPublicNumeric(*Instruction)) continue;
    if (Stage==ArmNumericStage::Matcher &&
        (armRequiresWindowsEnvironment(*Instruction->TheDef) ||
         armUserListWriteback(*Instruction)==ArmUserListWriteback::StoreReserved)) {
      if (Lowered.count(Opcode))
        PrintFatalError(Instruction->TheDef->getLoc(),"xda ARM: excluded assembly form marked reachable");
      continue;
    }
    if (Lowered.count(Opcode)) continue;
    PrintError(Instruction->TheDef->getLoc(),
               "xda ARM numeric " + StageName + " missing for " + Instruction->TheDef->getName());
    ++Missing;
  }
  if (Missing)
    PrintFatalError("xda ARM: " + Twine(Missing) + " public numeric records missing " + StageName);
}
} // namespace
