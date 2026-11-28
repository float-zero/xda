// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Build-only bridge from existing matcher indices to closed helper semantics.
namespace {
#include "XdaA64SysReg.inc"
#include "XdaA64Prefetch.inc"
#include "XdaA64NamedOperands.inc"
uint64_t arg(StringRef Name,unsigned Index) {
  auto Begin=Name.find('<'),End=Name.rfind('>');
  if(Begin==StringRef::npos||End==StringRef::npos||End<=Begin) PrintFatalError("xda helper: invalid template");
  StringRef Args=Name.slice(Begin+1,End);
  for(unsigned I=0;I<Index;++I) { auto P=Args.split(','); if(P.second.empty()) PrintFatalError("xda helper: missing parameter"); Args=P.second; }
  int64_t V=0;
  if(Args.split(',').first.trim().getAsInteger(10,V)) PrintFatalError("xda helper: noninteger parameter");
  return uint64_t(V);
}
uint64_t lastArg(StringRef Name) {
  if(!Name.consume_back("_GT_")) PrintFatalError("xda helper: invalid mangled template");
  size_t End=Name.size(),Start=End;
  while(Start&&isdigit(Name[Start-1])) --Start;
  uint64_t V=0;if(Start==End||Name.slice(Start,End).getAsInteger(10,V)) PrintFatalError("xda helper: invalid numeric argument");
  return V;
}
unsigned classIDByName(CodeGenTarget &T,StringRef Class) {
  unsigned I=0;
  for(const auto &R:T.getRegBank().getRegClasses()) { if(R.getOrder().empty()) continue; if(R.getName()==Class) return I; ++I; }
  PrintFatalError("xda helper: unknown register class");
}
unsigned classID(CodeGenTarget &T,StringRef Name) {
  auto Start=Name.find("AArch64::"),End=Name.find("RegClassID");
  if(Start==StringRef::npos||End==StringRef::npos||End<=Start+9) PrintFatalError("xda helper: invalid register class");
  return classIDByName(T,Name.slice(Start+9,End));
}
#include "XdaA64Runtime.inc"
std::optional<unsigned> helperIntegerWidth(StringRef Name) {
  for (unsigned Width:{8u,16u,32u,64u}) {
    auto Type="int"+utostr(Width);
    if (Name.contains(Type+"_t") || Name.contains(Type+"_95_t")) return Width;
  }
  return std::nullopt;
}

SmallVector<StringRef,6> helperArgs(StringRef Name) {
  auto Begin=Name.find('<'),End=Name.rfind('>');
  SmallVector<StringRef,6> Args;
  if (Begin==StringRef::npos || End==StringRef::npos || End<=Begin)
    PrintFatalError("xda: invalid helper template");
  Name.slice(Begin+1,End).split(Args,',');
  for (auto &A:Args) A=A.trim();
  return Args;
}

std::string helperRegisterSyntax(StringRef Type) {
  if (Type=="RegKind::NeonVector") return "sem.RegisterSyntax.Neon";
  if (Type=="RegKind::SVEDataVector") return "sem.RegisterSyntax.SVEData";
  if (Type=="RegKind::SVEPredicateVector") return "sem.RegisterSyntax.SVEPredicate";
  if (Type=="RegKind::SVEPredicateAsCounter") return "sem.RegisterSyntax.SVECounter";
  PrintFatalError("xda: unknown LLVM register-syntax helper parameter");
}

std::string lowerA64TemplatePredicate(CodeGenTarget &T,StringRef Name) {
  auto Begin=Name.find('<');
  if (Begin==StringRef::npos) return {};
  auto Base=Name.take_front(Begin);
  auto U=[](unsigned Value) { return utostr(Value)+"u"; };
  auto N=[&](unsigned I) { return U(arg(Name,I)); };
  const std::string Prefix="sem.Predicate.";
  if (Base=="isSImm") return Prefix+"SignedImmediate("+N(0)+")";
  if (Base=="isUImmScaled") {
    auto Args=helperArgs(Name);
    if (Args.size()==2) return Prefix+"UnsignedScaledImmediate("+N(0)+", "+N(1)+")";
    if (Args.size()==4 && Args[3]=="/*IsRange=*/true")
      return Prefix+"UnsignedScaledRange(sem.ScaledRange { bits = "+N(0)+", scale = "+N(1)+", offset = "+N(2)+" })";
  }
  if (Base=="isMemWExtend" || Base=="isMemXExtend")
    return Prefix+"MemExtend("+N(0)+", "+(Base=="isMemWExtend"?"true":"false")+")";
  if (Base=="isComplexRotation") return Prefix+"ComplexRotation("+N(0)+", "+N(1)+")";
  for (auto Entry:{std::pair(StringRef("isLogicalImm"),StringRef("LogicalImmediate")),
                   std::pair(StringRef("isSVECpyImm"),StringRef("SVECopyImmediate")),
                   std::pair(StringRef("isSVEAddSubImm"),StringRef("SVEAddSubImmediate")),
                   std::pair(StringRef("isSVEPreferredLogicalImm"),StringRef("SVELogicalPreferred"))}) {
    if (Base==Entry.first)
      if (auto Width=helperIntegerWidth(Name)) return Prefix+Entry.second.str()+"("+U(*Width)+")";
  }
  if (Base=="isSVEDataVectorRegOfWidth" || Base=="isSVEPredicateAsCounterRegOfWidth" ||
      Base=="isSVEDataVectorRegWithShiftExtend" || Base=="isSVEPredicateVectorRegOfWidth") {
    StringRef Kind=Base=="isSVEPredicateAsCounterRegOfWidth"?"SVECounter":
                   Base=="isSVEPredicateVectorRegOfWidth"?"SVEPredicate":"SVEData";
    auto Reg="sem.RegisterRule { syntax = sem.RegisterSyntax."+Kind.str()+
      ", width = "+N(0)+", register_class = "+U(classID(T,Name))+" }";
    if (Base!="isSVEDataVectorRegWithShiftExtend") return Prefix+"RegisterRule("+Reg+")";
    auto Args=helperArgs(Name);
    if (Args.size()!=5 || (Args[4]!="true" && Args[4]!="false")) return {};
    StringRef Shift=Args[2];
    if (!Shift.consume_front("AArch64_AM::") || (Shift!="LSL" && Shift!="UXTW" && Shift!="SXTW")) return {};
    auto Width=arg(Name,3);
    if (Width<8 || Width>128 || (Width&(Width-1u))) return {};
    unsigned Amount=0;
    for (;Width>8;Width>>=1) ++Amount;
    return Prefix+"ShiftedVectorRegister(sem.VectorShiftRule { vector = "+Reg+
      ", shift = sem.RegisterShift."+Shift.str()+", amount = "+U(Amount)+" })";
  }
  if (Base=="isTypedVectorList" || Base=="isTypedVectorListMultiple" ||
      Base=="isTypedVectorListStrided" || Base=="isImplicitlyTypedVectorList") {
    auto Args=helperArgs(Name);
    bool Implicit=Base=="isImplicitlyTypedVectorList", Strided=Base=="isTypedVectorListStrided";
    if ((Implicit && Args.size()!=2) || (!Implicit && (Args.size()<4 || Args.size()>5))) return {};
    StringRef Constraint=Implicit?"ImplicitType":Strided?"Strided":
                         Base=="isTypedVectorListMultiple"?"Aligned":"Exact";
    auto Stride=Implicit?"1u":Strided?N(2):Args.size()==5?N(4):"1u";
    auto Width=Implicit?"0u":N(3), Elements=(Implicit||Strided)?"0u":N(2);
    return Prefix+"RelatedVectorList(sem.ListRule { syntax = "+helperRegisterSyntax(Args[0])+
      ", constraint = sem.ListConstraint."+Constraint.str()+", count = "+N(1)+
      ", elements = "+Elements+", width = "+Width+", stride = "+Stride+" })";
  }
  if (Base=="isMatrixRegOperand") {
    auto Args=helperArgs(Name);
    if (Args.size()!=3) return {};
    auto Shape=Args[0];
    if (!Shape.consume_front("MatrixKind::")) return {};
    if (Shape=="Col") Shape="Column";
    if (Shape!="Array" && Shape!="Tile" && Shape!="Row" && Shape!="Column") return {};
    return Prefix+"MatrixRule(sem.MatrixRule { shape = sem.MatrixShape."+Shape.str()+
      ", width = "+N(1)+", register_class = "+U(classID(T,Name))+" })";
  }
  return {};
}
std::string a64ExactFloatPair(RecordKeeper &RK,StringRef Method) {
  std::vector<std::pair<size_t,unsigned>> Values;
  for (const auto *R:RK.getAllDerivedDefinitions("ExactFPImm")) {
    auto Name=R->getValueAsString("Name");
    auto Position=Method.find(Name);
    if (Position==StringRef::npos) continue;
    const auto *Bits=R->getValueAsBitsInit("Enum");
    unsigned Value=0;
    for (unsigned I=0;I<Bits->getNumBits();++I) {
      auto *B=dyn_cast<BitInit>(Bits->getBit(I));
      if (!B || I>=4) PrintFatalError("xda: unresolved exact FP identity");
      if (B->getValue()) Value|=1u<<I;
    }
    Values.push_back({Position,Value});
  }
  llvm::sort(Values);
  if (Values.size()!=2) PrintFatalError("xda: invalid exact FP matcher parameters");
  return "sem.ExactFloats { zero = "+utostr(Values[0].second)+"u, one = "+
    utostr(Values[1].second)+"u }";
}

std::string lowerPredicate(CodeGenTarget &T,StringRef Name) {
  if (Name.starts_with("isExactFPImm<"))
    return "sem.Predicate.ExactFloat("+a64ExactFloatPair(T.getTargetRecord()->getRecords(),Name)+")";
  if (Name=="isSystemPStateFieldWithImm0_15") return "sem.Predicate.ProcessorState(false)";
  if (Name=="isSystemPStateFieldWithImm0_1") return "sem.Predicate.ProcessorState(true)";
  if (auto Lowered=lowerA64TemplatePredicate(T,Name); !Lowered.empty()) return Lowered;
  if (Name=="isGPR64x8" || Name=="isWSeqPair" || Name=="isXSeqPair") {
    StringRef Class=Name=="isGPR64x8"?"GPR64x8Class":Name=="isWSeqPair"?"WSeqPairsClass":"XSeqPairsClass";
    return "sem.Predicate.GPR64("+utostr(classIDByName(T,Class))+"u)";
  }
  if (Name=="isUImm6") return "sem.Predicate.UnsignedScaledImmediate(6u, 1u)";
  if (Name=="isLogicalVecShifter") return "sem.Predicate.LogicalVectorShift(24u)";
  if (Name=="isLogicalVecHalfWordShifter") return "sem.Predicate.LogicalVectorShift(8u)";
  if (Name=="isMoveVecShifter") return "sem.Predicate.MoveVectorShift";
  if (Name=="isSIMDImmType10") return "sem.Predicate.SIMDBitMask";
  if (Name=="isSyspXzrPair") return "sem.Predicate.ExactRegister("+utostr(a64RegisterID(T,"XZR"))+"u)";
  if (Name=="isMatrixTileList") return "sem.Predicate.MatrixTileList";
  if (Name=="isSVEVecLenSpecifier") return "sem.Predicate.VectorLengthSpecifier";
  if(Name == "isImm") return "sem.Predicate.Imm";
  if(Name.starts_with("isImmInRange<")) return "sem.Predicate.ImmInRange(sem.Range { low = "+utostr(static_cast<uint64_t>(arg(Name,0)))+"u64, high = "+utostr(static_cast<uint64_t>(arg(Name,1)))+"u64 })";
  if(Name == "isAddSubImm") return "sem.Predicate.AddSubImm";
  if(Name == "isAddSubImmNeg") return "sem.Predicate.AddSubImmNeg";
  if(Name == "isAdrLabel" || Name == "isAdrpLabel") return "sem.Predicate.AdrLabel";
  if(Name == "isCondCode") return "sem.Predicate.CondCode";
  if(Name == "isFPImm") return "sem.Predicate.FPImm";
  if(Name == "isBarrier" || Name == "isBarriernXS") return "sem.Predicate.Barrier";
  if(Name == "isPSBHint") return "sem.Predicate.PSBHint";
  if(Name == "isBTIHint") return "sem.Predicate.BTIHint";
  if(Name == "isSysCR") return "sem.Predicate.SysCR";
  if(Name == "isMRSSystemRegister") return "sem.Predicate.SystemRegister(sem.SystemDirection.Read)";
  if(Name == "isMSRSystemRegister") return "sem.Predicate.SystemRegister(sem.SystemDirection.Write)";
  if(Name == "isSVCR") return "sem.Predicate.SVCR";
  if(Name.starts_with("isSVEPredicateVectorRegOfWidth<"))
    return "sem.Predicate.SVEPredicateVector("+std::to_string(arg(Name,0))+"u, "+std::to_string(classID(T,Name))+"u)";
  if(Name.starts_with("isSImmScaled<"))
    return "sem.Predicate.SignedScaledImmediate("+std::to_string(arg(Name,0))+"u, "+std::to_string(arg(Name,1))+"u)";
  if(Name == "isSVEPattern") return "sem.Predicate.SVEPattern";
  if(Name == "isShifter") return "sem.Predicate.Shifter";
  if(Name=="isExtend") return "sem.Predicate.ArithmeticExtend(sem.ArithmeticExtendKind.Any)";
  if(Name=="isExtend64") return "sem.Predicate.ArithmeticExtend(sem.ArithmeticExtendKind.WSource)";
  if(Name=="isExtendLSL64") return "sem.Predicate.ArithmeticExtend(sem.ArithmeticExtendKind.XSource)";
  if(Name == "isReg") return "sem.Predicate.Reg";
  if(Name.starts_with("isUImm12Offset<")) return "sem.Predicate.UImm12Offset("+std::to_string(arg(Name,0))+"u)";
  if(Name.starts_with("isBranchTarget<")) return "sem.Predicate.BranchTarget";
  if(Name == "isLogicalImm<int64_t>") return "sem.Predicate.LogicalImm64";
  if(Name == "isLogicalImm<int32_t>") return "sem.Predicate.LogicalImm32";
  if(Name.starts_with("isMOVZMovAlias<") || Name.starts_with("isMOVNMovAlias<")) {
    auto Args=helperArgs(Name);
    unsigned Width, Shift;
    if (Args.size()!=2 || Args[0].getAsInteger(10,Width) ||
        Args[1].getAsInteger(10,Shift) ||
        (Width!=32 && Width!=64) || Shift>=Width || Shift%16)
      return "sem.Predicate.Unsupported";
    return "sem.Predicate.MoveWideAlias(sem.MoveAlias { width = "+utostr(Width)+
      "u, shift = "+utostr(Shift)+"u, inverted = "+
      (Name.starts_with("isMOVN")?"true":"false")+" })";
  }
  if (Name=="isGPR64as32" || Name=="isGPR32as64")
    return "sem.Predicate.GPR64("+utostr(classIDByName(T,Name=="isGPR64as32"?"GPR32":"GPR64"))+"u)";
  if(Name.starts_with("isVectorIndex<")) return "sem.Predicate.VectorIndex(sem.Range { low = "+utostr(static_cast<uint64_t>(arg(Name,0)))+"u64, high = "+utostr(static_cast<uint64_t>(arg(Name,1)))+"u64 })";
  if(Name == "isVectorIndex") return "sem.Predicate.VectorIndex(sem.Range { low = 0u64, high = 15u64 })";
  if(Name == "isNeonVectorReg") return "sem.Predicate.NeonVectorReg";
  if(Name == "isNeonVectorRegLo") return "sem.Predicate.NeonVectorRegLo("+std::to_string(classIDByName(T,"FPR128_lo"))+"u,"+std::to_string(classIDByName(T,"FPR64_lo"))+"u)";
  if(Name.starts_with("isTypedVectorList<")) return "sem.Predicate.TypedVectorList(sem.VectorList { count = "+std::to_string(arg(Name,1))+"u, elements = "+std::to_string(arg(Name,2))+"u, width = "+std::to_string(arg(Name,3))+"u })";
  if(Name.starts_with("isGPR64WithShiftExtend<")) return "sem.Predicate.GPR64WithShiftExtend("+std::to_string(classID(T,Name))+"u)";
  if(Name.starts_with("isGPR64<") || Name.starts_with("isGPR32<")) return "sem.Predicate.GPR64("+std::to_string(classID(T,Name))+"u)";
  if(Name.starts_with("isFPRasZPR<")) return "sem.Predicate.FPRasZPR("+std::to_string(classID(T,Name))+"u)";
  if(Name.starts_with("isArithmeticShifter<")) return "sem.Predicate.ArithmeticShifter("+std::to_string(arg(Name,0))+"u)";
  if(Name.starts_with("isLogicalShifter<")) return "sem.Predicate.LogicalShifter("+std::to_string(arg(Name,0))+"u)";
  if(Name == "isMovImm32Shifter") return "sem.Predicate.MovImm32Shifter";
  if(Name == "isMovImm64Shifter") return "sem.Predicate.MovImm64Shifter";
  if(Name == "isPrefetch") return "sem.Predicate.Prefetch";
  if(Name.starts_with("isSImm9OffsetFB<")) return "sem.Predicate.SImm9OffsetFB("+std::to_string(arg(Name,0))+"u)";
  if(Name.starts_with("isSImm7Offset<")) return "sem.Predicate.SImm7Offset("+std::to_string(arg(Name,0))+"u)";
  if(Name.starts_with("isSImm9Offset<")) return "sem.Predicate.SImm9Offset";
  if(Name == "isGPR64sp0") return "sem.Predicate.GPR64sp0";
  return "sem.Predicate.Unsupported";
}
void emitA64SVEPatterns(RecordKeeper &RK,raw_ostream &OS) {
  std::map<unsigned,std::string> Patterns;
  for (auto *R:RK.getAllDerivedDefinitions("SVEPREDPAT")) {
    const auto *B=R->getValueAsBitsInit("Encoding");
    if (B->getNumBits()!=5) PrintFatalError("xda: unexpected SVE pattern width");
    unsigned Value=0;
    for (unsigned I=0;I<B->getNumBits();++I) {
      auto *Bit=dyn_cast<BitInit>(B->getBit(I));
      if (!Bit) PrintFatalError("xda: nonconstant SVE pattern");
      if (Bit->getValue()) Value|=1u<<I;
    }
    if (!Patterns.emplace(Value,R->getValueAsString("Name").str()).second)
      PrintFatalError("xda: duplicate SVE pattern encoding");
  }
  OS<<"@repr(USize) enum SVEPattern {\n";
  for (const auto &[Value,Name]:Patterns)
    OS<<xsIdentifier(StringRef(Name).upper())<<" = "<<Value<<",\n";
  OS<<"Unknown = 2147483647, };\nimpl SVEPattern { func name(self):Str { match self do {\n";
  for (const auto &[Value,Name]:Patterns) {
    OS<<"SVEPattern."<<xsIdentifier(StringRef(Name).upper())<<" => { Str(";
    xsText(OS,Name);
    OS<<") },\n";
  }
  OS<<"SVEPattern.Unknown => { Str(\"\") }, } }; };\n"
    "func sve_pattern_from_id(id:USize):SVEPattern { match id do {\n";
  for (const auto &[Value,Name]:Patterns)
    OS<<Value<<"u => { SVEPattern."<<xsIdentifier(StringRef(Name).upper())<<" },\n";
  OS<<"_ => { SVEPattern.Unknown }, } };\nfunc parse_sve_pattern(text:StrView):SVEPattern {\n";
  for (const auto &[Value,Name]:Patterns) {
    OS<<"if text == "; xsText(OS,Name);
    OS<<"[..] then { return SVEPattern."<<xsIdentifier(StringRef(Name).upper())<<"; };\n";
  }
  OS<<"SVEPattern.Unknown };\nexport { SVEPattern, sve_pattern_from_id, parse_sve_pattern };\n";
}
unsigned a64AddressFieldWidth(CodeGenTarget &T, StringRef RenderMethod) {
  unsigned Width = 0;
  for (const auto *Inst : T.getInstructionsByEnumValue()) {
    if (Inst->isPseudo) continue;
    for (const auto &Operand : Inst->Operands) {
      const auto *ParserClass = Operand.Rec->getValue("ParserMatchClass");
      const auto *Class = ParserClass ? dyn_cast<DefInit>(ParserClass->getValue()) : nullptr;
      if (!Class) continue;
      const auto *Method = dyn_cast<StringInit>(Class->getDef()->getValueInit("RenderMethod"));
      if (Method) {
        if (Method->getValue() != RenderMethod) continue;
      } else {
        const auto *Name = dyn_cast<StringInit>(Class->getDef()->getValueInit("Name"));
        if (!Name || ("add" + Name->getValue() + "Operands").str() != RenderMethod)
          continue;
      }
      const Record *Def = Inst->TheDef;
      const auto *Field = Def->getValue(Operand.Name);
      const auto *Bits = Field ? dyn_cast<BitsInit>(Field->getValue()) : nullptr;
      if (!Bits || Bits->getNumBits() == 0)
        PrintFatalError(Def->getLoc(), "xda helper: missing address encoding field " + Operand.Name);
      const unsigned FieldWidth = Bits->getNumBits();
      std::set<unsigned> MappedBits;
      const auto *Encoding = Def->getValueAsBitsInit("Inst");
      for (unsigned Index = 0; Index < Encoding->getNumBits(); ++Index) {
        const auto *Slice = dyn_cast<VarBitInit>(Encoding->getBit(Index));
        const auto *Var = Slice ? dyn_cast<VarInit>(Slice->getBitVar()) : nullptr;
        if (!Var || Var->getName() != Operand.Name) continue;
        const unsigned Bit = Slice->getBitNum();
        if (Bit >= FieldWidth || !MappedBits.insert(Bit).second)
          PrintFatalError(Def->getLoc(), "xda helper: invalid address encoding map " + Operand.Name);
      }
      if (MappedBits.size() != FieldWidth)
        PrintFatalError(Def->getLoc(), "xda helper: incomplete address encoding map " + Operand.Name);
      if (Width != 0 && Width != FieldWidth)
        PrintFatalError(Def->getLoc(), "xda helper: inconsistent address field width for " + RenderMethod);
      Width = FieldWidth;
    }
  }
  if (Width == 0)
    PrintFatalError("xda helper: missing address field for " + RenderMethod);
  return Width;
}

std::string lowerConversion(CodeGenTarget &T,StringRef Name) {
  const std::string Prefix="sem.Conversion.";
  if (Name.starts_with("addExactFPImmOperands_LT_"))
    return Prefix+"ExactFloatOperand("+a64ExactFloatPair(T.getTargetRecord()->getRecords(),Name)+")";
  if (Name=="addSystemPStateFieldWithImm0_95_15Operands") return Prefix+"ProcessorStateOperand(false)";
  if (Name=="addSystemPStateFieldWithImm0_95_1Operands") return Prefix+"ProcessorStateOperand(true)";
  if (Name.starts_with("addLogicalImmOperands_LT_") || Name.starts_with("addLogicalImmNotOperands_LT_")) {
    if (auto Width=helperIntegerWidth(Name))
      return Prefix+"LogicalImmediateOperands("+utostr(*Width)+"u, "+
        (Name.starts_with("addLogicalImmNot")?"true":"false")+")";
  }
  auto Map=[&](StringRef Source,StringRef Dest) {
    return Prefix+"MappedRegisterOperands(sem.RegisterTransform { source = "+
      utostr(classIDByName(T,Source))+"u, destination = "+utostr(classIDByName(T,Dest))+"u })";
  };
  if (Name=="addGPR32as64Operands") return Map("GPR64","GPR32");
  if (Name=="addGPR64as32Operands") return Map("GPR32","GPR64");
  if (Name=="addVectorReg64Operands") return Map("FPR128","FPR64");
  if (Name.starts_with("addFPRasZPRRegOperands_LT_")) {
    auto Width=lastArg(Name);
    if (Width==8||Width==16||Width==32||Width==64||Width==128)
      return Map("FPR"+utostr(Width),"ZPR");
  }
  if (Name.starts_with("addVectorListOperands_LT_")) {
    const StringRef D[]={"FPR64","DD","DDD","DDDD"};
    const StringRef Q[]={"FPR128","QQ","QQQ","QQQQ"};
    const StringRef Z[]={"ZPR","ZPR2","ZPR3","ZPR4"};
    const StringRef P[]={"PPR","PPR2"};
    ArrayRef<StringRef> Classes;
    if (Name.contains("VecListIdx_95_DReg")) Classes=D;
    if (Name.contains("VecListIdx_95_QReg")) Classes=Q;
    if (Name.contains("VecListIdx_95_ZReg")) Classes=Z;
    if (Name.contains("VecListIdx_95_PReg")) Classes=P;
    auto Count=lastArg(Name);
    if (Count>0 && Count<=Classes.size())
      return Prefix+"VectorTupleOperands("+utostr(classIDByName(T,Classes[Count-1]))+"u)";
    return Prefix+"Unsupported";
  }
  if (Name.starts_with("addStridedVectorListOperands_LT_")) {
    auto Count=lastArg(Name);
    if (Count==2 || Count==4)
      return Prefix+"VectorTupleOperands("+utostr(classIDByName(T,Count==2?"ZPR2Strided":"ZPR4Strided"))+"u)";
    return Prefix+"Unsupported";
  }
  if (Name=="addMatrixOperands") return Prefix+"MatrixOperand";
  if (Name=="addMatrixTileListOperands") return Prefix+"MatrixTileListOperand";
  if (Name=="addComplexRotationEvenOperands") return Prefix+"ComplexRotationOperands(90u, 0u)";
  if (Name=="addComplexRotationOddOperands") return Prefix+"ComplexRotationOperands(180u, 90u)";
  if (Name=="addSIMDImmType10Operands") return Prefix+"SIMDBitMaskOperand";
  if (Name=="addSyspXzrPairOperand") return Prefix+"RegOperands";
  if (Name=="addUImm6Operands") return Prefix+"ImmOperands";
  if (Name=="addMemExtend8Operands") return Prefix+"MemExtendExplicitZero";
  if(Name == "addRegOperands") return "sem.Conversion.RegOperands";
  if(Name == "addVectorRegLoOperands") return "sem.Conversion.RegOperands";
  if(Name == "addVectorReg64Operands" || Name == "addVectorReg128Operands") return "sem.Conversion.VectorReg64Operands";
  if(Name == "addSysCROperands") return "sem.Conversion.SysCROperands";
  if(Name == "addMRSSystemRegisterOperands") return "sem.Conversion.SystemRegister(sem.SystemDirection.Read)";
  if(Name == "addMSRSystemRegisterOperands") return "sem.Conversion.SystemRegister(sem.SystemDirection.Write)";
  if(Name == "addImmOperands") return "sem.Conversion.ImmOperands";
  if(Name.starts_with("addImmScaledOperands_LT_")) return "sem.Conversion.ImmScaledOperands("+std::to_string(lastArg(Name))+"u)";
  if(Name.starts_with("addImmScaledRangeOperands_LT_")) return "sem.Conversion.ImmScaledRangeOperands("+std::to_string(lastArg(Name))+"u)";
  if(Name == "addCondCodeOperands") return "sem.Conversion.CondCodeOperands";
  if(Name == "addBarrierOperands" || Name == "addBarriernXSOperands") return "sem.Conversion.BarrierOperands";
  if(Name == "addFPImmOperands") return "sem.Conversion.FPImmOperands";
  if(Name == "addPSBHintOperands") return "sem.Conversion.PSBHintOperands";
  if(Name == "addBTIHintOperands") return "sem.Conversion.BTIHintOperands";
  if(Name == "addSVCROperands") return "sem.Conversion.SVCROperands";
  if(Name == "addPrefetchOperands") return "sem.Conversion.PrefetchOperands";
  if(Name == "addVectorIndexOperands") return "sem.Conversion.VectorIndexOperands";
  if(Name == "addBranchTarget26Operands") return "sem.Conversion.BranchTarget26Operands(26u)";
  if(Name == "addBranchTarget14Operands") return "sem.Conversion.BranchTarget14Operands(14u)";
  if(Name == "addPCRelLabel19Operands") return "sem.Conversion.PCRelLabel19Operands(19u)";
  if(Name.starts_with("addUImm12OffsetOperands_LT_")) return "sem.Conversion.UImm12OffsetOperands("+std::to_string(lastArg(Name))+"u)";
  if (Name == "addAdrLabelOperands" || Name == "addAdrpLabelOperands")
    return ("sem.Conversion." + Name.drop_front(3) + "(" +
            Twine(a64AddressFieldWidth(T, Name)) + "u)").str();
  if(Name == "addShifterOperands") return "sem.Conversion.ShifterOperands";
  if(Name == "addExtendOperands") return "sem.Conversion.ExtendOperands";
  if(Name == "addExtend64Operands") return "sem.Conversion.Extend64Operands";
  if(Name == "addMemExtendOperands" || Name == "addMemExtend8Operands") return "sem.Conversion.MemExtendOperands";
  if(Name.starts_with("addMOVZMovAliasOperands_LT_")) return "sem.Conversion.MOVZMovAliasOperands("+std::to_string(lastArg(Name))+"u)";
  if(Name.starts_with("addMOVNMovAliasOperands_LT_")) return "sem.Conversion.MOVNMovAliasOperands("+std::to_string(lastArg(Name))+"u)";
  if(Name.starts_with("addImmWithOptionalShiftOperands_LT_") ||
     Name.starts_with("addImmNegWithOptionalShiftOperands_LT_")) {
    unsigned Width=lastArg(Name);
    if (Width!=8 && Width!=12) return "sem.Conversion.Unsupported";
    return "sem.Conversion.ShiftedImmediateOperands(sem.ShiftedConversion { width = "+
      utostr(Width)+"u, negate = "+(Name.starts_with("addImmNeg")?"true":"false")+" })";
  }
  if(Name == "addLogicalImmOperands_LT_int64_95_t_GT_") return "sem.Conversion.LogicalImmOperands64";
  if(Name == "addLogicalImmOperands_LT_int32_95_t_GT_") return "sem.Conversion.LogicalImmOperands32";
  if(Name.starts_with("addMOVZMovAliasOperands")) return "sem.Conversion.MOVZMovAliasOperandsNoOp";
  return "sem.Conversion.Unsupported";
}
std::string helperMangle(StringRef S) {
  std::string Out;
  for(unsigned char C:S) {
    if(isalnum(C)) Out+=C;
    else if(C=='<') Out+="_LT_";
    else if(C=='>') Out+="_GT_";
    else if(C==':') Out+="_COLON_";
    else Out+="_"+std::to_string(unsigned(C))+"_";
  } return Out;
}
void emitA64RecordUtilities(CodeGenTarget &T,RecordKeeper &RK,raw_ostream &OS) {
  emitA64Runtime(T,OS);
  emitA64SVEPatterns(RK,OS);
  emitA64SystemRegisters(RK,OS);
  emitA64StateOperands(RK,OS);
  emitA64ExactFloats(RK,OS);
  EmitA64NamedOperands(RK,OS);
  emitA64PrefetchHints(RK,OS);
}
void EmitA64RecordMetadata(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName()!="AArch64") PrintFatalError("xda: A64 record metadata requires AArch64");
  OS<<"# GENERATED by LLVM 17.0.6 from AArch64 helper records.\n"
      "import { U64 } from \"builtins\";\n"
      "import sem from \"../../isa/aarch64/semantics\";\n";
  emitA64RecordUtilities(T,RK,OS);
}
static TableGen::Emitter::Opt A64RecordMetadata(
    "gen-xda-a64-record-metadata",EmitFormattedXS<EmitA64RecordMetadata>,
    "Generate A64 register and named operand helper identities");
} // namespace
