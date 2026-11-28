// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// The X86 matcher reads LLVM's private normalized parser model via the build
// hook. Numeric audit identities are external and never interpreted at runtime.
#include "XdaTableGenHooks.h"
namespace {
struct XdaX86X87Alias {
  std::string From, To;
  unsigned Variant, Result;
  bool Wait;
};
struct XdaX86X87Aliases {
  std::vector<XdaX86X87Alias> Rules;
  unsigned WaitOpcode = 0;
};

XdaX86X87Aliases collectXdaX86X87Aliases(const xda::MatcherModel &Model, CodeGenTarget &Target,
                                        const XdaX86DecodeModel &Decoder) {
  std::map<const Record *, unsigned> IDs;
  const auto &Instructions = Target.getInstructionsByEnumValue();
  for (unsigned I = 0; I < Instructions.size(); ++I) IDs[Instructions[I]->TheDef] = I;
  std::array<std::set<std::string>, 2> Names, Nullary;
  for (const auto &Row : Model.Rows) {
    Names.at(Row.Variant).insert(Row.Mnemonic);
    if (Row.Classes.empty()) Nullary.at(Row.Variant).insert(Row.Mnemonic);
  }
  XdaX86X87Aliases Result;
  std::set<std::tuple<unsigned, std::string, bool>> Seen;
  for (const auto &Row : Model.Rows) {
    const unsigned UID = IDs.at(Row.Result);
    if (!Decoder.Decodable.count(UID)) continue;
    const auto &I = *Instructions[UID];
    const auto &Ops = Decoder.Operands[UID];
    const auto Add = [&](std::string From, StringRef To, bool Wait) {
      if (Seen.emplace(Row.Variant, From, Wait).second)
        Result.Rules.push_back({std::move(From), To.str(), Row.Variant, UID, Wait});
    };
    StringRef Name = Row.Mnemonic;
    if (Row.Classes.empty() && Name == "wait" && Ops.empty()) Result.WaitOpcode = UID;
    if (Name.consume_back("p") && Row.Classes.empty() && Names[Row.Variant].count(Name.str()) &&
        !Nullary[Row.Variant].count(Name.str()) &&
        llvm::any_of(Ops, [](auto O) { return O.Type == X86Disassembler::TYPE_ST; }))
      Add(Name.str(), Row.Mnemonic, false);
    Name = Row.Mnemonic;
    if (!Name.consume_front("fn")) continue;
    // A no-wait control instruction uses or defines the x87 status/control
    // register. Exclude the no-op, which has no waiting spelling.
    const auto Def = Row.Result;
    const auto Touches = [](ArrayRef<Record *> Registers) {
      return llvm::any_of(Registers, [](const Record *R) {
        return R->getName() == "FPSW" || R->getName() == "FPCW";
      });
    };
    const auto Writes = Def->getValueAsListOfDefs("SchedRW");
    if (llvm::any_of(Writes, [](const Record *R) { return R->getName() == "WriteNop"; }) ||
        (!Touches(Def->getValueAsListOfDefs("Defs")) && !Touches(Def->getValueAsListOfDefs("Uses"))))
      continue;
    const auto Alias = (Twine("f") + Name).str();
    if (!Names[Row.Variant].count(Alias)) Add(Alias, Row.Mnemonic, true);
    // GNU syntax also accepts the explicit word suffix on word-sized state
    // transfers, with either a memory operand or the implicit AX result.
    if ((I.Operands.size() == 1 && I.Operands[0].Rec->getName() == "i16mem") ||
        llvm::any_of(Def->getValueAsListOfDefs("Defs"),
                     [](const Record *R) { return R->getName() == "AX"; }))
      Add(Alias + "w", Row.Mnemonic, true);
  }
  llvm::sort(Result.Rules, [](const auto &A, const auto &B) {
    return std::tie(A.Variant, A.From, A.Wait) < std::tie(B.Variant, B.From, B.Wait);
  });
  if (!Result.WaitOpcode)
    PrintFatalError("xda x86: missing x87 wait opcode");
  return Result;
}

void EmitXdaX86MatcherAudit(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  if (Target.getName() != "X86")
    PrintFatalError("xda: X86 matcher requires X86 records");
  const auto Model = xda::collectMatcherModel(RK);
  const auto Writer = xda::collectWriterModel(RK);
  const auto &Insts = Target.getInstructionsByEnumValue();
  std::map<const Record *, unsigned> IDs;
  for (unsigned I = 0; I < Insts.size(); ++I)
    IDs.emplace(Insts[I]->TheDef, I);
  auto targetID = [&](const Record *R) {
    auto It = IDs.find(R);
    if (It == IDs.end())
      PrintFatalError("xda x86: unknown matcher or writer instruction");
    return It->second;
  };
  json::OStream J(OS, 2);
  J.object([&] {
    J.attribute("schema", 1);
    J.attribute("llvm", "17.0.6");
    J.attribute("target", "X86");
    J.attribute("has_mnemonic_first", Model.HasMnemonicFirst);
    J.attributeArray("classes", [&] {
      for (unsigned ID = 0; ID < Model.Classes.size(); ++ID) {
        const auto &C = Model.Classes[ID];
        J.object([&] {
          J.attribute("id", ID);
          J.attribute("kind", static_cast<unsigned>(C.Kind));
          J.attribute("name", C.Name);
          J.attribute("class", C.ClassName);
          J.attribute("token", C.ValueName);
          J.attribute("parser", C.Parser);
          J.attribute("predicate", C.Predicate);
          J.attribute("render", C.Render);
          J.attribute("default", C.Default);
          J.attribute("optional", C.Optional);
          J.attributeArray("supers", [&] {
            for (unsigned P : C.SuperClasses) J.value(P);
          });
          J.attributeArray("registers", [&] {
            for (unsigned R : C.Registers) J.value(R);
          });
        });
      }
    });
    J.attributeArray("rows", [&] {
      for (const auto &R : Model.Rows) J.object([&] {
        J.attribute("source", R.Source->getName());
        J.attribute("opcode", targetID(R.Result));
        J.attribute("record", R.Result->getName());
        J.attribute("mnemonic", R.Mnemonic);
        J.attribute("asm", R.Asm);
        J.attribute("variant", R.Variant);
        J.attribute("custom_conversion", R.CustomConversion);
        J.attributeArray("classes", [&] {
          for (unsigned C : R.Classes) J.value(C);
        });
        J.attributeArray("predicates", [&] {
          for (const auto *F : R.Features) J.value(F->getName());
        });
        J.attributeArray("conversion", [&] {
          for (const auto &C : R.Conversion) J.object([&] {
            J.attribute("kind", static_cast<unsigned>(C.Kind));
            J.attribute("count", C.Count);
            J.attribute("asm_index", C.AsmIndex);
            J.attribute("copy_index", C.Tie.CopySource.value_or(~0u));
            J.attribute("tied_first", C.Tie.FirstToken);
            J.attribute("tied_second", C.Tie.SecondToken);
            J.attribute("immediate", C.Immediate);
            J.attribute("register", C.Register);
          });
        });
      });
    });
    J.attributeArray("parser_rules", [&] {
      for (const auto &R : Model.ParserRules) J.object([&] {
        J.attribute("row", R.Row);
        J.attribute("class", R.Class);
        J.attribute("operand_mask", R.OperandMask);
      });
    });
    J.attributeArray("mnemonic_aliases", [&] {
      for (const auto *A : Model.MnemonicAliases) J.object([&] {
        J.attribute("source", A->getName());
        J.attribute("from", A->getValueAsString("FromMnemonic"));
        J.attribute("to", A->getValueAsString("ToMnemonic"));
        J.attribute("variant", A->getValueAsString("AsmVariantName"));
        J.attributeArray("predicates", [&] {
          for (const auto *P : A->getValueAsListOfDefs("Predicates")) J.value(P->getName());
        });
      });
    });
    J.attributeArray("writer_aliases", [&] {
      for (const auto &A : Writer.Aliases) J.object([&] {
        J.attribute("source", A.Source->getName());
        J.attribute("opcode", targetID(A.Result));
        J.attribute("operand_count", A.OperandCount);
        J.attributeArray("predicates", [&] {
          for (const auto *P : A.Features) J.value(P->getName());
        });
        J.attributeArray("conditions", [&] {
          for (const auto &C : A.Conditions) J.object([&] {
            J.attribute("kind", static_cast<unsigned>(C.Kind));
            J.attribute("operand", C.Operand);
            if (C.Constraint) J.attribute("constraint", C.Constraint->getName());
            J.attribute("value", C.Value);
          });
        });
        J.attributeArray("program", [&] {
          for (const auto &C : A.Program) J.object([&] {
            J.attribute("kind", static_cast<unsigned>(C.Kind));
            if (C.Kind == xda::AliasPrintKind::Text) J.attribute("text", C.Text);
            else {
              J.attribute("operand", C.Operand);
              J.attribute("helper", C.Helper);
              J.attribute("pc_relative", C.PCRel);
            }
          });
        });
      });
    });
  });
  OS << '\n';
}
static TableGen::Emitter::Opt XdaX86MatcherAuditRun(
    "gen-xda-x86-match-audit", EmitXdaX86MatcherAudit,
    "Audit X86 normalized LLVM matcher, conversions and aliases");
} // namespace

namespace {
std::string xdaX86RegClassExpr(CodeGenTarget &Target, StringRef Class, const Twine &Register) {
  auto &Bank = Target.getRegBank();
  auto It = llvm::find_if(Bank.getRegClasses(), [&](const auto &R) { return R.getName() == Class; });
  if (It == Bank.getRegClasses().end())
    PrintFatalError(Twine("xda x86: unknown matcher register class: ") + Class);
  std::string Code;
  raw_string_ostream OS(Code);
  OS << "match " << Register.str() << " do {\n";
  for (auto *R : It->getOrder())
    OS << Bank.getReg(R)->EnumValue << "u => { true },\n";
  OS << "_ => { false },\n}";
  return Code;
}

unsigned xdaX86RegisterID(CodeGenTarget &Target, StringRef Name) {
  auto &Bank = Target.getRegBank();
  auto It = llvm::find_if(Bank.getRegisters(), [&](const auto &R) { return R.getName() == Name; });
  if (It == Bank.getRegisters().end())
    PrintFatalError(Twine("xda x86: unknown matcher register: ") + Name);
  return It->EnumValue;
}

StringRef xdaX86MemSize(unsigned Width) {
  switch (Width) {
    case 0: return "None";
    case 8: return "Byte";
    case 16: return "Word";
    case 32: return "DWord";
    case 64: return "QWord";
    case 80: return "TByte";
    case 128: return "XmmWord";
    case 256: return "YmmWord";
    case 512: return "ZmmWord";
  }
  PrintFatalError("xda x86: unknown LLVM matcher memory width");
}

std::string xdaX86ModePredicate(const Record *R) {
  StringRef Name = R->getName();
  StringRef Cond = R->getValueAsString("CondString");
  if (Name == "Not64BitMode" && Cond == "!Subtarget->is64Bit()")
    return "mode != p.Mode.Long64";
  if (Name == "In64BitMode" && Cond == "Subtarget->is64Bit()")
    return "mode == p.Mode.Long64";
  if (Name == "In32BitMode" && Cond == "Subtarget->is32Bit()")
    return "mode == p.Mode.Protected32";
  if (Name == "In16BitMode" && Cond == "Subtarget->is16Bit()")
    return "mode == p.Mode.Real16";
  if (Name == "Not16BitMode" && Cond == "!Subtarget->is16Bit()")
    return "mode != p.Mode.Real16";
  PrintFatalError(Twine("xda x86: unknown matcher mode predicate: ") + Name);
}

void emitXdaX86MatchClass(raw_ostream &OS, CodeGenTarget &T, const xda::MatcherClass &C,
                         unsigned ID) {
  OS << "func check" << ID << "(atom:lex.Atom, mode:p.Mode, att:Bool):Bool {\n";
  if (C.Optional)
    PrintFatalError(Twine("xda x86: unlowered optional operand class ") + C.Name);
  if (C.Kind == xda::MatcherClassKind::Token) {
    StringRef Text = C.ValueName;
    if (Text == "{z}") OS << "m.zeroing(atom)\n";
    else if (Text == "{sae}") OS << "m.suppression(atom)\n";
    else if (Text.consume_front("{1to") && Text.consume_back("}")) {
      unsigned Count;
      if (Text.getAsInteger(10, Count))
        PrintFatalError("xda x86: malformed broadcast matcher literal");
      OS << "m.broadcast(atom, " << Count << "u)\n";
    } else {
      OS << "m.token(atom, ";
      xsText(OS, C.ValueName);
      OS << ")\n";
    }
    OS << "};\n";
    return;
  }
  if (C.Kind == xda::MatcherClassKind::Register) {
    OS << "match m.register(atom) do {\n";
    for (unsigned Reg : C.Registers)
      OS << Reg << "u => { true },\n";
    OS << "_ => { false },\n}\n};\n";
    return;
  }

  StringRef Name = C.ClassName;
  if (Name == "AVX512RC") OS << "m.rounding(atom).valid\n";
  else if (Name == "Imm") OS << "m.integer(atom, att, false).valid\n";
  else if (Name == "ImmUnsignedi4" || Name == "ImmUnsignedi8") {
    OS << "let v = m.integer(atom, att, false);\n";
    if (Name == "ImmUnsignedi4") OS << "v.valid and v.bits < 16u64\n";
    else OS << "v.valid and (v.bits < 256u64 or v.bits >= 0xffffffffffffff80u64)\n";
  } else if (Name.consume_front("ImmSExti")) {
    auto [Destination, Source] = Name.split('i');
    unsigned In, Out;
    if (Destination.getAsInteger(10, Out) || Source.getAsInteger(10, In) ||
        (In != 8 && In != 32) || (Out != 16 && Out != 32 && Out != 64) || In >= Out)
      PrintFatalError("xda x86: invalid LLVM matcher sign extension");
    OS << "let v = m.integer(atom, att, false);\nv.valid and m.signed_extension(v.bits, "
       << In << "u, " << Out << "u)\n";
  } else if (Name.starts_with("VK") && Name.ends_with("Pair")) {
    OS << xdaX86RegClassExpr(T, "VK1", "m.register(atom)") << '\n';
  } else if (Name == "GR16orGR32orGR64" || Name == "GR32orGR64") {
    OS << "let reg = m.register(atom);\n";
    if (Name == "GR16orGR32orGR64")
      OS << "let word = " << xdaX86RegClassExpr(T, "GR16", "reg")
         << ";\nif word then { return true; };\n";
    OS << "let dword = " << xdaX86RegClassExpr(T, "GR32", "reg")
       << ";\nif dword then { return true; };\n";
    OS << xdaX86RegClassExpr(T, "GR64", "reg") << '\n';
  } else if (Name == "AbsMem" || Name == "AbsMem16") {
    if (Name == "AbsMem16") OS << "if mode != p.Mode.Real16 then { return false; };\n";
    OS << "m.direct_address(atom)\n";
  } else if (Name == "SibMem") {
    // SIB may be selected even with a single base. The byte-generation
    // constraint is handled by the generated form's required-SIB rule.
    OS << "m.is_memory(atom, print.MemorySize.None, att)\n";
  } else if (Name.consume_front("MemOffs")) {
    auto [Address, Data] = Name.split('_');
    unsigned Bits, Width;
    if (Address.getAsInteger(10, Bits) || Data.getAsInteger(10, Width) ||
        (Bits != 16 && Bits != 32 && Bits != 64))
      PrintFatalError("xda x86: invalid LLVM offset class");
    OS << "m.is_memory(atom, print.MemorySize." << xdaX86MemSize(Width)
       << ", att) and m.absolute_memory(atom)\n";
  } else if (Name.starts_with("SrcIdx") || Name.starts_with("DstIdx")) {
    bool Destination = Name.consume_front("DstIdx");
    if (!Destination) Name.consume_front("SrcIdx");
    unsigned Width;
    if (Name.getAsInteger(10, Width))
      PrintFatalError("xda x86: invalid LLVM string index class");
    std::array<StringLiteral, 3> Index = Destination ?
        std::array<StringLiteral, 3>{"DI","EDI","RDI"} : std::array<StringLiteral, 3>{"SI","ESI","RSI"};
    OS << "m.is_memory(atom, print.MemorySize." << xdaX86MemSize(Width) << ", att) and "
          "m.implicit_index(atom, " << xdaX86RegisterID(T, Index[0]) << "u, "
       << xdaX86RegisterID(T, Index[1]) << "u, " << xdaX86RegisterID(T, Index[2]) << "u, "
       << xdaX86RegisterID(T, "ES") << "u, " << (Destination ? "true" : "false") << ")\n";
  } else if (Name.consume_front("Mem")) {
    auto [Size, Class] = Name.split('_');
    unsigned Width = 0;
    if (!Size.empty() && Size.getAsInteger(10, Width))
      PrintFatalError("xda x86: invalid LLVM memory matcher size");
    OS << "if not m.is_memory(atom, print.MemorySize." << xdaX86MemSize(Width)
       << ", att) then { return false; };\n";
    if (Class.empty()) OS << "true\n";
    else if (Class.starts_with("GR")) {
      OS << "let base = m.memory_base(atom);\nlet base_class = "
         << xdaX86RegClassExpr(T, Class, "base") << ";\nif base != 0u";
      if (Class == "GR32" || Class == "GR64")
        OS << " and base != " << xdaX86RegisterID(T, Class == "GR32" ? "EIP" : "RIP") << "u";
      OS << " and not base_class then { return false; };\n";
      if (Class == "GR16") OS << "true\n";
      else {
        OS << "let index = m.indirect_index(atom);\nlet index_class = "
           << xdaX86RegClassExpr(T, Class, "index") << ";\nindex == 0u or index == "
           << xdaX86RegisterID(T, Class == "GR32" ? "EIZ" : "RIZ")
           << "u or index_class\n";
      }
    } else if (Class.consume_front("RC")) {
      auto RegClass = (Twine("VR") + Class).str();
      OS << xdaX86RegClassExpr(T, RegClass, "m.indirect_index(atom)") << '\n';
    } else PrintFatalError(Twine("xda x86: unknown matcher memory register class ") + Class);
  } else PrintFatalError(Twine("xda x86: unknown target matcher class ") + C.ClassName);
  OS << "};\n";
}

std::string xdaX86RenderValue(StringRef Method, const std::string &Atom) {
  if (Method == "addRegOperands")
    return "op.Value.Register(m.register(" + Atom + "))";
  if (Method == "addImmOperands")
    return "m.immediate_value(" + Atom + ", att, false)";
  if (Method == "addAbsMemOperands")
    return "m.displacement(" + Atom + ")";
  if (Method == "addAVX512RCOperands")
    return "op.immediate(m.rounding(" + Atom + ").bits)";
  if (Method == "addMemOperands" || Method == "addMemOffsOperands" ||
      Method == "addSrcIdxOperands" || Method == "addDstIdxOperands")
    return "m.packed_address(" + Atom + ")";
  if (Method == "addMaskPairOperands")
    return "op.Value.Register(mask_pair(m.register(" + Atom + ")))";
  if (Method == "addGR32orGR64Operands" || Method == "addGR16orGR32orGR64Operands")
    return "op.Value.Register(convert_width(m.register(" + Atom + "), registers.Bank." +
        (Method == "addGR32orGR64Operands" ? "DWord" : "Word") + "))";
  return {};
}

bool xdaX86HasNoncommutativeShuffle(const Init *Value) {
  if (auto *Dag = dyn_cast<DagInit>(Value)) {
    if (auto *D = dyn_cast<DefInit>(Dag->getOperator())) {
      auto Name = D->getDef()->getName();
      if (Name == "X86Movhlps" || Name == "X86Unpckh") return true;
    }
    return llvm::any_of(Dag->getArgs(), xdaX86HasNoncommutativeShuffle);
  }
  return false;
}

// Per-record eligibility for the source interchange in LLVM 17
// X86EncodingOptimization::optimizeInstFromVEX3ToVEX2. The slot contract
// identifies the two sources and models the noncommutative shuffle DAGs.
enum class XdaX86Commute { None, Arithmetic, Comparison };
XdaX86Commute xdaX86CommuteRule(const CodeGenInstruction &Inst, StringRef Mnemonic,
                             ArrayRef<XdaX86DecodeModel::Operand> Logical) {
  using namespace X86Disassembler;
  const RecognizableInstrBase Bits(Inst);
  if (Bits.Encoding != X86Local::VEX || Bits.OpMap != X86Local::TB ||
      Bits.Form != X86Local::MRMSrcReg || Bits.HasREX_W || !Bits.HasVEX_4V ||
      Logical.size() < 3 || Logical[0].Encoding != ENCODING_REG ||
      Logical[1].Encoding != ENCODING_VVVV || Logical[2].Encoding != ENCODING_RM ||
      Logical[1].Type != Logical[2].Type)
    return XdaX86Commute::None;
  if (Logical.size() == 4 && Logical[3].Encoding == ENCODING_IB) {
    const auto Name = xdaX86CompareName(Mnemonic);
    if (Name && Name->Grammar == XdaX86CompareGrammar::AVX)
      return XdaX86Commute::Comparison;
  }
  if (Logical.size() == 3 && Inst.isCommutable &&
      !llvm::any_of(Inst.TheDef->getValueAsListInit("Pattern")->getValues(),
                    xdaX86HasNoncommutativeShuffle))
    return XdaX86Commute::Arithmetic;
  return XdaX86Commute::None;
}

enum class XdaX86PointerWidth { None, Word, DWord, QWord };
struct XdaX86PointerDefault {
  XdaX86PointerWidth Width = XdaX86PointerWidth::None;
  bool Immediate = false;
  bool FarCall = false;
};
XdaX86PointerDefault xdaX86PointerDefault(const xda::MatcherRow &R,
    const CodeGenInstruction &Inst, ArrayRef<XdaX86DecodeModel::Operand> Logical) {
  if (R.Variant != 1 || Logical.size() != 1) return {};
  const unsigned Type = Logical.front().Type;
  const bool IndirectPointer = (Inst.isCall || Inst.isIndirectBranch) &&
      Type == X86Disassembler::TYPE_M;
  const auto Uses = R.Result->getValueAsListOfDefs("Uses");
  const bool StackImmediate = Type == X86Disassembler::TYPE_IMM && Inst.mayStore &&
      Uses.size() == 1 && Uses == R.Result->getValueAsListOfDefs("Defs") &&
      runBits(Uses.front(), "HWEncoding") == 4;
  if (!IndirectPointer && !StackImmediate) return {};
  const X86Disassembler::RecognizableInstrBase Bits(Inst);
  // A stack transfer can use a sign-extended 32-bit field in long mode.
  // The parser default describes the architectural pointer width.
  const auto Predicates = R.Result->getValueAsListOfDefs("Predicates");
  const bool Long = llvm::any_of(Predicates,
                                [](const Record *P) { return P->getName() == "In64BitMode"; });
  auto Width = Long ? XdaX86PointerWidth::QWord :
               Bits.OpSize == X86Local::OpSize16 ? XdaX86PointerWidth::Word :
               Bits.OpSize == X86Local::OpSize32 ? XdaX86PointerWidth::DWord : XdaX86PointerWidth::QWord;
  return {Width, StackImmediate, IndirectPointer && Inst.isCall &&
                                Bits.Form == X86Local::MRM3m};
}

bool buildXdaX86MatchProgram(raw_ostream &OS, const xda::MatcherModel &Model,
                             const xda::MatcherRow &R, const CodeGenInstruction &Inst,
                             ArrayRef<XdaX86DecodeModel::Operand> Logical) {
  if (!R.CustomConversion.empty())
    return false;
  const auto Slots = xdaX86Slots(Logical);
  // Match LLVM's target predicate before testing candidate feature fallback.
  if (R.Result->getValueAsBit("ExplicitVEXPrefix"))
    OS << "if not m.explicit_vex(lexed.attributes) then { return m.Choice.Miss; };\n";
  const auto Pointer = xdaX86PointerDefault(R, Inst, Logical);
  if (Pointer.Width != XdaX86PointerWidth::None) {
    constexpr StringLiteral Sizes[] = {"", "W16", "W32", "W64"};
    OS << "if not m.pointer_default(lexed, mode, p.Width." << Sizes[unsigned(Pointer.Width)] << ", "
       << (Pointer.Immediate ? "true" : "false") << ", " << (Pointer.FarCall ? "true" : "false") << ") then { return m.Choice.Miss; };\n";
  }
  const bool StringIndex = llvm::any_of(Logical, [](const auto &Op) {
    return Op.Encoding == X86Disassembler::ENCODING_SI ||
           Op.Encoding == X86Disassembler::ENCODING_DI;
  });
  if (StringIndex) {
    std::vector<std::string> Defaults;
    for (unsigned CID : R.Classes) {
      const auto &C = Model.Classes[CID];
      StringRef Name = C.ClassName;
      if (C.Kind == xda::MatcherClassKind::Register && C.Registers.size() == 1) {
        Defaults.push_back("lex.Atom.Register(" + std::to_string(C.Registers.front()) + "u)");
        continue;
      }
      const bool Source = Name.consume_front("SrcIdx");
      if (!Source && !Name.consume_front("DstIdx")) { Defaults.clear(); break; }
      unsigned Width;
      if (Name.getAsInteger(10, Width)) { Defaults.clear(); break; }
      Defaults.push_back((Twine("m.implicit_memory(lookup.lookup(registers.general(implicit_width), ") +
                          (Source ? "6u" : "7u") + "), print.MemorySize." + xdaX86MemSize(Width) + ")").str());
    }
    if (!Defaults.empty()) {
      OS << "if lexed.used == 0u then {\n"
            "let implicit_width = m.implicit_width(mode, lexed.attributes);\n"
            "lexed = m.defaults(lexed, " << Defaults.size() << "u);\n";
      for (unsigned I = 0; I < Defaults.size(); ++I)
        OS << "lexed.atoms[" << I << "u] = " << Defaults[I] << ";\n";
      OS << "};\n";
    }
  }
  OS << "if lexed.used != " << R.Classes.size() << "u then { return m.Choice.Miss; };\n";
  for (auto *Predicate : R.Features)
    OS << "if not (" << xdaX86ModePredicate(Predicate) << ") then { return m.Choice.Miss; };\n";
  std::vector<std::string> Atoms;
  bool HasImmediateRange = false;
  for (unsigned I = 0; I < R.Classes.size(); ++I) {
    const auto ID = R.Classes[I];
    if (ID >= Model.Classes.size())
      PrintFatalError("xda x86: matcher class ID exceeds bounds");
    StringRef ClassName = Model.Classes[ID].ClassName;
    if (ClassName.consume_front("MemOffs")) {
      auto Width = StringSwitch<StringRef>(ClassName.split('_').first)
          .Case("16", "W16").Case("32", "W32").Case("64", "W64").Default("");
      if (Width.empty()) PrintFatalError("xda x86: unknown absolute address width");
      OS << "if m.implicit_width(mode, lexed.attributes) != p.Width." << Width
         << " then { return m.Choice.Miss; };\n";
    }
    auto Atom = "lexed.atoms[" + std::to_string(I) + "u]";
    const auto &Class = Model.Classes[ID];
    // The GAS-compatible (%dx) alias applies only to the generated DX port
    // class. Keep the original lexical operands for other candidate rows.
    if (Class.Kind == xda::MatcherClassKind::Register && ClassName == "DX" &&
        Class.Registers.size() == 1 && R.Variant == 0) {
      auto Local = "port" + std::to_string(I);
      OS << "let " << Local << " = m.port_operand(" << Atom << ", " << Class.Registers.front() << "u);\n";
      Atom = Local;
    }
    Atoms.push_back(Atom);
    if (ClassName == "ImmUnsignedi4" || ClassName == "ImmUnsignedi8" ||
        ClassName.starts_with("ImmSExti")) {
      if (!HasImmediateRange) OS << "let immediate_out_of_range = false;\n";
      HasImmediateRange = true;
      OS << "if not check" << ID << "(" << Atom << ", mode, att) then {\n"
            "if not m.integer(" << Atom << ", att, false).valid then { return m.Choice.Miss; };\n"
            "immediate_out_of_range = true;\n};\n";
      continue;
    }
    OS << "if not check" << ID << "(" << Atom
       << ", mode, att) then { return m.Choice.Miss; };\n";
  }
  unsigned Flat = 0;
  std::vector<std::string> Values(Logical.size());
  for (const auto &C : R.Conversion) {
    if (!C.Count || uint64_t(Flat) + C.Count > Slots.size())
      return false;
    const unsigned Dst = Slots[Flat].Index;
    if (!Values[Dst].empty())
      return false;
    for (unsigned I = Flat + 1; I < Flat + C.Count; ++I)
      if (Slots[I].Index != Dst)
        return false;
    if (Flat + C.Count < Slots.size() && Slots[Flat + C.Count].Index == Dst)
      return false;
    switch (C.Kind) {
    case xda::MatcherConversionKind::Render:
      if (C.AsmIndex >= R.Classes.size())
        PrintFatalError("xda x86: matcher conversion operand exceeds bounds");
      Values[Dst] = xdaX86RenderValue(Model.Classes[R.Classes[C.AsmIndex]].Render, Atoms[C.AsmIndex]);
      if (Values[Dst].empty())
        return false;
      break;
    case xda::MatcherConversionKind::Tied:
      if (!C.Tie.CopySource || *C.Tie.CopySource >= Flat || C.Tie.FirstToken >= R.Classes.size() ||
          C.Tie.SecondToken >= R.Classes.size())
        return false;
      if (C.Tie.checksEquality())
        OS << "if not m.equal_registers(lexed.atoms[" << C.Tie.FirstToken
           << "u], lexed.atoms[" << C.Tie.SecondToken << "u]) then { return m.Choice.Miss; };\n";
      Values[Dst] = "out.operands[" + std::to_string(Slots[*C.Tie.CopySource].Index) + "u]";
      break;
    case xda::MatcherConversionKind::Register:
      Values[Dst] = "op.Value.Register(" + std::to_string(C.Register) + "u)";
      break;
    case xda::MatcherConversionKind::Immediate:
      Values[Dst] = "op.immediate(" + std::to_string(uint64_t(C.Immediate)) + "u64)";
      break;
    }
    Flat += C.Count;
  }
  if (Slots.size() != Flat)
    return false;
  OS << "let out = model.mc();\nout.opcode = uid;\nout.attributes = lexed.attributes;\n";
  for (const auto &Value : Values)
    OS << "out.push(" << Value << ");\n";
  const auto Rule = xdaX86CommuteRule(Inst, R.Mnemonic, Logical);
  if (Rule != XdaX86Commute::None)
    OS << "m.vex_commute(out, mode, emit.hardware_index(out.reg(1u)), emit.hardware_index(out.reg(2u)), "
       << (Rule == XdaX86Commute::Comparison ? "true" : "false") << ");\n";
  const X86Disassembler::RecognizableInstrBase EncodedForm(Inst);
  if (R.Variant == 1 && (Inst.isCall || Inst.isReturn) &&
      EncodedForm.Form == X86Local::RawFrm &&
      (EncodedForm.OpSize == X86Local::OpSize16 ||
       EncodedForm.OpSize == X86Local::OpSize32)) {
    // In Intel spelling the near transfer has no width suffix. A BND
    // prefix cannot silently make it select the other legacy stack width.
    const auto Expected = EncodedForm.OpSize == X86Local::OpSize16
                              ? "W16" : "W32";
    OS << "if mode != p.Mode.Long64 then {\n"
          "match out.attributes do {\n"
          "model.Attributes.X86(attrs) => {\n"
          "if attrs.repeat == model.X86Repeat.Bounds and m.bounds_width(mode, attrs.operand_override) != p.Width." << Expected <<
          " then { return m.Choice.Miss; };\n"
          "}, _ => { },\n};\n};\n";
  }
  OS << "let encoded = encode_candidate(out, request.pc, mode);\n";
  if (HasImmediateRange)
    OS << "if immediate_out_of_range and encoded.status == target.OK then {\n"
          "if request.status != target.UNSUPPORTED then { request.status = target.RANGE_ERROR; };\n"
          "return m.Choice.Miss;\n};\n";
  OS << "if encoded.status != target.OK then {\n"
        "if encoded.status == target.RANGE_ERROR and request.status != target.UNSUPPORTED then { request.status = target.RANGE_ERROR; };\n"
        "return m.Choice.Miss;\n"
        "};\n"
        "match out.attributes do {\n"
        "model.Attributes.X86(attrs) => {\n"
        "if attrs.repeat == model.X86Repeat.Bounds and not request.bounds_prefix then { request.status = target.UNSUPPORTED; return m.Choice.Miss; };\n"
        "}, _ => { },\n};\n"
        "if not predicates.enabled(request.active, uid) then { request.status = target.UNSUPPORTED; return m.Choice.Miss; };\n"
        "m.Choice.Found(encoded)\n";
  return true;
}

void emitXdaX86MnemonicAliases(raw_ostream &OS, const xda::MatcherModel &Model) {
  for (StringRef Variant : {"att", "intel", "common"}) {
    std::map<std::string, std::vector<const Record *>> Groups;
    for (const auto *A : Model.MnemonicAliases) {
      const auto Name = A->getValueAsString("AsmVariantName");
      if ((Variant == "common" && Name.empty()) || Name == Variant)
        Groups[A->getValueAsString("FromMnemonic").lower()].push_back(A);
    }
    std::vector<unsigned> Pages;
    unsigned Count = 0;
    for (const auto &[Spelling, Candidates] : Groups) {
      if (Count % 24 == 0) {
        if (Count) OS << "false\n};\n";
        Pages.push_back(Count / 24);
        OS << "func alias_" << Variant << "_" << Count / 24
           << "(lexed:lex.Line, mode:p.Mode):Bool {\n";
      }
      ++Count;
      OS << "if asm.equal(lexed.mnemonic[..], ";
      xsText(OS, Spelling);
      OS << ") then {\n";
      const Record *Fallback = nullptr;
      auto remap = [&](const Record *A) {
        OS << "lexed.mnemonic = Str(";
        xsText(OS, A->getValueAsString("ToMnemonic").lower());
        OS << ");\nreturn true;\n";
      };
      for (const auto *A : Candidates) {
        const auto Required = A->getValueAsListOfDefs("Predicates");
        if (Required.empty()) {
          if (Fallback && Fallback->getValueAsString("ToMnemonic") != A->getValueAsString("ToMnemonic"))
            PrintFatalError(A->getLoc(), "xda x86: ambiguous unconditional mnemonic alias");
          Fallback = A;
          continue;
        }
        OS << "if true";
        for (const auto *P : Required) OS << " and (" << xdaX86ModePredicate(P) << ")";
        OS << " then {\n";
        remap(A);
        OS << "};\n";
      }
      if (Fallback) remap(Fallback);
      else OS << "return true;\n";
      OS << "};\n";
    }
    if (Count) OS << "false\n};\n";
    OS << "func alias_" << Variant << "(lexed:lex.Line, mode:p.Mode):Bool {\n";
    for (auto Page : Pages)
      OS << "if alias_" << Variant << "_" << Page << "(lexed, mode) then { return true; };\n";
    OS << "false\n};\n";
  }
  OS << "func remap(lexed:lex.Line, mode:p.Mode, att:Bool) {\n"
        "let matched = if att then { alias_att(lexed, mode) } else { alias_intel(lexed, mode) };\n"
        "if not matched then { alias_common(lexed, mode); };\n};\n";
}

void emitXdaX86ComparisonAliases(raw_ostream &OS, const xda::MatcherModel &Model) {
  // LLVM 17 X86AsmParser::parseInstruction supplies these lexical aliases
  // before matching the canonical TableGen instruction or its variants.
  constexpr StringLiteral Ordered[] = {
      "eq", "lt", "le", "unord", "neq", "nlt", "nle", "ord",
      "eq_uq", "nge", "ngt", "false", "neq_oq", "ge", "gt", "true",
      "eq_os", "lt_oq", "le_oq", "unord_s", "neq_us", "nlt_uq", "nle_uq", "ord_s",
      "eq_us", "nge_uq", "ngt_uq", "false_os", "neq_os", "ge_oq", "gt_oq", "true_us",
  };
  constexpr StringLiteral XOP[] = {"lt", "le", "gt", "ge", "eq", "neq", "false", "true"};
  constexpr std::pair<StringLiteral, unsigned> Synonyms[] = {
      {"eq_oq", 0}, {"lt_os", 1}, {"le_os", 2}, {"unord_q", 3},
      {"neq_uq", 4}, {"nlt_us", 5}, {"nle_us", 6}, {"ord_q", 7},
      {"nge_us", 9}, {"ngt_us", 10}, {"false_oq", 11},
      {"ge_os", 13}, {"gt_os", 14}, {"true_uq", 15},
  };
  std::map<unsigned, std::map<std::string, std::pair<std::string, unsigned>>> ByLength;
  std::set<std::string> Mnemonics;
  for (const auto &Row : Model.Rows) Mnemonics.emplace(Row.Mnemonic);
  for (const auto &Base : Mnemonics) {
    const auto Name = xdaX86CompareName(Base);
    if (!Name) continue;
    auto Add = [&](StringRef Condition, unsigned Code) {
      auto Alias = (Twine(Name->Stem) + Condition + Name->Suffix).str();
      auto [It, New] = ByLength[Alias.size()].try_emplace(Alias, Base, Code);
      if (!New && It->second != std::pair{Base, Code})
        PrintFatalError("xda x86: ambiguous vector compare grammar");
    };
    switch (Name->Grammar) {
    case XdaX86CompareGrammar::XOP:
      for (unsigned Code = 0; Code < std::size(XOP); ++Code) Add(XOP[Code], Code);
      break;
    case XdaX86CompareGrammar::AVX512Integer:
      for (unsigned Code : {0u, 1u, 2u, 4u, 5u, 6u})
        if (Code || Name->Suffix.starts_with("u")) Add(Ordered[Code], Code);
      break;
    case XdaX86CompareGrammar::SSE:
    case XdaX86CompareGrammar::AVX: {
      const unsigned Limit = Name->Grammar == XdaX86CompareGrammar::SSE ? 8 : std::size(Ordered);
      for (unsigned Code = 0; Code < Limit; ++Code) Add(Ordered[Code], Code);
      for (auto [Condition, Code] : Synonyms)
        if (Code < Limit) Add(Condition, Code);
      break;
    }
    }
  }
  for (const auto &[Length, Aliases] : ByLength) {
    unsigned Index = 0;
    for (const auto &[Alias, Target] : Aliases) {
      if (Index % 24 == 0) {
        if (Index) OS << "false\n};\n";
        OS << "func compare_len" << Length << "_p" << Index / 24
           << "(line:lex.Line, att:Bool):Bool {\n";
      }
      ++Index;
      OS << "if asm.equal(line.mnemonic[..], ";
      xsText(OS, Alias);
      OS << ") then { m.comparison_alias(line, Str(";
      xsText(OS, Target.first);
      OS << "), " << Target.second << "u, att); return true; };\n";
    }
    OS << "false\n};\nfunc compare_len" << Length << "(line:lex.Line, att:Bool) {\n";
    for (unsigned Page = 0; Page < (Index + 23) / 24; ++Page)
      OS << "if compare_len" << Length << "_p" << Page << "(line, att) then { return; };\n";
    OS << "};\n";
  }
  OS << "func remap_comparison(line:lex.Line, att:Bool) {\n"
        "if line.mnemonic.len < 6u then { return; };\n"
        "let head = line.mnemonic[0u..3u];\n"
        "if not asm.equal(head, \"cmp\") and not asm.equal(head, \"vcm\") and not asm.equal(head, \"vpc\") then { return; };\n"
        "match line.mnemonic.len do {\n";
  for (const auto &[Length, Aliases] : ByLength)
    OS << Length << "u => { compare_len" << Length << "(line, att); },\n";
  OS << "_ => { },\n}\n};\n";
}

void emitXdaX86X87Aliases(raw_ostream &OS, const XdaX86X87Aliases &Model) {
  OS << "func remap_x87(line:lex.Line, att:Bool):Bool {\n"
        "if line.mnemonic.len < 2u or (line.mnemonic[0u] | 32ub) != 102ub then { return false; };\n";
  for (const auto &Alias : Model.Rules) {
    OS << "if " << (Alias.Variant == 0 ? "att" : "not att");
    if (!Alias.Wait) OS << " and line.used == 0u";
    OS << " and asm.equal(line.mnemonic[..], ";
    xsText(OS, Alias.From);
    OS << ") then { line.mnemonic = Str(";
    xsText(OS, Alias.To);
    OS << "); return " << (Alias.Wait ? "true" : "false") << "; };\n";
  }
  OS << "false\n};\n"
        "func add_x87_wait(encoded:e.Buffer, request:m.Request):e.Buffer {\n"
        "let wait = model.mc();\nwait.opcode = " << Model.WaitOpcode << "u;\n"
        "if not predicates.enabled(request.active, wait.opcode) then { return missing(target.UNSUPPORTED); };\n"
        "m.prepend(emit.encode(wait, request.pc, request.mode), encoded)\n};\n";
}

// LLVM MC widens short branch forms when their numeric displacement does not
// fit. Identify the long forms from the same assembly and operand definitions.
void emitXdaX86BranchWidening(raw_ostream &OS, CodeGenTarget &Target,
                           const XdaX86DecodeModel &Decoder) {
  using namespace X86Disassembler;
  using Shape = std::vector<std::pair<unsigned,unsigned>>;
  using Key = std::tuple<std::string,Shape,std::vector<Record *>,std::vector<Record *>,std::vector<Record *>>;
  const auto &Instructions = Target.getInstructionsByEnumValue();
  std::map<Key,std::array<unsigned,3>> Groups;
  for (unsigned ID : Decoder.Decodable) {
    const auto &I = *Instructions[ID];
    const Record *R = I.TheDef;
    if (!R->getValueAsBit("isBranch") || R->getValueAsBit("isIndirectBranch") ||
        R->getValueAsBit("isPseudo") || I.AsmString.empty())
      continue;
    Shape Operands;
    std::optional<unsigned> Width;
    for (const auto O : Decoder.Operands[ID]) {
      if (O.Type == TYPE_REL || O.Type == TYPE_RELv) {
        if (Width) PrintFatalError(R->getLoc(), "xda x86: multiple relative branch fields");
        if (O.Encoding == ENCODING_IB) Width = 0;
        else if (O.Encoding == ENCODING_IW) Width = 1;
        else if (O.Encoding == ENCODING_ID) Width = 2;
        else if (O.Encoding == ENCODING_Iv) {
          const X86Disassembler::RecognizableInstrBase Bits(I);
          if (Bits.OpSize == X86Local::OpSize16) Width = 1;
          if (Bits.OpSize == X86Local::OpSize32) Width = 2;
        }
        Operands.push_back({ENCODING_NONE,TYPE_REL});
      } else {
        Operands.push_back({O.Encoding,O.Type});
      }
    }
    if (!Width || (*Width != 0 &&
        (!R->getValueAsBit("isCodeGenOnly") || !R->getValueAsBit("ForceDisassemble"))))
      continue;
    Key Tag{I.AsmString,Operands,R->getValueAsListOfDefs("Predicates"),
      R->getValueAsListOfDefs("Uses"),R->getValueAsListOfDefs("Defs")};
    auto &Slot = Groups[Tag][*Width];
    if (Slot && *Width != 0)
      PrintFatalError(R->getLoc(), "xda x86: ambiguous long relative branch form");
    Slot = ID;
  }
  OS << "func encode_branch_candidate(out:model.Mc, pc:U64, mode:p.Mode):e.Buffer {\n"
        "let bounds = match out.attributes do { model.Attributes.X86(attrs) => { attrs.repeat == model.X86Repeat.Bounds }, _ => { false }, };\n"
        "let hint = match out.attributes do { model.Attributes.X86(attrs) => { attrs.operand_override }, _ => { model.X86OperandOverride.Natural }, };\n"
        "let force_near = bounds and not selector.bounds_prefix(out.opcode);\n"
        "let original = if force_near then { e.Buffer { status = target.OPERAND_ERROR, bytes = Dsa[UByte; 0u], used = 0u } } else { emit.encode_source(out, pc, mode) };\n"
        "if not force_near and original.status != target.RANGE_ERROR then { return original; };\n"
        "let alternative = match out.opcode do {\n";
  for (const auto &Group : Groups) {
    const auto [Short,Word,DWord] = Group.second;
    if (Short && Word && DWord)
      OS << Short << "u => { if m.bounds_width(mode, hint) == p.Width.W16 then { " << Word
         << "u } else { " << DWord << "u } },\n";
  }
  OS << "_ => { 0u },\n};\n"
        "if alternative == 0u or (bounds and not selector.bounds_prefix(alternative)) then { return original; };\n"
        "out.opcode = alternative;\n"
        "emit.encode_source(out, pc, mode)\n};\n"
        "func encode_candidate(out:model.Mc, pc:U64, mode:p.Mode):e.Buffer {\n"
        "if mode != p.Mode.Long64 and selector.widths(out.opcode).mode_sized_vector_w then {\n"
        "return e.Buffer { status = target.OPERAND_ERROR, bytes = Dsa[UByte; 0u], used = 0u };\n};\n"
        "if out.is_reg(0u) and selector.writes_code_segment(out.opcode, out.reg(0u)) then {\n"
        "return e.Buffer { status = target.OPERAND_ERROR, bytes = Dsa[UByte; 0u], used = 0u };\n};\n"
        "match out.attributes do {\nmodel.Attributes.X86(attrs) => {\n"
        "if attrs.repeat == model.X86Repeat.Bounds and attrs.locked then {\n"
        "return e.Buffer { status = target.OPERAND_ERROR, bytes = Dsa[UByte; 0u], used = 0u };\n};\n"
        "let release = attrs.repeat == model.X86Repeat.Release;\n"
        "if release or attrs.repeat == model.X86Repeat.Acquire then {\n"
        "let memory = false;\nlet index = 0u;\nwhile index < out.n() do {\n"
        "match out.operands[index] do { op.Value.Memory(_) => { memory = true; }, _ => { }, };\n"
        "index = index + 1u;\n};\n"
        "if not memory or (if attrs.locked then { not selector.locked_elision(out.opcode) } else { not selector.unlocked_elision(out.opcode, release) }) then {\n"
        "return e.Buffer { status = target.OPERAND_ERROR, bytes = Dsa[UByte; 0u], used = 0u };\n};\n};\n"

        "let repeat = match attrs.repeat do {\n"
        "model.X86Repeat.Equal => { p.Repeat.Rep }, model.X86Repeat.NotEqual => { p.Repeat.Repne },\n"
        "_ => { p.Repeat.None },\n};\n"
        "if not selector.optional_repeat(selector.repeat_policy(out.opcode), repeat) then {\n"
        "return e.Buffer { status = target.OPERAND_ERROR, bytes = Dsa[UByte; 0u], used = 0u };\n"
        "};\n}, _ => { },\n};\n"
        "let original = encode_branch_candidate(out, pc, mode);\n"
        "if original.status != target.RANGE_ERROR or mode != p.Mode.Long64 then { return original; };\n"
        "let relative = m.relative_memory(out, " << xdaX86RegisterID(Target,"RIP") << "u);\n"
        "if not relative.valid then { return original; };\n"
        "let measure = emit.encode_source(relative.instruction, pc, mode);\n"
        "if measure.status != target.OK or not m.finish_relative_memory(relative,pc,measure.used) then { return original; };\n"
        "let resolved = emit.encode_source(relative.instruction, pc, mode);\n"
        "if resolved.status == target.OK and resolved.used == measure.used then { resolved } else { original }\n"
        "};\n";
}

void EmitXdaX86Matcher(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  if (Target.getName() != "X86")
    PrintFatalError("xda: X86 matcher requires X86 records");
  const auto Model = xda::collectMatcherModel(RK);
  const auto &Insts = Target.getInstructionsByEnumValue();
  XdaX86DecodeModel Decoder(Target);
  std::map<const Record *, unsigned> UID;
  for (unsigned I = 0; I < Insts.size(); ++I)
    UID.emplace(Insts[I]->TheDef, I);
  OS << "# Generated by LLVM 17.0.6 -gen-xda-x86-match. Do not edit.\n"
        "import { U64 } from \"builtins\";\n"
        "import p from \"../../isa/x86/prefix\";\n"
        "import lex from \"../../isa/x86/lexer\";\n"
        "import m from \"../../isa/x86/match_support\";\n"
        "import print from \"../../isa/x86/printing\";\n"
        "import model from \"../../core/mc\";\n"
        "import op from \"../../core/operand\";\n"
        "import asm from \"../../core/asm\";\n"
        "import registers from \"../../isa/x86/registers\";\n"
        "import lookup from \"./operands\";\n"
        "import predicates from \"./predicates\";\n"
        "import selector from \"./selector\";\n"
        "import emit from \"./encoder\";\n"
        "import e from \"../../isa/x86/encode_fields\";\n"
        "import strbuf from \"std/strbuf\";\n"
        "import features from \"../../core/features\";\n"
        "import target from \"../../core/target\";\n";
  emitXdaX86BranchWidening(OS, Target, Decoder);
  for (unsigned I = 0; I < Model.Classes.size(); ++I)
    emitXdaX86MatchClass(OS, Target, Model.Classes[I], I);

  OS << "func convert_width(reg:USize, bank:registers.Bank):USize {\n"
        "let number = match reg do {\n";
  std::set<const Record *> General;
  for (const auto &C : Target.getRegBank().getRegClasses())
    if (C.getName() == "GR16" || C.getName() == "GR32" || C.getName() == "GR64")
      General.insert(C.getOrder().begin(), C.getOrder().end());
  for (const auto &R : Target.getRegBank().getRegisters())
    if (General.count(R.TheDef))
      OS << R.EnumValue << "u => { " << runBits(R.TheDef, "HWEncoding") << "u },\n";
  OS << "_ => { 32u },\n};\nlookup.lookup(bank, number)\n};\n"
        "func mask_pair(reg:USize):USize {\n"
        "match reg do {\n";
  auto &Bank = Target.getRegBank();
  const auto Class = llvm::find_if(Bank.getRegClasses(), [](const auto &C) { return C.getName() == "VK1PAIR"; });
  if (Class == Bank.getRegClasses().end()) PrintFatalError("xda x86: missing LLVM mask pair class");
  for (auto *R : Class->getOrder())
    for (auto *Sub : R->getValueAsListOfDefs("SubRegs"))
      OS << Bank.getReg(Sub)->EnumValue << "u => { " << Bank.getReg(R)->EnumValue << "u },\n";
  OS << "_ => { 0u },\n}\n};\n";

  using Candidate = std::pair<unsigned, unsigned>;
  std::map<std::string, unsigned> Shapes;
  std::array<std::map<std::string, std::vector<Candidate>>, 2> Mnemonics;
  unsigned Rejected = 0;
  for (const auto &Row : Model.Rows) {
    if (Row.Variant > 1)
      PrintFatalError("xda x86: unknown asm matcher variant");
    const unsigned ID = UID.at(Row.Result);
    std::string Program;
    raw_string_ostream Body(Program);
    if (!buildXdaX86MatchProgram(Body, Model, Row, *Insts[ID], Decoder.Operands[ID])) {
      ++Rejected;
      PrintWarning(Row.Source->getLoc(), Twine("xda x86 matcher: no exact logical conversion for ") +
                   Row.Source->getName() + " (result " + Row.Result->getName() + ", syntax " +
                   Row.Asm + ")");
      continue;
    }
    auto [Found, Added] = Shapes.try_emplace(Program, Shapes.size());
    if (Added)
      OS << "func shape" << Found->second << "(uid:USize, lexed:lex.Line, request:m.Request):m.Choice {\n"
         << "let mode = request.mode; let att = request.att;\n" << Program << "};\n";
    Mnemonics[Row.Variant][Row.Mnemonic].push_back({ID, Found->second});
  }
  OS << "# Matchable rows missing an exact logical conversion: " << Rejected << "\n";

  for (unsigned Variant = 0; Variant < Mnemonics.size(); ++Variant) {
    using Name = std::pair<std::string, unsigned>;
    std::map<unsigned, std::vector<Name>> Buckets;
    unsigned Number = 0;
    for (const auto &[Text, Candidates] : Mnemonics[Variant]) {
      if (Text.empty()) continue;
      const unsigned ID = Number++;
      Buckets[static_cast<unsigned char>(Text.front())].push_back({Text, ID});
      unsigned Batch = 0;
      for (unsigned Offset = 0; Offset < Candidates.size(); Offset += 24) {
        OS << "func mnemonic" << Variant << "_" << ID << "_" << Batch++
           << "(lexed:lex.Line, request:m.Request):m.Choice {\n";
        for (unsigned I = Offset; I < std::min<size_t>(Offset + 24, Candidates.size()); ++I) {
          const auto [UID, Shape] = Candidates[I];
          OS << "match shape" << Shape << "(" << UID
             << "u, lexed, request) do { m.Choice.Found(inst) => { return m.Choice.Found(inst); }, _ => { }, };\n";
        }
        OS << "m.Choice.Miss\n};\n";
      }
      OS << "func mnemonic" << Variant << "_" << ID << "(lexed:lex.Line, request:m.Request):m.Choice {\n";
      for (unsigned I = 0; I < Batch; ++I)
        OS << "match mnemonic" << Variant << "_" << ID << "_" << I
           << "(lexed, request) do { m.Choice.Found(inst) => { return m.Choice.Found(inst); }, _ => { }, };\n";
      OS << "m.Choice.Miss\n};\n";
    }
    for (const auto &[Byte, Names] : Buckets) {
      unsigned Group = 0;
      for (unsigned Offset = 0; Offset < Names.size(); Offset += 24) {
        OS << "func letter" << Variant << "_" << Byte << "_" << Group++
           << "(lexed:lex.Line, request:m.Request):m.Choice {\n";
        for (unsigned I = Offset; I < std::min<size_t>(Offset + 24, Names.size()); ++I) {
          const auto &[Mnemonic, ID] = Names[I];
          OS << "if asm.equal(lexed.mnemonic[..], ";
          xsText(OS, Mnemonic);
          OS << ") then { return mnemonic" << Variant << "_" << ID << "(lexed, request); };\n";
        }
        OS << "m.Choice.Miss\n};\n";
      }
      OS << "func letter" << Variant << "_" << Byte << "(lexed:lex.Line, request:m.Request):m.Choice {\n";
      for (unsigned I = 0; I < Group; ++I)
        OS << "match letter" << Variant << "_" << Byte << "_" << I
           << "(lexed, request) do { m.Choice.Found(inst) => { return m.Choice.Found(inst); }, _ => { }, };\n";
      OS << "m.Choice.Miss\n};\n";
    }
    OS << "func variant" << Variant << "(head:UByte, lexed:lex.Line, request:m.Request):m.Choice {\n"
          "match head do {\n";
    for (const auto &[Byte, Names] : Buckets)
      OS << Byte << "ub => { letter" << Variant << "_" << Byte << "(lexed, request) },\n";
    OS << "_ => { m.Choice.Miss },\n}\n};\n";
  }
  // Register membership is read from LLVM's vector classes. The AT&T
  // suffix trial treats vector registers differently from all other banks.
  std::set<unsigned> VectorRegisters;
  for (const auto &C : Bank.getRegClasses())
    if (C.getName()=="VR128" || C.getName()=="VR256" || C.getName()=="VR512")
      for (auto *R : C.getOrder()) VectorRegisters.insert(Bank.getReg(R)->EnumValue);
  OS << "func is_vector_register(reg:USize):Bool { match reg do {\n";
  for (unsigned ID : VectorRegisters) OS << ID << "u => { true },\n";
  OS << "_ => { false },\n} };\n";
  OS << R"xs(
func suffix_att(lexed:lex.Line, request:m.Request, head:UByte):m.Choice {
    let base = lexed.mnemonic;
    let memory = lexed.used;
    let vector = false;
    let i = 0u;
    while i < lexed.used and memory == lexed.used do {
        match lexed.atoms[i] do {
            lex.Atom.Memory(_) => { memory = i; },
            lex.Atom.Register(reg) => { vector = vector or is_vector_register(reg); },
            _ => { },
        };
        i = i + 1u;
    };
    if vector and memory == lexed.used then { return m.Choice.Miss; };
    let floating = head == 102ub;
    let letters = if floating then { "slt" } else { "bwlq" };
    let found = m.Choice.Miss;
    let count = 0u;
    i = 0u;
    while i < letters.len do {
        let text = strbuf.StrBuf.create(base.len + 1u);
        text.push_str(base[..]); text.push_byte(letters[i]);
        lexed.mnemonic = text.to_str();
        if vector then {
            match lexed.atoms[memory] do {
                lex.Atom.Memory(operand) => {
                    operand.size = if floating then {
                        match i do {
                            0u => { print.MemorySize.DWord }, 1u => { print.MemorySize.QWord }, _ => { print.MemorySize.TByte },
                        }
                    } else {
                        match i do {
                            0u => { print.MemorySize.Byte }, 1u => { print.MemorySize.Word },
                            2u => { print.MemorySize.DWord }, _ => { print.MemorySize.QWord },
                        }
                    };
                },
                _ => { },
            };
        };
        let trial = variant0(head, lexed, request);
        match trial do {
            m.Choice.Found(_) => { found = trial; count = count + 1u; },
            _ => { },
        };
        i = i + 1u;
    };
    if count == 1u then { return found; };
    if count > 1u then { request.status = target.OPERAND_ERROR; };
    m.Choice.Miss
};
)xs";
  // The Intel matcher exposes full-width moffs under the explicit "abs"
  // spelling. Keep the ordinary candidate first, then retry only the exact
  // generated moffs rows if an absolute address failed its range check.
  std::map<std::string, std::vector<Candidate>> WideAbsolute;
  std::map<std::string, std::set<Candidate>> AddressOverrideAbsolute;
  auto isMoffs = [&](unsigned ID) {
    const X86Disassembler::RecognizableInstrBase B(*Insts[ID]);
    return B.Form == X86Local::RawFrmMemOffs &&
           llvm::any_of(Decoder.Operands[ID], [](auto Operand) {
             return Operand.Type == X86Disassembler::TYPE_MOFFS;
           });
  };
  for (const auto &[Spelling, Candidates] : Mnemonics[1]) {
    StringRef Base = Spelling;
    if (!Base.consume_back("abs")) continue;
    const auto Ordinary = Mnemonics[1].find(Base.str());
    if (Ordinary == Mnemonics[1].end()) continue;
    for (const auto &[ID, Shape] : Candidates) {
      const X86Disassembler::RecognizableInstrBase Wide(*Insts[ID]);
      if (!isMoffs(ID) || Wide.AdSize != X86Local::AdSize64) continue;
      WideAbsolute[Base.str()].push_back({ID, Shape});
      // The same absolute encoding may have an address-size sibling under
      // the base spelling. Match the record geometry before exposing it under
      // the explicit absolute spelling with address-override syntax.
      for (const auto &[Other, OtherShape] : Ordinary->second) {
        const X86Disassembler::RecognizableInstrBase Narrow(*Insts[Other]);
        if (isMoffs(Other) && Narrow.AdSize == X86Local::AdSize32 &&
            Narrow.Encoding == Wide.Encoding && Narrow.OpPrefix == Wide.OpPrefix &&
            Narrow.OpMap == Wide.OpMap && Narrow.Opcode == Wide.Opcode &&
            Narrow.OpSize == Wide.OpSize && Narrow.HasREX_W == Wide.HasREX_W)
          AddressOverrideAbsolute[Spelling].insert({Other, OtherShape});
      }
    }
  }
  auto emitAbsolute = [&](StringRef Name, const auto &Aliases) {
    OS << "func " << Name << "(lexed:lex.Line, request:m.Request):m.Choice {\n";
    for (const auto &[Spelling, Candidates] : Aliases) {
      OS << "if asm.equal(lexed.mnemonic[..], ";
      xsText(OS, Spelling);
      OS << ") then {\n";
      for (const auto &[ID, Shape] : Candidates)
        OS << "match shape" << Shape << "(" << ID
           << "u, lexed, request) do { m.Choice.Found(inst) => { return m.Choice.Found(inst); }, _ => { }, };\n";
      OS << "};\n";
    }
    OS << "m.Choice.Miss\n};\n";
  };
  emitAbsolute("absolute_intel", WideAbsolute);
  emitAbsolute("absolute_address_override", AddressOverrideAbsolute);
  emitXdaX86MnemonicAliases(OS, Model);
  emitXdaX86ComparisonAliases(OS, Model);
  emitXdaX86X87Aliases(OS, collectXdaX86X87Aliases(Model, Target, Decoder));
  OS << "func missing(status:USize):e.Buffer { e.Buffer { status = status, bytes = Dsa[UByte; 0u], used = 0u } };\n"
        "func assemble_matched(lexed:lex.Line, request:m.Request, x87_wait:Bool):e.Buffer {\n"
        "let att = request.att;\nremap_comparison(lexed, att);\nremap(lexed, request.mode, att);\n"
        "let head = lexed.mnemonic[0u];\n"
        "if head >= 65ub and head <= 90ub then { head = head + 32ub; };\n"
        "let choice = if att then { variant0(head, lexed, request) } else { variant1(head, lexed, request) };\n"
        "if not att and request.mode == p.Mode.Long64 and m.implicit_width(request.mode, lexed.attributes) == p.Width.W32 then { match choice do {\n"
        "m.Choice.Miss => { choice = absolute_address_override(lexed, request); }, _ => { },\n"
        "}; };\n"
        "if not att and request.mode == p.Mode.Long64 and request.status == target.RANGE_ERROR then { match choice do {\n"
        "m.Choice.Miss => { choice = absolute_intel(lexed, request); }, _ => { },\n"
        "}; };\n"
        "if att and request.status != target.UNSUPPORTED then { match choice do {\n"
        "m.Choice.Miss => { choice = suffix_att(lexed, request, head); }, _ => { },\n"
        "}; };\n"
        "match choice do {\nm.Choice.Found(encoded) => {\n"
        "if x87_wait then { add_x87_wait(encoded, request) } else { encoded }\n},\n"
        "m.Choice.Miss => { missing(request.status) },\n}\n"
        "};\n"
        "func assemble(input:lex.Line, mode:p.Mode, att:Bool, cache:features.PredicateCache, bounds_prefix:Bool, pc:U64):e.Buffer {\n"
        "let request = m.Request { mode = mode, att = att, active = cache, bounds_prefix = bounds_prefix, pc = pc, status = target.OPERAND_ERROR };\n"
        "let lexed = m.normalize(input, " << xdaX86RegisterID(Target,"K0") << "u);\n"
        "if not lexed.valid or lexed.mnemonic.len == 0u then { return missing(request.status); };\n"
        "if remap_x87(lexed, att) then { return assemble_matched(lexed, request, true); };\n"
        "assemble_matched(lexed, request, false)\n"
        "};\nexport { assemble };\n";
}
static TableGen::Emitter::Opt XdaX86MatchRun(
    "gen-xda-x86-match", EmitFormattedXS<EmitXdaX86Matcher>,
    "Generate directly typed X86 matcher rules from LLVM records");
} // namespace
