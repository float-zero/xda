// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Finite identities own their display methods; no generated string arrays.
namespace {
void xsText(raw_ostream &OS, StringRef Text) {
  OS << '"';
  for (char C : Text) {
    if (C == '\n') { OS << "\\n"; continue; }
    if (C == '\t') { OS << "\\t"; continue; }
    if (C == '\r') { OS << "\\r"; continue; }
    if (C == '"' || C == '\\') OS << '\\';
    OS << C;
  }
  OS << '"';
}
std::string xsIdentifier(StringRef Text) {
  std::string Out;
  for (unsigned char C : Text) {
    if (isAlnum(C) || C == '_') Out += C;
    else Out += "_x" + utohexstr(C) + "_";
  }
  if (Out.empty()) Out = "Empty";
  if (isDigit(Out.front())) Out = "V_" + Out;
  static const std::set<std::string> Keywords = {
    "and", "or", "not", "if", "then", "else", "match", "do", "while", "for",
    "in", "return", "break", "continue", "let", "const", "func", "class", "enum",
    "union", "impl", "import", "from", "export", "as", "self", "true", "false",
    "type", "where", "pub", "mut", "ref", "move", "async", "await", "yield"
  };
  if (Keywords.count(Out)) Out = "V_" + Out;
  if (Out == "Unknown") Out = "Value_Unknown";
  return Out;
}
std::vector<std::string> enumIDs(const std::vector<std::string> &Text,
                                 const std::vector<std::string> *Symbols) {
  std::vector<std::string> IDs;
  std::set<std::string> Seen;
  for (unsigned I = 0; I < Text.size(); ++I) {
    auto ID = xsIdentifier(Symbols ? (*Symbols)[I] : Text[I]);
    if (!Seen.insert(ID).second) ID += "_" + utostr(I);
    IDs.push_back(ID);
  }
  return IDs;
}
void emitEnumDeclaration(raw_ostream &OS, StringRef Type, ArrayRef<std::string> IDs) {
  OS << "@repr(USize) enum " << Type << " {\n";
  for (unsigned I = 0; I < IDs.size(); ++I)
    OS << "    " << IDs[I] << " = " << I << ",\n";
  OS << "    Unknown = 2147483647,\n};\n";
}
void emitEnumDisplay(raw_ostream &OS, StringRef Type, ArrayRef<std::string> Text,
                     ArrayRef<std::string> IDs) {
  constexpr unsigned Chunk = 128;
  OS << "\nimpl " << Type << " {\n";
  for (unsigned Start = 0; Start < std::max<size_t>(Text.size(), 1); Start += Chunk) {
    std::string Method = Start ? "name_page" + utostr(Start / Chunk) : "name";
    OS << "    func " << Method << "(self):Str {\n        match self do {\n";
    for (unsigned I = Start; I < Text.size() && I < Start + Chunk; ++I) {
      OS << "            " << Type << "." << IDs[I] << " => { Str(";
      xsText(OS, Text[I]); OS << ") },\n";
    }
    OS << "            _ => { ";
    if (Start + Chunk < Text.size()) OS << "self.name_page" << Start / Chunk + 1 << "()";
    else OS << "Str(\"?\")";
    OS << " },\n        }\n    };\n";
  }
  OS << "    func to_str(self):Str { self.name() };\n};\n";
}
void emitEnumLookup(raw_ostream &OS, StringRef Type, ArrayRef<std::string> IDs) {
  constexpr unsigned Chunk = 128;
  const std::string Lookup = Type.lower() + "_from_id";
  for (unsigned Start = 0; Start < IDs.size(); Start += Chunk) {
    OS << "func " << Lookup << "_page" << Start / Chunk << "(value:USize):" << Type
       << " {\n    match value do {\n";
    for (unsigned I = Start; I < IDs.size() && I < Start + Chunk; ++I)
      OS << "        " << I << "u => { " << Type << "." << IDs[I] << " },\n";
    OS << "        _ => { " << Type << ".Unknown },\n    }\n};\n";
  }
  OS << "func " << Lookup << "(value:USize):" << Type << " {\n    match value / " << Chunk << "u do {\n";
  for (unsigned Start = 0; Start < IDs.size(); Start += Chunk)
    OS << "        " << Start / Chunk << "u => { " << Lookup << "_page" << Start / Chunk << "(value) },\n";
  OS << "        _ => { " << Type << ".Unknown },\n    }\n};\n";
}
void emitNamedEnum(raw_ostream &OS, StringRef Type,
                   const std::vector<std::string> &Text,
                   StringRef Catalog = "",
                   const std::vector<std::string> *Symbols = nullptr) {
  const auto IDs = enumIDs(Text, Symbols);
  emitEnumDeclaration(OS, Type, IDs);
  emitEnumDisplay(OS, Type, Text, IDs);
  emitEnumLookup(OS, Type, IDs);
  const auto Lookup = Type.lower() + "_from_id";
  if (!Catalog.empty())
    OS << "func " << Catalog << "():names.Catalog {\n    names.Catalog {\n"
       << "        used = " << Text.size() << "u,\n"
       << "        lookup = $(index) { " << Lookup << "(index).name() },\n    }\n};\n";
}
void emitScalarArray(raw_ostream &OS, StringRef Name,
                     const std::vector<uint64_t> &Values, bool Bytes) {
  const char *Type = Bytes ? "UByte" : "USize", *Suffix = Bytes ? "ub" : "u";
  constexpr unsigned Chunk = 4096;
  for (unsigned Start = 0; Start < Values.size(); Start += Chunk) {
    OS << "const " << Name << "_chunk" << Start / Chunk << ":Array[" << Type << "] = [\n    ";
    for (unsigned I = Start; I < Values.size() && I < Start + Chunk; ++I) {
      OS << Values[I] << Suffix;
      if (I + 1 < Values.size() && I + 1 < Start + Chunk) OS << ", ";
      if ((I - Start) % 12 == 11) OS << "\n    ";
    }
    OS << "\n];\nfunc " << Name << "_copy" << Start / Chunk << "(data:Dsa[" << Type << "]) {\n"
       << "    let i = 0u;\n    while i < " << std::min<size_t>(Chunk, Values.size() - Start) << "u do {\n"
       << "        data[" << Start << "u + i] = " << Name << "_chunk" << Start / Chunk << "[i];\n"
       << "        i = i + 1u;\n    };\n};\n";
  }
  OS << "func " << Name << "():Dsa[" << Type << "] {\n    let data = Dsa[" << Type << "; " << Values.size() << "u];\n";
  for (unsigned Start = 0; Start < Values.size(); Start += Chunk)
    OS << "    " << Name << "_copy" << Start / Chunk << "(data);\n";
  OS << "    data\n};\n";
}
void emitNumberArray(raw_ostream &OS, StringRef Name, const std::vector<uint64_t> &Values) {
  emitScalarArray(OS, (Twine(Name) + "_values").str(), Values, false);
  OS << "func " << Name << "():regs.UList {\n    let data = " << Name
     << "_values();\n    regs.UList { data = data, used = data.len }\n};\n";
}
std::vector<std::string> opcodeNames(RecordKeeper &RK) {
  CodeGenTarget T(RK);
  std::vector<std::string> Text;
  for (const auto *I : T.getInstructionsByEnumValue())
    Text.push_back(I->TheDef->getName().str());
  return Text;
}
void EmitOpcodeIdentity(RecordKeeper &RK, raw_ostream &OS) {
  const auto Text = opcodeNames(RK);
  OS << "# GENERATED LLVM 17.0.6 opcode identity.\n";
  emitEnumDeclaration(OS, "Opcode", enumIDs(Text, nullptr));
  OS << "export { Opcode };\n";
}
void EmitOpcodeCatalog(RecordKeeper &RK, raw_ostream &OS) {
  const auto Text = opcodeNames(RK);
  const auto IDs = enumIDs(Text, nullptr);
  OS << "# GENERATED LLVM 17.0.6 opcode lookup and display.\n"
        "import { Opcode } from \"./opcode\";\n";
  emitEnumDisplay(OS, "Opcode", Text, IDs);
  emitEnumLookup(OS, "Opcode", IDs);
  OS << "func instruction_count():USize { " << IDs.size() << "u };\n"
        "export { opcode_from_id, instruction_count };\n";
}
void EmitDirectNames(RecordKeeper &RK, raw_ostream &OS) {
  std::vector<std::string> Features;
  auto F = RK.getAllDerivedDefinitions("SubtargetFeature"); llvm::sort(F, LessRecord());
  for (auto *R : F) Features.push_back(R->getName().str());
  Features.push_back("NumSubtargetFeatures");
  OS << "# GENERATED from LLVM 17.0.6; display methods belong to enums.\n";
  emitNamedEnum(OS, "Feature", Features);
  OS << "func feature_count():USize { " << Features.size() << "u };\n";
}
#include "XdaRegisterDisplay.inc"
void EmitDirectRegisters(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget T(RK); auto &Bank = T.getRegBank();
  std::vector<std::string> Names = {"NoRegister"}, Classes;
  std::vector<uint64_t> Encodings = {0}, Starts, Members, SubStarts = {0}, SubMembers;
  for (const auto &R : Bank.getRegisters()) {
    SubStarts.push_back(SubMembers.size());
    for (auto *Sub : R.TheDef->getValueAsListOfDefs("SubRegs"))
      SubMembers.push_back(Bank.getReg(Sub)->EnumValue);
    Names.push_back(R.getName().str()); auto *B = R.TheDef->getValueAsBitsInit("HWEncoding"); uint64_t V = 0;
    for (unsigned I = 0; I < B->getNumBits(); ++I) {
      auto *Bit = dyn_cast<BitInit>(B->getBit(I));
      if (!Bit || I >= 64) PrintFatalError("xda: invalid register encoding");
      if (Bit->getValue()) V |= uint64_t(1) << I;
    }
    Encodings.push_back(V);
  }
  SubStarts.push_back(SubMembers.size());
  Names.push_back("NUM_TARGET_REGS");
  for (const auto &C : Bank.getRegClasses()) {
    auto Order = C.getOrder(); if (Order.empty()) continue;
    Classes.push_back(C.getName()); Starts.push_back(Members.size());
    for (auto *R : Order) Members.push_back(Bank.getReg(R)->EnumValue);
  }
  OS << "# GENERATED from LLVM 17.0.6 register records.\n"
        "import regs from \"../../core/regs\";\nimport names from \"../../core/names\";\n";
  emitNamedEnum(OS, "Register", Names, "register_catalog");
  if (T.getName() == "AArch64") EmitA64RegisterDisplay(T, OS);
  emitNamedEnum(OS, "RegisterClass", Classes, "class_catalog");
  Starts.push_back(Members.size());
  emitNumberArray(OS, "starts", Starts); emitNumberArray(OS, "members", Members); emitNumberArray(OS, "encodings", Encodings);
  emitNumberArray(OS, "sub_starts", SubStarts); emitNumberArray(OS, "sub_regs", SubMembers);
  OS << "func build():regs.Regs {\n    regs.Regs {\n"
        "        names = register_catalog(), class_names = class_catalog(),\n"
        "        sub_starts = sub_starts(), sub_regs = sub_regs(),\n"
        "        class_starts = starts(), class_regs = members(), enc = encodings(),\n    }\n};\n";
}
static TableGen::Emitter::Opt DirectOpcodeIdentity("gen-xda-xs-opcode", EmitFormattedXS<EmitOpcodeIdentity>, "Generate XS opcode identity");
static TableGen::Emitter::Opt DirectOpcodeCatalog("gen-xda-xs-opcode-catalog", EmitFormattedXS<EmitOpcodeCatalog>, "Generate XS opcode lookup and display");
static TableGen::Emitter::Opt DirectNames("gen-xda-xs-names", EmitFormattedXS<EmitDirectNames>, "Generate XS enum display methods");
static TableGen::Emitter::Opt DirectRegisters("gen-xda-xs-registers", EmitFormattedXS<EmitDirectRegisters>, "Generate XS register enums and data");
}
