// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Register display comes from LLVM records, independently of writer IR strings.
// Keep register identity in the existing Register enum; only methods are added.
using RegisterDisplay = std::vector<std::pair<std::string, std::string>>;

void EmitRegisterDisplayMethod(raw_ostream &OS, StringRef Method,
                               const RegisterDisplay &Entries,
                               StringRef Missing) {
  constexpr unsigned Chunk = 128;
  OS << "impl Register {\n";
  for (unsigned Start = 0; Start < std::max<size_t>(Entries.size(), 1);
       Start += Chunk) {
    OS << "    func " << Method;
    if (Start) OS << "_page" << Start / Chunk;
    OS << "(self):Str {\n        match self do {\n";
    for (unsigned I = Start; I < Entries.size() && I < Start + Chunk; ++I) {
      OS << "            Register." << xsIdentifier(Entries[I].first)
         << " => { Str(";
      xsText(OS, Entries[I].second);
      OS << ") },\n";
    }
    OS << "            _ => { ";
    if (Start + Chunk < Entries.size())
      OS << "self." << Method << "_page" << Start / Chunk + 1 << "()";
    else { OS << "Str("; xsText(OS, Missing); OS << ")"; }
    OS << " },\n        }\n    };\n";
  }
  OS << "};\n";
}

void EmitA64RegisterDisplay(CodeGenTarget &Target, raw_ostream &OS) {
  const auto &Registers = Target.getRegBank().getRegisters();
  RegisterDisplay Assembly = {{"NoRegister", "?"}}, Vector;
  bool HasVectorIndex = false;
  for (const Record *Index : Target.getRegAltNameIndices())
    if (Index->getName() == "vreg") HasVectorIndex = true;
  if (!HasVectorIndex) PrintFatalError("xda: missing A64 vector register name index");
  for (const auto &Reg : Registers) {
    const Record *R = Reg.TheDef;
    StringRef AsmName = R->getValueAsString("AsmName");
    if (AsmName.empty()) AsmName = Reg.getName();
    Assembly.emplace_back(Reg.getName().str(), AsmName.str());
    // Same index association as LLVM AsmWriterEmitter. Empty/missing vector
    // names are deliberately omitted; the printer uses the ordinary spelling.
    auto Indices = R->getValueAsListOfDefs("RegAltNameIndices");
    auto AltNames = R->getValueAsListOfStrings("AltNames");
    for (unsigned I = 0; I < Indices.size(); ++I) {
      if (Indices[I]->getName() != "vreg") continue;
      if (I >= AltNames.size())
        PrintFatalError(R->getLoc(), "xda: register definition missing vreg alternate name");
      if (!AltNames[I].empty())
        Vector.emplace_back(Reg.getName().str(), AltNames[I].str());
    }
  }
  EmitRegisterDisplayMethod(OS, "asm_name", Assembly, "?");
  EmitRegisterDisplayMethod(OS, "vector_name", Vector, "");
  for (auto Mode : {std::make_pair("asm_catalog", "asm_name"),
                    std::make_pair("vector_catalog", "vector_name")}) {
    OS << "func " << Mode.first << "():names.Catalog {\n"
          "    names.Catalog {\n        used = " << Registers.size() + 1 << "u,\n"
          "        lookup = $(index) { register_from_id(index)." << Mode.second
       << "() },\n    }\n};\n";
  }
  errs() << "xda: record-derived register display=" << Registers.size()
         << " ordinary, " << Vector.size() << " vector\n";
}
