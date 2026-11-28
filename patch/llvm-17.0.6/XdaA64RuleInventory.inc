// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#include "XdaRuleInventory.inc"

void EmitA64RuleInventory(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName()!="AArch64") PrintFatalError("xda: A64 rule inventory requires AArch64");
  XdaRuleInventory Audit;
  const auto Matcher=llvm::xda::collectMatcherModel(RK);
  const auto WriterAliases=llvm::xda::collectWriterModel(RK,0,llvm::xda::WriterContents::Complete);
  std::set<const Record *> MatchSources, PrintSources, FrontendRewrites;
  for (const auto &Row:Matcher.Rows) {
    if (a64FrontendNarrowsUnsignedExtension(Row)) FrontendRewrites.insert(Row.Source);
    else MatchSources.insert(Row.Source);
  }
  for (const auto &Alias:WriterAliases.Aliases) PrintSources.insert(Alias.Source);
  const auto &Instructions=T.getInstructionsByEnumValue();
  std::map<const Record *,unsigned> IDs;
  for (unsigned ID=0;ID<Instructions.size();++ID) IDs[Instructions[ID]->TheDef]=ID;
  for (unsigned ID=0;ID<Instructions.size();++ID) {
    const auto &Inst=*Instructions[ID];
    const Record &Def=*Inst.TheDef;
    auto Add=[&](StringRef Category,StringRef Identity,StringRef Source,StringRef Consumer,StringRef Reason) {
      if (!Identity.empty())
        Audit.use(ID,Category,Identity,Source,"",Consumer,XdaRuleState::Partial,Reason);
    };
    if (Def.getValueAsString("Namespace")!="AArch64" || Inst.isPseudo ||
        Def.getValueAsInt("Size")!=4) {
      Audit.use(ID,"eligibility","machine-encoding","LLVM CodeGenInstruction",
                "", "aarch64",XdaRuleState::OutOfScope,"requires a real 32-bit AArch64 encoding; assembly roles audited separately");
    } else {
      uint64_t Base=0;
      std::string EncoderReason;
      auto Shape=lowerA64Encoding(T,Inst,Base,&EncoderReason);
      Audit.use(ID,"encoding","instruction-field-projection","LLVM CodeEmitterGen.cpp",
                "lowerA64Encoding","generated record encoder",
                Shape?XdaRuleState::Implemented:XdaRuleState::Missing,
                Shape?StringRef():
                      StringRef(EncoderReason));
    }
    Add("decode.callback",Def.getValueAsString("DecoderMethod"),
        "LLVM AArch64Disassembler.cpp","isa/aarch64/decode","declaration; active DecoderEmitter programs are separately checked by generated decoder");
    Add("decode.namespace",Def.getValueAsString("DecoderNamespace").empty()?"Default":
        Def.getValueAsString("DecoderNamespace"),
        "LLVM DecoderEmitter.cpp","isa/aarch64/decode","declaration; active 32-bit namespaces come from DecoderEmitter");
    for (const auto *Pred:Def.getValueAsListOfDefs("Predicates"))
      Add("predicate",Pred->getName(),"LLVM Predicate/AssemblerCondDag",
          "decoder and matcher","declared predicate; decoder and matcher independently select the executable conditions");
    Add("encode.post",Def.getValueAsString("PostEncoderMethod"),"LLVM AArch64MCCodeEmitter.cpp",
        "generated record encoder","declaration; actual encoder projections audited separately per record");
    for (const auto &Op:Inst.Operands) {
      const Record *R=Op.Rec;
      for (StringRef E:Op.EncoderMethodNames)
        Add("encode.operand",E.empty()?"getMachineOpValue":E,"LLVM AArch64MCCodeEmitter.cpp",
            "generated record encoder","declaration; actual encoder projections audited separately per record");
      if (R->getValue("DecoderMethod"))
        Add("decode.operand",R->getValueAsString("DecoderMethod"),"LLVM AArch64Disassembler.cpp",
            "isa/aarch64/decode","declaration; active decoder callback references are checked by generated decoder");
      if (R->isSubClassOf("RegisterOperand")) R=R->getValueAsDef("RegClass");
      if (R->isSubClassOf("RegisterClass"))
        Add("operand.register-class",R->getName(),"LLVM AArch64RegisterInfo.td",
            "decoder, matcher and printer","declared class; selected runtime classes are derived by each LLVM model");
      if (const auto *Field=Op.Rec->getValue("ParserMatchClass")) {
        if (auto *Class=dyn_cast<DefInit>(Field->getValue())) {
          const auto *C=Class->getDef();
          for (StringRef Method:{"ParserMethod","PredicateMethod","RenderMethod","DefaultMethod"}) {
            if (auto *V=dyn_cast<StringInit>(C->getValueInit(Method)))
              Add((Twine("match.")+Method).str(),V->getValue(),
                  "LLVM AArch64AsmParser.cpp","isa/aarch64/opnd and isa/aarch64/matcher",
                  "declared class; check active matcher bindings separately");
          }
        }
      }
      for (const auto &Constraint:Op.Constraints)
        if (Constraint.isTied())
          Add("match.constraint","TIED_TO","LLVM CodeGenInstruction and AsmMatcherEmitter.cpp",
              "isa/aarch64/matcher","declared tie; actual source and result slots are in LLVM matcher conversions");
    }
    if (!Inst.AsmString.empty()) {
      if (Inst.isPseudo && !Inst.isCodeGenOnly)
        Add("match.pseudo","assembly-spelling","LLVM CodeGenInstruction",
            "isa/aarch64/matcher","declared spelling; active pseudo obligations are represented by matcher rows");
      for (const auto &O:WriterAliases.Canonical.at(ID))
        if (O.Kind==llvm::xda::WriterCommandKind::Operand)
          Add("print.operand",O.Helper,"LLVM AArch64InstPrinter.cpp and AsmWriterInst",
              "isa/aarch64/writer","declared print operation; active canonical programs are validated by the RecordKeeper writer");
    }
    if (auto Format=a64BitfieldFormat(Inst))
      for (const auto &Rule:a64BitfieldRewrites(Format->Family))
        Audit.use(ID,"match.preprocess",Rule.Spelling,"LLVM AArch64AsmParser.cpp",
                  "emitA64BitfieldAliasMatcher","isa/aarch64/rules.match_bitfield_alias",
                  XdaRuleState::Implemented);
    if (!a64MatcherValidation(T,Inst).empty())
      Audit.use(ID,"match.post-validate","single-instruction operand relationships",
                "LLVM AArch64AsmParser.cpp","a64MatcherValidation",
                "isa/aarch64/rules.match_row",XdaRuleState::Implemented);
  }
  for (auto *R:RK.getAllDerivedDefinitions("InstAlias")) {
    auto *Def=dyn_cast<DefInit>(R->getValueAsDag("ResultInst")->getOperator());
    if (!Def || !IDs.count(Def->getDef())) continue;
    const unsigned ID=IDs.at(Def->getDef());
    if (MatchSources.count(R))
      Audit.use(ID,"alias.match",R->getName(),"LLVM CodeGenInstAlias/AsmMatcherEmitter",
                "collectMatcherModel","generated record matcher",XdaRuleState::Implemented);
    if (PrintSources.count(R))
      Audit.use(ID,"alias.print",R->getName(),"LLVM CodeGenInstAlias/AsmWriterEmitter",
                "collectWriterModel","generated record writer",XdaRuleState::Implemented);
    if (FrontendRewrites.count(R))
      Audit.use(ID,"alias.frontend-rewrite",R->getName(),"LLVM AArch64AsmParser::MatchAndEmitInstruction",
                "a64FrontendNarrowsUnsignedExtension","generated 32-bit alias matcher",XdaRuleState::OutOfScope,
                "destination register is narrowed before lookup; frontend selects UBFMWri, original wide row is unreachable");
    if (!MatchSources.count(R) && !PrintSources.count(R) && !FrontendRewrites.count(R))
      Audit.use(ID,"alias.inactive",R->getName(),"LLVM CodeGenInstAlias",
                "","AArch64",XdaRuleState::OutOfScope,
                "not selected by either LLVM assembly model for the emitted variants");
  }
  for (const auto &Row:Matcher.Rows) {
    if (a64FrontendNarrowsUnsignedExtension(Row)) continue;
    unsigned ID=IDs.at(Row.Result);
    for (auto ClassID:Row.Classes) {
      const auto &C=Matcher.Classes.at(ClassID);
      if (C.Kind!=llvm::xda::MatcherClassKind::Target) continue;
      if (C.Optional) {
        Audit.use(ID,"match.default",C.ClassName,"LLVM AsmMatcherEmitter",
                  "","generated record matcher",XdaRuleState::Missing,
                  "default operand insertion is not bound");
      }
      if (!C.Parser.empty()) {
        bool Lowered=a64MatcherParser(T,C,*Row.Result)!="sem.ParserRule.Unknown";
        Audit.use(ID,"match.live-parser",C.Parser,"LLVM AsmMatcherEmitter",
                  Lowered?"a64MatcherParser":"", "isa/aarch64/rules.bind_operand",
                  Lowered?XdaRuleState::Implemented:XdaRuleState::Missing,
                  Lowered?"":"unknown parser method");
      }
      if (!a64PrefetchParser(C.Parser) &&
          lowerPredicate(T,C.Predicate)=="sem.Predicate.Unsupported") {
        bool Symbol=StringRef(C.Predicate).starts_with("isMovWSymbolG");
        Audit.use(ID,"match.live-predicate",C.Predicate,"LLVM AArch64AsmParser.cpp",
                  "","isa/aarch64/matcher",
                  Symbol?XdaRuleState::OutOfScope:XdaRuleState::Missing,
                  Symbol?"MOVW relocation requires a symbolic expression":"unknown predicate");
      }
    }
    if (!Row.CustomConversion.empty())
      Audit.use(ID,"match.custom-conversion",Row.CustomConversion,"LLVM AsmMatcherEmitter",
                "","generated record matcher",XdaRuleState::Missing,
                "custom conversion has no bound consumer");
    for (const auto &Conversion:Row.Conversion) {
      if (Conversion.Kind!=llvm::xda::MatcherConversionKind::Render) continue;
      const auto &C=Matcher.Classes.at(Row.Classes.at(Conversion.AsmIndex));
      if (C.Kind!=llvm::xda::MatcherClassKind::Target || a64PrefetchParser(C.Parser)) continue;
      if (lowerConversion(T,helperMangle(C.Render))=="sem.Conversion.Unsupported")
        Audit.use(ID,"match.live-render",C.Render,"LLVM AArch64AsmParser.cpp",
                  "","isa/aarch64/matcher.render_operand",XdaRuleState::Missing,
                  "unknown renderer");
    }
  }
  Audit.emit("aarch64",Instructions.size(),OS);
}
static TableGen::Emitter::Opt A64RuleAudit(
    "gen-xda-a64-rule-inventory",EmitA64RuleInventory,
    "Report A64 rule bindings and their runtime dispositions");
