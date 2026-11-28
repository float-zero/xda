// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
void EmitA64LLVMModelAudit(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName()!="AArch64") PrintFatalError("xda: A64 LLVM model audit requires AArch64");
  auto Dis=llvm::xda::collectDecoderModel(RK,"AArch64");
  for (const auto &Table:Dis.Tables)
    OS<<"decode.table\t"<<Table.Namespace<<"\t"<<Table.Width<<"\t"<<Table.Bytes.size()<<"\n";
  std::set<std::string> Decoders;
  for (const auto &Program:Dis.Programs)
    for (const auto &Op:Program) {
      if (!Op.Helper.empty()) Decoders.insert(Op.Helper);
      if (Op.Fields.empty() && !Op.Helper.empty()) break;
    }
  for (const auto &Method:Decoders) OS<<"decode.helper\t"<<Method<<"\n";
  std::set<std::string> Printers,Conditions;
  const auto Writer=llvm::xda::collectWriterModel(RK,0,llvm::xda::WriterContents::Complete);
  for (const auto &Program:Writer.Canonical)
    for (const auto &Op:Program)
      if (Op.Kind==llvm::xda::WriterCommandKind::Operand)
        Printers.insert(Op.Helper+(Op.Modifier.empty()?"":"@"+Op.Modifier));
  OS<<"print.aliases\t"<<Writer.Aliases.size()<<"\n";
  for (const auto &Alias:Writer.Aliases) {
    for (const auto &Op:Alias.Program)
      if (Op.Kind==llvm::xda::AliasPrintKind::Operand) Printers.insert(Op.Helper);
    for (const auto &C:Alias.Conditions)
      if (C.Kind==llvm::xda::AliasConditionKind::Target)
        Conditions.insert(C.Constraint->getName().str());
  }
  for (const auto &Method:Printers) OS<<"print.helper\t"<<Method<<"\n";
  for (const auto &Method:Conditions) OS<<"print.alias-predicate\t"<<Method<<"\n";
  auto Asm=llvm::xda::collectMatcherModel(RK);
  OS<<"match.rows\t"<<Asm.Rows.size()<<"\nmatch.classes\t"<<Asm.Classes.size()
    <<"\nmatch.parser-rules\t"<<Asm.ParserRules.size()<<"\n";
  for (const auto &C:Asm.Classes)
    if (C.Kind==llvm::xda::MatcherClassKind::Target)
      OS<<"match.class\t"<<C.ClassName<<"\t"<<C.Parser<<"\t"<<C.Predicate<<"\t"
        <<C.Render<<"\t"<<C.Default<<"\n";
  std::set<std::string> MissingPredicates, MissingRenders, UnboundParsers;
  for (const auto &C:Asm.Classes) {
    if (C.Kind!=llvm::xda::MatcherClassKind::Target) continue;
    bool Prefetch=a64PrefetchParser(C.Parser)!=nullptr;
    if (!Prefetch && lowerPredicate(T,C.Predicate)=="sem.Predicate.Unsupported")
      MissingPredicates.insert(C.Predicate);
    if (!Prefetch && lowerConversion(T,helperMangle(C.Render))=="sem.Conversion.Unsupported")
      MissingRenders.insert(C.Render);
  }
  for (const auto &Row:Asm.Rows)
    for (auto ID:Row.Classes) {
      const auto &C=Asm.Classes.at(ID);
      if (C.Kind==llvm::xda::MatcherClassKind::Target &&
          a64MatcherParser(T,C,*Row.Result)=="sem.ParserRule.Unknown")
        UnboundParsers.insert(C.Parser);
    }
  for (const auto &Method:MissingPredicates) OS<<"missing.match-predicate\t"<<Method<<"\n";
  for (const auto &Method:MissingRenders) OS<<"missing.match-render\t"<<Method<<"\n";
  for (const auto &Method:UnboundParsers) OS<<"unbound.match-parser\t"<<Method<<"\n";
  auto Optional=llvm::count_if(Asm.Classes,[](const auto &C){return C.Optional;});
  OS<<"match.optional\t"<<Optional<<"\n";
  std::set<std::string> Converters;
  for (const auto &Row:Asm.Rows)
    if (!Row.CustomConversion.empty()) Converters.insert(Row.CustomConversion);
  for (const auto &Name:Converters) OS<<"match.custom\t"<<Name<<"\n";
}
static TableGen::Emitter::Opt A64LLVMModelAudit(
    "gen-xda-a64-llvm-model-audit",EmitA64LLVMModelAudit,
    "Report the live LLVM decoder and matcher rule interfaces");
