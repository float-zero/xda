// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Direct XS structures for assembler and text formatting. No runtime pack decoding.
void EmitRunRegisterCatalog(const std::vector<std::string> &Names,const std::vector<std::string> &Symbols,
                            const std::vector<uint64_t> &Registers,
                            const std::vector<std::pair<std::string,unsigned>> &Aliases,raw_ostream &OS) {
  emitNamedEnum(OS,"Register",Names,"register_catalog",&Symbols);emitNumberArray(OS,"register_map",Registers);
  std::vector<std::string> AN;std::vector<uint64_t> AR;
  for(auto &A:Aliases) { AN.push_back(A.first);AR.push_back(A.second); }
  emitNamedEnum(OS,"RegisterAlias",AN,"alias_catalog");emitNumberArray(OS,"alias_regs",AR);
}

void EmitExecData(const std::vector<RunInst> &Rows,unsigned Arch,const std::vector<std::string> &Names,const std::vector<std::string> &Symbols,
                  const std::vector<uint64_t> &Registers,const std::vector<std::pair<std::string,unsigned>> &Aliases,const XdaFeatures &Features,raw_ostream &OS) {
  bool X86=Arch==2;
  OS<<"# GENERATED directly by LLVM 17.0.6 -gen-xda-exec-xs.\n"
      "import tables from \"../../core/exec\";\nimport op from \"../../core/operand\";\n"
      "import encoding from \"../../core/encoding\";\nimport syntax from \"../../core/syntax\";\nimport regs from \"../../core/regs\";\nimport names from \"../../core/names\";\n";
  OS<<"import features from \"../../core/features\";\nimport local_features from \"./features\";\n";
  Features.emitCache(OS);
  EmitRunRegisterCatalog(Names,Symbols,Registers,Aliases,OS);
  const char *Kinds[]={"Invalid","Register","Immediate","Memory","Tied","ShiftedRegister"};
  const char *Banks[]={"ByteLegacy","ByteRex","Word","DWord","QWord","Integer","Float","Double","Vector128"};
  std::vector<std::string> OperandBodies,SyntaxBodies,OperandLists;std::vector<unsigned> SyntaxIDs,ListIDs;
  auto Intern=[](std::vector<std::string> &List,std::string Value) { unsigned I=0;while(I<List.size()&&List[I]!=Value) ++I;if(I==List.size()) List.push_back(std::move(Value));return I; };
  for(const auto &D:Rows) {
    std::string Syntax,Operands;raw_string_ostream S(Syntax),L(Operands);
    S<<"let data = Dsa[syntax.Command; "<<D.Syntax.size()<<"u];\n";
    for(unsigned I=0;I<D.Syntax.size();++I) {
      const auto &C=D.Syntax[I];S<<"data["<<I<<"u] = syntax.Command.";
      if(C.IsOperand) S<<"Operand("<<C.Index<<"u)";else { S<<"Literal(Str(";xsText(S,C.Literal);S<<"))"; }S<<";\n";
    }S<<"data";S.flush();SyntaxIDs.push_back(Intern(SyntaxBodies,Syntax));
    L<<"let data = Dsa[tables.Operand; "<<D.Ops.size()<<"u];\n";
    for(unsigned I=0;I<D.Ops.size();++I) {
      const auto &O=D.Ops[I];std::string Body;raw_string_ostream B(Body);
      uint64_t CaptureMask=0;
      for (auto Bit:O.Bits) CaptureMask|=uint64_t(1)<<Bit.second;
      B<<"tables.Operand { source = op.Source."<<runSourceName(O.Source)<<", kind = op.Kind."<<Kinds[unsigned(O.Kind)]
        <<", width = "<<O.Width<<"u, signed = "<<(O.Signed?"true":"false")<<", shift = "<<O.Shift<<"u, relative = "<<(O.Relative?"true":"false")
        <<", bank = op.Bank."<<Banks[O.Bank]<<", bias = "<<O.Bias<<"u, allowed = "<<O.Allowed<<"u, nonzero = "<<(O.NonZero?"true":"false")<<", capture_mask = "<<CaptureMask<<"u }";B.flush();
      L<<"data["<<I<<"u] = operand"<<Intern(OperandBodies,Body)<<"();\n";
    }L<<"data";L.flush();ListIDs.push_back(Intern(OperandLists,Operands));
  }
  for(unsigned I=0;I<OperandBodies.size();++I) OS<<"func operand"<<I<<"():tables.Operand { "<<OperandBodies[I]<<" };\n";
  for(unsigned I=0;I<OperandLists.size();++I) OS<<"func operands"<<I<<"():Dsa[tables.Operand] { "<<OperandLists[I]<<" };\n";
  for(unsigned I=0;I<SyntaxBodies.size();++I) OS<<"func syntax"<<I<<"():Dsa[syntax.Command] { "<<SyntaxBodies[I]<<" };\n";
  const char *Maps[]={"Primary","Escape0F","Escape0F38","Escape0F3A"};
  const char *Prefixes[]={"None","Operand","Repeat","RepeatNotEqual","NoMandatory","NoMandatoryWordFamily"},*Sizes[]={"Fixed","Word","DWord"};
  for(unsigned Start=0;Start<Rows.size();Start+=64) {
    OS<<"func rows"<<Start<<"(data:Dsa[tables.Instruction]) {\n";
    for(unsigned I=Start;I<Rows.size()&&I<Start+64;++I) {
      const auto &D=Rows[I];OS<<"data["<<I<<"u] = tables.Instruction { opcode = "<<D.UID<<"u, modes = "<<D.Modes<<"u, predicate = "<<D.Predicate<<"u, encoding = encoding.Encoding.";
      if(X86) OS<<"X86(encoding.X86Encoding { form = "<<nativeForm(D.Form)<<", prefix = encoding.Prefix."<<Prefixes[static_cast<unsigned>(D.Prefix)]<<", byte = "<<D.Opcode<<"u, map = encoding.OpcodeMap."<<Maps[D.Map]<<", rex_w = "<<(D.Rex?"true":"false")<<", operand_size = encoding.OperandSize."<<Sizes[D.OpSize]<<" })";
      else OS<<"Fixed(encoding.FixedEncoding { size = "<<D.Size<<"u, mask = "<<D.Mask<<"u, value = "<<D.Value<<"u })";
      OS<<", syntax = syntax"<<SyntaxIDs[I]<<"(), ops = operands"<<ListIDs[I]<<"() };\n";
    }OS<<"};\n";
  }
  OS<<"func build():tables.Tables { let rows = Dsa[tables.Instruction; "<<Rows.size()<<"u];\n";
  for(unsigned Start=0;Start<Rows.size();Start+=64) OS<<"rows"<<Start<<"(rows);\n";
  OS<<"tables.Tables { arch = "<<Arch<<"u, names = register_catalog(), registers = register_map().data, aliases = alias_catalog(), alias_regs = alias_regs().data, rows = rows } };\n";
  if (!X86) EmitFixedDeposit(Rows,OS);
  OS<<"export { build, predicate_cache, Register, RegisterAlias, register_from_id, registeralias_from_id };\n";
}
