// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Numeric operand printers from LLVM 17 ARMInstPrinter.cpp and the finite
// barrier option spellings from ARMBaseInfo.h (ARM_MB/ISB/TSB).
namespace {
void EmitArmScalarPrinterHelpers(RecordKeeper &RK, XdaFeatures &Features, raw_ostream &OS) {
  EmitArmSystemPrinter(RK,Features,OS);
  OS << "func print_adr_displacement(out:strbuf.StrBuf, operand:op.Value) {\n"
     << "let displacement = match operand do {\n"
     << "op.Value.ArmDisplacement(value) => { value },\n"
     // LLVM's flattened ADR operand uses INT32_MIN for its negative-zero
     // spelling. XDA's matcher uses the typed variant for real displacements.
     << "op.Value.Immediate(payload) => {\nlet value = payload.bits;\n"
     << "if (value & 0xffffffffu64) == 0x80000000u64 then { op.arm_subtract(0u64) }\n"
     << "else { arm_imm.adr_displacement(value, false) }\n},\n"
     << "_ => { return; },\n};\n"
     << "match displacement do {\n"
     << "op.ArmDisplacement.Add(value) => { out.push_str(\"#\"); numbers.write_unsigned(out, value.bits); },\n"
     << "op.ArmDisplacement.Subtract(value) => { out.push_str(\"#-\"); numbers.write_unsigned(out, value.bits); },\n"
     << "};\n};\n";
  // ARMBaseInfo.h ARM_PROC helpers, kept independent of generated ARMGen*.inc.
  const std::vector<std::string> IModSymbols{"Omitted","Reserved","Enable","Disable"};
  emitNamedEnum(OS,"CPSInterruptMode",{"","","ie","id"},"",&IModSymbols);
  constexpr std::pair<unsigned,char> IFlagSpellings[]={{4,'a'},{2,'i'},{1,'f'}};
  std::vector<std::string> Flags;
  for (unsigned Raw=0; Raw<8; ++Raw) {
    std::string Text;
    for (auto [Bit,Name]:IFlagSpellings)
      if (Raw & Bit) Text+=Name;
    Flags.push_back(Raw?std::move(Text):"none");
  }
  emitNamedEnum(OS,"CPSInterruptFlags",Flags,"");
  emitNamedEnum(OS,"ArmEndian",{"le","be"},"");
  auto Hex=[](unsigned Id){return "#0x"+StringRef(utohexstr(Id)).lower();};
  const std::vector<std::string> MemV8{
      Hex(0),"oshld","oshst","osh",Hex(4),"nshld","nshst","nsh",
      Hex(8),"ishld","ishst","ish",Hex(12),"ld","st","sy"};
  auto MemClassic=MemV8;
  for (unsigned Id:{1u,5u,9u,13u}) MemClassic[Id]=Hex(Id);
  std::vector<std::string> Instruction, Symbols;
  for (unsigned Id=0;Id<16;++Id) {
    Instruction.push_back(Id==15?"sy":Hex(Id));
    Symbols.push_back("Option"+utostr(Id));
  }
  emitNamedEnum(OS,"MemBarrier",MemClassic,"",&Symbols);
  emitNamedEnum(OS,"MemBarrierV8",MemV8,"",&Symbols);
  emitNamedEnum(OS,"InstructionBarrier",Instruction,"",&Symbols);
  emitNamedEnum(OS,"TraceBarrier",{"csync"},"");
  OS << "func print_mem_barrier(out:strbuf.StrBuf, predicates:features.PredicateCache, raw:USize) {\n"
     << "if predicates.enabled(" << fixedRequireFeature(Features,RK,"HasV8Ops")
     << "u) then { out.push_str(membarrierv8_from_id(raw).name()[..]); } else {"
        " out.push_str(membarrier_from_id(raw).name()[..]); };\n};\n";

  std::vector<std::string> Values, FloatSymbols;
  for (unsigned Id=0;Id<256;++Id) {
    std::string Text;
    raw_string_ostream Value(Text);
    Value << '#' << double(ARM_AM::getFPImmFloat(Id));
    Values.push_back(Value.str());
    FloatSymbols.push_back("Encoded"+utostr(Id));
  }
  emitNamedEnum(OS,"FloatOperand",Values,"",&FloatSymbols);
  OS << "func print_arm_modified(out:strbuf.StrBuf, raw:U64, unsigned_value:Bool) {\n"
     << "let value = arm_imm.decode_arm(raw);\nout.push_str(\"#\");\n"
     << "if arm_imm.encode_arm(value) != raw then {\n"
     << "numbers.write_unsigned(out, raw & 255u64);\nout.push_str(\", #\"); numbers.write_unsigned(out, (raw >> 8u64) * 2u64);\n"
     << "} else if unsigned_value then { numbers.write_unsigned(out, value & 4294967295u64); } else {\n"
     << "numbers.write_signed(out, value);\n};\n};\n"
     << "func print_amount(out:strbuf.StrBuf, raw:USize) { out.push_str(\"#\"); out.push_usize(raw); };\n"
     << "func print_shift_amount(out:strbuf.StrBuf, kind:local_features.ArmShiftKind, amount:USize) {\n"
     << "if amount == 0u then { return; };\nout.push_str(\", \"); out.push_str(kind.name()[..]);"
        " out.push_str(\" \"); print_amount(out, amount);\n};\n"
     << "func vector_modified(raw:U64):U64 {\n"
     << "let mode = (raw >> 8u64) & 31u64;\nlet byte = raw & 255u64;\n"
     << "if mode == 14u64 then { return byte; };\n"
     << "if (mode & 12u64) == 8u64 or (mode & 8u64) == 0u64 then { return byte << ((mode & 6u64) * 4u64); };\n"
     << "if (mode & 14u64) == 12u64 then { let n = 1u64 + (mode & 1u64);"
        " return (byte << (8u64 * n)) | (65535u64 >> (8u64 * (2u64 - n))); };\n"
     << "if mode == 30u64 then {\nlet value = 0u64;\nlet i = 0u64;\nwhile i < 8u64 do {\n"
     << "if (byte & (1u64 << i)) != 0u64 then { value = value | (255u64 << (8u64 * i)); };\n"
     << "i = i + 1u64;\n};\nreturn value;\n};\nassert(false, 49); 0u64\n};\n";
}

std::optional<std::pair<std::string,unsigned>> lowerArmScalarPrinter(const CodeGenInstruction &I,
    StringRef Method, unsigned Index, unsigned PC) {
  const auto Slot=utostr(Index)+"u";
  const std::string Imm="mi.val("+Slot+")";
  const std::string Value="("+Imm+" as USize)";
  auto Print=[&](std::string Code) -> std::optional<std::pair<std::string,unsigned>> {
    return {{std::move(Code)+";\n",1}};
  };
  if (Method=="printMemBOption") return Print("print_mem_barrier(out, predicates, "+Value+")");
  if (Method=="printInstSyncBOption") return Print("out.push_str(instructionbarrier_from_id("+Value+").name()[..])");
  if (Method=="printTraceSyncBOption") return Print("out.push_str(tracebarrier_from_id("+Value+").name()[..])");
  if (Method=="printFPImmOperand") return Print("out.push_str(floatoperand_from_id("+Value+" & 255u).name()[..])");
  if (Method=="printMveSaturateOp")
    return Print("out.push_str(\"#\"); out.push_usize(if "+Value+" == 1u then { 48u } else { 64u })");
  if (Method=="printVMOVModImmOperand")
    return Print("out.push_str(\"#0x\"); numbers.write_hex(out, vector_modified("+Imm+"))");
  auto LabelScale=Method;
  if (LabelScale.consume_front("printAdrLabelOperand<") && LabelScale.consume_back(">")) {
    unsigned Shift;
    if (LabelScale.getAsInteger(10,Shift) || Shift>2) return {};
    if (I.Operands.size()) {
      const auto &Last=I.Operands[I.Operands.size()-1];
      if (Index<Last.MIOperandNo+Last.MINumOperands) {
        const auto [Operand,Part]=I.Operands.getSubOperandNumber(Index);
        if (Operand>=I.Operands.size() || Part>=I.Operands[Operand].EncoderMethodNames.size())
          return {};
        if (I.Operands[Operand].EncoderMethodNames[Part]=="getAdrLabelOpValue") {
          if (Shift!=0) return {};
          return Print("print_adr_displacement(out, mi.operands["+Slot+"])");
        }
      }
    }
    return Print("let address_offset = ("+Imm+" << "+utostr(Shift)+"u64) & 4294967295u64;"
                 " if address_offset >= 2147483648u64 then { out.push_str(\"#-\");"
                 " numbers.write_unsigned(out, if address_offset == 2147483648u64 then { 0u64 } else { 4294967296u64 - address_offset }); }"
                 " else { out.push_str(\"#\"); numbers.write_unsigned(out, address_offset); }");
  }
  if (Method=="printBitfieldInvMaskImmOperand")
    return Print("let bits = (~"+Value+") & 4294967295u; let low = 0u; "
                 "while low < 32u and (bits & (1u << low)) == 0u do { low = low + 1u; }; "
                 "let top = low; while top < 32u and (bits & (1u << top)) != 0u do { top = top + 1u; }; "
                 "print_amount(out, low); out.push_str(\", \"); print_amount(out, top - low)");
  if (Method=="printVectorIndex")
    return Print("out.push_str(\"[\"); out.push_usize("+Value+"); out.push_str(\"]\")");
  if (Method=="printSetendOperand")
    return Print("out.push_str(armendian_from_id("+Value+").name()[..])");
  if (Method=="printCPSIMod")
    return Print("out.push_str(cpsinterruptmode_from_id("+Value+").name()[..])");
  if (Method=="printCPSIFlag")
    return Print("out.push_str(cpsinterruptflags_from_id("+Value+").name()[..])");
  auto MethodArguments=Method;
  if (MethodArguments.consume_front("printComplexRotationOp<") && MethodArguments.consume_back(">")) {
    auto [AngleText,RemainderText]=MethodArguments.split(',');
    unsigned Angle,Remainder;
    if (AngleText.trim().getAsInteger(10,Angle) || RemainderText.trim().getAsInteger(10,Remainder)) return {};
    return Print("print_amount(out, "+Value+" * "+utostr(Angle)+"u + "+utostr(Remainder)+"u)");
  }
  if (Method=="printNoHashImmediate")
    return Print("numbers.write_signed(out, "+Imm+")");
  if (Method=="printPImmediate" || Method=="printCImmediate")
    return Print(std::string("out.push_str(\"")+(Method=="printPImmediate"?"p":"c")+
                 "\"); out.push_usize("+Value+")");
  if (Method=="printCoprocOptionImm")
    return Print("out.push_str(\"{\"); out.push_usize("+Value+"); out.push_str(\"}\")");
  if (Method=="printPostIdxImm8Operand" || Method=="printPostIdxImm8s4Operand")
    return Print("out.push_str(if ("+Value+" & 256u) == 0u then { \"#-\" } else { \"#\" });"
                 " out.push_usize(("+Value+" & 255u)"+(Method=="printPostIdxImm8s4Operand"?" * 4u":"")+")");
  if (Method=="printMSRMaskOperand") {
    const bool Write=I.TheDef->getValueAsDag("OutOperandList")->getNumArgs()==0;
    return Print("print_msr_mask(out, "+Value+", "+(Write?"true":"false")+", predicates)");
  }
  if (Method=="printBankedRegOperand")
    return Print("out.push_str(arm_banked_name("+Value+" & 63u).name()[..])");
  if (Method=="printModImmOperand") {
    const auto &RK=I.TheDef->getRecords();
    std::string Unsigned=I.TheDef==RK.getDef("MSRi") ? "true" : "false";
    // The upstream printer treats the MOV-to-PC form as an unsigned word.
    if (I.TheDef==RK.getDef("MOVi") && Index!=0)
      Unsigned="mi.reg("+utostr(Index-1)+"u) == "+utostr(PC)+"u";
    return Print("print_arm_modified(out, "+Imm+", "+Unsigned+")");
  }
  if (Method=="printShiftImmOperand")
    return Print("if ("+Value+" & 32u) != 0u then { print_shift_amount(out, local_features.ArmShiftKind.Asr, "
                 "if ("+Value+" & 31u) == 0u then { 32u } else { "+Value+" & 31u }); } else { "
                 "print_shift_amount(out, local_features.ArmShiftKind.Lsl, "+Value+" & 31u); }");
  if (Method=="printPKHASRShiftImm")
    return Print("print_shift_amount(out, local_features.ArmShiftKind.Asr, if "+Value+
                 " == 0u then { 32u } else { "+Value+" })");
  if (Method=="printPKHLSLShiftImm") return Print("print_shift_amount(out, local_features.ArmShiftKind.Lsl, "+Value+")");
  if (Method=="printRotImmOperand") return Print("print_shift_amount(out, local_features.ArmShiftKind.Ror, "+Value+" * 8u)");
  if (Method=="printThumbSRImm") return Print("print_amount(out, if "+Value+" == 0u then { 32u } else { "+Value+" })");
  if (Method=="printThumbS4ImmOperand") return Print("print_amount(out, "+Value+" * 4u)");
  if (Method=="printImmPlusOneOperand") return Print("print_amount(out, "+Value+" + 1u)");
  if (Method=="printFBits16") return Print("print_amount(out, 16u - "+Value+")");
  if (Method=="printFBits32") return Print("print_amount(out, 32u - "+Value+")");
  return {};
}
} // namespace
