// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Emit direct bit deposit functions from normalized ARM/RISC-V encoding rows.
// The runtime supplies already checked and transformed operand bits.
std::string fixedDepositBody(const RunInst &Row) {
  std::string Result;
  raw_string_ostream OS(Result);
  OS << "word";
  for (unsigned Slot = 0; Slot < Row.Ops.size(); ++Slot) {
    const auto &Op = Row.Ops[Slot];
    if (Op.Source == RunSource::Condition || Op.Source == RunSource::Tied ||
        Op.Source == RunSource::Constant)
      continue;
    std::map<int, uint64_t> Groups;
    for (auto [InstBit, OperandBit] : Op.Bits)
      Groups[int(InstBit) - int(OperandBit)] |= uint64_t(1) << OperandBit;
    for (auto [Delta, Mask] : Groups) {
      OS << " | ((values[" << Slot << "u] & " << Mask << "u)";
      if (Delta > 0) OS << " << " << Delta << "u";
      if (Delta < 0) OS << " >> " << -Delta << "u";
      OS << ")";
    }
  }
  return Result;
}

void EmitFixedDeposit(ArrayRef<RunInst> Rows, raw_ostream &OS) {
  std::map<std::string, unsigned> Bodies;
  std::vector<unsigned> RowBodies;
  for (const auto &Row : Rows) {
    auto Body = fixedDepositBody(Row);
    unsigned Next = Bodies.size();
    auto Insertion = Bodies.emplace(std::move(Body), Next);
    RowBodies.push_back(Insertion.first->second);
    if (Insertion.second)
      OS << "func deposit" << Next
         << "(word:USize, values:Dsa[USize]):USize { " << Insertion.first->first << " };\n";
  }
  constexpr unsigned GroupSize = 64;
  for (unsigned Start = 0; Start < Rows.size(); Start += GroupSize) {
    OS << "func deposit_group" << Start
       << "(row:USize, word:USize, values:Dsa[USize]):USize {\nmatch row do {\n";
    for (unsigned Slot = Start; Slot < Rows.size() && Slot < Start + GroupSize; ++Slot)
      OS << Slot << "u => { deposit" << RowBodies[Slot] << "(word, values) },\n";
    OS << "_ => { assert(false, 46); 0u },\n}\n};\n";
  }
  OS << "func deposit_fixed(row:USize, word:USize, values:Dsa[USize]):USize {\n";
  for (unsigned Start = 0; Start < Rows.size(); Start += GroupSize)
    OS << "if row < " << Start + GroupSize << "u then { return deposit_group" << Start
       << "(row, word, values); };\n";
  OS << "assert(false, 46); 0u\n};\nexport { deposit_fixed };\n";
}
