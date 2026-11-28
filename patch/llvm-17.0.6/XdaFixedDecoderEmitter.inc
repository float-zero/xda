// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compile validated DecoderEmitter decisions to plain XS control flow.
namespace {
std::string xdaFixedExtract(XdaFixedField Field) {
  if (!Field.Width) return "0u";
  if (Field.Width == 64) return "ctx.word";
  return "((ctx.word >> " + utostr(Field.Start) + "u) & " +
         utostr((uint64_t(1) << Field.Width) - 1) + "u)";
}

void EmitXdaFixedDecoderState(raw_ostream &OS) {
  OS << "enum Outcome { Success, Failure, SoftFail, Incomplete, Unimplemented };\n"
     << "class Alternate { decision:USize, field:USize, soft_fail:Bool, disabled:Bool };\n"
     << "class State { decision:USize, field:USize, soft_fail:Bool, done:Bool, outcome:Outcome,"
        " disabled:Bool, alternate:Dsa[Alternate], pending:USize };\n"
     << "func remember(state:State, miss:USize) {\n"
     << "if state.pending == state.alternate.len then {\nlet list = Dsa[Alternate; (state.pending + 1u) * 2u];\n"
     << "let at = 0u;\nwhile at < state.pending do { list[at] = state.alternate[at]; at = at + 1u; };\n"
     << "state.alternate = list;\n};\n"
     << "state.alternate[state.pending] = Alternate { decision = miss, field = state.field,"
        " soft_fail = state.soft_fail, disabled = state.disabled };\n"
     << "state.pending = state.pending + 1u;\nstate.disabled = true;\n};\n"
     << "func resume(state:State) {\n"
     << "if state.pending == 0u then { state.outcome = Outcome.Failure; return; };\n"
     << "state.pending = state.pending - 1u;\nlet next = state.alternate[state.pending];\n"
     << "state.decision = next.decision; state.field = next.field; state.soft_fail = next.soft_fail;\n"
     << "state.disabled = next.disabled; state.done = false;\n};\n";
}

void EmitXdaFixedDecoderTable(ArrayRef<XdaFixedDecoderNode> Nodes, unsigned Table,
                             raw_ostream &OS,
                             function_ref<void(raw_ostream &, unsigned)> Prepare,
                             function_ref<void(raw_ostream &, unsigned, unsigned)> Complete) {
  constexpr size_t PageSize = 16, GroupSize = 96;
  const std::string Base = "table" + utostr(Table);
  for (size_t Page = 0; Page < Nodes.size(); Page += PageSize) {
    OS << "func " << Base << "_page" << Page/PageSize
       << "(ctx:DecodeContext, mi:model.Mc, state:State) {\n"
       << "match state.decision do {\n";
    for (size_t I = Page; I < Nodes.size() && I < Page + PageSize; ++I) {
      const auto &Node = Nodes[I];
      OS << I << "u => { ";
      auto Branch = [&](const std::string &Condition) {
        OS << "state.decision = if " << Condition << " then { "
           << *Node.Next << "u } else { " << *Node.Miss << "u };";
      };
      std::visit([&](const auto &Op) {
        using T = std::decay_t<decltype(Op)>;
        if constexpr (std::is_same_v<T, XdaFixedExtract>) {
          OS << "state.field = " << xdaFixedExtract(Op.Field)
             << "; state.decision = " << *Node.Next << "u;";
        } else if constexpr (std::is_same_v<T, XdaFixedFilter>) {
          Branch("state.field == " + utostr(Op.Value) + "u");
        } else if constexpr (std::is_same_v<T, XdaFixedCheckField>) {
          Branch(xdaFixedExtract(Op.Field) + " == " + utostr(Op.Value) + "u");
        } else if constexpr (std::is_same_v<T, XdaFixedCheckPredicate>) {
          OS << "if predicate" << Op.Index << "(ctx) then { state.decision = "
             << *Node.Next << "u; } else if ctx.diagnose and mode_compatible" << Op.Index << "(ctx) then { "
             << "remember(state, " << *Node.Miss << "u); state.decision = " << *Node.Next
             << "u; } else { state.decision = " << *Node.Miss << "u; };";
        } else if constexpr (std::is_same_v<T, XdaFixedDecode>) {
          OS << "mi.clear(); mi.opcode = " << Op.Opcode << "u; ";
          Prepare(OS, Op.Opcode);
          OS << "let attempt = operand" << Op.Program << "(ctx, mi); ";
          if (Op.Retry) {
            OS << "if attempt == Outcome.Incomplete then { mi.clear(); state.decision = "
               << *Node.Miss << "u; state.soft_fail = false; return; }; ";
          }
          OS << "if (attempt == Outcome.Success or attempt == Outcome.SoftFail) and"
                " (not ctx.diagnose or state.disabled) then { ";
          Complete(OS, Op.Opcode, Op.Program);
          OS << "}; ";
          OS << "state.outcome = if attempt == Outcome.Success and state.soft_fail then"
                " { Outcome.SoftFail } else { attempt }; "
                "state.done = true;";
        } else if constexpr (std::is_same_v<T, XdaFixedSoftFail>) {
          OS << "if (ctx.word & " << Op.PositiveMask << "u) != 0u or (~ctx.word & "
             << Op.NegativeMask << "u) != 0u then { state.soft_fail = true; }; "
             << "state.decision = " << *Node.Next << "u;";
        } else {
          OS << "state.outcome = Outcome.Failure; state.done = true;";
        }
      }, Node.Decision);
      OS << " },\n";
    }
    OS << "_ => { assert(false, 47); },\n}\n};\n";
  }

  const auto Pages = (Nodes.size() + PageSize - 1) / PageSize;
  const auto Groups = (Pages + GroupSize - 1) / GroupSize;
  for (size_t Group = 0; Group < Groups; ++Group) {
    OS << "func " << Base << "_group" << Group
       << "(ctx:DecodeContext, mi:model.Mc, state:State) {\n"
       << "match state.decision / " << PageSize << "u do {\n";
    for (size_t Page = Group * GroupSize; Page < Pages && Page < (Group + 1) * GroupSize; ++Page)
      OS << Page << "u => { " << Base << "_page" << Page << "(ctx, mi, state); },\n";
    OS << "_ => { assert(false, 47); },\n}\n};\n";
  }

  OS << "func " << Base << "(ctx:DecodeContext, mi:model.Mc):Outcome {\n"
     << "let state = State { decision = 0u, field = 0u, soft_fail = false,"
        " done = false, outcome = Outcome.Failure, disabled = ctx.namespace_disabled,"
        " alternate = Dsa[Alternate; 0u], pending = 0u };\n"
     << "while not state.done do {\nmatch state.decision / "
     << PageSize * GroupSize << "u do {\n";
  for (size_t Group = 0; Group < Groups; ++Group)
    OS << Group << "u => { " << Base << "_group" << Group << "(ctx, mi, state); },\n";
  OS << "_ => { assert(false, 47); },\n};\n"
     << "if ctx.diagnose and state.done and (not state.disabled or state.outcome != Outcome.Success) then {"
        " resume(state); };\n};\nstate.outcome\n};\n";
}
} // namespace
