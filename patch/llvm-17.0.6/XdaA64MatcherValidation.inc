// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Per-instruction subset of LLVM AArch64AsmParser::validateInstruction.
// The source instruction families and named operands bind the checks.
std::string a64MatcherValidation(CodeGenTarget &T,const CodeGenInstruction &I) {
  const auto *R=I.TheDef;
  auto Has=[&](StringRef Class) { return R->isSubClassOf(Class); };
  auto Slot=[&](StringRef Name) {
    unsigned Operand;
    if (!I.Operands.hasOperandNamed(Name,Operand) || I.Operands[Operand].MINumOperands!=1)
      PrintFatalError(R->getLoc(),"xda: missing scalar validation operand "+Name);
    return utostr(I.Operands[Operand].MIOperandNo)+"u";
  };
  auto Different=[&](StringRef L,StringRef R) {
    return " and matcher.unequal_registers(mi, "+Slot(L)+", "+Slot(R)+")";
  };
  auto DifferentView=[&](StringRef Parent,StringRef Child) {
    return " and matcher.disjoint_registers(r, mi, "+Slot(Parent)+", "+Slot(Child)+")";
  };
  std::string Expr;
  bool PairWriteback=Has("BaseLoadStorePairPreIdx") || Has("BaseLoadStorePairPostIdx");
  if (PairWriteback || Has("BaseLoadStorePairOffset")) {
    if (I.mayLoad) Expr+=Different("Rt","Rt2");
    if (PairWriteback)
      Expr+=DifferentView("Rn","Rt")+DifferentView("Rn","Rt2");
  }
  if (Has("BaseLoadStorePreIdx") || Has("BaseLoadStorePostIdx"))
    Expr+=DifferentView("Rn","Rt");
  if (Has("StoreExclusive") || Has("StoreExclusivePair")) {
    Expr+=DifferentView("Rt","Ws");
    if (Has("StoreExclusivePair")) Expr+=DifferentView("Rt2","Ws");
    Expr+=" and (mi.reg("+Slot("Rn")+") == "+utostr(a64RegisterID(T,"SP"))+"u or "+
          "matcher.disjoint_registers(r, mi, "+Slot("Rn")+", "+Slot("Ws")+"))";
  }
  if (Has("BaseAuthLoad")) {
    unsigned Writeback;
    if (I.Operands.hasOperandNamed("wback",Writeback)) Expr+=Different("Rt","Rn");
  }
  if (Has("sme_spill_fill_base"))
    Expr+=" and matcher.equal_immediates(mi, "+Slot("imm4")+", "+Slot("offset")+")";
  if (Has("MOPSMemoryCopyMoveBase"))
    Expr+=Different("Rd","Rs")+Different("Rd","Rn")+Different("Rs","Rn");
  if (Has("MOPSMemorySetBase"))
    Expr+=Different("Rd","Rn")+Different("Rd","Rm")+Different("Rn","Rm");
  return Expr;
}

void emitA64MatcherValidation(CodeGenTarget &T,raw_ostream &OS) {
  std::map<std::string,std::vector<unsigned>> Cases;
  const auto &Instructions=T.getInstructionsByEnumValue();
  for (unsigned ID=0;ID<Instructions.size();++ID) {
    auto Expr=a64MatcherValidation(T,*Instructions[ID]);
    if (!Expr.empty()) Cases[Expr].push_back(ID);
  }
  OS<<"func validate_inst(mi:model.Mc, r:regs.Regs):Bool {\n";
  for (const auto &[Expr,IDs]:Cases) {
    OS<<"if false";
    for (unsigned ID:IDs) OS<<" or mi.opcode == "<<ID<<"u";
    OS<<" then { return true"<<Expr<<"; };\n";
  }
  OS<<"true };\n";
}
