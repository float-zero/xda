// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// RISCVAsmParser::validateInstruction checks after matcher conversion.
namespace {
unsigned fixedRiscVConstant(const Record &R, StringRef Field, unsigned Offset, unsigned Width) {
  auto *Bits=R.getValueAsBitsInit(Field);
  unsigned Value=0;
  for (unsigned I=0;I<Width;++I) {
    auto *Bit=dyn_cast<BitInit>(Bits->getBit(Offset+I));
    if (!Bit) PrintFatalError(R.getLoc(),"xda RISC-V: expected fixed constraint selector");
    Value|=unsigned(Bit->getValue())<<I;
  }
  return Value;
}

void emitFixedRiscVConstraints(raw_ostream &OS, CodeGenTarget &Target,
                               const CodeGenInstruction &I, unsigned RV64,
                               unsigned V0) {
  const auto *R=I.TheDef;
  auto &RK=R->getRecords();
  auto Reject=[&](StringRef Expression) {
    OS << "if " << Expression << " then { mi.clear(); return MatchStatus.OperandMismatch; };\n";
  };
  auto Slot=[&](StringRef Name) {
    for (const auto &Operand:I.Operands)
      if (Operand.Name==Name) return Operand.MIOperandNo;
    PrintFatalError(R->getLoc(),"xda RISC-V: missing constraint operand " + Name);
  };
  auto Register=[&](unsigned Index) { return "mi.reg("+utostr(Index)+"u)"; };

  if (R->isSubClassOf("THLoadPair") || R->isSubClassOf("THStorePair")) {
    const unsigned Scale=fixedRiscVConstant(*R,"Inst",27,5)==31?4:3;
    Reject("mi.val("+utostr(Slot("const3or4"))+"u) != "+utostr(Scale)+"u64");
    if (R->isSubClassOf("THLoadPair")) {
      const auto Base=Register(Slot("rs1"));
      Reject(Base+" == "+Register(Slot("rd"))+" and "+Base+" == "+Register(Slot("rs2")));
    }
  }
  if (R->getValueAsString("DecoderNamespace")=="RVZcmp" && I.Operands.size()==2 &&
      R->getValueAsDag("OutOperandList")->getNumArgs()==2 &&
      I.Operands[0].Rec==RK.getDef("SR07") && I.Operands[1].Rec==RK.getDef("SR07"))
    Reject(Register(Slot("rs1"))+" == "+Register(Slot("rs2")));

  const auto *GPRPair=RK.getDef("GPRPF64");
  for (const auto &Operand:I.Operands) {
    auto *Type=Operand.Rec;
    if (Type->isSubClassOf("RegisterOperand")) Type=Type->getValueAsDef("RegClass");
    if (Type!=GPRPair) continue;
    const auto *X0=fixedRegisterRecord(Target,"X0");
    if (!X0) PrintFatalError(R->getLoc(),"xda RISC-V: missing integer register origin");
    // The parser keeps plain GPR identities in MC for pair operands.
    Reject("(("+Register(Operand.MIOperandNo)+" - "+utostr(X0->EnumValue)+"u) & 1u) != 0u");
  }
  if (R->isSubClassOf("AMO_rr")) {
    const auto *Zacas=RK.getDef("HasStdExtZacas");
    auto Predicates=R->getValueAsListOfDefs("Predicates");
    if (llvm::is_contained(Predicates,Zacas)) {
      const unsigned Width=fixedRiscVConstant(*R,"Inst",12,3);
      if (Width==3 || Width==4) {
        auto GPR=xdaRegisterDecodeMap(Target,"GPR");
        if (!GPR || GPR->Entries.size()!=32) PrintFatalError(R->getLoc(),"xda RISC-V: invalid pair register bank");
        const auto X0=GPR->Entries.front();
        for (auto [Index,ID]:llvm::enumerate(GPR->Entries))
          if (ID!=X0+Index) PrintFatalError(R->getLoc(),"xda RISC-V: non-contiguous GPR identities");
        const auto Difference="(("+Register(Slot("rd"))+" - "+utostr(X0)+"u) | ("+
                              Register(Slot("rs2"))+" - "+utostr(X0)+"u))";
        Reject((Width==3?"not predicates.enabled("+utostr(RV64)+"u) and ":"")+
               "("+Difference+" & 1u) != 0u");
      }
    }
  }
  if (R->isSubClassOf("Pseudo") && R->getValueAsDag("OutOperandList")->getNumArgs()==2) {
    auto Scratch=llvm::find_if(I.Operands,[](const auto &Op) { return Op.Name=="scratch"; });
    if (Scratch!=I.Operands.end() && Scratch->Rec==RK.getDef("VRNoV0") &&
        I.Operands[0].Rec==RK.getDef("VR"))
      Reject(Register(I.Operands[0].MIOperandNo)+" == "+Register(Scratch->MIOperandNo));
  }
  if (!R->getValue("RVVConstraint")) return;
  const auto *Constraint=R->getValueAsDef("RVVConstraint");
  const auto Flags=fixedRiscVConstant(*Constraint,"Value",0,3);
  if (!Flags) return;
  auto Has=[&](StringRef Name) { return (Flags & fixedRiscVConstant(*RK.getDef(Name),"Value",0,3))!=0; };
  const auto Dest=Register(0);
  const bool Vendor=R->isSubClassOf("CustomSiFiveVCIX") || R->isSubClassOf("CustomSiFiveVCIF");
  if (Has("VS2Constraint"))
    Reject(Dest+" == "+Register(Vendor?Slot("rs2"):1));
  if (Has("VS1Constraint")) {
    const unsigned Operand=Vendor?Slot("rs1"):2;
    Reject("mi.is_reg("+utostr(Operand)+"u) and "+Dest+" == "+Register(Operand));
  }
  if (!Vendor && Has("VMConstraint")) {
    const auto &Last=I.Operands.back();
    if (Last.Rec==RK.getDef("VMV0"))
      Reject(Dest+" == "+utostr(V0)+"u");
    else if (Last.Rec==RK.getDef("VMaskOp"))
      Reject(Dest+" == "+utostr(V0)+"u and "+Dest+" == "+Register(Last.MIOperandNo));
  }
}
} // namespace
