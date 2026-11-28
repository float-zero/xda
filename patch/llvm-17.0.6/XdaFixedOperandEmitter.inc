// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#include "XdaArmMveCompare.inc"
#include "XdaFixedPrimitiveOperands.inc"
#include "XdaRiscVDecoderPrograms.inc"
#include "XdaArmDecoderPrograms.inc"
#include "XdaArmThumbLoad.inc"
#include "XdaArmNeonMemory.inc"
#include "XdaArmNeonLane.inc"
#include "XdaArmMveMemory.inc"
#include "XdaArmHint.inc"
#include "XdaArmSystemOperand.inc"
#include "XdaArmVfpSystemMemory.inc"
#include "XdaArmWholeTransfers.inc"
#include "XdaArmStatusControl.inc"
#include "XdaArmCoprocessor.inc"
#include "XdaArmIndexedMemory.inc"
#include "XdaArmMultiTransfer.inc"
#include "XdaArmNeonConvert.inc"
#include "XdaArmRegisterTransfers.inc"
#include "XdaArmImmediateRemap.inc"
#include "XdaArmRemainingDecoder.inc"

namespace {
std::string fixedOperandBits(const xda::DecoderOperand &Operand, bool Wide) {
  const char *Suffix = Wide ? "u64" : "u";
  std::string Value = utostr(Operand.InitialValue) + Suffix;
  for (const auto &Field : Operand.Fields) {
    if (Field.Base > 64 || Field.Width > 64 - Field.Base ||
        Field.Offset > 64 || Field.Width > 64 - Field.Offset)
      PrintFatalError("xda fixed decoder: invalid operand placement");
    auto Bits = xdaFixedExtract({Field.Base, Field.Width});
    if (Wide) Bits = "(" + Bits + " as U64)";
    if (Field.Width && Field.Offset)
      Bits = "(" + Bits + " << " + utostr(Field.Offset) + Suffix + ")";
    Value += " | " + Bits;
  }
  return Value;
}

unsigned fixedRequireFeature(XdaFeatures &Features, RecordKeeper &RK, StringRef Name) {
  auto Predicate = Features.require(RK.getDef(Name));
  if (Predicate.size()!=1) PrintFatalError("xda fixed decoder: missing feature predicate " + Name);
  return Predicate.front();
}

std::vector<bool> EmitXdaScalarOperandPrograms(const xda::DecoderModel &Decoder, CodeGenTarget &Target,
                                  XdaFeatures &Features, RecordKeeper &RK, raw_ostream &OS) {
  if (Target.getName()=="ARM") {
    EmitArmBankedDecoder(RK,OS);
    EmitArmStateControlHelpers(Target,Features,RK,OS);
  }
  std::map<std::vector<unsigned>, unsigned> RegisterMaps;
  std::optional<unsigned> RVE, ArmV8, ArmD32, ArmV81M;
  if (Target.getName()=="RISCV") RVE = fixedRequireFeature(Features, RK, "FeatureRVE");
  else {
    ArmV8 = fixedRequireFeature(Features, RK, "HasV8Ops");
    ArmV81M = fixedRequireFeature(Features, RK, "HasV8_1MMainlineOps");
    ArmD32 = fixedRequireFeature(Features, RK, "FeatureD32");
  }
  if (Target.getName()=="ARM") {
    OS << "func arm_shift_opcode(raw:USize):USize {\nmatch raw do {\n";
    for (auto Kind : {ARM_AM::lsl,ARM_AM::lsr,ARM_AM::asr,ARM_AM::ror})
      OS << ARM_AM::getShiftOpcEncoding(Kind) << "u => { " << unsigned(Kind) << "u },\n";
    OS << "_ => { assert(false, 49); 0u },\n}\n};\n";
  }
  auto EmitRegister = [&](raw_ostream &Out, const XdaDecodeRegister &Op,
                          StringRef Value, StringRef Suffix, StringRef Failed) {
    const auto [At, New] = RegisterMaps.try_emplace(Op.Entries, RegisterMaps.size());
    const unsigned MapID = At->second;
    if (New) {
      OS << "func reg_map" << MapID << "(raw:USize):USize {\nmatch raw do {\n";
      for (unsigned Raw = 0; Raw < Op.Entries.size(); ++Raw)
        if (Op.Entries[Raw]) OS << Raw << "u => { " << Op.Entries[Raw] << "u },\n";
      OS << "_ => { 0u },\n}\n};\n";
    }
    if (Op.Gate==XdaRegisterGate::RVReduced)
      Out << "if ctx.predicates.enabled(" << *RVE << "u) and " << Value
          << " >= 16u then { return " << Failed << "; };\n";
    if (Op.Gate==XdaRegisterGate::ArmD32)
      Out << "if not ctx.predicates.enabled(" << *ArmD32 << "u) and " << Value
          << " >= 16u then { return " << Failed << "; };\n";
    if (Op.Gate==XdaRegisterGate::ArmV8SP)
      Out << "if not ctx.predicates.enabled(" << *ArmV8 << "u) and " << Value
          << " == 13u then { soft_fail = true; };\n";
    Out << "let reg" << Suffix << " = reg_map" << MapID << "(" << Value
        << ");\nif reg" << Suffix << " == 0u then { return " << Failed
        << "; };\n";
    if (Op.SoftMask)
      Out << "if (" << Op.SoftMask << "u & (1u << " << Value
          << ")) != 0u then { soft_fail = true; };\n";
    Out << "mi.push_reg(reg" << Suffix << ");\n";
  };
  std::vector<bool> Lowered(Decoder.Programs.size(),true);
  for (unsigned Program = 0; Program < Decoder.Programs.size(); ++Program) {
    ArrayRef<xda::DecoderOperand> Operands = Decoder.Programs[Program];
    if (Target.getName()=="ARM" && Operands.size()==1 && Operands.front().Fields.empty()) {
      const auto Helper=StringRef(Operands.front().Helper);
      if (Helper=="DecodeCPSInstruction" || Helper=="DecodeT2CPSInstruction" || Helper=="DecodeSETPANInstruction") {
        StringRef Route=Helper=="DecodeCPSInstruction"?"decode_arm_cps":
                        Helper=="DecodeT2CPSInstruction"?"decode_thumb_cps":"decode_setpan";
        OS << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome { "
           << Route << "(ctx, mi) };\n";
        continue;
      }
      if (Helper=="DecodeSMLAInstruction" || Helper=="DecodeQADDInstruction" ||
          Helper=="DecodeSwap" || Helper=="DecodeTSTInstruction") {
        EmitArmStatusOverlap(Target,Program,Helper,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeLDRPreImm" || Helper=="DecodeLDRPreReg" ||
          Helper=="DecodeSTRPreImm" || Helper=="DecodeSTRPreReg" || Helper=="DecodeLDR") {
        EmitArmPreIndex(Target,Program,Helper,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeMVEVPNOT" || Helper=="DecodeMveVCTP" ||
          Helper=="DecodeVSHLMaxInstruction" || Helper=="DecodeMVEVADCInstruction" ||
          Helper=="DecodeMVEModImmInstruction") {
        EmitArmMveMisc(Target,Program,Helper,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeMemMultipleWritebackInstruction") {
        EmitArmMultiTransfer(Target,Program,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeVCVTD" || Helper=="DecodeVCVTQ" || Helper=="DecodeVMOVModImmInstruction") {
        unsigned FullFP16=0;
        if (Helper!="DecodeVMOVModImmInstruction") FullFP16=fixedRequireFeature(Features,RK,"FeatureFullFP16");
        EmitArmNeonConvert(Target,Program,Helper,FullFP16,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeDoubleRegLoad" || Helper=="DecodeDoubleRegStore" ||
          Helper=="DecoderForMRRC2AndMCRR2" || Helper=="DecodeVMOVSRR" ||
          Helper=="DecodeVMOVRRS" || Helper=="DecodeMVEVMOVDRegtoQ" || Helper=="DecodeMVEVMOVQtoDReg") {
        EmitArmRegisterTransfer(Target,Program,Helper,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeT2Adr" || Helper=="DecodeT2AddSubSPImm") {
        EmitArmThumbImmediateRemap(Target,Program,Helper,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeMVEOverlappingLongShift") {
        EmitArmMveLongShift(Target,Program,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeTSBInstruction" || Helper=="DecodeMVEVCVTt1fp" ||
          Helper=="DecodeVSCCLRM" || Helper=="DecodeNEONComplexLane64Instruction") {
        EmitArmRemainingProgram(Target,Program,Helper,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeLOLoop") {
        EmitArmLowOverheadLoop(Target,Program,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeForVMRSandVMSR") {
        EmitArmVfpRegisterTransfer(Target,Program,*ArmV8,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeTBLInstruction") {
        EmitArmVectorTable(Target,Program,OS,EmitRegister);
        continue;
      }
      if (auto Compare=xdaMveCompare(Helper)) {
        const auto *VPR=fixedRegisterRecord(Target,"VPR");
        auto Vector=xdaScalarRegisterDecoder(Target,"DecodeMQPRRegisterClass");
        auto Scalar=xdaScalarRegisterDecoder(Target,"DecodeGPRwithZRRegisterClass");
        if (!VPR || !Vector || !Scalar) PrintFatalError("xda ARM decoder: missing MVE compare register banks");
        std::string Text;
        raw_string_ostream Out(Text);
        Out << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
            << "let soft_fail = false;\nmi.push_reg(" << VPR->EnumValue << "u);\n";
        EmitRegister(Out,*Vector,"((ctx.word >> 17u) & 7u)","left","Outcome.Failure");
        if (Compare->Scalar)
          EmitRegister(Out,*Scalar,"(ctx.word & 15u)","scalar","Outcome.Failure");
        else
          EmitRegister(Out,*Vector,"(((ctx.word >> 1u) & 7u) | ((ctx.word >> 1u) & 16u))","vector","Outcome.Failure");
        Out << "let fc = ((ctx.word >> 10u) & 4u) | ((ctx.word >> 7u) & 1u) | "
            << (Compare->Scalar?"((ctx.word >> 4u) & 2u)":"((ctx.word & 1u) << 1u)") << ";\n";
        EmitArmMvePredicate(Out,Compare->Domain,"fc","Outcome.Failure");
        // The post-decoder inserts VPT state into the generated predicate slot.
        Out << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
        OS << Out.str();
        continue;
      }
      if (Helper=="DecodeThumbAddSPReg" || Helper=="DecodeThumbAddSpecialReg" ||
          Helper=="DecodeT2MOVTWInstruction" || Helper=="DecodeArmMOVTWInstruction") {
        EmitArmSpecialIntegerTransfer(Target,Program,Helper,OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeVSTRVLDR_SYSREG<false>" || Helper=="DecodeVSTRVLDR_SYSREG<true>") {
        EmitArmVfpSystemMemory(Target,Program,Helper=="DecodeVSTRVLDR_SYSREG<true>",
            fixedRequireFeature(Features,RK,"HasMVEIntegerOps"),
            fixedRequireFeature(Features,RK,"FeatureVFP2"),OS,EmitRegister);
        continue;
      }
      if (Helper=="DecodeT2LDRDPreInstruction" || Helper=="DecodeT2STRDPreInstruction") {
        EmitThumbDoublePreIndex(Target,Program,Helper=="DecodeT2LDRDPreInstruction",OS,EmitRegister);
        continue;
      }
      if (Operands.front().Helper=="DecodeAddrMode2IdxInstruction") {
        EmitArmMode2Index(Target,Program,OS,EmitRegister);
        continue;
      }
      if (Operands.front().Helper=="DecodeAddrMode3Instruction") {
        EmitArmMode3(Target,Program,OS,EmitRegister);
        continue;
      }
      if (Operands.front().Helper=="DecodeCopMemInstruction") {
        auto *CPSR=fixedRegisterRecord(Target,"CPSR");
        if (!CPSR) PrintFatalError("xda ARM decoder: missing CPSR");
        EmitArmCoprocessorMemory(Target,Program,*ArmV8,*ArmV81M,CPSR->EnumValue,OS,EmitRegister);
        continue;
      }
      if (Operands.front().Helper=="DecodeVMOVModImmInstruction") {
        EmitArmNeonModifiedImmediate(Target,Program,OS,EmitRegister);
        continue;
      }
      if (Operands.front().Helper=="DecodeT2HintSpaceInstruction" ||
          Operands.front().Helper=="DecodeHINTInstruction") {
        const bool Thumb=Operands.front().Helper=="DecodeT2HintSpaceInstruction";
        EmitArmHint(Target,Program,Thumb,fixedRequireFeature(Features,RK,"FeatureRAS"),OS);
        continue;
      }
      if (auto Memory=xdaMveMemory(Operands.front().Helper)) {
        EmitArmMveMemory(Target,*Memory,Program,OS,EmitRegister);
        continue;
      }
      if (auto Lane=xdaNeonLane(Operands.front().Helper)) {
        EmitArmNeonLane(Target,*Lane,Program,OS,EmitRegister);
        continue;
      }
      if (auto Count=xdaNeonDupCount(Operands.front().Helper)) {
        EmitArmNeonMemoryProgram(Target,Count,Program,OS,EmitRegister,true);
        continue;
      }
      if (auto Count=xdaNeonStructureCount(Operands.front().Helper)) {
        EmitArmNeonMemoryProgram(Target,Count,Program,OS,EmitRegister);
        continue;
      }
    }
    if (Target.getName()=="ARM" && Operands.size()==1 && Operands.front().Fields.empty() &&
        Operands.front().Helper=="DecodeIT") {
      // LLVM keeps the terminator bit but normalizes encoded condition-bit
      // replacements to a Then/Else mask for the following instructions.
      OS << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
         << "let condition = (ctx.word >> 4u) & 15u;\nlet mask = ctx.word & 15u;\n"
         << "if mask == 0u then { return Outcome.Failure; };\n"
         << "let invalid = condition == 15u;\nif invalid then { condition = 14u; };\n"
         << "if (condition & 1u) != 0u then {\n"
         << "let terminate = mask & (0u - mask);\nmask = mask ^ ((0u - (terminate << 1u)) & 15u);\n};\n"
         << "mi.push_unsigned_field(condition);\nmi.push_unsigned_field(mask);\n"
         << "if invalid then { Outcome.SoftFail } else { Outcome.Success }\n};\n";
      continue;
    }
    if (Target.getName()=="ARM" && Operands.size()==1 && Operands.front().Fields.empty()) {
      if (auto LoadForm = xdaThumbLoadForm(Operands.front().Helper)) {
        using Form = XdaThumbLoadForm;
        const auto Mode = *LoadForm;
        auto GPR = xdaScalarRegisterDecoder(Target, "DecodeGPRRegisterClass");
        auto Restricted = xdaScalarRegisterDecoder(Target, "DecoderGPRRegisterClass");
        if (!GPR || !Restricted) PrintFatalError("xda ARM load decoder: missing register classes");
        const unsigned V7 = fixedRequireFeature(Features,RK,"HasV7Ops");
        const unsigned MP = fixedRequireFeature(Features,RK,"FeatureMP");
        std::string Body;
        raw_string_ostream Out(Body);
        Out << "let soft_fail = false;\nlet rt = (ctx.word >> 12u) & 15u;\n"
               "let rn = (ctx.word >> 16u) & 15u;\n"
               "let destination = ctx.load.has_destination;\n";
        if (Mode!=Form::Literal)
          Out << "if rn == 15u then {\nif ctx.load.literal == 0u then { return Outcome.Failure; };\n"
                 "mi.opcode = ctx.load.literal;\n";
        Out << "if rt == 15u and destination then {\n"
               "if ctx.load.literal_invalid_pc then { return Outcome.Failure; };\n"
               "if ctx.load.literal_pc != 0u then { mi.opcode = ctx.load.literal_pc; destination = false; };\n"
               "};\nif not destination and ctx.load.literal_v7 and not ctx.predicates.enabled("
            << V7 << "u) then { return Outcome.Failure; };\n"
               "if destination then {\n";
        EmitRegister(Out, *GPR, "rt", "literal", "Outcome.Failure");
        Out << "};\nlet magnitude = ctx.word & 4095u;\n"
               "if ((ctx.word >> 23u) & 1u) != 0u then { mi.push_unsigned_field(magnitude); } else {\n"
               "mi.push_imm(if magnitude == 0u then { 0u64 - 2147483648u64 } else { 0u64 - (magnitude as U64) });\n};\n";
        if (Mode==Form::Literal) {
          Out << "Outcome.Success\n";
        } else {
          Out << "return Outcome.Success;\n};\n";
          if (Mode!=Form::Unprivileged && Mode!=Form::Indexed) {
            Out << "if rt == 15u and destination then {\n"
                   "if ctx.load.pc_invalid then { return Outcome.Failure; };\n"
                   "if ctx.load.pc_result != 0u";
            if (Mode==Form::Offset8)
              Out << " and (not ctx.load.pc_result_mp or ((ctx.word >> 9u) & 1u) == 0u)";
            Out << " then {\n"
                   "if not ctx.predicates.enabled(" << V7 << "u) or (ctx.load.pc_result_mp and "
                   "not ctx.predicates.enabled(" << MP << "u)) then { return Outcome.Failure; };\n"
                   "mi.opcode = ctx.load.pc_result; destination = false;\n};\n};\n";
          }
          if (Mode==Form::Indexed) {
            Out << "let load = (ctx.word & 1048576u) != 0u;\nif not load then {\n";
            EmitRegister(Out, *GPR, "rn", "storeback", "Outcome.Failure");
            Out << "};\n";
            EmitRegister(Out, *GPR, "rt", "indexedtarget", "Outcome.Failure");
            Out << "if load then {\n";
            EmitRegister(Out, *GPR, "rn", "loadback", "Outcome.Failure");
            Out << "};\n";
          } else {
            Out << "if not destination and ((ctx.load.preload_v7 and not ctx.predicates.enabled("
                << V7 << "u)) or (ctx.load.preload_mp and not ctx.predicates.enabled("
                << MP << "u))) then { return Outcome.Failure; };\nif destination then {\n";
            EmitRegister(Out, Mode==Form::Unprivileged ? *Restricted : *GPR,
                         "rt", "target", "Outcome.Failure");
            Out << "};\n";
          }
          EmitRegister(Out, *GPR, "rn", "base", "Outcome.Failure");
          if (Mode==Form::Shifted) {
            EmitRegister(Out, *Restricted, "(ctx.word & 15u)", "index", "Outcome.Failure");
            Out << "mi.push_unsigned_field((ctx.word >> 4u) & 3u);\n";
          } else if (Mode==Form::Offset8 || Mode==Form::Indexed) {
            Out << "let magnitude = ctx.word & 255u;\n"
                   "if ((ctx.word >> 9u) & 1u) != 0u then { mi.push_unsigned_field(magnitude); } else {\n"
                   "mi.push_imm(if magnitude == 0u then { 0u64 - 2147483648u64 } else { 0u64 - (magnitude as U64) });\n};\n";
          } else {
            Out << "mi.push_unsigned_field(ctx.word & " << (Mode==Form::Offset12 ? 4095 : 255) << "u);\n";
          }
          Out << "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }\n";
        }
        OS << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
           << Out.str() << "};\n";
        continue;
      }
    }
    if (Target.getName()=="ARM" && Operands.size()==1 && Operands.front().Fields.empty() &&
        Operands.front().Helper=="DecodeThumb2BCCInstruction") {
      auto *CPSR = fixedRegisterRecord(Target, "CPSR");
      if (!CPSR) PrintFatalError("xda ARM decoder: missing CPSR");
      OS << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
         << "let condition = (ctx.word >> 22u) & 15u;\n"
         << "if condition >= 14u then {\nmatch ctx.word >> 4u do {\n";
      unsigned Barriers = 0;
      for (auto [Index, Candidate] : llvm::enumerate(Target.getInstructionsByEnumValue())) {
        if (Candidate->Operands.size()!=2 ||
            Candidate->TheDef->getValueAsString("DecoderNamespace")!="Thumb2")
          continue;
        const auto *Option = Candidate->Operands[0].Rec;
        if (!Option->getValue("DecoderMethod")) continue;
        auto Helper = Option->getValueAsString("DecoderMethod");
        if (Helper!="DecodeMemBarrierOption" && Helper!="DecodeInstSyncBarrierOption") continue;
        const auto *Inst = Candidate->TheDef->getValueAsBitsInit("Inst");
        unsigned Prefix = 0;
        for (unsigned Bit=4; Bit<32; ++Bit) {
          auto *Value = dyn_cast<BitInit>(Inst->getBit(Bit));
          if (!Value) PrintFatalError(Candidate->TheDef->getLoc(), "xda: variable Thumb barrier prefix");
          Prefix |= unsigned(Value->getValue()) << (Bit-4);
        }
        OS << Prefix << "u => { mi.opcode = " << Index
           << "u; mi.push_unsigned_field(ctx.word & 15u); "
           << (Candidate->isPredicable ? "mi.push_unsigned_field(14u); mi.push_reg(0u); " : "")
           << "Outcome.Success },\n";
        ++Barriers;
      }
      if (Barriers!=3) PrintFatalError("xda ARM decoder: changed Thumb barrier forms");
      OS << "_ => { Outcome.Failure },\n}\n} else {\n"
         << "let offset = ((ctx.word & 2047u) << 1u) | (((ctx.word >> 11u) & 1u) << 19u) | "
            "(((ctx.word >> 13u) & 1u) << 18u) | (((ctx.word >> 16u) & 63u) << 12u) | "
            "(((ctx.word >> 26u) & 1u) << 20u);\n"
         << "mi.push_imm(tables.sign(offset as U64, 21u));\nmi.push_unsigned_field(condition);\n"
         << "mi.push_reg(" << CPSR->EnumValue << "u);\nOutcome.Success\n}\n};\n";
      continue;
    }
    if (Target.getName()=="ARM" && Operands.size()==1 && Operands.front().Fields.empty() &&
        Operands.front().Helper=="DecodeBranchImmInstruction") {
      // LLVM's A32 branch helper redirects condition 0xf to the immediate
      // exchange form. Find its unique encoder operand in the same records.
      std::optional<unsigned> ExchangeOpcode;
      for (auto [Index, Candidate] : llvm::enumerate(Target.getInstructionsByEnumValue())) {
        if (!Candidate->isCall || Candidate->Operands.size()!=1) continue;
        auto *TargetOperand = Candidate->Operands[0].Rec;
        if (!TargetOperand->getValue("EncoderMethod") ||
            TargetOperand->getValueAsString("EncoderMethod")!="getARMBLXTargetOpValue")
          continue;
        if (ExchangeOpcode) PrintFatalError("xda ARM decoder: ambiguous branch exchange target");
        ExchangeOpcode = Index;
      }
      auto *CPSR = fixedRegisterRecord(Target, "CPSR");
      if (!ExchangeOpcode || !CPSR)
        PrintFatalError("xda ARM decoder: missing branch exchange target or CPSR");
      OS << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
         << "let condition = (ctx.word >> 28u) & 15u;\n"
         << "let offset = (ctx.word & 16777215u) << 2u;\n"
         << "if condition == 15u then {\nmi.opcode = " << *ExchangeOpcode << "u;\n"
         << "offset = offset | (((ctx.word >> 24u) & 1u) << 1u);\n"
         << "mi.push_imm(tables.sign(offset as U64, 26u));\nreturn Outcome.Success;\n};\n"
         << "mi.push_imm(tables.sign(offset as U64, 26u));\n"
         << "if ctx.condition == ArmConditionRule.Predicable then {\n"
         << "mi.push_unsigned_field(condition);\nmi.push_reg(if condition == 14u then { 0u } else { "
         << CPSR->EnumValue << "u });\n};\nOutcome.Success\n};\n";
      continue;
    }
    std::optional<std::vector<xda::DecoderOperand>> Expanded;
    StringRef WholeHelper;
    if (Operands.size()==1 && Operands.front().Fields.empty())
      WholeHelper = Operands.front().Helper;
    if (!WholeHelper.empty())
      Expanded = Target.getName()=="ARM" ? xdaArmInstructionProgram(WholeHelper) :
                                           xdaRiscVInstructionProgram(WholeHelper);
    if (Expanded) Operands = *Expanded;
    std::vector<XdaScalarDecode> Plan;
    for (const auto &Operand : Operands) {
      // A helper with no fields consumes the entire instruction and produces
      // an operand sequence. It is not a scalar shape.
      if (!Expanded && Operand.Fields.empty() && !Operand.Helper.empty()) break;
      auto Scalar = xdaScalarDecoder(Target, Operand.Helper);
      if (!Scalar) break;
      if (Plan.empty() && WholeHelper=="DecodeThumbTableBranch")
        std::get<XdaDecodeRegister>(*Scalar).Gate = XdaRegisterGate::ArmV8SP;
      Plan.push_back(std::move(*Scalar));
    }

    if (Plan.size()!=Operands.size()) {
      Lowered[Program]=false;
      OS << "func operand" << Program
         << "(ctx:DecodeContext, mi:model.Mc):Outcome { Outcome.Unimplemented };\n";
      continue;
    }

    std::string Body;
    raw_string_ostream Out(Body);
    const bool CanSoftFail = llvm::any_of(Plan, [](const XdaScalarDecode &Op) {
      auto *Status = std::get_if<XdaDecodeArmStatus>(&Op);
      auto *Register = std::get_if<XdaDecodeRegister>(&Op);
      auto *Address = std::get_if<XdaDecodeArmAddress>(&Op);
      auto *Imm=std::get_if<XdaDecodeImmediate>(&Op);
      auto *System=std::get_if<XdaDecodeArmSystem>(&Op);
      return std::holds_alternative<XdaDecodeArmShift>(Op) ||
             std::holds_alternative<XdaDecodeArmList>(Op) ||
             (Imm && Imm->Kind==XdaImmediateDecode::ArmBitfieldMask) ||
             (System && System->Kind==XdaArmSystem::Mask) ||
             (Status && Status->Kind==XdaArmStatusOperand::Condition) ||
             (Address && (Address->Base.SoftMask ||
                          Address->Form==XdaArmAddressForm::ThumbRegisterShift)) ||
             (Register && (Register->SoftMask || Register->Gate==XdaRegisterGate::ArmV8SP));
    });
    if (CanSoftFail) Out << "let soft_fail = false;\n";
    for (unsigned I = 0; I < Plan.size(); ++I) {
      if (std::holds_alternative<XdaDecodeDeferredPredicate>(Plan[I])) continue;
      const auto &Operand = Operands[I];
      const std::string Value = "op" + utostr(I);
      const StringRef Failed = Operand.Complete ? "Outcome.Failure" : "Outcome.Incomplete";
      const bool Wide = std::holds_alternative<XdaDecodeImmediate>(Plan[I]) ||
                        std::holds_alternative<XdaDecodePlain>(Plan[I]);
      Out << "let " << Value << " = " << fixedOperandBits(Operand, Wide) << ";\n";
      std::visit([&](const auto &Op) {
        using T = std::decay_t<decltype(Op)>;
        if constexpr (std::is_same_v<T, XdaDecodePlain>) {
          Out << "mi.push_imm(" << Value << ");\n";
        } else if constexpr (std::is_same_v<T, XdaDecodeBranchFuture>) {
          if (!Op.AllowZero) Out << "if " << Value << " == 0u then { return " << Failed << "; };\n";
          auto Displacement="(("+Value+" as U64) << 1u64)";
          if (Op.Signed) Displacement="tables.sign("+Displacement+", "+utostr(Op.Width+1)+"u)";
          if (Op.Negate) Displacement="0u64 - "+Displacement;
          Out << "mi.push_imm(" << Displacement << ");\n";
        } else if constexpr (std::is_same_v<T, XdaDecodeBranchAfter>) {
          Out << "mi.push_imm(mi.val(0u) + (2u64 << (" << Value << " as U64)));\n";
        } else if constexpr (std::is_same_v<T, XdaDecodeImmediate>) {
          if (Op.Kind==XdaImmediateDecode::UnsignedNonZero ||
              Op.Kind==XdaImmediateDecode::SignedNonZero)
            Out << "if " << Value << " == 0u64 then { return " << Failed << "; };\n";
          if (Op.Kind==XdaImmediateDecode::ThumbModified)
            Out << Value << " = arm_immediate.decode_thumb(" << Value << ");\n";
          if (Op.Kind==XdaImmediateDecode::WidthComplement)
            Out << Value << " = " << Op.Width << "u64 - " << Value << ";\n";
          if (Op.Kind==XdaImmediateDecode::ThumbShiftControl)
            Out << "if " << Value << " == 32u64 then { return " << Failed << "; };\n";
          if (Op.Kind==XdaImmediateDecode::ZcmpRegisterList)
            Out << "if " << Value << " <= 3u64 then { return " << Failed << "; };\n";
          if (Op.Kind==XdaImmediateDecode::Rounding)
            Out << "if not rounding.valid(" << Value << " as USize) then { return " << Failed << "; };\n";
          if (Op.Kind==XdaImmediateDecode::Signed || Op.Kind==XdaImmediateDecode::SignedNonZero)
            Out << Value << " = tables.sign(" << Value << ", " << Op.Width << "u);\n";
          if (Op.Kind==XdaImmediateDecode::SignedMagnitude7 || Op.Kind==XdaImmediateDecode::SignedMagnitude8) {
            const unsigned Bits=Op.Kind==XdaImmediateDecode::SignedMagnitude7?7:8;
            Out << "let magnitude = (" << Value << " & " << ((1u<<Bits)-1)
                << "u64) << " << Op.Width << "u64;\n"
                << Value << " = if (" << Value << " & " << (1u<<Bits)
                << "u64) != 0u64 then { magnitude } else { if magnitude == 0u64 then { 0u64 - 2147483648u64 }"
                   " else { 0u64 - magnitude } };\n";
          }
          if (Op.Kind==XdaImmediateDecode::NonzeroLongShift)
            Out << "if " << Value << " == 0u64 then { " << Value << " = 32u64; };\n";
          if (Op.Kind==XdaImmediateDecode::ArmBitfieldMask) {
            const auto Top="top"+utostr(I), Low="low"+utostr(I);
            Out << "let " << Top << " = (" << Value << " >> 5u64) & 31u64;\n"
                << "let " << Low << " = " << Value << " & 31u64;\n"
                << "if " << Low << " > " << Top << " then { soft_fail = true; "
                << Low << " = " << Top << "; };\n"
                << Value << " = (~(((1u64 << (" << Top << " + 1u64)) - 1u64) ^ "
                << "((1u64 << " << Low << ") - 1u64))) & 4294967295u64;\n";
          }
          if (Op.Kind==XdaImmediateDecode::SignedLsl1)
            Out << Value << " = tables.sign(" << Value << " << 1u64, " << Op.Width << "u);\n";
          if (Op.Kind==XdaImmediateDecode::UnsignedLsl1)
            Out << Value << " = " << Value << " << 1u64;\n";
          if (Op.Kind==XdaImmediateDecode::UnsignedLsl2)
            Out << Value << " = " << Value << " << 2u64;\n";
          if (Op.Kind==XdaImmediateDecode::ExclusiveUpperBound)
            Out << "if " << Value << " >= " << Op.Width << "u64 then { return " << Failed << "; };\n";
          if (Op.Kind==XdaImmediateDecode::Coprocessor)
            Out << "let bank = " << Value << " & 14u64;\n"
                << "if bank == 10u64 or (ctx.predicates.enabled(" << *ArmV8
                << "u) and bank != 14u64) or (ctx.predicates.enabled(" << *ArmV81M
                << "u) and (bank == 8u64 or bank == 14u64)) then { return " << Failed << "; };\n";
          if (Op.Kind==XdaImmediateDecode::ThumbLongBranch) {
            // LLVM receives S:J1:J2:imm21 from the operand program.
            // Complement J1 and J2 when S is clear, producing S:I1:I2:imm21.
            Out << "if (" << Value << " & 8388608u64) == 0u64 then { "
                << Value << " = " << Value << " ^ 6291456u64; };\n"
                << Value << " = tables.sign(" << Value << " << 1u64, " << Op.Width << "u);\n";
          }
          if (Op.Kind==XdaImmediateDecode::VPTMask) {
            const auto Suffix=utostr(I);
            const auto At="mask_at"+Suffix, Previous="mask_bit"+Suffix, Mask="mask_value"+Suffix;
            Out << "let " << At << " = 4u64;\nlet " << Previous << " = 0u64;\n"
                << "let " << Mask << " = 0u64;\nwhile " << At << " != 0u64 do {\n"
                << At << " = " << At << " - 1u64;\n"
                << Previous << " = " << Previous << " ^ ((" << Value << " >> "
                << At << ") & 1u64);\n" << Mask << " = " << Mask << " | (" << Previous
                << " << " << At << ");\nif (" << Value << " & ((1u64 << " << At
                << ") - 1u64)) == 0u64 then {\n" << Mask << " = " << Mask << " | (1u64 << "
                << At << ");\nbreak;\n};\n};\n" << Value << " = " << Mask << ";\n";
          }
          if (Op.Kind==XdaImmediateDecode::CompressedLui)
            Out << Value << " = tables.sign(" << Value << ", 6u) & 1048575u64;\n";
          Out << "mi.push_imm(" << Value << ");\n";
        } else if constexpr (std::is_same_v<T, XdaDecodePowerTwo>) {
          Out << "if " << Value << " < " << Op.Minimum << "u or " << Value << " > " << Op.Maximum
              << "u then { return " << Failed << "; };\nmi.push_imm(1u64 << (" << Value << " as U64));\n";
        } else if constexpr (std::is_same_v<T, XdaDecodeMveCondition>) {
          EmitArmMvePredicate(Out,Op.Domain,Value,Failed);
        } else if constexpr (std::is_same_v<T, XdaDecodeArmSystem>) {
          if (Op.Kind==XdaArmSystem::Banked) {
            Out << "if not arm_banked_valid(" << Value << " & 63u) then { return " << Failed << "; };\n";
          } else {
            auto Require=[&](StringRef Feature) {
              return "ctx.predicates.enabled("+utostr(fixedRequireFeature(Features,RK,Feature))+"u)";
            };
            const auto M=Require("FeatureMClass"), V7=Require("HasV7Ops");
            const auto V8=Require("HasV8MMainlineOps"), Sec=Require("Feature8MSecExt");
            const auto PAC=Require("FeaturePACBTI"), DSP=Require("FeatureDSP");
            const std::string Low="syslow"+utostr(I);
            Out << "if " << M << " then {\nlet " << Low << " = " << Value << " & 255u;\n"
                << "match " << Low << " do {\n";
            for (unsigned Raw:{0u,1u,2u,3u,5u,6u,7u,8u,9u,16u,20u})
              Out << Raw << "u => { },\n";
            auto EmitRequired=[&](ArrayRef<unsigned> Raw, StringRef Requirement) {
              for (auto Key:Raw)
                Out << Key << "u => { if not (" << Requirement << ") then { return " << Failed << "; }; },\n";
            };
            EmitRequired({17,18,19},V7);
            EmitRequired({0x8a,0x8b,0x91,0x93},V8+" and "+Sec);
            EmitRequired({10,11,0x88,0x89,0x90,0x94,0x98},Sec);
            EmitRequired({0x20,0x21,0x22,0x23,0x24,0x25,0x26,0x27,0xa0,0xa1,0xa2,0xa3,0xa4,0xa5,0xa6,0xa7},PAC);
            Out << "_ => { soft_fail = true; },\n};\n";
            const bool Write=llvm::any_of(Operands[I].Fields,[](const auto &Field) {
              return Field.Offset+Field.Width>8;
            });
            if (Write)
              Out << "let mask = (" << Value << " >> 10u) & 3u;\n"
                  << "if not " << V7 << " then { if mask != 2u then { soft_fail = true; }; }"
                  << " else if mask == 0u or (mask != 2u and " << Low << " > 3u) or (not " << DSP
                  << " and (mask & 1u) != 0u) then { soft_fail = true; };\n";
            Out << "} else if " << Value << " == 0u then { return " << Failed << "; };\n";
          }
          Out << "mi.push_unsigned_field(" << Value << ");\n";
        } else if constexpr (std::is_same_v<T, XdaDecodeArmStatus>) {
          if (Op.Kind==XdaArmStatusOperand::Flags) {
            Out << "mi.push_reg(if " << Value << " != 0u then { "
                << Op.CPSR << "u } else { 0u });\n";
          } else {
            Out << "if " << Value << " == 15u or (" << Value
                << " == 14u and ctx.condition == ArmConditionRule.CompactBranch) then { return "
                << Failed << "; };\n"
                << "if " << Value << " != 14u and ctx.condition == ArmConditionRule.Unconditional then { soft_fail = true; };\n"
                << "mi.push_unsigned_field(" << Value << ");\nmi.push_reg(if " << Value
                << " == 14u then { 0u } else { " << Op.CPSR << "u });\n";
          }
        } else if constexpr (std::is_same_v<T, XdaDecodeVMask>) {
          Out << "if " << Value << " > 1u then { return " << Failed << "; };\n"
              << "mi.push_reg(if " << Value << " == 0u then { " << Op.V0
              << "u } else { 0u });\n";
        } else if constexpr (std::is_same_v<T, XdaDecodeArmShift>) {
          EmitRegister(Out, Op.Register, "(" + Value + " & 15u)", utostr(I)+"a", Failed);
          std::string Kind = "shift_kind" + utostr(I);
          Out << "let " << Kind << " = arm_shift_opcode((" << Value << " >> 5u) & 3u);\n";
          if (Op.Form==XdaArmShiftForm::Register) {
            EmitRegister(Out, Op.Register, "((" + Value + " >> 8u) & 15u)", utostr(I)+"b", Failed);
            Out << "mi.push_unsigned_field(" << Kind << ");\n";
          } else {
            std::string Amount = "shift_amount" + utostr(I);
            Out << "let " << Amount << " = (" << Value << " >> 7u) & 31u;\n"
                << "if " << Kind << " == " << unsigned(ARM_AM::ror) << "u and " << Amount
                << " == 0u then { " << Kind << " = " << unsigned(ARM_AM::rrx) << "u; };\n"
                << "mi.push_unsigned_field(" << Kind << " | (" << Amount << " << 3u));\n";
          }
        } else if constexpr (std::is_same_v<T, XdaDecodeArmList>) {
          using Form = XdaArmListForm;
          const auto Slot = utostr(I);
          const std::string Position = "list_at" + Slot;
          if (Op.Form==Form::Mask) {
            auto WithAPSR=xdaScalarRegisterDecoder(Target, "DecodeCLRMGPRRegisterClass");
            if (!WithAPSR) PrintFatalError("xda ARM decoder: missing CLRM register list class");
            Out << "if " << Value << " == 0u then { return " << Failed << "; };\n"
                << "let " << Position << " = 0u;\nwhile " << Position << " < 16u do {\n"
                << "if (" << Value << " & (1u << " << Position << ")) != 0u then {\n"
                << "if ctx.list_with_apsr then {\n";
            EmitRegister(Out, *WithAPSR, Position, Slot+"apsr", Failed);
            Out << "} else {\n";
            EmitRegister(Out, Op.Register, Position, Slot+"list", Failed);
            Out << "if ctx.list_disjoint and mi.reg(0u) == reg" << Slot
                << "list then { soft_fail = true; };\n};\n};\n"
                << Position << " = " << Position << " + 1u;\n};\n";
          } else {
            const bool Double = Op.Form==Form::DoublePrecision;
            const std::string Count = "list_length" + Slot;
            Out << "let " << Position << " = (" << Value << " >> 8u) & 31u;\n"
                << "let " << Count << " = "
                << (Double ? "(" + Value + " >> 1u) & 127u" : Value + " & 255u")
                << ";\nif " << Count << " == 0u then { " << Count
                << " = 1u; soft_fail = true; };\n";
            if (Double)
              Out << "if " << Count << " > 16u then { "
                  << Count << " = 16u; soft_fail = true; };\n";
            Out << "if " << Position << " + " << Count << " > 32u then { "
                << Count << " = 32u - " << Position << "; soft_fail = true; };\n"
                << "let stop" << Slot << " = " << Position << " + " << Count << ";\n"
                << "while " << Position << " < stop" << Slot << " do {\n";
            EmitRegister(Out, Op.Register, Position, Slot+"list", Failed);
            Out << Position << " = " << Position << " + 1u;\n};\n";
          }
        } else if constexpr (std::is_same_v<T, XdaDecodeArmAddress>) {
          using Address = XdaArmAddressForm;
          const std::string Slot = utostr(I);
          const std::string Base = "base" + Slot;
          auto Field = [&](unsigned Offset, unsigned Width) {
            return "((" + Value + " >> " + utostr(Offset) + "u) & " +
                   utostr((1u << Width) - 1) + "u)";
          };
          unsigned BaseShift = 0;
          switch (Op.Form) {
          case Address::PostIndexedReg:
          case Address::ThumbStack:
            break;
          case Address::ThumbPair:
          case Address::ThumbScaled:
            break;
          case Address::MveRegisterPair:
            BaseShift=3;
            break;
          case Address::ThumbRegisterShift:
            BaseShift=6;
            break;
          case Address::ThumbSigned7:
          case Address::ThumbSigned7Compact:
          case Address::ThumbUnsigned8:
            BaseShift=8;
            break;
          case Address::ArmMode5:
          case Address::ThumbSigned8:
            BaseShift=9;
            break;
          case Address::ArmOffset12:
          case Address::ThumbOffset12:
          case Address::ArmRegisterShift:
            BaseShift=13;
            break;
          }
          const bool Compact = Op.Form==Address::ThumbPair || Op.Form==Address::ThumbScaled ||
                               Op.Form==Address::ThumbSigned7Compact;
          Out << "let " << Base << " = "
              << (Op.Form==Address::ThumbStack ? "13u" : Field(BaseShift, Compact ? 3 : 4))
              << ";\n";
          if (Op.Form==Address::ThumbRegisterShift || Op.Form==Address::ThumbOffset12 ||
              (Op.Form==Address::ThumbSigned8 && Op.Scale==0))
            Out << "if ctx.arm_store and " << Base << " == 15u then { return " << Failed << "; };\n";
          EmitRegister(Out, Op.Base, Base, Slot+"base", Failed);
          if (Op.Form==Address::PostIndexedReg) {
            Out << "mi.push_unsigned_field(" << Field(4,1) << ");\n";
          } else if (Op.Form==Address::ThumbPair) {
            EmitRegister(Out, Op.Base, Field(3,3), Slot+"index", Failed);
          } else if (Op.Form==Address::MveRegisterPair) {
            auto Index = xdaScalarRegisterDecoder(Target,"DecodeMQPRRegisterClass");
            if (!Index) PrintFatalError("xda ARM decoder: missing MVE index register class");
            EmitRegister(Out,*Index,Field(0,3),Slot+"index",Failed);
          } else if (Op.Form==Address::ThumbRegisterShift) {
            auto Index = xdaScalarRegisterDecoder(Target, "DecoderGPRRegisterClass");
            if (!Index) PrintFatalError("xda ARM decoder: missing indexed address register class");
            EmitRegister(Out, *Index, Field(2,4), Slot+"index", Failed);
            Out << "mi.push_unsigned_field(" << Field(0,2) << ");\n";
          } else if (Op.Form==Address::ArmRegisterShift) {
            EmitRegister(Out, Op.Base, Field(0,4), Slot+"index", Failed);
            const auto Shift="index_kind"+Slot, Amount="index_amount"+Slot;
            Out << "let " << Shift << " = arm_shift_opcode(" << Field(5,2) << ");\n"
                << "let " << Amount << " = " << Field(7,5) << ";\n"
                << "if " << Shift << " == " << unsigned(ARM_AM::ror) << "u and " << Amount
                << " == 0u then { " << Shift << " = " << unsigned(ARM_AM::rrx) << "u; };\n"
                << "mi.push_unsigned_field(" << Amount << " | (" << Shift << " << 13u) | ((1u ^ "
                << Field(12,1) << ") << 12u));\n";
          } else if (Op.Form==Address::ThumbStack) {
            Out << "mi.push_unsigned_field(" << Value << ");\n";
          } else if (Op.Form==Address::ThumbScaled) {
            Out << "mi.push_unsigned_field(" << Field(3,5) << ");\n";
          } else if (Op.Form==Address::ThumbOffset12 || Op.Form==Address::ThumbUnsigned8) {
            Out << "mi.push_unsigned_field(" << Field(0,BaseShift==13 ? 12 : 8) << ");\n";
          } else if (Op.Form==Address::ArmMode5) {
            Out << "mi.push_unsigned_field(" << Field(0,8) << " | ((1u ^ " << Field(8,1)
                << ") << 8u));\n";
          } else {
            const unsigned MagnitudeBits = Op.Form==Address::ArmOffset12 ? 12 :
                                           (Op.Form==Address::ThumbSigned7 || Op.Form==Address::ThumbSigned7Compact) ? 7 : 8;
            const std::string Magnitude = "magnitude" + Slot;
            Out << "let " << Magnitude << " = " << Field(0,MagnitudeBits);
            if (Op.Scale) Out << " << " << Op.Scale << "u";
            Out << ";\nif " << Field(MagnitudeBits,1) << " == 0u";
            if (Op.Form==Address::ThumbSigned8 && Op.Scale==0)
              Out << " and not ctx.arm_positive_offset";
            // Preserve LLVM MC's signed-zero marker inside the raw operand
            // program. Logical ARM addresses carry a typed displacement.
            Out << " then {\nif " << Magnitude << " == 0u then { mi.push_imm("
                << (Op.Form==Address::ArmOffset12 ? "2147483648u64" : "0u64 - 2147483648u64")
                << "); } else { mi.push_imm((0u64 - (" << Magnitude << " as U64))";
            if (Op.Form==Address::ArmOffset12) Out << " & 4294967295u64";
            Out << "); };\n} else { mi.push_unsigned_field(" << Magnitude << "); };\n";
          }
        } else if constexpr (std::is_same_v<T, XdaDecodeRegister>) {
          EmitRegister(Out, Op, Value, utostr(I), Failed);
        }
      }, Plan[I]);
    }
    OS << "func operand" << Program << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
       << Out.str()
       << (CanSoftFail ? "if soft_fail then { Outcome.SoftFail } else { Outcome.Success }"
                       : "Outcome.Success")
       << "\n};\n";
  }
  return Lowered;
}
} // namespace
