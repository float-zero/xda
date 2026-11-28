// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
void emitArmConstantFold(raw_ostream &OS, CodeGenTarget &Target, XdaFeatures &Features,
                         const CodeGenInstruction &Source) {
  unsigned Dest, Value, Cond;
  const auto &In=Source.Operands;
  if (!In.hasOperandNamed("immediate",Value) ||
      In[Value].Rec->getName()!="const_pool_asm_imm") return;
  if (!In.hasOperandNamed("Rt",Dest) ||
      (!In.hasOperandNamed("p",Cond) && !In.hasOperandNamed("q",Cond)))
    PrintFatalError(Source.TheDef->getLoc(),"xda ARM: unknown constant-load operand layout");
  const auto &Def=*Source.TheDef;
  const bool Thumb=!Def.isSubClassOf("ARMAsmPseudo");
  auto &Records=Def.getRecords();
  const auto &Instructions=Target.getInstructionsByEnumValue();
  const auto EncodedClass=Thumb?"t2_so_imm":"mod_imm";
  const auto Namespace=Thumb?"Thumb2":"ARM";
  auto Select=[&](StringRef Mnemonic,StringRef Immediate) {
    std::optional<unsigned> Result;
    for (const auto [UID,Target]:llvm::enumerate(Instructions)) {
      const auto &Record=*Target->TheDef;
      const auto Asm=Record.getValueAsString("AsmString");
      unsigned Slot;
      if (Record.getValueAsBit("isPseudo") || Record.getValueAsBit("isCodeGenOnly") ||
          Record.getValueAsString("DecoderNamespace")!=Namespace ||
          Asm.split('$').first!=Mnemonic ||
          !Target->Operands.hasOperandNamed("imm",Slot) ||
          Target->Operands[Slot].Rec->getName()!=Immediate)
        continue;
      if (Result) PrintFatalError(Def.getLoc(),"xda ARM: ambiguous constant-load expansion");
      Result=UID;
    }
    if (!Result) PrintFatalError(Def.getLoc(),"xda ARM: no constant-load expansion");
    return *Result;
  };
  const auto Direct=Select("mov",EncodedClass);
  const auto Inverted=Select("mvn",EncodedClass);
  const auto Wide=Select("movw","imm0_65535_expr");
  const auto *PC=fixedRegisterRecord(Target,"PC"), *SP=fixedRegisterRecord(Target,"SP");
  const auto WideGate=fixedRequireFeature(Features,Records,Thumb?"HasV8MBaselineOps":"HasV6T2Ops");
  const auto Thumb2=Thumb?fixedRequireFeature(Features,Records,"FeatureThumb2"):0;
  const auto DestSlot=In[Dest].MIOperandNo;
  const auto ValueSlot=In[Value].MIOperandNo;
  const auto CondSlot=In[Cond].MIOperandNo;
  OS << "let dest = mi.operands[" << DestSlot << "u];\n"
     << "let constant = mi.val(" << ValueSlot << "u);\n"
     << "let pred = mi.operands[" << CondSlot << "u];\n"
     << "let pred_reg = mi.operands[" << CondSlot+1 << "u];\n"
     << "if mi.reg(" << DestSlot << "u) == " << PC->EnumValue << "u or mi.reg("
     << DestSlot << "u) == " << SP->EnumValue
     << "u then { mi.clear(); return MatchStatus.Unsupported; };\n"
     << "let complemented = (~constant) & 0xffffffffu64;\n"
     << "let positive = arm_imm." << (Thumb?"encode_thumb":"encode_arm") << "(constant);\n"
     << "let negative = arm_imm." << (Thumb?"encode_thumb":"encode_arm") << "(complemented);\n"
     << "mi.clear();\nmi.push(dest);\n";
  const auto Conditional=[&](StringRef Name) {
    OS << "if ";
    if (Thumb) OS << "predicates.enabled(" << Thumb2 << "u) and ";
    OS << Name << " < 4096u64 then {\n";
  };
  Conditional("positive");
  OS << "mi.opcode = " << Direct << "u;\nmi.push_imm(" << (Thumb?"constant":"positive")
     << ");\n} else ";
  Conditional("negative");
  OS << "mi.opcode = " << Inverted << "u;\nmi.push_imm(" << (Thumb?"complemented":"negative")
     << ");\n} else if predicates.enabled(" << WideGate << "u) and constant <= 65535u64 then {\n"
     << "mi.opcode = " << Wide << "u;\nmi.push_imm(constant);\n"
     << "} else { mi.clear(); return MatchStatus.Unsupported; };\n"
     << "mi.push(pred);\nmi.push(pred_reg);\n"
     << "if mi.opcode != " << Wide << "u then { mi.push_reg(0u); };\n";
}
} // namespace
