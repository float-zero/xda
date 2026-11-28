// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Runtime classifications derived from instruction/operand records, not opcode lists.
unsigned a64RegisterID(CodeGenTarget &T,StringRef Name) {
  for(const auto &R:T.getRegBank().getRegisters()) if(R.getName()==Name) return R.EnumValue;
  PrintFatalError("xda: missing A64 helper register");
}
std::string lowerEncoder(CodeGenTarget &T,StringRef Name) {
  const std::string P="encop.Operation.";
  if(Name=="getMachineOpValue") return P+"Machine";
  if(Name=="EncodePPR_p8to15") return P+"RegisterOffset("+std::to_string(a64RegisterID(T,"P8"))+"u)";
  if(Name=="encodeMatrixIndexGPR32<AArch64::W12>"||Name=="encodeMatrixIndexGPR32<AArch64::W8>")
    return P+"RegisterOffset("+std::to_string(a64RegisterID(T,Name.contains("W12")?"W12":"W8"))+"u)";
  if(Name=="EncodeRegAsMultipleOf<2>"||Name=="EncodeRegAsMultipleOf<4>") return P+"RegisterMultiple("+std::to_string(arg(Name,0))+"u)";
  for(unsigned W:{8u,16u,32u,64u}) {
    if(Name=="getVecShiftL"+std::to_string(W)+"OpValue") return P+"VectorShiftLeft("+std::to_string(W)+"u)";
    if(Name=="getVecShiftR"+std::to_string(W)+"OpValue") return P+"VectorShiftRight("+std::to_string(W)+"u)";
  }
  if(Name=="getAddSubImmOpValue") return P+"AddSubImmediate";
  if(Name=="getFixedPointScaleOpValue") return P+"FixedPointScale";
  if(Name=="getMoveWideImmOpValue") return P+"MoveWideImmediate";
  if(Name=="getSVEIncDecImm") return P+"Increment";
  if(Name=="getMoveVecShifterOpValue") return P+"MoveVectorShift";
  if(Name=="getVecShifterOpValue") return P+"VectorShift";
  if(Name=="EncodeZPR2StridedRegisterClass") return P+"StridedRegister(2u)";
  if(Name=="EncodeZPR4StridedRegisterClass") return P+"StridedRegister(4u)";
  if(Name=="getMemExtendOpValue") return P+"MemoryExtend";
  if(Name=="getImm8OptLsl") return P+"OptionalShift8";
  // These helpers consume values already scaled by the matcher conversion.
  if(Name=="getTestBranchTargetOpValue"||Name=="getLoadLiteralOpValue"||Name=="getCondBranchTargetOpValue"||
     Name=="getAdrLabelOpValue"||Name=="getBranchTargetOpValue"||Name=="EncodeMatrixTileListRegisterClass"||
     Name.starts_with("getLdStUImm12OpValue<")) return P+"Identity";
  return P+"Unsupported";
}

enum class A64Role { taddr_w_shift, taddr_w, taddr_x_shift, taddr_x, mov_w, mov_x, movk, erx_w, erx_ws, erx_x, erx_xs, erx_x64, erx_xs64, logical_ands, modimm_shift, modimm_msl, u_prfm, u_w32, u_w64, u_q, u_d, u_s, u_h, u_b, s_wb, s_prfum, s_w32, s_w64, s_q, s_d, s_s, s_h, s_b, p_wb, p_disjoint, p_w64, p_w32, p_q, p_d, p_s, e_rs32, e_rs64, e_rs32_pair, e_rs64_pair, e_w32, e_w64, e_pair_w, e_pair_x, e_ldxp_pair, auth_wb, op_movid, op_dupm, prfm_ro_w, prfm_ro_x };
const char *A64RoleNames[] = {"taddr_w_shift","taddr_w","taddr_x_shift","taddr_x","mov_w","mov_x","movk","erx_w","erx_ws","erx_x","erx_xs","erx_x64","erx_xs64","logical_ands","modimm_shift","modimm_msl","u_prfm","u_w32","u_w64","u_q","u_d","u_s","u_h","u_b","s_wb","s_prfum","s_w32","s_w64","s_q","s_d","s_s","s_h","s_b","p_wb","p_disjoint","p_w64","p_w32","p_q","p_d","p_s","e_rs32","e_rs64","e_rs32_pair","e_rs64_pair","e_w32","e_w64","e_pair_w","e_pair_x","e_ldxp_pair","auth_wb","op_movid","op_dupm","prfm_ro_w","prfm_ro_x"};
const char *A64Classes[] = {"FPR128","FPR64","FPR32","FPR16","FPR8","GPR64common","GPR64","GPR64x8Class","GPR64sp","MatrixIndexGPR32_8_11","MatrixIndexGPR32_12_15","GPR32","GPR32sp","ZPR","ZPR2","ZPR3","ZPR4","ZPR2Strided","ZPR4Strided","PPR","PPR2","QQ","QQQ","QQQQ","DD","DDD","DDDD","WSeqPairsClass","XSeqPairsClass","MPR8","MPR16","MPR32","MPR64","MPR128"};
Record *a64Operand(const CodeGenInstruction &I,StringRef Name) {
  for(const auto &O:I.Operands) if(O.Name==Name) return O.Rec;
  return nullptr;
}
StringRef a64OperandName(const CodeGenInstruction &I,StringRef Name) {
  auto *R=a64Operand(I,Name);return R?R->getName():StringRef();
}
StringRef a64OperandClass(const CodeGenInstruction &I,StringRef Name) {
  auto *R=a64Operand(I,Name);if(!R) return {};
  if(R->isSubClassOf("RegisterOperand")) R=R->getValueAsDef("RegClass");
  return R->isSubClassOf("RegisterClass")?R->getName():StringRef();
}
uint64_t a64Roles(const CodeGenInstruction &I) {
  auto *R=I.TheDef;StringRef D=R->getValueAsString("DecoderMethod");uint64_t Flags=0;
  auto Add=[&](A64Role Role){ Flags|=uint64_t(1)<<unsigned(Role); };
  auto Rd=a64OperandClass(I,"Rd"),Rt=a64OperandClass(I,"Rt"),Rm=a64OperandClass(I,"Rm");
  bool W=Rt=="GPR32",X=Rt=="GPR64",WB=a64Operand(I,"wback"),Pair=a64Operand(I,"Rt2");
  if(D=="DecodeThreeAddrSRegInstruction") {
    bool Arith=a64OperandName(I,"Rm_and_shift").starts_with("arith_shifted_reg");
    if(Rd=="GPR32") Add(Arith?A64Role::taddr_w_shift:A64Role::taddr_w);
    if(Rd=="GPR64") Add(Arith?A64Role::taddr_x_shift:A64Role::taddr_x);
  }
  if(D=="DecodeMoveImmInstruction") {
    if(Rd=="GPR32") Add(A64Role::mov_w);
    if(Rd=="GPR64") Add(A64Role::mov_x);
    for(const auto &O:I.Operands) if(O.getTiedRegister()>=0) { Add(A64Role::movk);break; }
  }
  if(D=="DecodeAddSubERegInstruction") {
    if(Rd=="GPR32sp") Add(A64Role::erx_w);
    if(Rd=="GPR32") Add(A64Role::erx_ws);
    if(Rd=="GPR64sp") Add(Rm=="GPR64"?A64Role::erx_x64:A64Role::erx_x);
    if(Rd=="GPR64") Add(Rm=="GPR64"?A64Role::erx_xs64:A64Role::erx_xs);
  }
  if(D=="DecodeLogicalImmInstruction"&&(Rd=="GPR32"||Rd=="GPR64")) Add(A64Role::logical_ands);
  if(D=="DecodeModImmInstruction") {
    auto Shift=a64OperandName(I,"shift");
    if(Shift=="logical_vec_hw_shift"||Shift=="logical_vec_shift") Add(A64Role::modimm_shift);
    if(Shift=="move_vec_shift") Add(A64Role::modimm_msl);
    if(a64OperandName(I,"Rd")=="FPR64") Add(A64Role::op_movid);
  }
  if(D=="DecodeUnsignedLdStInstruction") {
    if(a64OperandName(I,"Rt")=="prfop") Add(A64Role::u_prfm);
    if(W) Add(A64Role::u_w32);if(X) Add(A64Role::u_w64);
    if(Rt=="FPR128") Add(A64Role::u_q);if(Rt=="FPR64") Add(A64Role::u_d);
    if(Rt=="FPR32") Add(A64Role::u_s);if(Rt=="FPR16") Add(A64Role::u_h);if(Rt=="FPR8") Add(A64Role::u_b);
  }
  if(D=="DecodeSignedLdStInstruction") {
    if(WB) Add(A64Role::s_wb);
    if(a64OperandName(I,"Rt")=="prfop") Add(A64Role::s_prfum);
    if(W) Add(A64Role::s_w32);if(X) Add(A64Role::s_w64);
    if(Rt=="FPR128") Add(A64Role::s_q);if(Rt=="FPR64") Add(A64Role::s_d);
    if(Rt=="FPR32") Add(A64Role::s_s);if(Rt=="FPR16") Add(A64Role::s_h);if(Rt=="FPR8") Add(A64Role::s_b);
  }
  if(D=="DecodePairLdStInstruction") {
    if(WB) Add(A64Role::p_wb);if(WB&&(W||X)) Add(A64Role::p_disjoint);
    if(W) Add(A64Role::p_w32);if(X) Add(A64Role::p_w64);
    if(Rt=="FPR128") Add(A64Role::p_q);if(Rt=="FPR64") Add(A64Role::p_d);if(Rt=="FPR32") Add(A64Role::p_s);
  }
  if(D=="DecodeExclusiveLdStInstruction") {
    bool Status=a64Operand(I,"Ws");
    if(Status) {
      if(Pair) { if(W) Add(A64Role::e_rs32_pair);if(X) Add(A64Role::e_rs64_pair); }
      else { if(W) Add(A64Role::e_rs32);if(X) Add(A64Role::e_rs64); }
    }
    if(Pair) { if(W) Add(A64Role::e_pair_w);if(X) Add(A64Role::e_pair_x);if(!Status) Add(A64Role::e_ldxp_pair); }
    else { if(W) Add(A64Role::e_w32);if(X) Add(A64Role::e_w64); }
  }
  if(D=="DecodeAuthLoadInstruction"&&WB) Add(A64Role::auth_wb);
  if(D=="DecodeSVELogicalImmInstruction"&&a64Operand(I,"Zd")) Add(A64Role::op_dupm);
  if(D=="DecodePRFMRegInstruction") {
    if(Rm=="GPR32") Add(A64Role::prfm_ro_w);if(Rm=="GPR64") Add(A64Role::prfm_ro_x);
  }
  return Flags;
}
void emitA64Runtime(CodeGenTarget &T,raw_ostream &OS) {
  OS<<"enum RegisterClass { ";for(auto *N:A64Classes) OS<<N<<", ";OS<<"};\n";
  OS<<"func register_class(c:RegisterClass):USize { match c do {\n";
  for(auto *Name:A64Classes) OS<<"RegisterClass."<<Name<<" => { "<<classID(T,"AArch64::"+std::string(Name)+"RegClassID")<<"u },\n";
  OS<<"} };\n";
  OS<<"enum Role { ";for(auto *N:A64RoleNames) OS<<N<<", ";OS<<"};\n";
  OS<<"func role_bit(role:Role):U64 { match role do {\n";unsigned K=0;
  for(auto *N:A64RoleNames) OS<<"Role."<<N<<" => { "<<(uint64_t(1)<<K++)<<"u64 },\n";
  OS<<"} };\n";
  std::vector<std::pair<unsigned,uint64_t>> Rows;unsigned UID=0;
  for(auto *I:T.getInstructionsByEnumValue()) { auto F=a64Roles(*I);if(F) Rows.push_back({UID,F});++UID; }
  for(unsigned Start=0;Start<Rows.size();Start+=128) {
    OS<<"func flags"<<Start<<"(opcode:USize):U64 { match opcode do {\n";
    for(unsigned I=Start;I<Rows.size()&&I<Start+128;++I) OS<<Rows[I].first<<"u => { "<<Rows[I].second<<"u64 },\n";
    OS<<"_ => { 0u64 }, } };\n";
  }
  OS<<"func decode_flags(opcode:USize):U64 {\n";
  for(unsigned Start=0;Start<Rows.size();Start+=128) OS<<"if opcode <= "<<Rows[std::min<size_t>(Start+127,Rows.size()-1)].first<<"u then { return flags"<<Start<<"(opcode); };\n";
  OS<<"0u64 };\nfunc has_role(opcode:USize, role:Role):Bool { (decode_flags(opcode) & role_bit(role)) != 0u64 };\n"
      "export { RegisterClass, register_class, Role, has_role };\n";
}
