// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
namespace {
[[noreturn]] void rvObjectError(const Twine &Rule) {
  PrintFatalError("xda RISC-V object: unsupported upstream helper structure: " + Rule);
}

// These inputs are handwritten LLVM target helpers alongside RISCV.td.
std::string rvObjectSource(RecordKeeper &RK, StringRef Directory, StringRef File) {
  SmallString<256> Path(RK.getInputFilename());
  sys::path::remove_filename(Path);
  sys::path::append(Path, Directory, File);
  auto Buffer = MemoryBuffer::getFile(Path);
  if (!Buffer) PrintFatalError("xda RISC-V object: cannot read " + Path);
  auto Text = (*Buffer)->getBuffer();
  std::string Result;
  while (!Text.empty()) {
    if (Text.consume_front("//")) {
      Text = Text.drop_until([](char C) { return C == '\n'; });
    } else if (Text.consume_front("/*")) {
      auto End = Text.find("*/");
      if (End == StringRef::npos) rvObjectError(File);
      Text = Text.drop_front(End + 2);
    } else if (Text.front() == '"' || Text.front() == '\'') {
      const char Quote = Text.front();
      Result += Quote;
      Text = Text.drop_front();
      while (!Text.empty() && Text.front() != Quote) {
        if (Text.front() == '\\' && Text.size() > 1) {
          Result.append(Text.take_front(2));
          Text = Text.drop_front(2);
        } else {
          Result += Text.front();
          Text = Text.drop_front();
        }
      }
      if (!Text.consume_front(StringRef(&Quote, 1))) rvObjectError(File);
      Result += Quote;
    } else {
      if (!llvm::isSpace(Text.front())) Result += Text.front();
      Text = Text.drop_front();
    }
  }
  return Result;
}

StringRef rvObjectBody(StringRef Source, StringRef Signature) {
  if (Source.count(Signature) != 1) rvObjectError(Signature);
  auto Rest = Source.split(Signature).second.split('{').second;
  unsigned Depth = 1;
  for (size_t I = 0; I < Rest.size(); ++I) {
    const char C = Rest[I];
    if (C == '"' || C == '\'') {
      do {
        ++I;
        if (I < Rest.size() && Rest[I] == '\\') ++I;
      } while (I < Rest.size() && Rest[I] != C);
    } else if (C == '{') {
      ++Depth;
    } else if (C == '}' && --Depth == 0) {
      return Rest.take_front(I);
    }
  }
  rvObjectError(Signature);
}

SmallVector<StringRef> rvObjectMatch(StringRef Text, StringRef Pattern, StringRef Rule = {}) {
  SmallVector<StringRef> Groups;
  if (!Regex(Pattern).match(Text, &Groups)) rvObjectError(Rule.empty() ? Pattern : Rule);
  return Groups;
}

std::map<StringRef, StringRef> rvObjectCases(StringRef Body, StringRef Prefix,
                                           bool WithDefault = false) {
  SmallVector<StringRef> Parts;
  size_t Start = 0;
  unsigned Depth = 0;
  for (size_t I = 0; I < Body.size(); ++I) {
    const char C = Body[I];
    if (C == '"' || C == '\'') {
      do {
        ++I;
        if (I < Body.size() && Body[I] == '\\') ++I;
      } while (I < Body.size() && Body[I] != C);
    } else if (C == '{') {
      ++Depth;
    } else if (C == '}') {
      if (Depth == 0) rvObjectError(Prefix);
      --Depth;
    } else if (Depth == 0 && WithDefault && Body.substr(I).starts_with("default:")) {
      Parts.push_back(Body.slice(Start, I));
      Start = I;
      I += sizeof("default:") - 2;
    } else if (Depth == 0 && Body.substr(I).starts_with(Prefix)) {
      Parts.push_back(Body.slice(Start, I));
      Start = I + Prefix.size();
      I = Start - 1;
    }
  }
  if (Depth != 0) rvObjectError(Prefix);
  Parts.push_back(Body.substr(Start));
  std::map<StringRef, StringRef> Cases;
  SmallVector<StringRef> Pending;
  for (auto Part : ArrayRef(Parts).drop_front()) {
    auto [Name, Code] = Part.split(':');
    if (Name.empty() || !llvm::all_of(Name, [](char C) { return llvm::isAlnum(C) || C == '_'; }))
      rvObjectError(Prefix);
    Pending.push_back(Name);
    if (Code.empty()) continue;
    for (auto Key : Pending)
      if (!Cases.emplace(Key, Code).second) rvObjectError(Key);
    Pending.clear();
  }
  if (!Pending.empty()) rvObjectError(Prefix);
  return Cases;
}

StringRef rvObjectSwitch(StringRef Body, StringRef Selector, StringRef Before,
                         StringRef After) {
  const auto Cases = rvObjectBody(Body, Selector);
  const auto Open = Cases.data() - Body.data() - 1;
  const auto Close = Open + Cases.size() + 1;
  if (Body.take_front(Open) != Before || Body.drop_front(Close + 1) != After)
    rvObjectError(Selector);
  return Cases;
}

StringRef rvObjectCase(const std::map<StringRef, StringRef> &Cases, StringRef Name) {
  auto It = Cases.find(Name);
  if (It == Cases.end()) rvObjectError(Name);
  return It->second;
}

struct RVObjectAddress {
  StringRef Variant, Low64, Low32;
  unsigned Data, Scratch, Symbol;
};

RVObjectAddress rvObjectAddress(StringRef Parser, StringRef Case) {
  if (Case.starts_with("emitLoadStoreSymbol(")) {
    auto Call = rvObjectMatch(Case, "^emitLoadStoreSymbol[(]Inst,RISCV::([A-Za-z0-9_]+),IDLoc,Out,(true|false)[)];returnfalse;$");
    auto Body = rvObjectBody(Parser, "voidRISCVAsmParser::emitLoadStoreSymbol(");
    const auto Variant = rvObjectMatch(Body,
        R"(^unsignedDestRegOpIdx=HasTmpReg\?1:0;MCOperandDestReg=Inst\.getOperand\(DestRegOpIdx\);)"
        R"(unsignedSymbolOpIdx=HasTmpReg\?2:1;MCOperandTmpReg=Inst\.getOperand\(0\);)"
        R"(constMCExpr\*Symbol=Inst\.getOperand\(SymbolOpIdx\)\.getExpr\(\);)"
        R"(emitAuipcInstPair\(DestReg,TmpReg,Symbol,RISCVMCExpr::(VK_RISCV_[A-Z_]+),Opcode,IDLoc,Out\);$)",
        "emitLoadStoreSymbol operand binding")[1];
    const bool HasScratch = Call[2] == "true";
    return {Variant, Call[1], Call[1], unsigned(HasScratch), 0, HasScratch ? 2u : 1u};
  }
  auto Helper = rvObjectMatch(Case, "^([A-Za-z0-9_]+)[(]Inst,IDLoc,Out[)];returnfalse;$")[1];
  auto Body = rvObjectBody(Parser, ("voidRISCVAsmParser::" + Helper + "(").str());
  // The object API chooses the non-PIC side of LLVM's conditional helper.
  if (Body.starts_with("if(ParserOptions.IsPicEnabled)")) {
    Helper = rvObjectMatch(Body, "^if[(]ParserOptions.IsPicEnabled[)][A-Za-z0-9_]+[(]Inst,IDLoc,Out[)];else([A-Za-z0-9_]+)[(]Inst,IDLoc,Out[)];$")[1];
    Body = rvObjectBody(Parser, ("voidRISCVAsmParser::" + Helper + "(").str());
  }
  auto Pair = rvObjectMatch(Body,
      R"(^MCOperandDestReg=Inst\.getOperand\(([0-9])\);)"
      R"(constMCExpr\*Symbol=Inst\.getOperand\(([0-9])\)\.getExpr\(\);)"
      R"((unsignedSecondOpcode=isRV64\(\)\?RISCV::([A-Za-z0-9_]+):RISCV::([A-Za-z0-9_]+);)?)"
      R"(emitAuipcInstPair\(DestReg,DestReg,Symbol,RISCVMCExpr::(VK_RISCV_[A-Z_]+),)"
      R"((SecondOpcode|RISCV::([A-Za-z0-9_]+)),IDLoc,Out\);$)", Helper);
  const bool ByMode = Pair[7] == "SecondOpcode";
  if (ByMode != !Pair[3].empty()) rvObjectError(Helper);
  const unsigned Data = Pair[1].front() - '0';
  return {Pair[6], ByMode ? Pair[4] : Pair[8], ByMode ? Pair[5] : Pair[8],
          Data, Data, unsigned(Pair[2].front() - '0')};
}
}
