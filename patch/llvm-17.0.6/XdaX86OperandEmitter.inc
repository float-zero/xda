// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Direct logical operand extraction for LLVM X86 decoder records.
namespace {
StringRef x86RegisterBank(X86Disassembler::OperandType Type) {
  using namespace X86Disassembler;
  switch (Type) {
  case TYPE_R8: return "Byte";
  case TYPE_R16: return "Word";
  case TYPE_R32: return "DWord";
  case TYPE_R64: return "QWord";
  case TYPE_Rv: return "General";
  case TYPE_MM64: return "MM";
  case TYPE_XMM:
  case TYPE_MVSIBX: return "XMM";
  case TYPE_YMM:
  case TYPE_MVSIBY: return "YMM";
  case TYPE_ZMM:
  case TYPE_MVSIBZ: return "ZMM";
  case TYPE_VK: return "Mask";
  case TYPE_VK_PAIR: return "MaskPair";
  case TYPE_TMM: return "Tile";
  case TYPE_ST: return "Stack";
  case TYPE_SEGMENTREG: return "Segment";
  case TYPE_DEBUGREG: return "Debug";
  case TYPE_CONTROLREG: return "Control";
  default:
    return {};
  }
}

void emitX86RegisterLookups(CodeGenTarget &Target, raw_ostream &OS) {
  constexpr std::pair<StringLiteral, StringLiteral> Banks[] = {
      {"ByteLegacy","GR8_NOREX"}, {"ByteRex","GR8"}, {"Word","GR16"},
      {"DWord","GR32"}, {"QWord","GR64"}, {"MM","VR64"}, {"XMM","VR128X"},
      {"YMM","VR256X"}, {"ZMM","VR512"}, {"Mask","VK1"}, {"MaskPair","VK1PAIR"},
      {"Tile","TILE"}, {"Stack","RST"}, {"Segment","SEGMENT_REG"},
      {"Debug","DEBUG_REG"}, {"Control","CONTROL_REG"},
  };
  auto &Bank = Target.getRegBank();
  for (const auto &[Name, Class] : Banks) {
    const auto It = llvm::find_if(Bank.getRegClasses(), [&](const auto &C) {
      return C.getName() == Class;
    });
    if (It == Bank.getRegClasses().end())
      PrintFatalError(Twine("xda x86: missing LLVM register class ") + Class);
    OS << "func reg" << Name << "(number:USize):USize {\nmatch number do {\n";
    std::map<unsigned, unsigned> Codes;
    for (auto *R : It->getOrder()) {
      const auto *Reg = Bank.getReg(R);
      StringRef Symbol = Reg->getName();
      if (Symbol == "RIP" || Symbol == "EIP")
        continue;
      if (Name == "ByteRex" && Reg->TheDef->isSubClassOf("X86Reg") &&
          llvm::is_contained(It->getOrder(), R)) {
        // The no-REX table has the legacy encodings. Prefer its low four
        // registers, and exclude the high byte class from the REX map.
        const auto High = llvm::find_if(Bank.getRegClasses(), [](const auto &C) {
          return C.getName() == "GR8_ABCD_H";
        });
        if (High == Bank.getRegClasses().end())
          PrintFatalError("xda x86: missing high-byte register class");
        if (llvm::is_contained(High->getOrder(), R))
          continue;
      }
      auto Encoding = runBits(R, "HWEncoding");
      if (!Codes.emplace(Encoding, Reg->EnumValue).second)
        PrintFatalError(Twine("xda x86: register class has ambiguous encoding: ") + Class);
    }
    for (const auto &[Code, ID] : Codes)
      OS << Code << "u => { " << ID << "u },\n";
    OS << "_ => { 0u },\n}\n};\n";
  }
  OS << "func lookup(bank:r.Bank, number:USize):USize {\nmatch bank do {\n";
  for (const auto &[Name, Class] : Banks)
    OS << "r.Bank." << Name << " => { reg" << Name << "(number) },\n";
  OS << "_ => { 0u },\n}\n};\n";

  auto named = [&](StringRef Name) {
    auto It = llvm::find_if(Bank.getRegisters(), [&](const auto &R) { return R.getName() == Name; });
    if (It == Bank.getRegisters().end())
      PrintFatalError(Twine("xda x86: missing architectural register ") + Name);
    return It->EnumValue;
  };
  OS << "func pointer(width:p.Width):USize {\n"
        "match width do {\np.Width.W16 => { 0u },\n"
        "p.Width.W32 => { " << named("EIP") << "u },\n"
        "p.Width.W64 => { " << named("RIP") << "u },\n}\n};\n";
  OS << "func unindexed(width:p.Width):USize {\n"
        "if width == p.Width.W64 then { " << named("RIZ")
     << "u } else { " << named("EIZ") << "u }\n};\n";
  OS << "func segment(kind:p.Segment):USize {\nmatch kind do {\n";
  for (auto Name : {"CS", "SS", "DS", "ES", "FS", "GS"})
    OS << "p.Segment." << Name << " => { " << named(Name) << "u },\n";
  OS << "_ => { 0u },\n}\n};\n";
}

void emitX86Register(raw_ostream &OS, StringRef Bank, const Twine &Index) {
  if (Bank.empty())
    PrintFatalError("xda x86: decoder register source has no LLVM register family");
  OS << "add_register(s, out, r.Bank." << Bank << ", " << Index.str() << ");\n";
}

struct XdaX86AddressField {
  StringRef Sib;
  unsigned Factor;
};
std::optional<XdaX86AddressField> xdaX86AddressField(const XdaX86DecodeModel::Operand &Op) {
  using namespace X86Disassembler;
  if (Op.Encoding >= ENCODING_VSIB && Op.Encoding <= ENCODING_VSIB_CD64)
    return XdaX86AddressField{"Vector", 1u << (Op.Encoding - ENCODING_VSIB)};
  if (Op.Type != TYPE_M && Op.Type != TYPE_MSIB)
    return std::nullopt;
  if (Op.Encoding == ENCODING_SIB)
    return XdaX86AddressField{"Required", 1u};
  if (Op.Encoding >= ENCODING_RM && Op.Encoding <= ENCODING_RM_CD64)
    return XdaX86AddressField{"Standard", 1u << (Op.Encoding - ENCODING_RM)};
  return std::nullopt;
}

void emitX86ExtractOperand(raw_ostream &OS, const XdaX86DecodeModel::Operand &Op,
                           bool &SharedImmediate) {
  using namespace X86Disassembler;
  StringRef Width, RegSource;
  const auto Bank = x86RegisterBank(Op.Type);
  switch (Op.Encoding) {
  case ENCODING_NONE:
  case ENCODING_DUP:
    llvm_unreachable("handled by the direct operand program");
  case ENCODING_REG: RegSource = "ModReg"; break;
  case ENCODING_VVVV: RegSource = "Vector"; break;
  case ENCODING_WRITEMASK: RegSource = "Mask"; break;
  case ENCODING_FP: RegSource = "FPStack"; break;
  case ENCODING_RB:
  case ENCODING_RW:
  case ENCODING_RD:
  case ENCODING_RO:
  case ENCODING_Rv:
    RegSource = "Opcode";
    break;
  CASE_ENCODING_RM:
  case ENCODING_SIB:
  CASE_ENCODING_VSIB: {
    if (const auto Field = xdaX86AddressField(Op)) {
      OS << "add_memory(s, out, effective, r.Bank."
         << (Field->Sib == "Vector" ? Bank : "General") << ");\n";
    } else {
      emitX86Register(OS, Bank, "f.register_index(s, f.RegisterField.ModRM)");
    }
    return;
  }
  case ENCODING_IB:
    if (Op.Type == TYPE_XMM || Op.Type == TYPE_YMM || Op.Type == TYPE_ZMM) {
      emitX86Register(OS, Bank, "f.immediate_register(s)");
      SharedImmediate = true;
      return;
    }
    if (SharedImmediate) {
      OS << "out.push_imm(f.split_immediate(s) as U64);\n";
      SharedImmediate = false;
      return;
    }
    Width = "One";
    break;
  case ENCODING_IW: Width = "Two"; break;
  case ENCODING_ID: Width = "Four"; break;
  case ENCODING_IO: Width = "Eight"; break;
  case ENCODING_Iv: Width = (Op.Type == TYPE_REL || Op.Type == TYPE_RELv) ? "RelativeSize" : "ImmediateSize"; break;
  case ENCODING_Ia: Width = "AddressSize"; break;
  case ENCODING_IRC: OS << "out.push_imm(f.rounding(s) as U64);\n"; return;
  case ENCODING_CC: OS << "out.push_imm(f.condition(s) as U64);\n"; return;
  case ENCODING_SI: OS << "implicit_memory(s, out, true);\n"; return;
  case ENCODING_DI: OS << "implicit_memory(s, out, false);\n"; return;
  case ENCODING_max: llvm_unreachable("invalid X86 decoder field");
  }
  if (!RegSource.empty()) {
    emitX86Register(OS, Bank, Twine("f.register_index(s, f.RegisterField.") + RegSource + ")");
    return;
  }
  if (Op.Type == TYPE_MOFFS) {
    OS << "absolute_memory(s, out, f.immediate(s, f.ByteCount." << Width
       << ", f.ImmediateSign.Unsigned));\n";
    return;
  }
  // LLVM translateImmediate sign-extends fixed narrow TYPE_IMM fields.
  // Variable-size absolute immediates keep their raw nonnegative bit pattern.
  const bool Signed = Op.Type == TYPE_REL || Op.Type == TYPE_RELv ||
      (Op.Type == TYPE_IMM &&
       (Op.Encoding == ENCODING_IB || Op.Encoding == ENCODING_IW ||
        Op.Encoding == ENCODING_ID));
  OS << "out.push_imm(f.immediate(s, f.ByteCount." << Width << ", f.ImmediateSign."
     << (Signed ? "Signed" : "Unsigned") << "));\n";
}

void EmitXdaX86Operands(RecordKeeper &RK, raw_ostream &OS) {
  using namespace X86Disassembler;
  CodeGenTarget Target(RK);
  if (Target.getName() != "X86")
    PrintFatalError("xda: X86 operand emitter requires X86 records");
  XdaX86DecodeModel Model(Target);
  OS << "# Generated by LLVM 17.0.6 -gen-xda-x86-operands. Do not edit.\n"
        "import { U64 } from \"builtins\";\n"
        "import a from \"../../isa/x86/address\";\n"
        "import f from \"../../isa/x86/decode_fields\";\n"
        "import p from \"../../isa/x86/prefix\";\n"
        "import r from \"../../isa/x86/registers\";\n"
        "import mc from \"../../core/mc\";\n"
        "import op from \"../../core/operand\";\n"
        "import target from \"../../core/target\";\n";
  emitX86RegisterLookups(Target, OS);
  OS << "func add_register(s:f.Fields, out:mc.Mc, bank:r.Bank, number:USize) {\n"
        "let code = r.physical(s, bank, number);\n"
        "let id = lookup(code.bank, code.number);\n"
        "if id == 0u then { s.status = target.INVALID; };\nout.push_reg(id);\n};\n"
        "func add_memory(s:f.Fields, out:mc.Mc, value:a.Address, index_bank:r.Bank) {\n"
        "let general = r.general(value.width);\n"
        "let base = match value.base do {\n"
        "a.Base.Absent => { 0u },\na.Base.General(number) => { lookup(general, number) },\n"
        "a.Base.InstructionPointer => { pointer(value.width) },\n};\n"
        "let index = match value.index do {\n"
        "a.Index.Absent => { 0u },\na.Index.UnindexedSib => { unindexed(value.width) },\na.Index.General(number) => { lookup(general, number) },\n"
        "a.Index.Vector(number) => { lookup(index_bank, number) },\n};\n"
        "out.push(op.Value.Memory(op.Memory { base = base, scale = value.scale, index = index,\n"
        "displacement = value.displacement, segment = segment(value.segment) }));\n};\n"
        "func implicit_memory(s:f.Fields, out:mc.Mc, src:Bool) {\n"
        "let base = lookup(r.general(s.frame.address_width), if src then { 6u } else { 7u });\n"
        "let seg = if src then { segment(s.frame.segment) } else { 0u };\n"
        "out.push(op.Value.Memory(op.Memory { base = base, scale = 1u, index = 0u, displacement = 0u64, segment = seg }));\n};\n"
        "func absolute_memory(s:f.Fields, out:mc.Mc, offset:U64) {\n"
        "out.push(op.Value.Memory(op.Memory { base = 0u, scale = 1u, index = 0u,\n"
        "displacement = offset, segment = segment(s.frame.segment) }));\n};\n";

  const auto &Instructions = Target.getInstructionsByEnumValue();
  const auto &Needed = Model.Decodable;
  std::map<std::string, unsigned> Shapes;
  std::map<unsigned, std::vector<std::pair<unsigned, unsigned>>> Blocks;
  for (unsigned UID : Needed) {
    const auto &Ops = Model.Operands[UID];
    std::string Text;
    raw_string_ostream Body(Text);
    const RecognizableInstrBase Desc(*Instructions[UID]);
    const bool ModRM = Desc.Form >= X86Local::MRMDestMem4VOp3CC;
    if (ModRM)
      Body << "f.require_modrm(s);\n";
    // Physical ModRM/SIB/displacement bytes precede immediates. The logical
    // slot order may place an Imm8Reg register before its memory operand.
    bool HasAddress = false;
    for (const auto &Op : Ops) {
      if (const auto Field = xdaX86AddressField(Op)) {
        if (HasAddress) PrintFatalError("xda x86: more than one ModRM address");
        Body << "let effective = f.address(s, a.Sib." << Field->Sib << ", a.Disp8Scale.Bytes"
             << Field->Factor << ");\n";
        HasAddress = true;
      }
    }
    bool SharedImmediate = false;
    std::vector<std::pair<unsigned, unsigned>> Ties;
    for (unsigned Slot = 0; Slot < Ops.size(); ++Slot) {
      const auto &O = Ops[Slot];
      if (O.Encoding == ENCODING_DUP) {
        Ties.emplace_back(Slot, xdaX86TiedSource(Ops, Slot));
        Body << "out.push_imm(0u64);\n";
      } else {
        emitX86ExtractOperand(Body, O, SharedImmediate);
      }
    }
    for (const auto &[To, From] : Ties)
      Body << "out.operands[" << To << "u] = out.operands[" << From << "u];\n";
    Body << "let status = f.finish(s);\nif status != target.OK then { return status; };\n";
    for (unsigned I = 0; I < Ops.size(); ++I) {
      const auto &O = Ops[xdaX86TiedSource(Ops, I)];
      if (O.Type != TYPE_REL && O.Type != TYPE_RELv) continue;
      StringRef Width;
      switch (O.Encoding) {
      case ENCODING_IB: Width = "One"; break;
      case ENCODING_IW: Width = "Two"; break;
      case ENCODING_ID: Width = "Four"; break;
      case ENCODING_Iv: Width = "RelativeSize"; break;
      default: PrintFatalError("xda x86: unknown relative operand field size");
      }
      Body << "out.operands[" << I << "u] = op.immediate(f.relative(s, out.val("
           << I << "u), f.ByteCount." << Width << "));\n";
    }
    Body << "target.OK\n";
    auto [Found, Inserted] = Shapes.try_emplace(Text, Shapes.size());
    if (Inserted)
      OS << "func shape" << Found->second << "(s:f.Fields, out:mc.Mc):USize {\n"
         << Text << "};\n";
    Blocks[UID / 32].emplace_back(UID, Found->second);
  }
  for (const auto &[Block, Members] : Blocks) {
    OS << "func group" << Block << "(uid:USize, s:f.Fields, out:mc.Mc):USize {\nmatch uid do {\n";
    for (const auto &[UID, Shape] : Members)
      OS << UID << "u => { shape" << Shape << "(s, out) },\n";
    OS << "_ => { target.INVALID },\n}\n};\n";
  }
  std::map<unsigned, std::vector<unsigned>> SuperBlocks;
  for (const auto &[Block, Members] : Blocks)
    SuperBlocks[Block / 32].push_back(Block);
  for (const auto &[Super, Blocks] : SuperBlocks) {
    OS << "func super" << Super << "(uid:USize, s:f.Fields, out:mc.Mc):USize {\n"
          "match uid / 32u do {\n";
    for (unsigned Block : Blocks)
      OS << Block << "u => { group" << Block << "(uid, s, out) },\n";
    OS << "_ => { target.INVALID },\n}\n};\n";
  }
  OS << "func extract(uid:USize, s:f.Fields, out:mc.Mc):USize {\nmatch uid / 1024u do {\n";
  for (const auto &[Super, Groups] : SuperBlocks)
    OS << Super << "u => { super" << Super << "(uid, s, out) },\n";
  OS << "_ => { target.INVALID },\n}\n};\nexport { extract, lookup };\n";
}

static TableGen::Emitter::Opt XdaX86OperandRun(
    "gen-xda-x86-operands", EmitFormattedXS<EmitXdaX86Operands>,
    "Generate direct typed X86 decoder operands from LLVM records");
} // namespace
