// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Direct encoder from the typed physical sources and logical operand slots.
namespace {
StringRef xdaX86PrefixFamily(unsigned Family) {
  switch (Family) {
  case 0: return "Legacy";
  case X86Local::VEX: return "Vex3";
  case X86Local::XOP: return "Xop";
  case X86Local::EVEX: return "Evex";
  }
  PrintFatalError("xda x86: unknown encoding family");
}
StringRef xdaX86Map(unsigned Map) {
  constexpr StringLiteral Names[] = {"Primary", "Escape0F", "Escape0F38", "Escape0F3A",
      "Xop8", "Xop9", "XopA", "ThreeDNow", "Map5", "Map6"};
  if (Map >= std::size(Names)) PrintFatalError("xda x86: unknown map");
  return Names[Map];
}
StringRef xdaX86Mandatory(unsigned Value) {
  switch (Value) {
  case 0:
  case X86Local::PS: return "Unprefixed";
  case X86Local::PD: return "P66";
  case X86Local::XS: return "PF3";
  case X86Local::XD: return "PF2";
  }
  PrintFatalError("xda x86: unknown mandatory prefix");
}
std::string xdaX86EncodeForm(unsigned Form) {
  using namespace X86Local;
  if (Form >= MRM_C0)
    return "e.ModRM.Exact(" + std::to_string(Form - MRM_C0 + 192) + "u)";
  for (unsigned First : {MRM0m, MRM0r, MRM0X})
    if (Form >= First && Form < First + 8)
      return "e.ModRM.Extension(" + std::to_string(Form - First) + "u)";
  if (Form >= MRMDestMem4VOp3CC)
    return "e.ModRM.Dynamic";
  return "e.ModRM.Absent";
}
void emitX86EncodedRegisters(CodeGenTarget &T, raw_ostream &OS) {
  auto &Bank = T.getRegBank();
  auto getClass = [&](StringRef Name) -> const CodeGenRegisterClass & {
    auto It = llvm::find_if(Bank.getRegClasses(), [&](const auto &Class) {
      return Class.getName() == Name;
    });
    if (It == Bank.getRegClasses().end())
      PrintFatalError(Twine("xda x86: unknown encoder register class: ") + Name);
    return *It;
  };
  const auto &G8 = getClass("GR8");
  const auto &G8NoRex = getClass("GR8_NOREX");
  const auto &G8High = getClass("GR8_ABCD_H");
  const auto &G16 = getClass("GR16");
  const auto &G32 = getClass("GR32");
  const auto &G64 = getClass("GR64");
  const auto &XMM = getClass("VR128X");
  const auto &YMM = getClass("VR256X");
  const auto &ZMM = getClass("VR512");
  auto has = [](const auto &Class, const Record *R) { return llvm::is_contained(Class.getOrder(), R); };
  const auto &Regs = Bank.getRegisters();
  for (unsigned Start = 0; Start < Regs.size(); Start += 64) {
    OS << "func bits" << Start / 64 << "(id:USize):e.Register {\nmatch id do {\n";
    for (unsigned I = Start; I < std::min<size_t>(Start + 64, Regs.size()); ++I) {
      const auto &R = Regs[I];
      auto Byte = "Ordinary";
      if (has(G8High, R.TheDef)) Byte = "HighByte";
      else if (has(G8, R.TheDef) && !has(G8NoRex, R.TheDef)) Byte = "RequiresRex";
      OS << R.EnumValue << "u => { e.Register { valid = true, code = "
         << runBits(R.TheDef, "HWEncoding") << "u, byte_register = e.ByteRegister."
         << Byte << " } },\n";
    }
    OS << "_ => { invalid_register() },\n}\n};\n";
  }
  OS << "func invalid_register():e.Register { e.Register { valid = false, code = 0u, byte_register = e.ByteRegister.Ordinary } };\n"
        "func physical_id(id:USize):e.Register {\nif id == 0u then { return invalid_register(); };\n"
        "match (id - 1u) / 64u do {\n";
  for (unsigned Start = 0; Start < Regs.size(); Start += 64)
    OS << Start / 64 << "u => { bits" << Start / 64 << "(id) },\n";
  OS << "_ => { invalid_register() },\n}\n};\n"
        "func physical(s:e.Fields, value:op.Value):USize {\nmatch value do {\n"
        "op.Value.Register(id) => { e.register(s, physical_id(id)) },\n"
        "_ => { s.out.status = target.OPERAND_ERROR; 0u },\n}\n};\n"
        "class EffectiveRegister { valid:Bool, width:p.Width, code:USize, vector:Bool, ip:Bool };\n"
        "func invalid_effective():EffectiveRegister {\n"
        "EffectiveRegister { valid = false, width = p.Width.W32, code = 0u, vector = false, ip = false }\n};\n";

  std::vector<const CodeGenRegister *> AddressRegs;
  for (const auto &R : Regs)
    if (has(G16, R.TheDef) || has(G32, R.TheDef) || has(G64, R.TheDef) ||
        has(XMM, R.TheDef) || has(YMM, R.TheDef) || has(ZMM, R.TheDef) ||
        R.getName() == "EIP" || R.getName() == "RIP" || R.getName() == "EIZ" || R.getName() == "RIZ")
      AddressRegs.push_back(&R);
  for (unsigned Start = 0; Start < AddressRegs.size(); Start += 64) {
    OS << "func ea" << Start / 64 << "(id:USize):EffectiveRegister {\nmatch id do {\n";
    for (unsigned I = Start; I < std::min<size_t>(Start + 64, AddressRegs.size()); ++I) {
      const auto &R = *AddressRegs[I];
      const StringRef Name = R.getName();
      const bool IP = Name == "RIP" || Name == "EIP";
      const bool None = Name == "EIZ" || Name == "RIZ";
      const bool Vector = has(XMM,R.TheDef) || has(YMM,R.TheDef) || has(ZMM,R.TheDef);
      const auto Width = has(G16,R.TheDef) ? "W16" :
          (has(G64,R.TheDef) || Name == "RIP" || Name == "RIZ") ? "W64" : "W32";
      OS << R.EnumValue << "u => { EffectiveRegister { valid = true, width = p.Width." << Width
         << ", code = " << (None ? 32 : runBits(R.TheDef,"HWEncoding"))
         << "u, vector = " << (Vector ? "true" : "false") << ", ip = "
         << (IP ? "true" : "false") << " } },\n";
    }
    OS << "_ => { invalid_effective() },\n}\n};\n";
  }
  OS << "func effective(id:USize):EffectiveRegister {\n";
  for (unsigned Start = 0; Start < AddressRegs.size(); Start += 64)
    OS << "if id <= " << AddressRegs[std::min<size_t>(Start + 64, AddressRegs.size()) - 1]->EnumValue
       << "u then { return ea" << Start / 64 << "(id); };\n";
  OS << "invalid_effective()\n};\n"
        "func segment(id:USize):p.Segment {\nmatch id do {\n";
  for (auto Name : {"CS","SS","DS","ES","FS","GS"})
    OS << xdaX86RegisterID(T, Name) << "u => { p.Segment." << Name << " },\n";
  OS << "_ => { p.Segment.Default },\n}\n};\n";
}

void emitX86EncoderUtilities(raw_ostream &OS) {
  OS << "func mem(s:e.Fields, value:op.Value, sib:a.Sib, factor:a.Disp8Scale) {\n"
        "match value do {\nop.Value.Memory(m) => {\n"
        "let basis = effective(m.base);\n"
        "let indexed = effective(m.index);\n"
        "if (m.base != 0u and (not basis.valid or basis.vector or basis.code >= 32u)) or "
        "(m.index != 0u and (not indexed.valid or indexed.ip)) then { s.out.status = target.OPERAND_ERROR; return; };\n"
        "let base = if m.base == 0u then { a.Base.Absent } else {\n"
        "if basis.ip then { a.Base.InstructionPointer } else { a.Base.General(basis.code) } };\n"
        "let index = if m.index == 0u then { a.Index.Absent } else {\n"
        "if indexed.code == 32u then { a.Index.UnindexedSib } else {\n"
        "if indexed.vector then { a.Index.Vector(indexed.code) } else { a.Index.General(indexed.code) } } };\n"
        "let width = e.address_size(s.options);\n"
        "if m.base != 0u then { width = basis.width; };\n"
        "if m.index != 0u and not indexed.vector then {\n"
        "if m.base != 0u and indexed.width != width then { s.out.status = target.OPERAND_ERROR; return; };\n"
        "width = indexed.width;\n};\n"
        "if s.options.address_size != e.AddressSize.Inferred and width != e.address_size(s.options) then {\n"
        "s.out.status = target.OPERAND_ERROR; return; };\n"
        "let seg = segment(m.segment);\n"
        "if seg == p.Segment.Default and m.segment != 0u then { s.out.status = target.OPERAND_ERROR; return; };\n"
        "e.add_memory(s, a.Address { status = target.OK, base = base, index = index, scale = m.scale,\n"
        "displacement = m.displacement, width = width, segment = seg }, sib, factor);\n"
        "},\n_ => { s.out.status = target.OPERAND_ERROR; },\n}\n};\n"
        "func immediate(s:e.Fields, value:op.Value):U64 {\nmatch value do {\n"
        "op.Value.Immediate(imm) => { imm.bits },\n_ => { s.out.status = target.OPERAND_ERROR; 0u64 },\n}\n};\n"
        "func set_segment(s:e.Fields, value:op.Value, implicit:Bool, source:Bool):U64 {\n"
        "match value do {\nop.Value.Memory(m) => {\n"
        "if not implicit and (m.base != 0u or m.index != 0u or m.scale != 1u) then { s.out.status = target.OPERAND_ERROR; return 0u64; };\n"
        "if not implicit or source then { s.segment = segment(m.segment); };\n"
        "if implicit and m.base != 0u then {\n"
        "let base = effective(m.base);\n"
        "if not base.valid or base.vector or base.ip then { s.out.status = target.OPERAND_ERROR; return 0u64; };\n"
        "s.options.address_size = match base.width do {\n"
        "p.Width.W16 => { e.AddressSize.Word }, p.Width.W32 => { e.AddressSize.DWord },\n"
        "p.Width.W64 => { e.AddressSize.QWord },\n};\n};\nm.displacement\n},\n"
        "_ => { s.out.status = target.OPERAND_ERROR; 0u64 },\n}\n};\n";
}

struct XdaX86EncoderCode {
  std::string Bind, Append;
};
XdaX86EncoderCode buildXdaX86Encoder(ArrayRef<XdaX86DecodeModel::Operand> Ops) {
  using namespace X86Disassembler;
  XdaX86EncoderCode Code;
  raw_string_ostream Bind(Code.Bind), Append(Code.Append);
  std::optional<unsigned> SplitLow;
  for (unsigned I = 0; I < Ops.size(); ++I) {
    const auto &O = Ops[I];
    std::string Value = "inst.operands[" + std::to_string(I) + "u]";
    const std::string Register = "physical(s, " + Value + ")";
    const std::string Imm = "immediate(s, " + Value + ")";
    StringRef Size;
    switch (O.Encoding) {
    case ENCODING_NONE:
    case ENCODING_DUP: continue;
    case ENCODING_REG: Bind << "s.reg = " << Register << ";\n"; continue;
    case ENCODING_FP: Bind << "s.rm = " << Register << ";\n"; continue;
    case ENCODING_VVVV: Bind << "s.vvvv = " << Register << "; s.has_vvvv = true;\n"; continue;
    case ENCODING_WRITEMASK: Bind << "s.mask = " << Register << ";\n"; continue;
    case ENCODING_RB:
    case ENCODING_RW:
    case ENCODING_RD:
    case ENCODING_RO:
    case ENCODING_Rv:
      Bind << "s.rm = " << Register << "; s.opcode = s.opcode + (s.rm & 7u);\n";
      continue;
    case ENCODING_CC:
      Bind << "let cond = " << Imm << ";\n"
              "if cond >= 16u64 then { s.out.status = target.OPERAND_ERROR; };\n"
              "s.opcode = s.opcode + ((cond & 15u64) as USize);\n";
      continue;
    CASE_ENCODING_RM:
    case ENCODING_SIB:
    CASE_ENCODING_VSIB: {
      StringRef Sib = "Standard";
      unsigned Scale = 1;
      const bool VSIB = O.Encoding >= ENCODING_VSIB && O.Encoding <= ENCODING_VSIB_CD64;
      if (VSIB) {
        Sib = "Vector";
        Scale = 1u << (O.Encoding - ENCODING_VSIB);
      } else if (O.Encoding == ENCODING_SIB) {
        Sib = "Required";
      } else {
        Scale = 1u << (O.Encoding - ENCODING_RM);
      }
      if (O.Type == TYPE_M || O.Type == TYPE_MSIB || VSIB)
        Bind << "mem(s, " << Value << ", a.Sib." << Sib << ", a.Disp8Scale.Bytes" << Scale << ");\n";
      else Bind << "s.rm = " << Register << ";\n";
      continue;
    }
    case ENCODING_IRC: Bind << "e.set_rounding(s, " << Imm << ");\n"; continue;
    case ENCODING_SI:
    case ENCODING_DI:
      Bind << "set_segment(s, " << Value << ", true, "
           << (O.Encoding == ENCODING_SI ? "true" : "false") << ");\n";
      continue;
    case ENCODING_IB:
      if (O.Type == TYPE_XMM || O.Type == TYPE_YMM || O.Type == TYPE_ZMM) {
        Bind << "s.split_register = " << Register << "; s.has_split_register = true;\n";
        // Logical operands can contain a ModRM-backed source between the
        // two operands of a physical Imm8Reg field.
        auto Next = llvm::find_if(Ops.drop_front(I + 1),
                                  [](const auto &V) { return V.Encoding == ENCODING_IB; });
        if (Next == Ops.end())
          Append << "if s.split_register >= 16u then { s.out.status = target.OPERAND_ERROR; };\n"
                    "e.put(s.out, s.split_register << 4u, 1u);\n";
        else
          SplitLow = Next - Ops.begin();
        continue;
      }
      if (SplitLow == I) {
        Append << "let low = " << Imm << ";\n"
                  "if low >= 16u64 or s.split_register >= 16u then { s.out.status = target.OPERAND_ERROR; };\n"
                  "e.put(s.out, (s.split_register << 4u) | ((low & 15u64) as USize), 1u);\n";
        continue;
      }
      Size = "1u"; break;
    case ENCODING_IW: Size = "2u"; break;
    case ENCODING_ID: Size = "4u"; break;
    case ENCODING_IO: Size = "8u"; break;
    case ENCODING_Ia: Size = "d.width_bytes(e.address_size(s.options))"; break;
    case ENCODING_Iv:
      Size = "if s.options.operand_size == e.OperandSize.Word then { 2u } else { 4u }";
      break;
    case ENCODING_max: llvm_unreachable("invalid X86 encoder field");
    }
    if (O.Type == TYPE_MOFFS) {
      Bind << "let offs" << I << " = set_segment(s, " << Value << ", false, true);\n";
      Append << "e.immediate(s, offs" << I << ", " << Size << ", e.ImmediateKind.Plain);\n";
    } else {
      Append << "e.immediate(s, " << Imm << ", " << Size << ", e.ImmediateKind."
             << (O.Type == TYPE_REL || O.Type == TYPE_RELv ? "Relative" : "Plain") << ");\n";
    }
  }
  return Code;
}

void EmitXdaX86Encoder(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  if (Target.getName() != "X86") PrintFatalError("xda: X86 encoder requires X86 records");
  XdaX86DecodeModel Model(Target);
  const auto &Insts = Target.getInstructionsByEnumValue();
  OS << "# Generated by LLVM 17.0.6 -gen-xda-x86-encoder. Do not edit.\n"
        "import { U64 } from \"builtins\";\n"
        "import a from \"../../isa/x86/address\";\n"
        "import d from \"../../isa/x86/decode_fields\";\n"
        "import e from \"../../isa/x86/encode_fields\";\n"
        "import p from \"../../isa/x86/prefix\";\n"
        "import v from \"../../isa/x86/prefix_encode\";\n"
        "import target from \"../../core/target\";\n"
        "import op from \"../../core/operand\";\n"
        "import mc from \"../../core/mc\";\n";
  emitX86EncodedRegisters(Target, OS);
  emitX86EncoderUtilities(OS);
  OS << "func missing():e.Buffer { e.Buffer { status = target.UNSUPPORTED, bytes = Dsa[UByte; 0u], used = 0u } };\n";

  const auto Needed = Model.executable();
  std::map<std::string, unsigned> Shapes;
  std::map<unsigned, std::vector<std::pair<unsigned, unsigned>>> Blocks;
  constexpr StringLiteral OperandSizes[]{"Default", "Word", "DWord"};
  constexpr StringLiteral AddressSizes[]{"Inferred", "Word", "DWord", "QWord"};
  constexpr StringLiteral Controls[]{"LL00", "LL01", "LL10", "LL11"};
  for (unsigned UID : Needed) {
    const auto &I = *Insts[UID];
    const auto &R = *I.TheDef;
    using namespace X86Local;
    const X86Disassembler::RecognizableInstrBase D(I);
    const auto &Operands = Model.Operands[UID];
    auto Code = buildXdaX86Encoder(Operands);
    if (D.OpSize >= std::size(OperandSizes) || D.AdSize >= std::size(AddressSizes))
      PrintFatalError("xda x86: unknown LLVM encoding size");
    const bool LateSegment = D.Form == RawFrmMemOffs || D.Form == RawFrmSrc || D.Form == RawFrmDstSrc;
    std::string XS;
    raw_string_ostream S(XS);
    S << "if inst.used != " << Operands.size() << "u then { return missing(); };\n"
         "let options = e.Options { mode = mode, family = p.Family." << xdaX86PrefixFamily(D.Encoding)
      << ", map = p.Map." << xdaX86Map(D.OpMap) << ", selector = p.Selector." << xdaX86Mandatory(D.OpPrefix)
      << ", control = p.VectorControl." << Controls[D.HasVEX_L + 2 * D.HasEVEX_L2] << ", form = "
      << xdaX86EncodeForm(D.Form) << ", operand_size = e.OperandSize." << OperandSizes[D.OpSize]
      << ", address_size = e.AddressSize." << AddressSizes[D.AdSize] << ", w = " << (D.HasREX_W ? "true" : "false")
      << ", repeat = p.Repeat." << (R.getValueAsBit("hasREPPrefix") ? "Rep" : "None")
      << ", lock = " << (R.getValueAsBit("hasLockPrefix") ? "true" : "false")
      << ", no_track = " << (R.getValueAsBit("hasNoTrackPrefix") ? "true" : "false")
      << ", segment_order = e.SegmentOrder." << (LateSegment ? "AfterAddress" : "BeforeRepeat")
      << ", short = v.ShortVex.IfRepresentable"
      << ", z = " << (D.HasEVEX_KZ ? "true" : "false") << ", b = " << (D.HasEVEX_B ? "true" : "false")
      << " };\nlet s = e.create(options, opcode);\ne.attributes(s, inst.attributes);\n"
      << Code.Bind << "e.header(s);\n" << Code.Append
      << "e.finish(s, pc)\n";
    auto [Found, Added] = Shapes.try_emplace(XS, Shapes.size());
    if (Added)
      OS << "func encode" << Found->second << "(opcode:USize, inst:mc.Mc, pc:U64, mode:p.Mode):e.Buffer {\n"
         << XS << "};\n";
    Blocks[UID / 32].emplace_back(UID, Found->second);
  }
  std::map<unsigned, std::vector<unsigned>> Super;
  for (const auto &[Block, Rows] : Blocks) {
    OS << "func group" << Block << "(inst:mc.Mc, pc:U64, mode:p.Mode):e.Buffer {\nmatch inst.opcode do {\n";
    for (const auto &[UID, Shape] : Rows) {
      X86Disassembler::RecognizableInstrBase D(*Insts[UID]);
      OS << UID << "u => { encode" << Shape << "(" << unsigned(D.Opcode) << "u, inst, pc, mode) },\n";
    }
    OS << "_ => { missing() },\n}\n};\n";
    Super[Block / 32].push_back(Block);
  }
  for (const auto &[Group, Members] : Super) {
    OS << "func top" << Group << "(inst:mc.Mc, pc:U64, mode:p.Mode):e.Buffer {\n"
          "match inst.opcode / 32u do {\n";
    for (unsigned Block : Members)
      OS << Block << "u => { group" << Block << "(inst, pc, mode) },\n";
    OS << "_ => { missing() },\n}\n};\n";
  }
  OS << "func encode(inst:mc.Mc, pc:U64, mode:p.Mode):e.Buffer {\nmatch inst.opcode / 1024u do {\n";
  for (const auto &[Group, Members] : Super)
    OS << Group << "u => { top" << Group << "(inst, pc, mode) },\n";
  OS << "_ => { missing() },\n}\n};\n"
        "func hardware_index(id:USize):USize {\n"
        "let bits = physical_id(id);\nif bits.valid then { bits.code } else { 32u }\n};\n"
        "func constant_form(inst:mc.Mc):USize {\n"
        "if inst.used == 0u or not inst.is_imm(inst.used - 1u) then { return 0u; };\n"
        "match inst.opcode do {\n";
  std::map<unsigned, std::vector<XdaX86DecodeModel::ImmediateAlias>> Aliases;
  for (auto Alias : Model.ImmediateAliases) Aliases[Alias.Source].push_back(Alias);
  for (const auto &[Source, Members] : Aliases) {
    OS << Source << "u => { match inst.val(inst.used - 1u) do {\n";
    for (auto Alias : Members)
      OS << Alias.Value << "u64 => { " << Alias.Destination << "u },\n";
    OS << "_ => { 0u },\n} },\n";
  }
  OS << "_ => { 0u },\n}\n};\n"
        "func encode_source(inst:mc.Mc, pc:U64, mode:p.Mode):e.Buffer {\n"
        "let uid = constant_form(inst);\n"
        "if uid == 0u then { return encode(inst, pc, mode); };\n"
        "let constant = mc.mc();\nconstant.opcode = uid;\nconstant.attributes = inst.attributes;\n"
        "let i = 0u;\nwhile i + 1u < inst.used do { constant.push(inst.operands[i]); i = i + 1u; };\n"
        "encode(constant, pc, mode)\n};\n"
        "export { encode, encode_source, hardware_index };\n";
}

static TableGen::Emitter::Opt XdaX86EncodeRun(
    "gen-xda-x86-encoder", EmitFormattedXS<EmitXdaX86Encoder>,
    "Generate directly typed X86 encoder operand programs");
} // namespace
