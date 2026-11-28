// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Generic ARM numeric addressing printers ported from LLVM 17 ARMInstPrinter.cpp.
namespace {
std::optional<std::pair<std::string,unsigned>> lowerArmAddressPrinter(StringRef Method,
                                                                    StringRef Slot,
                                                                    unsigned PC) {
  if (Method=="printGPRPairOperand")
    return {{"print_gpr_pair(out, t, mi.reg("+Slot.str()+"));\n",1}};
  if (Method=="printRegisterList")
    return {{"print_arm_register_list(out, t, mi, " + Slot.str() + ");\n", 1}};
  auto Vector=Method;
  if (Vector.consume_front("printVectorList")) {
    const bool Lanes=Vector.consume_back("AllLanes"), Spaced=Vector.consume_back("Spaced");
    unsigned Count=Vector=="One"?1:Vector=="Two"?2:Vector=="Three"?3:Vector=="Four"?4:0;
    if (!Count) return {};
    return {{"print_neon_list(out, t, mi.reg("+Slot.str()+"), "+utostr(Count)+"u, "+
             (Spaced?"2u":"1u")+", "+(Lanes?"true":"false")+");\n",1}};
  }
  if (Method=="printAddrMode6Operand")
    return {{"out.push_str(\"[\"); print_plain(out, t, mi, "+Slot.str()+");"
             " if mi.val("+Slot.str()+" + 1u) != 0u64 then { out.push_str(\":\");"
             " numbers.write_unsigned(out, mi.val("+Slot.str()+" + 1u) << 3u64); }; out.push_str(\"]\");\n",2}};
  if (Method=="printAddrMode6OffsetOperand")
    return {{"if mi.reg("+Slot.str()+") == 0u then { out.push_str(\"!\"); }"
             " else { out.push_str(\", \"); print_plain(out, t, mi, "+Slot.str()+"); };\n",1}};
  if (Method=="printAddrMode2Operand")
    return {{"out.push_str(\"[\"); print_plain(out, t, mi, "+Slot.str()+");"
             " if mi.val("+Slot.str()+" + 1u) != 0u64 or (mi.val("+Slot.str()+" + 2u ) & 8191u64) != 0u64 then {"
             " out.push_str(\", \"); print_arm_mode2_offset(out, t, mi, "+Slot.str()+" + 1u); };"
             " out.push_str(\"]\");\n",3}};
  if (Method=="printAddrMode2OffsetOperand")
    return {{"print_arm_mode2_offset(out, t, mi, "+Slot.str()+");\n",2}};
  if (Method=="printPostIdxRegOperand")
    return {{"if mi.val("+Slot.str()+" + 1u) == 0u64 then { out.push_str(\"-\"); };"
             " print_plain(out, t, mi, "+Slot.str()+");\n",2}};
  if (Method=="printAddrMode3OffsetOperand")
    return {{"print_arm_mode3_offset(out, t, mi, "+Slot.str()+");\n",2}};
  if (Method=="printAddrMode3Operand<true>" || Method=="printAddrMode3Operand<false>") {
    const std::string Always=Method=="printAddrMode3Operand<true>"?"true":"false";
    return {{"out.push_str(\"[\"); print_plain(out, t, mi, "+Slot.str()+");"
             " if "+Always+" or mi.val("+Slot.str()+" + 1u) != 0u64 or (mi.val("+Slot.str()+" + 2u ) & 511u64) != 0u64 then {"
             " out.push_str(\", \"); print_arm_mode3_offset(out, t, mi, "+Slot.str()+" + 1u); };"
             " out.push_str(\"]\");\n",3}};
  }
  if (Method=="printT2AddrModeImm8OffsetOperand" || Method=="printT2AddrModeImm8s4OffsetOperand")
    return {{"print_arm_signed_offset(out, mi.val("+Slot.str()+"), true);\n",1}};
  if (Method=="printAddrMode7Operand")
    return {{"out.push_str(\"[\"); print_plain(out, t, mi, " + Slot.str() +
             "); out.push_str(\"]\");\n", 1}};
  if (Method=="printThumbLdrLabelOperand")
    return {{"out.push_str(\"[\"); out.push_str(t.names.get(" + utostr(PC) +
             "u)[..]); print_arm_signed_offset(out, mi.val(" + Slot.str() +
             "), true); out.push_str(\"]\");\n", 1}};
  if (Method=="printThumbAddrModeRROperand" || Method=="printAddrModeTBB" ||
      Method=="printAddrModeTBH" || Method=="printT2AddrModeSoRegOperand") {
    const bool EncodedShift = Method=="printT2AddrModeSoRegOperand";
    const std::string Shift = EncodedShift ? "(mi.val(" + Slot.str() + " + 2u) as USize)" :
                              Method=="printAddrModeTBH" ? "1u" : "0u";
    return {{"print_arm_index(out, t, mi, " + Slot.str() + ", " + Shift + ");\n",
             EncodedShift ? 3u : 2u}};
  }

  const auto [Name, Argument] = Method.split('<');
  const bool Always = Argument=="true>";
  if (Name=="printMVEVectorList") {
    if (Argument!="2>" && Argument!="4>") return {};
    return {{"print_mve_tuple"+Argument.take_front(1).str()+"(out, t, mi.reg("+Slot.str()+"));\n",1}};
  }
  if (Name=="printMveAddrModeRQOperand") {
    auto Template=Argument;
    unsigned Shift;
    if (!Template.consume_back(">") || Template.getAsInteger(10,Shift) || Shift>3) return {};
    const std::string ShiftText=Shift ? ", "+std::string(ARM_AM::getShiftOpcStr(ARM_AM::uxtw))+" #"+utostr(Shift) : "";
    return {{"out.push_str(\"[\"); print_plain(out, t, mi, "+Slot.str()+
             "); out.push_str(\", \"); print_plain(out, t, mi, "+Slot.str()+
             " + 1u); out.push_str(\""+ShiftText+"]\");\n",2}};
  }
  unsigned Scale = 1;
  std::string Offset = "mi.val(" + Slot.str() + " + 1u)";
  if (Method=="printThumbAddrModeImm5S4Operand" || Method=="printThumbAddrModeSPOperand" ||
      Method=="printT2AddrModeImm0_1020s4Operand") {
    Scale = 4;
  } else if (Method=="printThumbAddrModeImm5S2Operand") {
    Scale = 2;
  } else if (Name=="printAddrMode5Operand" || Name=="printAddrMode5FP16Operand") {
    Scale = Name=="printAddrMode5Operand" ? 4 : 2;
    Offset = "arm_mode5_offset(" + Offset + ", " + utostr(Scale) + "u64)";
    Scale = 1;
  } else if (Method!="printThumbAddrModeImm5S1Operand" && Name!="printAddrModeImm12Operand" &&
             Name!="printT2AddrModeImm8Operand" && Name!="printT2AddrModeImm8s4Operand") {
    return {};
  }
  return {{"out.push_str(\"[\"); print_plain(out, t, mi, " + Slot.str() +
           "); print_arm_signed_offset(out, " + Offset + " * " + utostr(Scale) +
           "u64, " + (Always ? "true" : "false") + "); out.push_str(\"]\");\n", 2}};
}

void EmitArmAddressPrinterHelpers(CodeGenTarget &Target, raw_ostream &OS) {
  OS << "func print_arm_signed_offset(out:strbuf.StrBuf, raw:U64, always:Bool) {\n"
     << "let value = raw & 4294967295u64;\n"
     << "if value >= 2147483648u64 then {\n"
     << "out.push_str(\", #-\"); numbers.write_unsigned(out, if value == 2147483648u64 then { 0u64 }"
        " else { 4294967296u64 - value });\n"
     << "} else { if always or value != 0u64 then { out.push_str(\", #\"); numbers.write_unsigned(out, value); }; };\n"
     << "};\n"
     << "func arm_mode5_offset(raw:U64, scale:U64):U64 {\n"
     << "let magnitude = (raw & 255u64) * scale;\n"
     << "if (raw & 256u64) == 0u64 then { magnitude } else {\n"
     << "if magnitude == 0u64 then { 2147483648u64 } else { 0u64 - magnitude }\n}\n};\n"
     << "func print_arm_index(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, slot:USize, shift:USize) {\n"
     << "out.push_str(\"[\"); print_plain(out, t, mi, slot);\n"
     << "if mi.reg(slot + 1u) != 0u then { out.push_str(\", \"); print_plain(out, t, mi, slot + 1u); };\n"
     << "if shift != 0u then { out.push_str(\", \"); out.push_str("
        "local_features.arm_shift_kind_from_bits(" << ARM_AM::getShiftOpcEncoding(ARM_AM::lsl)
     << "u).name()[..]); out.push_str(\" #\"); out.push_usize(shift); };\n"
     << "out.push_str(\"]\");\n};\n"
     << "func print_arm_mode3_offset(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, slot:USize) {\n"
     << "let raw = mi.val(slot + 1u) as USize;\nlet negative = (raw & 256u) != 0u;\n"
     << "if mi.reg(slot) == 0u then {\n"
     << "out.push_str(if negative then { \"#-\" } else { \"#\" }); out.push_usize(raw & 255u);\n"
     << "} else { if negative then { out.push_str(\"-\"); }; print_plain(out, t, mi, slot); };\n};\n"
     << "func print_arm_mode2_offset(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, slot:USize) {\n"
     << "let raw = mi.val(slot + 1u) as USize;\nlet amount = raw & 4095u;\n"
     << "let negative = (raw & 4096u) != 0u;\n"
     << "if mi.reg(slot) == 0u then {\n"
     << "out.push_str(if negative then { \"#-\" } else { \"#\" }); out.push_usize(amount); return;\n};\n"
     << "if negative then { out.push_str(\"-\"); };\nprint_plain(out, t, mi, slot);\n"
     << "let shift = (raw >> 13u) & 7u;\n"
     << "if shift == " << unsigned(ARM_AM::no_shift) << "u or (shift == " << unsigned(ARM_AM::lsl)
     << "u and amount == 0u) then { return; };\n"
     << "out.push_str(\", \"); out.push_str(arm_shift_name(shift)[..]);\n"
     << "if shift == " << unsigned(ARM_AM::rrx) << "u then { return; };\n"
     << "out.push_str(\" #\"); out.push_usize(if amount == 0u then { 32u } else { amount });\n};\n"
     << "func print_arm_register_list(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, slot:USize) {\n"
     << "out.push_str(\"{\");\nlet at = slot;\nwhile at < mi.used do {\n"
     << "if at != slot then { out.push_str(\", \"); };\n"
     << "print_plain(out, t, mi, at);\nat = at + 1u;\n};\n"
     << "out.push_str(\"}\");\n};\n";
  auto Map=xdaRegisterDecodeMap(Target,"DPR");
  if (!Map || Map->Entries.size()!=32) PrintFatalError("xda ARM writer: invalid double register file");
  OS << "const neon_double_registers:Array[USize] = [";
  for (auto Id:Map->Entries) OS << Id << "u,";
  OS << "];\n";
  auto &Bank=Target.getRegBank();
  auto &RK=Target.getInstructionsByEnumValue().front()->TheDef->getRecords();
  for (auto [Class,Count]:{std::pair<StringRef,unsigned>{"MQQPR",2},{"MQQQQPR",4}}) {
    auto *Regs=Bank.getRegClass(RK.getDef(Class));
    OS << "func print_mve_tuple" << Count << "(out:strbuf.StrBuf, t:tables.Tables, tuple:USize) {\n"
       << "match tuple do {\n";
    for (auto *Tuple:Regs->getOrder()) {
      const auto *Register=Bank.getReg(Tuple);
      OS << Register->EnumValue << "u => { out.push_str(\"{\"); ";
      for (unsigned I=0;I<Count;++I) {
        if (I) OS << "out.push_str(\", \"); ";
        const auto Name="qsub_"+utostr(I);
        const auto &SubRegs=Register->getSubRegs();
        auto Member=llvm::find_if(SubRegs,[&](const auto &Sub) { return Sub.first->getName()==Name; });
        if (Member==SubRegs.end()) PrintFatalError(Tuple->getLoc(),"xda ARM writer: missing MVE Q subregister");
        OS << "out.push_str(t.names.get(" << Member->second->EnumValue << "u)[..]); ";
      }
      OS << "out.push_str(\"}\"); },\n";
    }
    OS << "_ => { assert(false, 49); },\n}\n};\n";
  }
  auto *GeneralPairs=Bank.getRegClass(RK.getDef("GPRPair"));
  OS << "func print_gpr_pair(out:strbuf.StrBuf, t:tables.Tables, value:USize) {\nmatch value do {\n";
  for (auto *Tuple:GeneralPairs->getOrder()) {
    const auto *Reg=Bank.getReg(Tuple);
    const auto FindSub=[&](StringRef Name) {
      auto At=llvm::find_if(Reg->getSubRegs(),[&](const auto &Entry) { return Entry.first->getName()==Name; });
      if (At==Reg->getSubRegs().end()) PrintFatalError(Tuple->getLoc(),"xda ARM writer: missing GPR pair member");
      return At->second->EnumValue;
    };
    OS << Reg->EnumValue << "u => { out.push_str(t.names.get(" << FindSub("gsub_0")
       << "u)[..]); out.push_str(\", \"); out.push_str(t.names.get(" << FindSub("gsub_1") << "u)[..]); },\n";
  }
  OS << "_ => { assert(false, 49); },\n}\n};\n";
  std::set<unsigned> Pairs;
  OS << "func neon_pair(t:tables.Tables, out:strbuf.StrBuf, value:USize, all_lanes:Bool) {\n"
     << "match value do {\n";
  for (StringRef Class:{"DPair","DPairSpc"}) {
    auto *Regs=Bank.getRegClass(RK.getDef(Class));
    for (auto *Tuple:Regs->getOrder()) {
      auto Sub=Tuple->getValueAsListOfDefs("SubRegs");
      auto Id=Bank.getReg(Tuple)->EnumValue;
      if (Sub.size()!=2) PrintFatalError(Tuple->getLoc(),"xda ARM writer: invalid vector tuple");
      if (!Pairs.insert(Id).second) continue;
      OS << Id << "u => { print_neon_member(t, out, " << Bank.getReg(Sub[0])->EnumValue
         << "u, all_lanes); out.push_str(\", \"); print_neon_member(t, out, "
         << Bank.getReg(Sub[1])->EnumValue << "u, all_lanes); },\n";
    }
  }
  OS << "_ => { assert(false, 49); },\n}\n};\n"
     << "func print_neon_member(t:tables.Tables, out:strbuf.StrBuf, reg:USize, lanes:Bool) {\n"
     << "out.push_str(t.names.get(reg)[..]);\nif lanes then { out.push_str(\"[]\"); };\n};\n"
     << "func print_neon_list(out:strbuf.StrBuf, t:tables.Tables, first:USize, count:USize, stride:USize, lanes:Bool) {\n"
     << "out.push_str(\"{\");\nif count == 2u then { neon_pair(t, out, first, lanes); } else {\n"
     << "let ordinal = 0u;\nwhile ordinal < neon_double_registers.len and neon_double_registers[ordinal] != first "
        "do { ordinal = ordinal + 1u; };\n"
     << "assert(ordinal < neon_double_registers.len, 49);\nlet i = 0u;\nwhile i < count do {\n"
     << "if i != 0u then { out.push_str(\", \"); };\n"
     << "print_neon_member(t, out, neon_double_registers[(ordinal + i * stride) & 31u], lanes);\n"
     << "i = i + 1u;\n};\n};\nout.push_str(\"}\");\n};\n";
}
} // namespace
