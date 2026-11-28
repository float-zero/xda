// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Canonical commands and filtered alias programs share the LLVM writer model.
struct A64RecordPrintBinding {
  std::string Action;
  unsigned Count;
  std::string Guard;
};

std::optional<unsigned> a64PrintNumber(StringRef S) {
  unsigned Number=0;
  return S.trim().getAsInteger(10,Number)?std::nullopt:std::optional(Number);
}
std::optional<unsigned> a64PrintChar(StringRef S) {
  S=S.trim();
  if (S=="0") return 0u;
  if (S.size()==3 && S.front()=='\'' && S.back()=='\'') return uint8_t(S[1]);
  return std::nullopt;
}
std::optional<unsigned> a64PrintIntegerWidth(StringRef T) {
  if (!T.consume_front("int")) return std::nullopt;
  if (!T.consume_back("_t")) return std::nullopt;
  auto Width=a64PrintNumber(T);
  if (Width && (*Width==8||*Width==16||*Width==32||*Width==64)) return Width;
  return std::nullopt;
}

std::optional<unsigned> a64PrinterElement(unsigned Width) {
  switch (Width) {
  case 0: return 0u;
  case 8: return 'b';
  case 16: return 'h';
  case 32: return 's';
  case 64: return 'd';
  case 128: return 'q';
  default: return std::nullopt;
  }
}
std::optional<StringRef> a64ExactFPSpelling(RecordKeeper &RK,StringRef Identity) {
  if (!Identity.consume_front("AArch64ExactFPImm::")) return std::nullopt;
  for (const auto *R:RK.getAllDerivedDefinitions("ExactFPImm"))
    if (R->getValueAsString("Name")==Identity) return R->getValueAsString("Repr");
  return std::nullopt;
}

unsigned a64PrinterRecordEncoding(const Record &R) {
  const auto *Bits=R.getValueAsBitsInit("Encoding");
  unsigned Result=0;
  for (unsigned I=0;I<Bits->getNumBits();++I) {
    auto *B=dyn_cast<BitInit>(Bits->getBit(I));
    if (!B || I>=32) PrintFatalError("xda: unresolved writer operand encoding");
    if (B->getValue()) Result|=1u<<I;
  }
  return Result;
}
std::optional<std::string> lowerA64AliasPredicate(const Record &R,StringRef Operand,StringRef Value) {
  auto Code=R.getValueAsString("MCOperandPredicate");
  auto Guard="mi.is_imm("+Operand.str()+") and ";
  StringRef Hint;
  unsigned Xor=0;
  if (Code.contains("lookupBTIByEncoding") && Code.contains("getImm() ^ 32")) {
    Hint="BTI";
    Xor=32;
  } else if (Code.contains("lookupPSBByEncoding") && Code.contains("getImm()"))
    Hint="PSB";
  if (!Hint.empty()) {
    std::string Test;
    for (const auto *Option:R.getRecords().getAllDerivedDefinitions(Hint)) {
      if (!Test.empty()) Test+=" or ";
      Test+=Value.str()+" == "+utostr(a64PrinterRecordEncoding(*Option)^Xor)+"u";
    }
    if (Test.empty()) return std::nullopt;
    return Guard+"("+Test+")";
  }
  if (Code.contains("getImm() != AArch64CC::AL") &&
      Code.contains("getImm() != AArch64CC::NV"))
    return Guard+Value.str()+" < 14u";
  auto Start=Code.find("isSVEMaskOfIdenticalElements<");
  if (Start!=StringRef::npos && Code.contains("decodeLogicalImmediate(MCOp.getImm(), 64)")) {
    auto Type=Code.drop_front(Start+StringRef("isSVEMaskOfIdenticalElements<").size()).split('>').first;
    auto Width=a64PrintIntegerWidth(Type);
    if (!Width) return std::nullopt;
    return "engine.record_sve_logical_alias(mi, "+Operand.str()+", "+
      utostr(*Width)+"u, "+(Code.contains("isSVEMoveMaskPreferredLogicalImmediate")?"true":"false")+")";
  }
  return std::nullopt;
}
std::optional<A64RecordPrintBinding> lowerA64RecordPrint(
    const CodeGenInstruction &Inst,StringRef Method,StringRef Modifier,bool PCRel,unsigned Operand) {
  if (!Modifier.empty() || Inst.Operands.empty() ||
      Operand>=Inst.Operands.back().MIOperandNo+Inst.Operands.back().MINumOperands)
    return std::nullopt;
  auto O=utostr(Operand)+"u";
  auto Wide="mi.val("+O+")";
  auto V="("+Wide+" as USize)";
  auto Reg="mi.reg("+O+")";
  auto Call=[&](const Twine &Body,unsigned Count=1u) -> std::optional<A64RecordPrintBinding> {
    return A64RecordPrintBinding{("engine."+Body+";\n").str(),Count};
  };
  if (PCRel) {
    StringRef Kind;
    if (Method=="printAlignedLabel") Kind="WordOffset";
    else if (Method=="printAdrAdrpLabel") {
      auto Sub=Inst.Operands.getSubOperandNumber(Operand);
      const auto *Op=Inst.Operands[Sub.first].Rec;
      if (!Op->getValue("ParserMatchClass")) return std::nullopt;
      auto P=Op->getValueAsDef("ParserMatchClass")->getValueAsString("ParserMethod");
      if (P=="tryParseAdrLabel") Kind="ByteOffset";
      else if (P=="tryParseAdrpLabel") Kind="PageOffset";
    }
    if (Kind.empty()) return std::nullopt;
    return Call("record_print_pc(w, b, "+Wide+", sem.LabelKind."+Kind+")");
  }
  if (auto *Prefetch=a64PrefetchPrinter(Method))
    return Call("record_print_prefetch(w, b, "+V+", sem.PrefetchDomain."+Prefetch->Variant+")");

  auto [Base,Parameter]=Method.split('<');
  if (Base!=Method && !Parameter.consume_back(">")) return std::nullopt;
  SmallVector<StringRef,4> Args;
  if (Base!=Method && !Parameter.empty()) Parameter.split(Args,',');
  auto Arg=[&](unsigned I) { return I<Args.size()?Args[I].trim():StringRef(); };
  auto Number=[&](unsigned I) { return a64PrintNumber(Arg(I)); };
  auto Char=[&](unsigned I) { return a64PrintChar(Arg(I)); };
  auto N=[](unsigned X) { return utostr(X)+"u"; };
  if (Base=="printOperand" && Args.empty()) return Call("print_operand_m(w, mi, "+O+", 0u, b)");
  if (Base=="printGPR64as32" && Args.empty()) return Call("print_gpr64as32(w, b, "+Reg+")");
  if (Base=="printGPR64x8" && Args.empty())
    return A64RecordPrintBinding{"engine.print_gpr64x8(w, b, "+Reg+");\n",1u,
      "mi.is_reg("+O+") and engine.valid_gpr64x8(w, "+Reg+")"};
  if (Base=="printVRegOperand" && Args.empty()) return Call("print_reg_vreg(w, b, "+Reg+")");
  if (Base=="printImm" && Args.empty()) return Call("record_print_imm(b, "+Wide+")");
  if (Base=="printImmHex" && Args.empty()) return Call("record_print_hex(b, "+Wide+")");
  if (Base=="printShifter" && Args.empty()) return Call("print_shifter(w, b, mi, "+O+")");
  if (Base=="printArithExtend" && Args.empty()) return Call("print_arith_extend(w, b, mi, "+O+")");
  if (Base=="printAddSubImm" && Args.empty()) return Call("print_addsub_imm(w, b, mi, "+O+")",2);
  if (Base=="printShiftedRegister" && Args.empty())
    return Call("print_reg(w, b, "+Reg+"); engine.print_shifter(w, b, mi, "+N(Operand+1u)+")",2);
  if (Base=="printExtendedRegister" && Args.empty())
    return Call("print_reg(w, b, "+Reg+"); engine.print_arith_extend(w, b, mi, "+N(Operand+1u)+")",2);
  if (Base=="printMRSSystemRegister" && Args.empty())
    return Call("sysreg(w, b, "+V+", sem.SystemDirection.Read)");
  if (Base=="printMSRSystemRegister" && Args.empty())
    return Call("sysreg(w, b, "+V+", sem.SystemDirection.Write)");
  if (Base=="printFPImmOperand" && Args.empty()) return Call("record_print_fp(b, "+V+")");
  if (Base=="printSVEPattern" && Args.empty()) return Call("sve_pattern(b, "+V+")");
  if (Base=="printSVEVecLenSpecifier" && Args.empty()) return Call("record_print_option(b, "+V+", sem.NamedDomain.VectorLength)");
  if (Base=="printPSBHintOp" && Args.empty()) return Call("record_print_option(b, "+V+", sem.NamedDomain.PSB)");
  if (Base=="printBTIHintOp" && Args.empty()) return Call("record_print_option(b, "+V+", sem.NamedDomain.BTI)");
  if (Base=="printBarrierOption" && Args.empty())
    return Call("record_print_option(b, "+V+", sem.NamedDomain."+a64BarrierDomain(*Inst.TheDef)+")");
  if (Base=="printBarriernXSOption" && Args.empty())
    return Call("record_print_option(b, "+V+", sem.NamedDomain.BarrierXS)");
  if (Base=="printSysCROperand" && Args.empty()) return Call("record_print_cr(b, "+V+")");
  if (Base=="printCondCode" && Args.empty()) return Call("record_print_cc(b, "+V+")");
  if (Base=="printInverseCondCode" && Args.empty()) return Call("record_print_cc(b, "+V+" ^ 1u)");
  if (Base=="printSIMDType10Operand" && Args.empty()) return Call("record_print_simd10(b, "+V+")");
  if (Base=="printMatrixTile" && Args.empty()) return Call("print_reg(w, b, "+Reg+")");
  if (Base=="printMatrixTileList" && Args.empty()) return Call("record_print_matrix_list(w, b, "+V+")");
  if (Base=="printMatrixIndex" && Args.empty()) return Call("record_print_index(b, "+V+")");
  if (Base=="printSyspXzrPair" && Args.empty()) return Call("record_print_register_pair(w, b, "+V+")");
  if (Base=="printSVCROp" && Args.empty()) return A64RecordPrintBinding{"print_svcr(w, b, "+V+");\n",1u};
  if (Base=="printSystemPStateField" && Args.empty())
    return A64RecordPrintBinding{"print_pstate(w, b, "+V+");\n",1u};

  if (Base=="printSVERegOp" && Args.empty()) return Call("sve_reg(w, b, "+V+", 0u)");
  if (Base=="printVectorIndex" && Args.empty()) return Call("record_print_lane(b, "+V+")");
  if (Args.size()==1u) {
    if (auto X=Number(0)) {
      if ((Base=="printUImm12Offset"||Base=="printImmScale") && *X>0)
        return Call("record_print_imm(b, "+Wide+" * "+utostr(*X)+"u64)");
      if (Base=="printSImm" && *X>0 && *X<=64)
        return Call("record_print_signed(b, "+Wide+", "+N(*X)+")");
      if (Base=="printPostIncOperand") return Call("post_inc(w, b, mi, "+O+", "+N(*X)+")");
      if (Base=="printVectorIndex" && *X>0) return Call("record_print_lane(b, "+V+" * "+N(*X)+")");
      if (Base=="printPredicateAsCounter") return Call("pred_as_counter(w, b, "+V+", "+N(*X)+")");
      if (Base=="printGPRSeqPairsClassOperand" && (*X==32 || *X==64))
        return Call("gpr_seq_pairs(w, b, "+V+", "+N(*X)+")");
      if (Base=="printZPRasFPR") return Call("zpr_as_fpr(w, b, "+V+", "+N(*X)+")");
      if (Base=="printMatrix") {
        auto Suffix=a64PrinterElement(*X);
        if (!Suffix) return std::nullopt;
        return Call("sve_reg(w, b, "+V+", "+N(*Suffix)+")");
      }
      if (Base=="printMatrixTileVector" && *X<=1)
        return Call("record_print_matrix_vector(w, b, "+V+", "+(*X?"true":"false")+")");
    }
    if (auto X=Char(0); X && Base=="printSVERegOp")
      return Call("sve_reg(w, b, "+V+", "+N(*X)+")");
    auto T=Arg(0);
    bool Signed=!T.consume_front("u");
    if (auto Width=a64PrintIntegerWidth(T)) {
      if (Base=="printImm8OptLsl")
        return Call("record_print_imm8_lsl(w, b, mi, "+O+", "+(Signed?"true":"false")+")",2);
      if (Base=="printLogicalImm")
        return Call("record_print_logical(b, "+V+", "+N(*Width)+")");
      if (Base=="printSVELogicalImm")
        return Call("record_print_sve_logical(b, "+V+", "+N(*Width)+")");
    }
  }
  if (Args.size()==2u) {
    if (Base=="printTypedVectorList" && Number(0) && Char(1))
      return Call("record_print_vector_list(w, b, "+V+", "+N(*Number(0))+", "+N(*Char(1))+")");
    if (Base=="printMemExtend" && Char(0) && Number(1))
      return Call("mem_extend(w, b, mi, "+O+", "+N(*Char(0))+", "+N(*Number(1))+")",2);
    if (Base=="printComplexRotationOp" && Number(0) && Number(1))
      return Call("complex_rot(b, "+V+", "+N(*Number(0))+", "+N(*Number(1))+")");
    if (Base=="printImmRangeScale" && Number(0) && Number(1))
      return Call("record_print_range(b, "+Wide+", "+N(*Number(0))+", "+N(*Number(1))+")");
    if (Base=="printExactFPImm") {
      auto L=a64ExactFPSpelling(Inst.TheDef->getRecords(),Arg(0));
      auto R=a64ExactFPSpelling(Inst.TheDef->getRecords(),Arg(1));
      if (!L || !R) return std::nullopt;
      std::string Body;
      raw_string_ostream OS(Body);
      OS<<"exact_fp_choice(b, "<<V<<", "; xsText(OS,*L); OS<<"[..], ";
      xsText(OS,*R); OS<<"[..])";
      return Call(OS.str());
    }
  }
  if (Base=="printRegWithShiftExtend" && Args.size()==4u &&
      (Arg(0)=="true"||Arg(0)=="false") && Number(1) && Char(2) && Char(3))
    return Call("record_print_shift_extend(w, b, mi, "+O+", "+Arg(0)+", "+
                N(*Number(1))+", "+N(*Char(2))+", "+N(*Char(3))+")");
  return std::nullopt;
}

std::optional<std::string> lowerA64AliasCondition(CodeGenTarget &T,const llvm::xda::AliasCondition &C) {
  auto O=utostr(C.Operand)+"u";
  auto Wide="mi.val("+O+")";
  auto V="("+Wide+" as USize)";
  switch (C.Kind) {
  case llvm::xda::AliasConditionKind::RegisterClass:
    return "engine.record_register_in_class(w, mi, "+O+", "+
      utostr(classIDByName(T,C.Constraint->getName()))+"u)";
  case llvm::xda::AliasConditionKind::TiedRegister: {
    auto Other=utostr(C.Value)+"u";
    return "mi.is_reg("+O+") and mi.is_reg("+Other+") and mi.reg("+O+") == mi.reg("+Other+")";
  }
  case llvm::xda::AliasConditionKind::Immediate:
    return "mi.is_imm("+O+") and "+Wide+" == "+utostr(static_cast<uint64_t>(C.Value))+"u64";
  case llvm::xda::AliasConditionKind::Register: {
    auto Reg=C.Constraint?a64RegisterID(T,C.Constraint->getName()):0u;
    return "mi.is_reg("+O+") and mi.reg("+O+") == "+utostr(Reg)+"u";
  }
  case llvm::xda::AliasConditionKind::Target:
    return lowerA64AliasPredicate(*C.Constraint,O,V);
  }
  return std::nullopt;
}

void EmitA64NamedPrint(RecordKeeper &RK,raw_ostream &OS,
                       const std::map<const Record *,unsigned> &FeatureIDs,
                       StringRef Function,ArrayRef<StringRef> Domains) {
  // AArch64InstPrinter tries the ordinary PState range before the restricted
  // range; the record's feature predicate gates its spelling.
  std::map<unsigned,std::vector<const Record *>> Names;
  for (const auto &Domain:Domains)
    for (const auto *R:RK.getAllDerivedDefinitions(Domain))
      Names[a64PrinterRecordEncoding(*R)].push_back(R);
  if (Names.empty()) PrintFatalError("xda: empty A64 named writer domain");
  std::map<std::string,unsigned> Indices;
  for (const auto &[Record,ID]:FeatureIDs) Indices.emplace(Record->getName().str(),ID);
  OS<<"func "<<Function<<"(w:engine.PrintState, b:strbuf.StrBuf, value:USize) { match value do {\n";
  for (const auto &[Value,Candidates]:Names) {
    OS<<Value<<"u => {\n";
    for (const auto *R:Candidates) {
      OS<<"if ";
      if (R->isSubClassOf("SVCR")) OS<<"true";
      else emitA64HaveFeatures(OS,a64OperandFeatures(*R,Indices),Indices.at("FeatureAll"),"w.feats");
      OS<<" then { b.push_str(";
      xsText(OS,R->getValueAsString("Name"));
      OS<<"[..]); return; };\n";
    }
    OS<<"engine.record_print_imm(b, value as U64); },\n";
  }
  OS<<"_ => { engine.record_print_imm(b, value as U64); }, } };\n";
}

std::string lowerA64PrinterPrelude(const CodeGenInstruction &I) {
  auto *Def=I.TheDef;
  auto *Bits=Def->getValueAsBitsInit("Inst");
  if (Bits->getNumBits()!=32) return {};
  if (Def->isSubClassOf("BasePrefetchRO")) {
    auto *Option=dyn_cast<BitInit>(Bits->getBit(13));
    if (!Option || I.Operands.size()!=4 || I.Operands[3].MINumOperands!=2)
      PrintFatalError(Def->getLoc(),"xda: unexpected register-offset prefetch layout");
    const auto Range=llvm::find_if(A64PrefetchDomains,[](const auto &D) {
      return D.Domain==A64PrefetchDomain::Range;
    });
    return (Twine("engine.record_try_range_prefetch(w, mi, b, ")+
      (Option->getValue()?"true":"false")+", \""+StringRef(Range->RecordClass).lower()+"\"[..])").str();
  }
  auto *High=dyn_cast<BitInit>(Bits->getBit(31));
  auto *OpHigh=dyn_cast<BitInit>(Bits->getBit(30));
  auto *OpLow=dyn_cast<BitInit>(Bits->getBit(29));
  if (!High || !OpHigh || !OpLow) return {};
  auto Width=High->getValue()?"64u":"32u";
  unsigned Operation=(unsigned(OpHigh->getValue())<<1u)|unsigned(OpLow->getValue());
  StringRef Kind;
  if (Def->isSubClassOf("BaseMoveImmediate")) {
    if (Operation==0u) Kind="Ones";
    if (Operation==2u) Kind="Zero";
  } else if (Def->isSubClassOf("BaseLogicalImm") && Operation==1u) Kind="Logical";
  if (Kind.empty()) return {};
  return (Twine("engine.record_try_move(w, mi, b, ")+Width+", sem.MoveAliasKind."+Kind+")").str();
}

void EmitA64RecordWriter(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName()!="AArch64") PrintFatalError("xda: A64 record writer requires AArch64");
  const auto &Instructions=T.getInstructionsByEnumValue();
  const auto Writer=llvm::xda::collectWriterModel(RK,llvm::xda::WriterContents::Complete);
  OS<<"# GENERATED from LLVM 17.0.6 AsmWriterInst and alias rules.\n"
      "import { U64 } from \"builtins\";\n"
      "import engine from \"../../isa/aarch64/writer\";\n"
      "import model from \"../../core/mc\";\n"
      "import sem from \"../../isa/aarch64/semantics\";\n"
      "import strbuf from \"std/strbuf\";\n";
  auto Features=RK.getAllDerivedDefinitions("SubtargetFeature");
  llvm::sort(Features,LessRecord());
  std::map<const Record *,unsigned> FeatureIDs;
  for (unsigned I=0;I<Features.size();++I) FeatureIDs.emplace(Features[I],I);
  EmitA64NamedPrint(RK,OS,FeatureIDs,"print_svcr",{"SVCR"});
  EmitA64NamedPrint(RK,OS,FeatureIDs,"print_pstate",{"PStateImm0_15","PStateImm0_1"});
  emitA64SystemAliasWriter(RK,OS,false);
  emitA64SystemAliasWriter(RK,OS,true);

  struct Program { unsigned Opcode,Shape,Required; std::string Guard; };
  std::vector<Program> Canonical;
  std::map<std::string,unsigned> Shapes;
  std::map<const Record *,unsigned> IDs;
  std::map<std::string,unsigned> Missing;
  std::vector<std::pair<unsigned,std::string>> Prelude;
  auto SystemAliasOpcode=a64SystemAliasOpcode(T);
  const auto [PairedSystemOpcode,ZeroPairSystemOpcode]=a64PairedSystemOpcodes(T);
  auto Literal=[&](raw_ostream &Out,StringRef Text) {
    Out<<"b.push_str("; xsText(Out,Text); Out<<"[..]);\n";
  };
  auto ShapeFor=[&](const std::string &Body) {
    auto [Shape,Fresh]=Shapes.emplace(Body,Shapes.size());
    if (Fresh)
      OS<<"func program"<<Shape->second<<"(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf) {\n"
        <<Body<<"};\n";
    return Shape->second;
  };

  for (unsigned ID=0;ID<Instructions.size();++ID) {
    const auto &Inst=*Instructions[ID];
    IDs[Inst.TheDef]=ID;
    if (Inst.AsmString.empty() || Inst.isPseudo || Inst.isCodeGenOnly) continue;
    if (Inst.TheDef->isSubClassOf("CRmSystemI") &&
        a64BarrierDomain(*Inst.TheDef)=="TraceBarrier") {
      auto Named=RK.getAllDerivedDefinitions("TSB");
      if (Named.size()!=1)
        PrintFatalError(Inst.TheDef->getLoc(),"xda: unexpected trace barrier domain");
      auto Mnemonic=StringRef(Inst.AsmString).split('\t').first;
      OS<<"func trace_barrier"<<ID<<"(b:strbuf.StrBuf):Bool {\n";
      Literal(OS,"\t"+Mnemonic.str()+"\t"+Named.front()->getValueAsString("Name").lower());
      OS<<"true };\n";
      Prelude.push_back({ID,"trace_barrier"+utostr(ID)+"(b)"});
    } else if (SystemAliasOpcode && ID==*SystemAliasOpcode)
      Prelude.push_back({ID,"print_system_alias(w, mi, b)"});
    else if (ID==PairedSystemOpcode || ID==ZeroPairSystemOpcode)
      Prelude.push_back({ID,"print_paired_system_alias(w, mi, b)"});
    else if (auto Format=a64BitfieldFormat(Inst)) {
      auto Feature=FeatureIDs.find(RK.getDef("HasV8_2aOps"));
      if (Feature==FeatureIDs.end()) PrintFatalError("xda: missing bitfield alias feature identity");
      emitA64BitfieldPrint(Inst,*Format,ID,Feature->second,OS);
      Prelude.push_back({ID,"bitfield_preferred"+utostr(ID)+"(w, mi, b)"});
    }
    else if (auto Action=lowerA64PrinterPrelude(Inst); !Action.empty())
      Prelude.push_back({ID,std::move(Action)});
    std::string Text;
    raw_string_ostream Body(Text);
    unsigned Required=0;
    std::string Guard;
    bool Complete=true;
    for (const auto &Op:Writer.Canonical.at(ID)) {
      if (Op.Kind==xda::WriterCommandKind::Text) {
        Literal(Body,PrinterLiteral(Op.Text));
      } else if (Op.Kind==xda::WriterCommandKind::Operand) {
        auto Action=lowerA64RecordPrint(Inst,Op.Helper,Op.Modifier,Op.PCRel,Op.Operand);
        if (!Action) { ++Missing[Op.Helper]; Complete=false; continue; }
        Body<<Action->Action;
        if (!Action->Guard.empty()) Guard+=" and ("+Action->Guard+")";
        Required=std::max(Required,Op.Operand+Action->Count);
      } else if (Op.Text!="return;") {
        ++Missing["literal statement"];
        Complete=false;
      }
    }
    if (Complete && !Body.str().empty()) Canonical.push_back({ID,ShapeFor(Body.str()),Required,std::move(Guard)});
  }
  std::map<unsigned,std::vector<unsigned>> AliasRows;
  unsigned AliasID=0;
  for (const auto &Alias:Writer.Aliases) {
    const auto &Inst=*Instructions[IDs.at(Alias.Result)];
    bool Complete=true;
    std::string Text,Predicate;
    raw_string_ostream Body(Text),Check(Predicate);
    Check<<"mi.used == "<<Alias.OperandCount<<"u";
    for (const auto *Pred:Alias.Features)
      Check<<" and "<<a64DecoderFeature(Pred->getValueInit("AssemblerCondDag"),FeatureIDs,"w.feats");
    for (const auto &Condition:Alias.Conditions) {
      auto P=lowerA64AliasCondition(T,Condition);
      if (!P || Condition.Operand>=Alias.OperandCount) {
        ++Missing[Condition.Constraint?Condition.Constraint->getName().str():"alias operand bounds"];
        Complete=false;
        continue;
      }
      Check<<" and ("<<*P<<")";
    }
    for (const auto &Part:Alias.Program) {
      if (Part.Kind==llvm::xda::AliasPrintKind::Text) {
        Literal(Body,PrinterLiteral(Part.Text));
        continue;
      }
      auto Action=lowerA64RecordPrint(Inst,Part.Helper,"",Part.PCRel,Part.Operand);
      if (!Action || Part.Operand+Action->Count>Alias.OperandCount) {
        ++Missing[Part.Helper];
        Complete=false;
        continue;
      }
      Body<<Action->Action;
      if (!Action->Guard.empty()) Check<<" and ("<<Action->Guard<<")";
    }
    if (!Complete || Body.str().empty()) continue;
    auto Shape=ShapeFor(Body.str());
    OS<<"func alias"<<AliasID<<"(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool {\n"
      <<"if not ("<<Check.str()<<") then { return false; };\n"
      <<"program"<<Shape<<"(w, mi, b); true };\n";
    AliasRows[IDs.at(Alias.Result)].push_back(AliasID++);
  }
  for (unsigned Start=0;Start<Canonical.size();Start+=64) {
    OS<<"func canonical"<<Start<<"(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool { match mi.opcode do {\n";
    for (unsigned I=Start;I<Canonical.size()&&I<Start+64;++I) {
      const auto &P=Canonical[I];
      OS<<P.Opcode<<"u => { if mi.used < "<<P.Required<<"u then { return false; }; ";
      if (!P.Guard.empty()) OS<<"if not (true"<<P.Guard<<") then { return false; }; ";
      OS<<"program"<<P.Shape<<"(w, mi, b); true },\n";
    }
    OS<<"_ => { false }, } };\n";
  }
  std::vector<unsigned> AliasOpcodes;
  for (const auto &[Opcode,Rows]:AliasRows) AliasOpcodes.push_back(Opcode);
  for (unsigned Start=0;Start<AliasOpcodes.size();Start+=64) {
    OS<<"func alias_page"<<Start<<"(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool { match mi.opcode do {\n";
    for (unsigned I=Start;I<AliasOpcodes.size()&&I<Start+64;++I) {
      unsigned Op=AliasOpcodes[I];
      OS<<Op<<"u => {\n";
      for (unsigned Alias:AliasRows.at(Op))
        OS<<"if alias"<<Alias<<"(w, mi, b) then { return true; };\n";
      OS<<"false },\n";
    }
    OS<<"_ => { false }, } };\n";
  }
  OS<<"func try_alias(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool {\n";
  for (unsigned Start=0;Start<AliasOpcodes.size();Start+=64)
    OS<<"if mi.opcode <= "<<AliasOpcodes[std::min<size_t>(Start+63,AliasOpcodes.size()-1)]
      <<"u then { return alias_page"<<Start<<"(w, mi, b); };\n";
  OS<<"false };\n";
  OS<<"func preferred_alias(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool { match mi.opcode do {\n";
  for (const auto &[Opcode,Action]:Prelude)
    OS<<Opcode<<"u => { "<<Action<<" },\n";
  OS<<"_ => { false }, } };\n";
  OS<<"func print(w:engine.PrintState, mi:model.Mc, address:U64, b:strbuf.StrBuf):Bool {\n"
      "w.address = address; if preferred_alias(w, mi, b) then { return true; };\n"
      "if try_alias(w, mi, b) then { return true; };\n";
  for (unsigned Start=0;Start<Canonical.size();Start+=64)
    OS<<"if mi.opcode <= "<<Canonical[std::min<size_t>(Start+63,Canonical.size()-1)].Opcode
      <<"u then { return canonical"<<Start<<"(w, mi, b); };\n";
  OS<<"false };\nexport { print };\n";
  errs()<<"xda: direct A64 canonical writer="<<Canonical.size()<<" aliases="<<AliasID
        <<"/"<<Writer.Aliases.size()<<" shapes="<<Shapes.size()<<"\n";
  for (const auto &[Method,Count]:Missing) errs()<<"xda: unsupported A64 writer "<<Method<<" uses="<<Count<<"\n";
}

static TableGen::Emitter::Opt A64RecordWriter(
    "gen-xda-a64-record-writer",EmitFormattedXS<EmitA64RecordWriter>,
    "Compile LLVM A64 canonical and alias writer rules into direct XS");
