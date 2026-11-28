// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// LLVM AArch64AsmParser::parseSysAlias and AArch64InstPrinter::printSysAlias.
// Names, feature requirements and argument arity come from the searchable tables.
struct A64SystemAlias {
  std::string Mnemonic, Name;
  unsigned Encoding;
  bool NeedsReg;
  std::vector<unsigned> Features;
  bool PredictionRestriction=false;
};

std::vector<A64SystemAlias> collectA64SystemAliases(RecordKeeper &RK) {
  auto IDs=a64OperandFeatureIDs(RK);
  std::vector<A64SystemAlias> Result;
  std::set<std::pair<std::string,std::string>> Names;
  for (StringRef Class:{"AT","DC","IC","TLBIEntry"}) {
    std::string Mnemonic=Class=="TLBIEntry"?"tlbi":Class.lower();
    for (const auto *R:RK.getAllDerivedDefinitions(Class)) {
      unsigned Encoding=a64NamedEncoding(*R,"Encoding");
      if (R->getValueAsBitsInit("Encoding")->getNumBits()!=14)
        PrintFatalError(R->getLoc(),"xda: unexpected SYS alias encoding width");
      bool NeedsReg=!R->getValue("NeedsReg") || R->getValueAsBit("NeedsReg");
      std::vector<unsigned> Features;
      if (Class=="TLBIEntry") {
        for (StringRef Field:{"Requires","ExtraRequires"}) {
          for (StringRef Name:R->getValueAsListOfStrings(Field)) {
            if (!Name.consume_front("AArch64::"))
              PrintFatalError(R->getLoc(),"xda: malformed TLBI feature");
            auto ID=IDs.find(Name.str());
            if (ID==IDs.end())
              PrintFatalError(R->getLoc(),"xda: unknown TLBI feature");
            Features.push_back(ID->second);
          }
        }
        llvm::sort(Features);
        Features.erase(std::unique(Features.begin(),Features.end()),Features.end());
      } else if (R->getValue("Requires")) {
        Features=a64OperandFeatures(*R,IDs);
      }
      std::string Name=R->getValueAsString("Name").lower();
      if (!Names.emplace(Mnemonic,Name).second)
        PrintFatalError(R->getLoc(),"xda: duplicate system alias name");
      Result.push_back({Mnemonic,Name,Encoding,NeedsReg,std::move(Features)});
    }
  }
  // The RCTX grammar and opc2 mapping are specified by the two C++ helpers
  // above. LLVM 17 has no searchable prediction-restriction record family.
  const StringRef Restrictions[]={"cfp","dvp","cosp","cpp"};
  unsigned Predicate=IDs.at("FeaturePredRes");
  unsigned Predicate2=IDs.at("FeatureSPECRES2");
  for (unsigned I=0;I<std::size(Restrictions);++I) {
    std::vector<unsigned> Requires{Predicate};
    if (I==2) Requires.push_back(Predicate2);
    unsigned Encoding=(3u<<11u)|(7u<<7u)|(3u<<3u)|(4u+I);
    Result.push_back({Restrictions[I].str(),"rctx",Encoding,true,std::move(Requires),true});
  }
  return Result;
}

std::optional<unsigned> a64SystemAliasOpcode(CodeGenTarget &T) {
  const auto &Instructions=T.getInstructionsByEnumValue();
  std::optional<unsigned> Result;
  for (unsigned I=0;I<Instructions.size();++I) {
    auto &Inst=*Instructions[I];
    if (!Inst.TheDef->isSubClassOf("SystemXtI") ||
        Inst.Operands.size()!=5 || !StringRef(Inst.AsmString).starts_with("sys\t"))
      continue;
    if (Result) PrintFatalError("xda: ambiguous scalar system alias machine instruction");
    Result=I;
  }
  return Result;
}

std::pair<unsigned,unsigned> a64PairedSystemOpcodes(CodeGenTarget &T) {
  const auto &Instructions=T.getInstructionsByEnumValue();
  std::optional<unsigned> Pair, Zero;
  for (unsigned I=0;I<Instructions.size();++I) {
    const auto &Inst=*Instructions[I];
    if (!Inst.TheDef->isSubClassOf("BaseSystemI") || Inst.Operands.size()!=5) continue;
    if (Inst.TheDef->isSubClassOf("SystemPXtI")) {
      if (Pair) PrintFatalError("xda: ambiguous paired system instruction");
      Pair=I;
    } else if (Inst.Operands[4].Rec->getName()=="SyspXzrPairOperand") {
      if (Zero) PrintFatalError("xda: ambiguous zero-pair system instruction");
      Zero=I;
    }
  }
  if (!Pair || !Zero) PrintFatalError("xda: missing paired system instruction");
  return {*Pair,*Zero};
}

void emitA64SystemAliasFeatures(raw_ostream &OS,ArrayRef<unsigned> Features,
                                unsigned All) {
  if (Features.empty()) { OS<<"true"; return; }
  OS<<"(("<<All<<"u < feats.len and feats["<<All<<"u] != 0ub) or (true";
  for (unsigned F:Features)
    OS<<" and "<<F<<"u < feats.len and feats["<<F<<"u] != 0ub";
  OS<<"))";
}

void emitA64SystemAliasMatcher(CodeGenTarget &T,RecordKeeper &RK,raw_ostream &OS) {
  auto Opcode=a64SystemAliasOpcode(T);
  if (!Opcode) PrintFatalError("xda: missing scalar system alias machine instruction");
  auto Options=collectA64SystemAliases(RK);
  const auto IDs=a64OperandFeatureIDs(RK);
  unsigned All=IDs.at("FeatureAll");
  const auto [Pair,Zero]=a64PairedSystemOpcodes(T);
  const auto ScalarCount=Options.size();
  for (size_t I=0;I<ScalarCount;++I) {
    if (Options[I].Mnemonic!="tlbi") continue;
    auto Paired=Options[I];
    Paired.Mnemonic+="p";
    Options.push_back(std::move(Paired));
  }
  OS<<"func lookup_system_alias(mnemonic:StrView, option:StrView, feats:Dsa[UByte]):matcher.SystemAlias {\n";
  for (size_t First=0;First<Options.size();) {
    size_t End=First+1;
    while (End<Options.size() && Options[End].Mnemonic==Options[First].Mnemonic) ++End;
    OS<<"if mnemonic == "; xsText(OS,Options[First].Mnemonic); OS<<"[..] then {\n";
    for (size_t I=First;I<End;I+=24)
      OS<<"let alias"<<I<<" = lookup_sys"<<I<<"(option, feats);\n"
          "match alias"<<I<<" do { matcher.SystemAlias.Unknown => { },"
          " _ => { return alias"<<I<<"; }, };\n";
    OS<<"return matcher.SystemAlias.Invalid; };\n";
    First=End;
  }
  OS<<"matcher.SystemAlias.Unknown };\n";
  for (size_t First=0;First<Options.size();) {
    size_t End=First+1;
    while (End<Options.size() && Options[End].Mnemonic==Options[First].Mnemonic) ++End;
    for (size_t Start=First;Start<End;Start+=24) {
      OS<<"func lookup_sys"<<Start<<"(option:StrView, feats:Dsa[UByte]):matcher.SystemAlias {\n";
      for (size_t I=Start;I<End && I<Start+24;++I) {
        const auto &Alias=Options[I];
        OS<<"if option == ";
        xsText(OS,Alias.Name);
        OS<<"[..] then { return matcher.SystemAlias.Value(matcher.SystemAliasValue { opcode = "
          <<(I<ScalarCount?*Opcode:Pair)<<"u, encoding = "<<Alias.Encoding<<"u, operands = ";
        if (I<ScalarCount)
          OS<<"matcher.SystemAliasOperands."<<(Alias.NeedsReg?"Scalar":"ImplicitZero");
        else
          OS<<"matcher.SystemAliasOperands.Pair(matcher.SystemAliasPair { zero_opcode = "
            <<Zero<<"u, register_class = "<<classIDByName(T,"XSeqPairsClass")<<"u })";
        OS<<", available = ";
        emitA64SystemAliasFeatures(OS,Alias.Features,All);
        if (I>=ScalarCount) {
          auto Feature=IDs.find("FeatureD128");
          if (Feature==IDs.end()) PrintFatalError("xda: missing paired SYS feature");
          OS<<" and ";
          emitA64SystemAliasFeatures(OS,ArrayRef<unsigned>(Feature->second),All);
        }
        OS<<" }); };\n";
      }
      OS<<"matcher.SystemAlias.Unknown };\n";
    }
    First=End;
  }
}

void emitA64SystemAliasWriter(RecordKeeper &RK,raw_ostream &OS,bool Pair) {
  auto Rows=collectA64SystemAliases(RK);
  const auto IDs=a64OperandFeatureIDs(RK);
  unsigned All=IDs.at("FeatureAll");
  StringRef Stem=Pair?"paired_system":"system";
  // SearchableTable sorts by its first key (Name) before forming secondary
  // indexes. Select that first spelling for a shared encoding.
  llvm::sort(Rows,[](const auto &A,const auto &B) {
    return std::tie(A.Encoding,A.Name)<std::tie(B.Encoding,B.Name);
  });
  std::map<unsigned,std::vector<A64SystemAlias>> Pages;
  std::set<unsigned> Seen;
  for (auto &A:Rows) {
    unsigned CRn=(A.Encoding>>7)&15, CRm=(A.Encoding>>3)&15;
    // The scalar printer's CRn/CRm selector in AArch64InstPrinter.
    bool UsesScalar=
      A.PredictionRestriction ||
      (A.Mnemonic=="at" && CRn==7 && (CRm==8 || CRm==9)) ||
      (A.Mnemonic=="ic" && CRn==7 && (CRm==1 || CRm==5)) ||
      (A.Mnemonic=="dc" && CRn==7 &&
       (CRm==4 || CRm==6 || (CRm>=10 && CRm<=14))) ||
      (A.Mnemonic=="tlbi" && (CRn==8 || CRn==9));
    if (Pair) {
      if (A.Mnemonic!="tlbi" || (CRn!=8 && CRn!=9)) continue;
      A.Mnemonic+="p";
    } else if (!UsesScalar) continue;
    if (!Seen.insert(A.Encoding).second) continue;
    Pages[A.Encoding>>8].push_back(std::move(A));
  }
  for (const auto &[Page,Aliases]:Pages) {
    OS<<"func "<<Stem<<"_print"<<Page<<"(code:USize, w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool {\n"
        "let feats = w.feats; match code do {\n";
    for (const auto &A:Aliases) {
      OS<<A.Encoding<<"u => { if not ";
      if (A.PredictionRestriction)
        emitA64SystemAliasFeatures(OS,ArrayRef<unsigned>(A.Features.back()),All);
      else
        emitA64SystemAliasFeatures(OS,A.Features,All);
      OS<<" then { return false; }; engine."
        <<(Pair?"record_print_paired_system_alias":"record_print_system_alias")<<"(w, mi, b, ";
      xsText(OS,A.Mnemonic+"\t"+A.Name);
      OS<<"[..]";
      if (!Pair) OS<<", "<<(A.NeedsReg?"true":"false");
      OS<<") },\n";
    }
    OS<<"_ => { false }, } };\n";
  }
  OS<<"func print_"<<Stem<<"_alias(w:engine.PrintState, mi:model.Mc, b:strbuf.StrBuf):Bool {\n"
      "if not mi.is_imm(0u) or not mi.is_imm(1u) or not mi.is_imm(2u) or not mi.is_imm(3u) then { return false; };\n"
      "let code = ((mi.val(0u) as USize) << 11u) | ((mi.val(1u) as USize) << 7u) | ((mi.val(2u) as USize) << 3u) | (mi.val(3u) as USize);\n";
  if (Pair) {
    unsigned XS=IDs.at("FeatureXS");
    OS<<"if (mi.val(1u) as USize) == 9u and not engine.feature_on(w, "<<XS<<"u) then { return false; };\n";
  }
  OS<<"match code >> 8u do {\n";
  for (const auto &[Page,Unused]:Pages)
    OS<<Page<<"u => { "<<Stem<<"_print"<<Page<<"(code, w, mi, b) },\n";
  OS<<"_ => { false }, } };\n";
}
