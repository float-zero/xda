// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Decode numeric LLVM programs once, during generation; XS executes plain branches.
std::string a64Field(uint64_t Start,uint64_t Width) {
  if(Start>31||Width>32||Start+Width>32) PrintFatalError("xda: invalid A64 bit field");
  return "((ctx.insn >> "+utostr(Start)+"u) & "+utostr(Width?((uint64_t(1)<<Width)-1):0)+"u)";
}
void EmitA64NativeTables(const std::vector<std::vector<uint64_t>> &S,raw_ostream &OS,
                         size_t PredicateCount,size_t ProgramCount) {
  OS<<"class State { pc:USize, field:USize, done:Bool, result:USize };\n";
  for(unsigned Table=0;Table<2;++Table) {
    auto &V=S[Table];struct Node { unsigned Op;uint64_t A=0,B=0,C=0,Next=0,Miss=0; };
    std::vector<Node> Nodes;std::map<size_t,size_t> At;size_t Pos=0;
    auto Byte=[&]() { if(Pos==V.size()) PrintFatalError("xda: truncated A64 decoder state");return V[Pos++]; };
    auto Number=[&]() { uint64_t N=0;for(unsigned I=0;I<10;++I) {auto B=Byte();if(I==9&&B>1) PrintFatalError("xda: A64 decoder integer overflow");N|=(B&127)<<(7*I);if(B<128) return N;}PrintFatalError("xda: A64 decoder integer overflow"); };
    auto Skip=[&]() { uint64_t A=Byte(),B=Byte(),C=Byte();return A+(B<<8)+(C<<16); };
    while(Pos<V.size()) {
      // LLVM emits a trailing zero sentinel after OPC_Fail.
      if(Pos+1==V.size() && V[Pos]==0 && !Nodes.empty() && Nodes.back().Op==8) break;
      At[Pos]=Nodes.size();Node N;N.Op=Byte();uint64_t Delta=0;
      switch(N.Op) {
      case 1:N.A=Byte();N.B=Byte();a64Field(N.A,N.B);break;
      case 2:N.A=Number();Delta=Skip();break;
      case 3:N.A=Byte();N.B=Byte();N.C=Number();Delta=Skip();a64Field(N.A,N.B);break;
      case 4:N.A=Number();Delta=Skip();if(N.A>=PredicateCount) PrintFatalError("xda: A64 predicate index");break;
      case 5:case 6:N.A=Number();N.B=Number();if(N.B>=ProgramCount) PrintFatalError("xda: A64 operand index");if(N.Op==6) Delta=Skip();break;
      case 7:N.A=Number();N.B=Number();break;
      case 8:break;
      default:PrintFatalError(Twine("xda: unknown A64 decoder state ")+Twine(N.Op)+" at "+Twine(Pos-1)+" of "+Twine(V.size()));
      }
      N.Next=Pos;N.Miss=Pos+Delta;Nodes.push_back(N);
    }
    auto Index=[&](uint64_t Offset) { auto I=At.find(Offset);if(I==At.end()) PrintFatalError("xda: invalid A64 decoder edge");return I->second; };
    constexpr size_t PageSize = 16, GroupSize = 128;
    for(size_t Page=0;Page<Nodes.size();Page+=PageSize) {
      OS<<"func table"<<Table<<"_page"<<Page/PageSize<<"(ctx:engine.Ctx, state:State, mi:model.Mc) { match state.pc do {\n";
      for(size_t I=Page;I<Nodes.size()&&I<Page+PageSize;++I) {
        auto &N=Nodes[I];OS<<I<<"u => { ";
        switch(N.Op) {
        case 1:OS<<"state.field = "<<a64Field(N.A,N.B)<<"; state.pc = "<<Index(N.Next)<<"u;";break;
        case 2:OS<<"state.pc = if state.field == "<<N.A<<"u then { "<<Index(N.Next)<<"u } else { "<<Index(N.Miss)<<"u };";break;
        case 3:OS<<"state.pc = if "<<a64Field(N.A,N.B)<<" == "<<N.C<<"u then { "<<Index(N.Next)<<"u } else { "<<Index(N.Miss)<<"u };";break;
        case 4:OS<<"state.pc = if predicate"<<N.A<<"(ctx) then { "<<Index(N.Next)<<"u } else { "<<Index(N.Miss)<<"u };";break;
        case 5:case 6:
          OS<<"mi.clear(); mi.opcode = "<<N.A<<"u; ";
          OS<<"let status = operands"<<N.B<<"(ctx, mi); ";
          if (N.Op==6)
            OS<<"if status == retry_decode then { mi.clear(); state.pc = "<<Index(N.Miss)
              <<"u; state.result = engine.ST_SUCCESS; return; }; ";
          OS<<"if status == engine.ST_FAIL or status == retry_decode then { state.result = engine.ST_FAIL; }"
              " else { if status == engine.ST_SOFT_FAIL then { state.result = status; }; state.result = finalize(ctx, mi, state.result); };"
              " state.done = true;";
          break;
        case 7:
          OS<<"if (ctx.insn & "<<N.A<<"u) != 0u or ((ctx.insn ^ 4294967295u) & "<<N.B
              <<"u) != 0u then { state.result = engine.ST_SOFT_FAIL; }; ";
          OS<<"state.pc = "<<Index(N.Next)<<"u;";
          break;
        case 8:OS<<"state.result = engine.ST_FAIL; state.done = true;";break;
        }
        OS<<" },\n";
      }
      OS<<"_ => { state.done = true; state.result = engine.ST_FAIL; }, } };\n";
    }
    const size_t Pages = (Nodes.size() + PageSize - 1) / PageSize;
    const size_t Groups = (Pages + GroupSize - 1) / GroupSize;
    if (Groups >= 255) PrintFatalError("xda: A64 decoder exceeds group dispatcher limit");
    for (size_t Group = 0; Group < Groups; ++Group) {
      OS << "func table" << Table << "_group" << Group << "(ctx:engine.Ctx, state:State, mi:model.Mc) {\n"
         << "match state.pc / " << PageSize << "u do {\n";
      for (size_t Page = Group * GroupSize; Page < Pages && Page < (Group + 1) * GroupSize; ++Page)
        OS << Page << "u => { table" << Table << "_page" << Page << "(ctx, state, mi); },\n";
      OS << "_ => { state.done = true; state.result = engine.ST_FAIL; }, } };\n";
    }
    OS << "func table" << Table << "(ctx:engine.Ctx, mi:model.Mc):USize { let state = State { pc = 0u, field = 0u, done = false, result = engine.ST_SUCCESS };\n"
       << "while not state.done do { match state.pc / " << PageSize * GroupSize << "u do {\n";
    for (size_t Group = 0; Group < Groups; ++Group)
      OS << Group << "u => { table" << Table << "_group" << Group << "(ctx, state, mi); },\n";
    OS << "_ => { state.done = true; state.result = engine.ST_FAIL; }, } }; state.result };\n";

  }
  OS<<"func decode(ctx:engine.Ctx, mi:model.Mc):USize { let result = table0(ctx, mi); if result == engine.ST_FAIL then { table1(ctx, mi) } else { result } };\n";
}
