// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Match classes, priority and operand bindings are LLVM AsmMatcherInfo results.
std::string a64MatchRegisterRule(ArrayRef<unsigned> Registers) {
  std::vector<unsigned> IDs(Registers.begin(),Registers.end());
  llvm::sort(IDs);
  std::string Result;
  for (unsigned I=0;I<IDs.size();) {
    unsigned Start=I++;
    while (I<IDs.size() && IDs[I]==IDs[I-1]+1u) ++I;
    if (!Result.empty()) Result+=" or ";
    if (I-Start==1u) Result+="reg == "+utostr(IDs[Start])+"u";
    else Result+="(reg >= "+utostr(IDs[Start])+"u and reg <= "+utostr(IDs[I-1])+"u)";
  }
  return Result.empty()?"false":Result;
}

void a64TokenSupers(const llvm::xda::MatcherModel &M,unsigned Class,std::set<unsigned> &Result) {
  if (!Result.insert(Class).second) return;
  for (unsigned Super:M.Classes.at(Class).SuperClasses)
    a64TokenSupers(M,Super,Result);
}

StringRef a64BarrierDomain(const Record &R) {
  auto Mnemonic=R.getValueAsString("AsmString").split('\t').first.trim();
  for (const auto &D:A64NamedDomains)
    if ((D.Variant=="InstructionBarrier" || D.Variant=="TraceBarrier") &&
        Mnemonic.equals_insensitive(D.Class))
      return D.Variant;
  return "DataBarrier";
}

std::string a64MatcherParser(CodeGenTarget &T,const llvm::xda::MatcherClass &C,const Record &R) {
  const std::string Prefix="sem.ParserRule.";
  StringRef Name=C.Parser;
  if (Name.empty() || a64PrefetchParser(Name)) return Prefix+"Generic";
  if (Name=="tryParseAdrLabel" || Name=="tryParseAdrpLabel") return Prefix+"NumericAddress";
  if (Name=="tryParseFPImm<false>" || Name=="tryParseFPImm<true>") return Prefix+"Floating";
  if (Name=="tryParseSysReg") return Prefix+"SystemRegister";
  if (Name=="tryParseSysCROperand") return Prefix+"SystemCR";
  if (Name=="tryParseImmRange") return Prefix+"ImmediateRange";
  if (Name=="tryParseImmWithOptionalShift") return Prefix+"ShiftedImmediate";
  if (Name=="tryParseMatrixRegister") return Prefix+"MatrixRegister";
  if (Name=="tryParseMatrixTileList") return Prefix+"MatrixList";
  if (Name=="tryParseGPR64sp0Operand") return Prefix+"NoIndexBase";
  if (Name=="tryParseGPROperand<true>") return Prefix+"ShiftedScalar";
  if (Name=="tryParseGPROperand<false, RegConstraintEqualityTy::EqualsSubReg>")
    return Prefix+"RelatedScalar(sem.RegisterEquality.SubRegister)";
  if (Name=="tryParseGPROperand<false, RegConstraintEqualityTy::EqualsSuperReg>")
    return Prefix+"RelatedScalar(sem.RegisterEquality.SuperRegister)";
  if (Name=="tryParseGPRSeqPair" &&
      (C.Predicate=="isWSeqPair" || C.Predicate=="isXSeqPair"))
    return Prefix+"RegisterPair("+utostr(classIDByName(T,C.Predicate=="isWSeqPair"?
      "WSeqPairsClass":"XSeqPairsClass"))+"u)";
  if (Name=="tryParseSyspXzrPair")
    return Prefix+"ZeroRegisterPair("+utostr(a64RegisterID(T,"XZR"))+"u)";
  if (Name=="tryParseGPR64x8")
    return Prefix+"RegisterGroup("+utostr(classIDByName(T,"GPR64x8Class"))+"u)";
  if (Name=="tryParseSVEPattern") return Prefix+"Generic"; // Lexer creates a typed SVE pattern.
  if (Name.starts_with("tryParseSVEPredicateVector<") || Name.starts_with("tryParseVectorList<")) {
    auto Args=helperArgs(Name);
    if (Args.size()!=1) return Prefix+"Unknown";
    return Prefix+(Name.starts_with("tryParseVectorList")?"VectorList(":"Predicate(")+
      helperRegisterSyntax(Args[0])+")";
  }
  if (Name.starts_with("tryParseSVEDataVector<")) {
    auto Args=helperArgs(Name);
    if (Args.size()!=2 || (Args[0]!="true" && Args[0]!="false") ||
        (Args[1]!="true" && Args[1]!="false")) return Prefix+"Unknown";
    return Prefix+"Vector(sem.VectorParse { shift = "+Args[0].str()+
      ", suffix = "+Args[1].str()+" })";
  }
  StringRef Domain;
  if (Name=="tryParseBarrierOperand") Domain=a64BarrierDomain(R);
  if (Name=="tryParseBarriernXSOperand") Domain="BarrierXS";
  if (Name=="tryParseBTIHint") Domain="BTI";
  if (Name=="tryParsePSBHint") Domain="PSB";
  if (Name=="tryParseSVCR") Domain="SVCR";
  if (Name=="tryParseSVEVecLenSpecifier") Domain="VectorLength";
  if (!Domain.empty()) return Prefix+"Named(sem.NamedDomain."+Domain.str()+")";
  return Prefix+"Unknown";
}

// LLVM AArch64AsmParser::MatchAndEmitInstruction adjusts the scalar register
// views used by extension aliases. Identify the aliases by their result DAG:
// zero rotation, fixed extension endpoint and a signed/unsigned bitfield.
struct A64ScalarExtensionAlias { bool Wide, Unsigned, Short; };

std::optional<A64ScalarExtensionAlias> a64ScalarExtensionAlias(const llvm::xda::MatcherRow &Row) {
  if (!Row.Source->isSubClassOf("InstAlias") ||
      !Row.Result->isSubClassOf("BaseBitfieldImm")) return {};
  const auto *DAG=Row.Source->getValueAsDag("ResultInst");
  if (DAG->getNumArgs()!=4 || !isa<DefInit>(DAG->getArg(0)) ||
      !isa<DefInit>(DAG->getArg(1))) return {};
  const auto *Rotate=dyn_cast<IntInit>(DAG->getArg(2));
  const auto *End=dyn_cast<IntInit>(DAG->getArg(3));
  const auto *Bits=Row.Result->getValueAsBitsInit("Inst");
  const auto *Width=dyn_cast<BitInit>(Bits->getBit(31));
  const auto *Unsigned=dyn_cast<BitInit>(Bits->getBit(30));
  if (!Rotate || Rotate->getValue()!=0 || !End || !Width || !Unsigned) return {};
  const bool Short=End->getValue()==7 || End->getValue()==15;
  if (!Short && End->getValue()!=31) return {};
  return A64ScalarExtensionAlias{Width->getValue(),Unsigned->getValue(),Short};
}

bool a64FrontendNarrowsUnsignedExtension(const llvm::xda::MatcherRow &Row) {
  const auto Alias=a64ScalarExtensionAlias(Row);
  return Alias && Alias->Wide && Alias->Unsigned && Alias->Short;
}

std::string a64ScalarAliasParser(CodeGenTarget &T,const llvm::xda::MatcherModel &Model,
                                const llvm::xda::MatcherRow &Row,unsigned Index) {
  if (Model.Classes.at(Row.Classes[Index]).Kind!=llvm::xda::MatcherClassKind::Register)
    return {};
  const auto Alias=a64ScalarExtensionAlias(Row);
  if (!Alias) return {};
  unsigned Operand=0;
  bool Narrow=false;
  if (Alias->Wide && (!Alias->Short || !Alias->Unsigned)) {
    Operand=1;
  } else if (!Alias->Wide && Alias->Unsigned && Alias->Short) {
    Narrow=true;
  } else return {};
  const auto &Conversion=Row.Conversion;
  if (Conversion.size()!=4 || Conversion[Operand].Kind!=llvm::xda::MatcherConversionKind::Render ||
      Conversion[Operand].AsmIndex!=Index || Conversion[Operand].Count!=1)
    return {};
  return "sem.ParserRule.ScalarAlias(sem.RegisterTransform { source = "+
      utostr(classIDByName(T,Narrow?"GPR64":"GPR32"))+"u, destination = "+
      utostr(classIDByName(T,Narrow?"GPR32":"GPR64"))+"u })";
}

std::string a64ConditionParser(const llvm::xda::MatcherClass &C,
                              const llvm::xda::MatcherRow &Row) {
  if (C.Predicate!="isCondCode") return {};
  bool Inverted=false;
  if (Row.Source->isSubClassOf("InstAlias")) {
    const auto *DAG=Row.Source->getValueAsDag("ResultInst");
    for (unsigned I=0;I<DAG->getNumArgs();++I) {
      const auto *Op=dyn_cast<DefInit>(DAG->getArg(I));
      if (Op && Op->getDef()->getName()=="inv_ccode") Inverted=true;
    }
  }
  return std::string("sem.ParserRule.Condition(")+(Inverted?"true":"false")+")";
}

std::string a64MatchFeatureSet(ArrayRef<const Record *> Predicates,
                               const std::map<const Record *,unsigned> &FeatureIDs) {
  std::string Expr="true";
  for (const auto *Pred:Predicates) {
    if (!Pred->getValue("AssemblerCondDag") ||
        !isa<DagInit>(Pred->getValue("AssemblerCondDag")->getValue()))
      PrintFatalError("xda: unbound A64 matcher feature");
    Expr+=" and "+a64DecoderFeature(Pred->getValueInit("AssemblerCondDag"),FeatureIDs,"feats");
  }
  return Expr;
}

void EmitA64MatchRegisterLookup(CodeGenTarget &T,raw_ostream &OS) {
  // AsmMatcherEmitter::emitMatchRegisterName and emitMatchRegisterAltName.
  // The A64 frontend lowercases names before querying either domain.
  std::map<std::string,unsigned> All;
  const auto &Regs=T.getRegBank().getRegisters();
  for (const auto &Reg:Regs) {
    auto Name=Reg.TheDef->getValueAsString("AsmName").lower();
    if (!Name.empty()) All.emplace(Name,Reg.EnumValue);
  }
  for (const auto &Reg:Regs)
    for (auto Name:Reg.TheDef->getValueAsListOfStrings("AltNames"))
      if (!Name.trim().empty()) All.emplace(Name.trim().lower(),Reg.EnumValue);
  std::map<unsigned,std::vector<std::pair<std::string,unsigned>>> Groups;
  for (const auto &[Name,ID]:All) Groups[uint8_t(Name.front())].push_back({Name,ID});
  for (const auto &[Initial,Values]:Groups) {
    for (unsigned Start=0;Start<Values.size();Start+=64) {
      OS<<"func register_lookup_"<<Initial<<"_"<<Start<<"(text:StrView):USize {\n";
      for (unsigned I=Start;I<Values.size()&&I<Start+64;++I) {
        const auto &[Name,ID]=Values[I];
        OS<<"if text == "; xsText(OS,Name); OS<<"[..] then { return "<<ID<<"u; };\n";
      }
      if (Start+64<Values.size()) OS<<"register_lookup_"<<Initial<<"_"<<Start+64<<"(text)";
      else OS<<"USIZE_MAX";
      OS<<" };\n";
    }
  }
  OS<<"func register_lookup(text:StrView):USize {\n"
      "if text.len == 0u then { return USIZE_MAX; };\nmatch text[0u] do {\n";
  for (const auto &[Initial,Values]:Groups)
    OS<<Initial<<"ub => { register_lookup_"<<Initial<<"_0(text) },\n";
  OS<<"_ => { USIZE_MAX }, } };\n";
}

int a64MovWideGroup(const llvm::xda::MatcherModel &Model, const llvm::xda::MatcherRow &Row) {
  if (Row.Classes.size()!=2) return -1;
  const auto &Register=Model.Classes.at(Row.Classes[0]);
  const auto &Operand=Model.Classes.at(Row.Classes[1]);
  StringRef Predicate=Operand.Predicate;
  if (!Predicate.consume_front("isMovWSymbolG")) return -1;
  if (Predicate.size()!=1 || Predicate.front()<'0' || Predicate.front()>'3' ||
      Register.Kind!=llvm::xda::MatcherClassKind::Register || !Row.Features.empty())
    PrintFatalError(Row.Source->getLoc(), "xda A64: unsupported move-wide relocation matcher");
  return Predicate.front()-'0';
}

void EmitA64MoveWideRelocations(const llvm::xda::MatcherModel &Model, raw_ostream &OS) {
  std::set<std::tuple<std::string,unsigned,unsigned>> Forms;
  for (const auto &Row:Model.Rows) {
    int Group=a64MovWideGroup(Model,Row);
    if (Group>=0) Forms.emplace(Row.Mnemonic,Row.Classes[0],Group);
  }
  OS<<"func move_wide_matches(mnemonic:StrView,reg:USize,group:opnd.MoveWideGroup):Bool {\n";
  for (const auto &[Mnemonic,Class,Group]:Forms) {
    OS<<"if mnemonic == "; xsText(OS,Mnemonic);
    OS<<"[..] and group == opnd.MoveWideGroup.G"<<Group<<" and ("<<a64MatchRegisterRule(Model.Classes.at(Class).Registers)
      <<") then { return true; };\n";
  }
  OS<<"false\n};\n"
      "func move_wide_relocation(text:StrView):opnd.RelocationOperand {\n"
      "match opnd.move_wide_symbol(text) do {\n"
      "opnd.MoveWideOperand.None => { opnd.RelocationOperand.None },\n"
      "opnd.MoveWideOperand.Symbol(value) => {\n"
      "if move_wide_matches(value.mnemonic[..], register_lookup(value.reg[..]), value.group) then {\n"
      "if value.absolute then { opnd.RelocationOperand.Absolute(value) } else { opnd.RelocationOperand.Symbol(value.span) }\n"
      "} else { opnd.RelocationOperand.None } }, }\n};\n";
}

void EmitA64RelocationDirectives(RecordKeeper &RK,raw_ostream &OS) {
  // AArch64MCCodeEmitter::encodeInstruction emits only a TLSDESC relocation
  // for this RecordKeeper pseudo. The following instruction supplies bytes.
  const auto *Record=RK.getDef("TLSDESCCALL");
  if (!Record || !Record->isSubClassOf("Pseudo") ||
      Record->getValueAsInt("Size")!=0 ||
      Record->getValueAsDag("InOperandList")->getNumArgs()!=1)
    PrintFatalError("xda A64: invalid TLSDESC relocation record");
  const auto [Name,Symbol]=Record->getValueAsString("AsmString").split(' ');
  if (!Name.startswith(".") || Symbol.trim()!="$sym")
    PrintFatalError(Record->getLoc(),"xda A64: invalid relocation directive spelling");
  OS << "func tlsdesc_call_operand(text:StrView):opnd.RelocationOperand {\n"
        "opnd.directive_symbol(text, ";
  xsText(OS,Name);
  OS << "[..])\n};\n"
        "func relocation_operand(text:StrView):opnd.RelocationOperand {\n"
        "let directive = tlsdesc_call_operand(text);\n"
        "match directive do { opnd.RelocationOperand.Symbol(_) => { directive }, opnd.RelocationOperand.Absolute(_) => { directive },\n"
        "opnd.RelocationOperand.None => { move_wide_relocation(text) }, }\n};\n";
}

void EmitA64RecordMatcher(RecordKeeper &RK,raw_ostream &OS,raw_ostream *Audit) {
  CodeGenTarget T(RK);
  if (T.getName()!="AArch64") PrintFatalError("xda: A64 record matcher requires AArch64");
  auto M=llvm::xda::collectMatcherModel(RK);
  if (!M.HasMnemonicFirst) PrintFatalError("xda: unsupported A64 mnemonic position");
  OS<<"# GENERATED from LLVM 17.0.6 AsmMatcherInfo.\n"
      "import { USIZE_MAX } from \"builtins\";\n"
      "import sem from \"../../isa/aarch64/semantics\";\n"
      "import names from \"../../core/names\";\n"
      "import model from \"../../core/mc\";\n"
      "import regs from \"../../core/regs\";\n"
      "import opnd from \"../../isa/aarch64/opnd\";\n"
      "import operands from \"../../isa/aarch64/matcher\";\n"
      "import matcher from \"../../isa/aarch64/rules\";\n";
  EmitA64MoveWideRelocations(M,OS);
  EmitA64RelocationDirectives(RK,OS);
  EmitA64MatchRegisterLookup(T,OS);
  std::map<unsigned,std::set<std::string>> Tokens;
  for (unsigned I=0;I<M.Classes.size();++I) {
    if (M.Classes[I].Kind!=llvm::xda::MatcherClassKind::Token) continue;
    std::set<unsigned> Supers;
    a64TokenSupers(M,I,Supers);
    for (unsigned Super:Supers) Tokens[Super].insert(M.Classes[I].ValueName);
  }
  std::vector<std::string> ClassLowering(Audit?M.Classes.size():0);
  for (unsigned Start=0;Start<M.Classes.size();Start+=64) {
    OS<<"func init_classes"<<Start<<"(data:Dsa[matcher.MatchClass]) {\n";
    for (unsigned I=Start;I<M.Classes.size()&&I<Start+64;++I) {
      const auto &C=M.Classes[I];
      OS<<"data["<<I<<"u] = matcher.MatchClass.";
      switch (C.Kind) {
      case llvm::xda::MatcherClassKind::Token:
        OS<<"Token(matcher.TokenClass { contains = $(text) { false";
        for (const auto &Value:Tokens[I]) {
          OS<<" or text == "; xsText(OS,Value); OS<<"[..]";
        }
        OS<<" }, contains_imm = $(value) { false";
        for (StringRef Literal:Tokens[I]) {
          int64_t Value;
          if (Literal.consume_front("#") && !Literal.getAsInteger(0,Value))
            OS<<" or value == "<<static_cast<uint64_t>(Value)<<"u64";
        }
        OS<<" } })"; break;
      case llvm::xda::MatcherClassKind::Register:
        OS<<"Register(matcher.RegisterClass { contains = $(reg) { "<<a64MatchRegisterRule(C.Registers)<<" } })"; break;
      case llvm::xda::MatcherClassKind::Target:
        if (const auto *Domain=a64PrefetchParser(C.Parser))
          OS<<"Prefetch(sem.PrefetchDomain."<<Domain->Variant<<")";
        else {
          const std::string Lowering=C.Optional?"sem.Predicate.Unsupported":lowerPredicate(T,C.Predicate);
          if (Audit) ClassLowering[I]=Lowering;
          OS<<"Target("<<Lowering<<")";
        }
        break;
      }
      OS<<";\n";
    }
    OS<<"};\n";
  }
  const auto &Insts=T.getInstructionsByEnumValue();
  std::map<const Record *,unsigned> Opcodes;
  for (unsigned I=0;I<Insts.size();++I) Opcodes.emplace(Insts[I]->TheDef,I);
  auto Features=RK.getAllDerivedDefinitions("SubtargetFeature");
  llvm::sort(Features,LessRecord());
  std::map<const Record *,unsigned> FeatureIDs;
  for (unsigned I=0;I<Features.size();++I) FeatureIDs.emplace(Features[I],I);
  std::map<std::string,unsigned> Shapes, Predicates, Mnemonics;
  std::map<std::pair<unsigned,std::string>,unsigned> FloatingZero;
  for (const auto &P:M.ParserRules) {
    if (M.Classes.at(P.Class).Parser!="tryParseFPImm<true>") continue;
    const auto &Row=M.Rows.at(P.Row);
    FloatingZero[{Row.Variant,StringRef(Row.Mnemonic).lower()}]|=P.OperandMask;
  }
  std::vector<std::string> MnemonicTexts;
  struct Row { unsigned Opcode,Variant,Shape,Predicate,Mnemonic; };
  std::vector<Row> Rows;
  std::vector<A64MatcherFormAudit> Forms;
  for (const auto &Rule:M.Rows) {
    // LLVM's frontend narrows the result register of the byte/halfword
    // unsigned extension aliases before generated matching. The wide alias
    // row remains a TableGen identity but has no public input after rewriting.
    const unsigned OpcodeID=Opcodes.at(Rule.Result);
    if (a64FrontendNarrowsUnsignedExtension(Rule)) {
      if (Audit) Forms.push_back({&Rule,OpcodeID,0,0,true,false,false,false});
      continue;
    }
    // An omitted assembler variant can leave a mnemonic plus synthesized
    // zero operands. It cannot provide a physical record's explicit fields.
    if (Rule.Source==Rule.Result && Rule.Classes.empty() &&
        !Rule.Conversion.empty() && Rule.Asm==Rule.Mnemonic &&
        Rule.Result->getValueAsString("AsmString").contains('$')) {
      if (Audit) Forms.push_back({&Rule,OpcodeID,0,0,false,false,false,true});
      continue;
    }
    bool UnsupportedShape=false;
    if (a64MovWideGroup(M,Rule)>=0) {
      if (Audit) Forms.push_back({&Rule,OpcodeID,0,0,false,false,true,false});
      continue;
    }
    std::string Body;
    raw_string_ostream Code(Body);
    auto IntegerZero=FloatingZero.find({Rule.Variant,StringRef(Rule.Mnemonic).lower()});
    Code<<"let classes = Dsa[matcher.Formal; "<<Rule.Classes.size()<<"u];\n";
    for (unsigned I=0;I<Rule.Classes.size();++I) {
      auto Parser=a64ConditionParser(M.Classes.at(Rule.Classes[I]),Rule);
      if (Parser.empty()) Parser=a64ScalarAliasParser(T,M,Rule,I);
      if (Parser.empty()) Parser=a64MatcherParser(T,M.Classes.at(Rule.Classes[I]),*Rule.Result);
      if (M.Classes.at(Rule.Classes[I]).Kind==llvm::xda::MatcherClassKind::Token &&
          M.Classes.at(Rule.Classes[I]).ValueName=="#0" &&
          IntegerZero!=FloatingZero.end() && I<32 && ((IntegerZero->second>>I)&1u))
        Parser="sem.ParserRule.FloatingZero";
      if (Audit && (Parser=="sem.ParserRule.Unsupported" || ClassLowering[Rule.Classes[I]]=="sem.Predicate.Unsupported"))
        UnsupportedShape=true;
      Code<<"classes["<<I<<"u] = matcher.Formal { criterion = "<<Rule.Classes[I]
          <<"u, parser = "<<Parser<<" };\n";
    }
    Code<<"let conversions = Dsa[matcher.Convert; "<<Rule.Conversion.size()<<"u];\n";
    for (unsigned I=0;I<Rule.Conversion.size();++I) {
      const auto &R=Rule.Conversion[I];
      Code<<"conversions["<<I<<"u] = matcher.Convert.";
      switch (R.Kind) {
      case llvm::xda::MatcherConversionKind::Render: {
        if (R.AsmIndex>=Rule.Classes.size()) PrintFatalError("xda: invalid A64 matcher render source");
        const auto &C=M.Classes.at(Rule.Classes[R.AsmIndex]);
        if (const auto *Domain=a64PrefetchParser(C.Parser)) {
          if (R.Count!=1) PrintFatalError("xda: prefetch conversion has a compound result");
          Code<<"Prefetch(matcher.Prefetch { index = "<<R.AsmIndex+1u
              <<"u, domain = sem.PrefetchDomain."<<Domain->Variant<<" })";
          break;
        }
        auto Action=C.Kind==llvm::xda::MatcherClassKind::Register?
          "sem.Conversion.RegOperands":lowerConversion(T,helperMangle(C.Render));
        if (Audit && Action=="sem.Conversion.Unsupported") UnsupportedShape=true;
        Code<<"Render(matcher.Render { index = "<<R.AsmIndex+1u<<"u, count = "<<R.Count
            <<"u, action = "<<Action<<" })";
        break;
      }
      case llvm::xda::MatcherConversionKind::Tied: {
        const bool Copy=R.Tie.CopySource.has_value();
        Code<<"Tied(matcher.Tie { copy = "<<(Copy?"true":"false")
            <<", source = "<<R.Tie.CopySource.value_or(0u)<<"u, first = "<<R.Tie.FirstToken+1u
            <<"u, second = "<<R.Tie.SecondToken+1u<<"u })";
        break;
      }
      case llvm::xda::MatcherConversionKind::Register:
        Code<<"Register("<<R.Register<<"u)"; break;
      case llvm::xda::MatcherConversionKind::Immediate:
        Code<<"Immediate("<<static_cast<uint64_t>(R.Immediate)<<"u)"; break;
      }
      Code<<";\n";
    }
    Code<<"matcher.Shape { classes = classes, conversion = conversions }";
    auto [Shape,FreshShape]=Shapes.emplace(Code.str(),Shapes.size());
    if (FreshShape)
      OS<<"func shape"<<Shape->second<<"():matcher.Shape {\n"<<Code.str()<<"\n};\n";
    auto Expr=Rule.CustomConversion.empty()?a64MatchFeatureSet(Rule.Features,FeatureIDs):"false";
    auto [Pred,FreshPred]=Predicates.emplace(Expr,Predicates.size());
    if (FreshPred)
      OS<<"func predicate"<<Pred->second<<"(feats:Dsa[UByte]):Bool { "<<Expr<<" };\n";
    auto [Mnemonic,FreshMnemonic]=Mnemonics.emplace(StringRef(Rule.Mnemonic).lower(),Mnemonics.size());
    if (FreshMnemonic) MnemonicTexts.push_back(Mnemonic->first);
    auto Opcode=Opcodes.find(Rule.Result);
    if (Opcode==Opcodes.end()) PrintFatalError("xda: missing A64 matcher opcode");
    Rows.push_back({Opcode->second,Rule.Variant,Shape->second,Pred->second,Mnemonic->second});
    if (Audit) Forms.push_back({&Rule,OpcodeID,Shape->second,Pred->second,false,UnsupportedShape,false,false});
  }
  if (Audit) EmitA64MatcherForms(*Audit,M,Forms,ClassLowering,Shapes,Predicates);
  llvm::stable_sort(Rows,[&](const auto &A,const auto &B) {
    return std::tie(A.Variant,MnemonicTexts[A.Mnemonic])<
           std::tie(B.Variant,MnemonicTexts[B.Mnemonic]);
  });
  emitNamedEnum(OS,"Mnemonic",MnemonicTexts,"match_mnemonics");
  for (unsigned Start=0;Start<Shapes.size();Start+=64) {
    OS<<"func init_shapes"<<Start<<"(data:Dsa[matcher.Shape]) {\n";
    for (unsigned I=Start;I<Shapes.size()&&I<Start+64;++I)
      OS<<"data["<<I<<"u] = shape"<<I<<"();\n";
    OS<<"};\n";
  }
  for (unsigned Start=0;Start<Rows.size();Start+=64) {
    OS<<"func init_rows"<<Start<<"(data:Dsa[matcher.Row]) {\n";
    for (unsigned I=Start;I<Rows.size()&&I<Start+64;++I) {
      const auto &R=Rows[I];
      OS<<"data["<<I<<"u] = matcher.Row { mnemonic = "<<R.Mnemonic<<"u, opcode = "<<R.Opcode
        <<"u, variant = "<<R.Variant<<"u, shape = "<<R.Shape<<"u, predicate = "<<R.Predicate<<"u };\n";
    }
    OS<<"};\n";
  }
  OS<<"func enabled(predicate_id:USize, feats:Dsa[UByte]):Bool { match predicate_id do {\n";
  for (const auto &[Expr,ID]:Predicates)
    OS<<ID<<"u => { predicate"<<ID<<"(feats) },\n";
  OS<<"_ => { false }, } };\n";
  OS<<"func remap_mnemonic(text:StrView, variant:USize, feats:Dsa[UByte]):Str {\n";
  for (bool Conditional:{true,false}) {
    for (const auto *R:M.MnemonicAliases) {
      auto Requires=R->getValueAsListOfDefs("Predicates");
      if (Requires.empty()==Conditional) continue;
      auto Name=R->getValueAsString("AsmVariantName");
      OS<<"if text == "; xsText(OS,R->getValueAsString("FromMnemonic").lower());
      OS<<"[..]";
      if (!Name.empty()) {
        bool Found=false;
        for (unsigned I=0;I<T.getAsmParserVariantCount();++I) {
          auto *V=T.getAsmParserVariant(I);
          if (V->getValueAsString("Name")!=Name) continue;
          auto Variant=V->getValueAsInt("Variant");
          if (Variant<0) PrintFatalError("xda: invalid assembly variant");
          OS<<" and variant == "<<Variant<<"u";
          Found=true;
          break;
        }
        if (!Found) PrintFatalError("xda: unknown mnemonic alias variant");
      }
      OS<<" and "<<a64MatchFeatureSet(Requires,FeatureIDs)<<" then { return Str(";
      xsText(OS,R->getValueAsString("ToMnemonic").lower());
      OS<<"); };\n";
    }
  }
  OS<<"Str(text) };\n";
  emitA64SystemAliasMatcher(T,RK,OS);
  emitA64BitfieldAliasMatcher(T,OS);
  emitA64LiteralPseudoMatcher(T,OS);
  emitA64MatcherValidation(T,OS);
  OS<<"func build():matcher.Rules {\n"
      "let classes = Dsa[matcher.MatchClass; "<<M.Classes.size()<<"u];\n"
      "let shapes = Dsa[matcher.Shape; "<<Shapes.size()<<"u];\n"
      "let rows = Dsa[matcher.Row; "<<Rows.size()<<"u];\n";
  for (unsigned Start=0;Start<M.Classes.size();Start+=64)
    OS<<"init_classes"<<Start<<"(classes);\n";
  for (unsigned Start=0;Start<Shapes.size();Start+=64)
    OS<<"init_shapes"<<Start<<"(shapes);\n";
  for (unsigned Start=0;Start<Rows.size();Start+=64)
    OS<<"init_rows"<<Start<<"(rows);\n";
  OS<<"matcher.Rules { mnemonics = match_mnemonics(), classes = classes, shapes = shapes,"
      " rows = rows, enabled = $(id, feats) { enabled(id, feats) },"
      " mnemonic_alias = $(text, variant, feats) { remap_mnemonic(text, variant, feats) },"
      " system_alias = $(text, option, feats) { lookup_system_alias(text, option, feats) },"
      " bitfield_alias = $(text, env, parsed, inst) { bitfield_alias(text, env, parsed, inst) },"
      " literal_pseudo = $(text, env, parsed, inst) { literal_pseudo(text, env, parsed, inst) },"
      " validate_inst = $(inst, r) { validate_inst(inst, r) } } };\n";
  errs()<<"xda: direct A64 matcher classes="<<M.Classes.size()<<" rows="<<Rows.size()
        <<" shapes="<<Shapes.size()<<" predicates="<<Predicates.size()<<"\n";
}

void EmitA64RecordMatcher(RecordKeeper &RK,raw_ostream &OS) {
  EmitA64RecordMatcher(RK,OS,nullptr);
}

void EmitA64MatcherFormInventory(RecordKeeper &RK,raw_ostream &OS) {
  raw_null_ostream Unused;
  EmitA64RecordMatcher(RK,Unused,&OS);
}

static TableGen::Emitter::Opt A64MatcherFormsRun(
    "gen-xda-a64-matcher-forms",EmitA64MatcherFormInventory,
    "Audit all A64 matcher forms, generated shape IDs, and feature signatures");

static TableGen::Emitter::Opt A64RecordMatcher(
    "gen-xda-a64-record-matcher",EmitFormattedXS<EmitA64RecordMatcher>,
    "Compile LLVM A64 matcher records into typed XS rules");
