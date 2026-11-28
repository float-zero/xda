// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Numeric operand encoders from LLVM 17 ARMMCCodeEmitter.cpp. Each lowering
// consumes the physical MC operand slots described by CodeGenInstruction.
namespace {
std::optional<std::string> lowerFixedArmOperand(CodeGenTarget &Target,
    const CGIOperandList::OperandInfo &Descriptor,
    StringRef Method, unsigned First, unsigned FieldWidth, StringRef Output) {
  std::string Code;
  raw_string_ostream OS(Code);
  auto Slot=[&](unsigned Index){return utostr(First+Index)+"u";};
  auto Value=[&](unsigned Index){return "mi.val("+Slot(Index)+")";};
  auto Reg=[&](unsigned Index) {
    auto IndexText=Slot(Index), RawValue="mi.reg("+IndexText+")";
    OS << "if not mi.is_reg(" << IndexText << ") or " << RawValue
       << " >= hw_encoding.len then { return Word.Invalid; };\n";
    return "(hw_encoding["+RawValue+"] as U64)";
  };
  auto Imm=[&](unsigned Index) {
    OS << "if not mi.is_imm(" << Slot(Index) << ") then { return Word.Invalid; };\n";
    return Value(Index);
  };
  auto Assign=[&](StringRef Expression){OS<<"let "<<Output<<" = "<<Expression<<";\n";};
  auto ShiftRight=Method;
  if (ShiftRight.consume_front("getShiftRight") && ShiftRight.consume_back("Imm")) {
    unsigned Width;
    if (ShiftRight.getAsInteger(10,Width) ||
        (Width!=8 && Width!=16 && Width!=32 && Width!=64)) return {};
    auto Amount=Imm(0);
    OS << "if " << Amount << " == 0u64 or " << Amount << " > " << Width
       << "u64 then { return Word.Invalid; };\n";
    Assign(utostr(Width)+"u64 - "+Amount);
  } else if (Method=="getModImmOpValue" || Method=="getHiLoImmOpValue" ||
      Method=="getBranchTargetOpValue") {
    Assign(Imm(0));
  } else if (Method.starts_with("getMVEPairVectorIndexOpValue<")) {
    auto Start=Method.drop_front(StringRef("getMVEPairVectorIndexOpValue<").size());
    unsigned FirstLane;
    if (!Start.consume_back(">") || Start.getAsInteger(10,FirstLane) ||
        (FirstLane!=0 && FirstLane!=2)) return {};
    const auto Lane=Imm(0);
    OS << "if " << Lane << " < " << FirstLane << "u64 or " << Lane
       << " > " << FirstLane+1 << "u64 then { return Word.Invalid; };\n";
    Assign(Lane+" - "+utostr(FirstLane)+"u64");
  } else if (Method=="getPowerTwoOpValue") {
    const auto Value=Imm(0);
    OS << "if " << Value << " == 0u64 or (" << Value << " & (" << Value
       << " - 1u64)) != 0u64 then { return Word.Invalid; };\n";
    Assign("0u64");
    OS << "while (" << Value << " >> " << Output << ") != 1u64 do { "
       << Output << " = " << Output << " + 1u64; };\n";
  } else if (Method=="getAdrLabelOpValue") {
    OS << "if mi.used <= " << Slot(0) << " then { return Word.Invalid; };\n";
    Assign("arm_imm.encode_adr_operand(mi.operands["+Slot(0)+"])");
    OS << "if " << Output << " >= 16384u64 then { return Word.Invalid; };\n";
  } else if (Method=="getMVEShiftImmOpValue") {
    // The record fixes the high lane-size bits and binds only the shift bits.
    if (FieldWidth!=3 && FieldWidth!=4) return {};
    const unsigned Lane=1u<<FieldWidth;
    const auto Amount=Imm(0);
    OS << "if " << Amount << " == 0u64 or " << Amount << " >= " << Lane
       << "u64 then { return Word.Invalid; };\n";
    Assign(utostr(Lane)+"u64 + "+Amount);
  } else if (Method=="getBFAfterTargetOpValue") {
    // LLVM's MC helper derives this bit from the distance to operand zero.
    if (First==0 || FieldWidth!=1) return {};
    const auto After=Imm(0), Difference=Output.str()+"_difference";
    OS << "if not mi.is_imm(0u) then { return Word.Invalid; };\n"
       << "let " << Difference << " = " << After << " - mi.val(0u);\n"
       << "if " << Difference << " != 2u64 and " << Difference
       << " != 4u64 then { return Word.Invalid; };\n";
    Assign(Difference+" >> 2u64");
  } else if (Method=="getNEONVcvtImm32OpValue") {
    const auto Amount=Imm(0);
    OS << "if " << Amount << " == 0u64 or " << Amount << " > 32u64 then { return Word.Invalid; };\n";
    Assign("64u64 - "+Amount);
  } else if (Method.starts_with("getBFTargetOpValue<")) {
    auto Parameters=Method.drop_front(StringRef("getBFTargetOpValue<").size());
    const auto Parts=Parameters.split(',');
    if ((Parts.first!="true" && Parts.first!="false") ||
        !Parts.second.trim().starts_with("ARM::fixup_") || !Parts.second.ends_with(">"))
      return {};
    const auto Target=Imm(0);
    OS << "if (" << Target << " & 1u64) != 0u64 then { return Word.Invalid; };\n";
    Assign((Parts.first=="true" ? "(0u64 - "+Target+")" : Target)+" >> 1u64");
  } else if (Method=="getT2SOImmOpValue") {
    Assign("arm_imm.encode_thumb("+Imm(0)+")");
    OS << "if " << Output << " >= 4096u64 then { return Word.Invalid; };\n";
  } else if (Method=="getRestrictedCondCodeOpValue") {
    const auto ConditionValue=Imm(0);
    OS << "let " << Output << " = match " << ConditionValue << " do {\n";
    for (auto [Condition, Encoding]:{std::pair<ArmCondition,unsigned>{ArmCondition::EQ,0},
         {ArmCondition::HS,0},{ArmCondition::HI,1},{ArmCondition::NE,1},{ArmCondition::GE,4},
         {ArmCondition::LT,5},{ArmCondition::GT,6},{ArmCondition::LE,7}})
      OS << unsigned(Condition) << "u64 => { " << Encoding << "u64 },\n";
    OS << "_ => { return Word.Invalid; },\n};\n";
  } else if (Method=="getCCOutOpValue") {
    auto *CPSR=fixedRegisterRecord(Target,"CPSR");
    if (!CPSR) PrintFatalError("xda ARM encoder: missing CPSR");
    Reg(0);
    Assign("if "+Value(0)+" == "+utostr(CPSR->EnumValue)+"u64 then { 1u64 } else { 0u64 }");
  } else if (Method=="getMveAddrModeRQOpValue") {
    const auto Base=Reg(0), Index=Reg(1);
    OS << "if " << Base << " >= 15u64 or " << Index << " >= 8u64 then { return Word.Invalid; };\n";
    Assign("("+Base+" << 3u64) | "+Index);
  } else if (Method=="getThumbAddrModeRegRegOpValue" || Method=="getT2AddrModeSORegOpValue") {
    auto Base=Reg(0), Index=Reg(1);
    if (Method=="getThumbAddrModeRegRegOpValue")
      Assign("("+Index+" << 3u64) | "+Base);
    else
      Assign("("+Base+" << 6u64) | ("+Index+" << 2u64) | "+Imm(2));
  } else if (Method=="getAddrModeISOpValue" || Method=="getAddrModeThumbSPOpValue" ||
             Method=="getT2AddrModeImm0_1020s4OpValue") {
    auto Base=Reg(0), Offset=Imm(1);
    if (Method=="getAddrModeISOpValue") Assign("(("+Offset+" & 31u64) << 3u64) | "+Base);
    else if (Method=="getAddrModeThumbSPOpValue") {
      OS << "if " << Base << " != 13u64 then { return Word.Invalid; };\n";
      Assign(Offset+" & 255u64");
    } else {
      Assign("("+Base+" << 8u64) | "+Offset);
    }
  } else if (Method=="getAddrModePCOpValue" || Method=="getThumbAdrLabelOpValue") {
    auto Offset=Imm(0);
    if (Method=="getAddrModePCOpValue") Assign(Offset+" >> 2u64");
    else Assign(Offset);
  } else if (Method=="getAddrMode5OpValue" || Method=="getAddrMode5FP16OpValue") {
    auto Base=Reg(0), Offset=Imm(1);
    Assign("("+Base+" << 9u64) | ("+Offset+" ^ 256u64)");
  } else if (Method=="getAddrMode6AddressOpValue" ||
             Method=="getAddrMode6OneLane32AddressOpValue" ||
             Method=="getAddrMode6DupAddressOpValue") {
    const auto Base=Reg(0), Alignment=Imm(1);
    const auto Code=Output.str()+"_alignment";
    OS << "let " << Code << " = match " << Alignment << " do {\n0u => { 0u64 },\n";
    if (Method=="getAddrMode6OneLane32AddressOpValue")
      OS << "2u64 => { 0u64 },\n4u => { 3u64 },\n8u => { 0u64 },\n16u => { 0u64 },\n32u => { 0u64 },\n";
    else {
      OS << "2u64 => { 1u64 },\n4u => { 1u64 },\n8u => { 1u64 },\n";
      if (Method=="getAddrMode6DupAddressOpValue")
        OS << "16u64 => { 3u64 },\n32u => { 0u64 },\n";
      else
        OS << "16u64 => { 2u64 },\n32u => { 3u64 },\n";
    }
    OS << "_ => { return Word.Invalid; },\n};\n";
    Assign(Base+" | ("+Code+" << 4u64)");
  } else if (Method=="getAddrMode6OffsetOpValue") {
    const auto Raw=Reg(0);
    Assign("if "+Value(0)+" == 0u64 then { 13u64 } else { "+Raw+" }");
  } else if (Method=="getPostIdxRegOpValue") {
    auto Offset=Reg(0), Add=Imm(1);
    Assign(Offset+" | ((if "+Add+" != 0u64 then { 1u64 } else { 0u64 }) << 4u64)");
  } else if (Method=="getLdStSORegOpValue" || Method=="getAddrMode2OffsetOpValue") {
    const bool BasePresent=Method=="getLdStSORegOpValue";
    auto Base=BasePresent?Reg(0):"0u64";
    unsigned IndexSlot=BasePresent?1:0;
    auto Index=Reg(IndexSlot), Offset=Imm(IndexSlot+1);
    const auto Shift=Output.str()+"_shift";
    OS << "let " << Shift << " = arm_shift_bits((" << Offset << " >> 13u64) & 7u64);\n";
    const auto EncodedAmount="("+Offset+" & 4095u64)";
    OS << "if " << Value(IndexSlot) << " != 0u64 and (" << Shift << " >= 4u64 or "
       << EncodedAmount << " >= 32u64) then { return Word.Invalid; };\n";
    Assign("(" + Base + " << 13u64) | ((" + Offset + " ^ 4096u64) & 4096u64)"
           " | (if "+Value(IndexSlot)+" == 0u64 then { "+EncodedAmount+" } else { "+
           "(("+EncodedAmount+" << 7u64) | ("+Shift+" << 5u64) | "+Index+")"+
           (BasePresent?"":" | 8192u64")+" })");
  } else if (Method=="getAddrMode3OffsetOpValue" || Method=="getAddrMode3OpValue") {
    const bool BasePresent=Method=="getAddrMode3OpValue";
    auto Base=BasePresent?Reg(0):"0u64";
    unsigned IndexSlot=BasePresent?1:0;
    auto Index=Reg(IndexSlot), Offset=Imm(IndexSlot+1);
    auto Encoded="(if "+Value(IndexSlot)+" == 0u64 then { ("+Offset+" & 255u64) | "+
                 (BasePresent?"8192u64":"512u64")+" } else { "+Index+" })";
    Assign(Encoded+" | (("+Offset+" ^ 256u64) & 256u64) | ("+Base+" << 9u64)");
  } else if (Method=="getAddrModeImm12OpValue" || Method=="getT2AdrLabelOpValue" ||
             Method=="getT2AddrModeImm8s4OpValue" || Method=="getT2AddrModeImm7s4OpValue" ||
             Method=="getT2AddrModeImm8OffsetOpValue" ||
             Method.starts_with("getT2AddrModeImmOpValue<") ||
             Method.starts_with("getT2ScaledImmOpValue<") ||
             Method.starts_with("getMveAddrModeQOpValue<")) {
    unsigned Bits=12, Shift=0;
    bool RegOffset=Method!="getT2AdrLabelOpValue" && Method!="getT2AddrModeImm8OffsetOpValue";
    if (Method=="getT2AddrModeImm8s4OpValue") { Bits=8; Shift=2; }
    if (Method=="getT2AddrModeImm7s4OpValue") { Bits=7; Shift=2; }
    if (Method=="getT2AddrModeImm8OffsetOpValue") Bits=8;
    auto Parameters=Method;
    const bool ScaledImmediate=Parameters.consume_front("getT2ScaledImmOpValue<");
    if (ScaledImmediate) RegOffset=false;
    const bool MveVector=Parameters.consume_front("getMveAddrModeQOpValue<");
    if (MveVector) {
      Bits=7;
      if (!Parameters.consume_back(">") || Parameters.getAsInteger(10,Shift) || (Shift!=2 && Shift!=3))
        return {};
    }
    if (ScaledImmediate || Parameters.consume_front("getT2AddrModeImmOpValue<")) {
      auto Pieces=Parameters.split(',');
      auto Scale=Pieces.second.trim();
      if (!Scale.consume_back(">") || Pieces.first.trim().getAsInteger(10,Bits) ||
          Scale.getAsInteger(10,Shift) || (Bits!=7 && Bits!=8) || Shift>2)
        return {};
    }
    // Literal load records already fix the PC field and expose only an
    // offset in the MC model.
    if (Method=="getAddrModeImm12OpValue" && Descriptor.MINumOperands==1)
      RegOffset=false;
    auto Base=RegOffset?Reg(0):"0u64";
    if (MveVector) OS << "if " << Base << " >= 8u64 then { return Word.Invalid; };\n";
    auto Offset=Imm(RegOffset?1:0);
    const std::string Signed=Output.str()+"_sign", Magnitude=Output.str()+"_mag";
    OS << "let " << Signed << " = " << Offset << " & 4294967295u64;\n"
       << "let " << Magnitude << " = if " << Signed << " < 2147483648u64 then { "
       << Signed << " } else { if " << Signed << " == 2147483648u64 then { 0u64 } "
       << "else { 4294967296u64 - " << Signed << " } };\n";
    if (Shift)
      OS << "if (" << Magnitude << " & " << ((1u<<Shift)-1)
         << "u64) != 0u64 then { return Word.Invalid; };\n";
    OS << "if (" << Magnitude << " >> " << Shift << "u64) >= " << (1u<<Bits)
       << "u64 then { return Word.Invalid; };\n";
    auto Add=Method=="getT2AdrLabelOpValue"?" >= ":" < ";
    Assign("("+Magnitude+" >> "+utostr(Shift)+"u64) | (if "+Signed+Add+"2147483648u64 then { "+
           utostr(1u<<Bits)+"u64 } else { 0u64 }) | ("+Base+" << "+utostr(Bits+1)+"u64)");
  } else if (Method=="getSORegRegOpValue" || Method=="getSORegImmOpValue" ||
             Method=="getT2SORegOpValue") {
    const bool ByRegister=Method=="getSORegRegOpValue";
    auto RM=Reg(0), RS=ByRegister?Reg(1):"0u64";
    auto Shift=Imm(ByRegister?2:1);
    const std::string Selection=Output.str()+"_shift";
    OS << "let " << Selection << " = arm_shift_bits(" << Shift << " & 7u64);\n"
       << "if " << Selection << " >= 4u64 then { return Word.Invalid; };\n";
    if (ByRegister) {
      OS << "if (" << Shift << " >> 3u64) != 0u64 or (" << Shift << " & 7u64) == "
         << unsigned(ARM_AM::rrx) << "u64 then { return Word.Invalid; };\n";
      Assign(RM+" | (if "+Value(1)+" == 0u64 then { 0u64 } else { ("+Selection+" << 5u64) | 16u64 }) | ("+RS+" << 8u64)");
    } else {
      OS << "if (" << Shift << " >> 3u64) >= 32u64 then { return Word.Invalid; };\n";
      Assign(RM+" | ("+Selection+" << 5u64) | (if ("+Shift+" & 7u64) == "+utostr(ARM_AM::rrx)+
             "u64 then { 0u64 } else { ("+Shift+" >> 3u64) << 7u64 })");
    }
  } else if (Method=="getITMaskOpValue" || Method=="getVPTMaskOpValue") {
    auto Mask=Imm(0);
    OS << "if " << Mask << " == 0u64 or " << Mask << " > 15u64 then { return Word.Invalid; };\n";
    if (Method=="getITMaskOpValue") {
      if (!First) return {};
      auto Cond=utostr(First-1)+"u";
      OS << "if not mi.is_imm(" << Cond << ") then { return Word.Invalid; };\n";
      Assign("if (mi.val("+Cond+") & 1u64) == 0u64 then { "+Mask+" } else { "+Mask+
             " ^ ((0u64 - (("+Mask+" & (0u64 - "+Mask+")) << 1u64)) & 15u64) }");
    } else {
      auto Keep="((0u64 - ("+Mask+" & (0u64 - "+Mask+"))) & 15u64)";
      Assign("("+Mask+" ^ ("+Mask+" >> 1u64)) & "+Keep+" | ("+Mask+" & (0u64 - "+Mask+"))");
    }
  } else if (Method=="getRegisterListOpValue") {
    const auto Name=Descriptor.Rec->getName();
    const bool Double=Name=="dpr_reglist" || Name=="fp_dreglist_with_vpr";
    const bool Single=Name=="spr_reglist" || Name=="fp_sreglist_with_vpr";
    const bool VPR=Name=="fp_dreglist_with_vpr" || Name=="fp_sreglist_with_vpr";
    auto Initial=Reg(0);
    if (Double || Single) {
      const std::string Count=Output.str()+"_length";
      OS << "let " << Count << " = (mi.used - " << First << "u) as U64;\n";
      if (VPR) {
        auto *Status=fixedRegisterRecord(Target,"VPR");
        if (!Status) PrintFatalError("xda ARM encoder: missing VPR");
        OS << "if " << Count << " < 2u64 or not mi.is_reg(mi.used - 1u) or "
           << "mi.reg(mi.used - 1u) != " << Status->EnumValue << "u then { return Word.Invalid; };\n"
           << Count << " = " << Count << " - 1u64;\n";
      }
      Assign("(("+Initial+" & 31u64) << 8u64) | ("+Count+(Double?" << 1u64)":" & 255u64)"));
    } else {
      const std::string At=Output.str()+"_at", Encoded=Output.str()+"_reg";
      Assign("0u64");
      OS << "let " << At << " = " << First << "u;\nwhile " << At << " < mi.used do {\n"
         << "if not mi.is_reg(" << At << ") or mi.reg(" << At
         << ") >= hw_encoding.len then { return Word.Invalid; };\n"
         << "let " << Encoded << " = hw_encoding[mi.reg(" << At << ")] as U64;\n"
         << "if " << Encoded << " >= 16u64 then { return Word.Invalid; };\n"
         << Output << " = " << Output << " | (1u64 << " << Encoded << ");\n"
         << At << " = " << At << " + 1u;\n};\n";
    }
  } else if (Method=="getBitfieldInvertedMaskOpValue") {
    auto Mask=Imm(0);
    const std::string Inverted=Output.str()+"_inv", Top=Output.str()+"_top", Low=Output.str()+"_low";
    OS << "let " << Inverted << " = (~" << Mask << ") & 4294967295u64;\n"
       << "if " << Inverted << " == 0u64 then { return Word.Invalid; };\n"
       << "let " << Low << " = 0u64;\nwhile ((" << Inverted << " >> " << Low
       << ") & 1u64) == 0u64 do { " << Low << " = " << Low << " + 1u64; };\n"
       << "let " << Top << " = 31u64;\nwhile ((" << Inverted << " >> " << Top
       << ") & 1u64) == 0u64 do { " << Top << " = " << Top << " - 1u64; };\n";
    Assign(Low+" | ("+Top+" << 5u64)");
  } else {
    return {};
  }
  return Code;
}
void EmitFixedArmEncodingHelpers(raw_ostream &OS) {
  OS << "func arm_shift_bits(raw:U64):U64 {\nmatch raw do {\n";
  for (auto Kind:{ARM_AM::lsl,ARM_AM::lsr,ARM_AM::asr,ARM_AM::ror,ARM_AM::rrx})
    OS << unsigned(Kind) << "u64 => { "
       << ARM_AM::getShiftOpcEncoding(Kind==ARM_AM::rrx?ARM_AM::ror:Kind) << "u64 },\n";
  OS << unsigned(ARM_AM::no_shift) << "u64 => { 0u64 },\n_ => { 4u64 },\n}\n};\n";
}
bool lowerFixedArmPostEncoding(StringRef Method, raw_ostream &OS) {
  if (Method.empty()) return true;
  std::string Transform;
  if (Method=="NEONThumb2DataIPostEncoder")
    Transform="(word & 0xefffffffu) | ((word & 0x01000000u) << 4u) | 0x0f000000u";
  else if (Method=="NEONThumb2LoadStorePostEncoder")
    Transform="(word & 0xf0ffffffu) | 0x09000000u";
  else if (Method=="NEONThumb2DupPostEncoder")
    Transform="(word & 0x00ffffffu) | 0xee000000u";
  else if (Method=="NEONThumb2V8PostEncoder")
    Transform="word | 0x0c000000u";
  else if (Method=="VFPThumb2PostEncoder")
    Transform="(word & 0x0fffffffu) | 0xe0000000u";
  else return false;
  OS << "if thumb then { word = " << Transform << "; };\n";
  return true;
}
} // namespace
