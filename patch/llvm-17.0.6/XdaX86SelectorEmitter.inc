// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Emit direct selections from LLVM's resolved prefix and ModRM decisions.
namespace {
std::string xdaX86Unsigned(unsigned Value) { return std::to_string(Value) + "u"; }

struct XdaX86WidthRecord {
  unsigned ID, Operand, Address;
  bool Mandatory66, MandatoryRepeat, EncodedRepeat, LongDefault, RexW, ModeSizedVectorW;
};

std::set<unsigned> collectXdaX86ModeSizedVectorW(
    ArrayRef<const CodeGenInstruction *> Instructions, const XdaX86DecodeModel &Model) {
  using namespace X86Disassembler;
  using namespace X86Local;
  using Key = std::tuple<unsigned, unsigned, unsigned, unsigned, unsigned, StringRef>;
  std::map<Key, std::vector<unsigned>> Narrow;
  std::set<unsigned> Result;
  auto encodingKey = [&](unsigned ID, const RecognizableInstrBase &B) {
    StringRef Mnemonic = StringRef(Instructions[ID]->AsmString).split('\t').first.split('{').first;
    return Key(B.Encoding, B.OpMap, B.Opcode, B.Form, B.OpPrefix, Mnemonic);
  };
  // LLVM tracks MXCSR scheduling/exception dependencies inconsistently
  // between otherwise identical width variants. Preserve every other
  // implicit use when proving that W only changes the scalar operand width.
  auto implicitUses = [](const CodeGenInstruction &I) {
    auto Uses = I.TheDef->getValueAsListOfDefs("Uses");
    Uses.erase(std::remove_if(Uses.begin(), Uses.end(),
                              [](const Record *R) { return R->getName() == "MXCSR"; }),
               Uses.end());
    return Uses;
  };
  auto isVector = [](const RecognizableInstrBase &B) {
    return B.Encoding == VEX || B.Encoding == EVEX;
  };
  for (unsigned ID : Model.Decodable) {
    const RecognizableInstrBase B(*Instructions[ID]);
    if (isVector(B) && !B.HasREX_W)
      Narrow[encodingKey(ID, B)].push_back(ID);
  }
  for (unsigned ID : Model.Decodable) {
    const auto &Wide = *Instructions[ID];
    const RecognizableInstrBase B(Wide);
    if (!isVector(B) || !B.HasREX_W) continue;
    const auto Found = Narrow.find(encodingKey(ID, B));
    if (Found == Narrow.end()) continue;
    for (unsigned Peer : Found->second) {
      const auto &Small = *Instructions[Peer];
      const RecognizableInstrBase P(Small);
      if (B.OpSize != P.OpSize || B.AdSize != P.AdSize ||
          B.HasVEX_4V != P.HasVEX_4V || B.HasVEX_L != P.HasVEX_L ||
          B.HasEVEX_L2 != P.HasEVEX_L2 || B.HasEVEX_K != P.HasEVEX_K ||
          B.HasEVEX_KZ != P.HasEVEX_KZ || B.HasEVEX_B != P.HasEVEX_B ||
          B.EncodeRC != P.EncodeRC || Wide.Operands.size() != Small.Operands.size() ||
          Wide.TheDef->getValueInit("Predicates") != Small.TheDef->getValueInit("Predicates") ||
          implicitUses(Wide) != implicitUses(Small) ||
          Wide.TheDef->getValueInit("Defs") != Small.TheDef->getValueInit("Defs") ||
          Wide.TheDef->getValueInit("Constraints") != Small.TheDef->getValueInit("Constraints"))
        continue;
      bool ChangesScalarWidth = false;
      bool SameForm = true;
      for (unsigned I = 0; I < Wide.Operands.size(); ++I) {
        const auto &A = Small.Operands[I];
        const auto &D = Wide.Operands[I];
        if (A.Name != D.Name || A.MINumOperands != D.MINumOperands) { SameForm = false; break; }
        if (A.Rec == D.Rec) continue;
        StringRef From = A.Rec->getName(), To = D.Rec->getName();
        if ((From == "GR32" && To == "GR64") || (From == "i32mem" && To == "i64mem"))
          ChangesScalarWidth = true;
        else { SameForm = false; break; }
      }
      if (SameForm && ChangesScalarWidth) {
        Result.insert(ID);
        break;
      }
    }
  }
  return Result;
}

void emitXdaX86WidthPolicy(CodeGenTarget &Target, const XdaX86DecodeModel &Model,
                           raw_ostream &OS) {
  using namespace X86Disassembler;
  using namespace X86Local;
  const auto &Instructions = Target.getInstructionsByEnumValue();
  const auto ModeSized = collectXdaX86ModeSizedVectorW(Instructions, Model);
  std::map<unsigned, std::vector<XdaX86WidthRecord>> Groups;
  for (unsigned ID : Model.Decodable) {
    const RecognizableInstrBase B(*Instructions[ID]);
    const bool MandatoryRepeat = B.OpPrefix == XS || B.OpPrefix == XD;
    const bool EncodedRepeat = Instructions[ID]->TheDef->getValueAsBit("hasREPPrefix");
    const bool LongDefault = !B.Encoding && B.OpSize == OpSize32 &&
      (Instructions[ID]->isReturn || Instructions[ID]->isCall || Instructions[ID]->isBranch) &&
      llvm::any_of(Instructions[ID]->TheDef->getValueAsListOfDefs("Predicates"),
                   [](const Record *R) { return R->getName() == "In64BitMode"; });
    const bool ModeSizedVectorW = ModeSized.count(ID);
    if (ModeSizedVectorW || (!B.Encoding && (B.OpSize || B.AdSize || B.OpPrefix == PD ||
                                             MandatoryRepeat || EncodedRepeat || B.HasREX_W)))
      Groups[ID / 64].push_back({ID, B.OpSize, B.AdSize, B.OpPrefix == PD, MandatoryRepeat,
                                EncodedRepeat, LongDefault, B.HasREX_W, ModeSizedVectorW});
  }
  OS << "union Width { Any, Fixed(p.Width) };\n"
        "class WidthPolicy { operand:Width, address:Width, mandatory66:Bool, mandatory_repeat:Bool, encoded_repeat:Bool, long_default:Bool, rex_w:Bool, mode_sized_vector_w:Bool };\n"
        "func any_width():WidthPolicy { WidthPolicy { operand = Width.Any, address = Width.Any, mandatory66 = false, mandatory_repeat = false, encoded_repeat = false, long_default = false, rex_w = false, mode_sized_vector_w = false } };\n";
  auto width = [](unsigned Bits) -> StringRef {
    switch (Bits) {
    case 0: return "Width.Any";
    case 16: return "Width.Fixed(p.Width.W16)";
    case 32: return "Width.Fixed(p.Width.W32)";
    case 64: return "Width.Fixed(p.Width.W64)";
    }
    llvm_unreachable("invalid X86 policy width");
  };
  for (const auto &[Group, Rows] : Groups) {
    OS << "func size_group" << Group << "(uid:USize):WidthPolicy {\nmatch uid do {\n";
    for (auto N : Rows) {
      unsigned Operand = N.Operand == OpSize16 ? 16 : N.Operand == OpSize32 ? 32 : 0;
      unsigned Address = N.Address == AdSize16 ? 16 : N.Address == AdSize32 ? 32 : N.Address == AdSize64 ? 64 : 0;
      OS << N.ID << "u => { WidthPolicy { operand = " << width(Operand)
         << ", address = " << width(Address) << ", mandatory66 = "
         << (N.Mandatory66 ? "true" : "false") << ", mandatory_repeat = "
         << (N.MandatoryRepeat ? "true" : "false") << ", encoded_repeat = "
         << (N.EncodedRepeat ? "true" : "false") << ", long_default = "
         << (N.LongDefault ? "true" : "false") << ", rex_w = "
         << (N.RexW ? "true" : "false") << ", mode_sized_vector_w = "
         << (N.ModeSizedVectorW ? "true" : "false") << " } },\n";
    }
    OS << "_ => { any_width() },\n}\n};\n";
  }
  std::map<unsigned, std::vector<unsigned>> Supergroups;
  for (const auto &[Group, Rows] : Groups)
    Supergroups[Group / 32].push_back(Group);
  for (const auto &[Super, Children] : Supergroups) {
    OS << "func size_super" << Super << "(uid:USize):WidthPolicy {\nmatch uid / 64u do {\n";
    for (unsigned Group : Children)
      OS << Group << "u => { size_group" << Group << "(uid) },\n";
    OS << "_ => { any_width() },\n}\n};\n";
  }
  OS << "func widths(uid:USize):WidthPolicy {\nmatch uid / 2048u do {\n";
  for (const auto &[Super, Children] : Supergroups)
    OS << Super << "u => { size_super" << Super << "(uid) },\n";
  OS << "_ => { any_width() },\n}\n};\n"
        "func supports(width:Width, desired:p.Width):Bool {\n"
        "match width do { Width.Any => { true }, Width.Fixed(value) => { value == desired }, }\n};\n"
        "func supports_operand(policy:WidthPolicy, desired:p.Width):Bool {\n"
        "supports(policy.operand, desired) or (policy.long_default and desired == p.Width.W64)\n};\n"
        "func specifies(width:Width):Bool {\nmatch width do { Width.Fixed(_) => { true }, _ => { false }, }\n};\n";
}

// Apply Intel SDM E.5.3 to the exact form and operands of LLVM records.
bool xdaX86BoundsEligible(const CodeGenInstruction &I,
                          ArrayRef<XdaX86DecodeModel::Operand> Ops) {
  using namespace X86Local;
  using namespace X86Disassembler;
  const RecognizableInstrBase B(I);
  if (B.Encoding || (B.OpPrefix && B.OpPrefix != PS) ||
      I.TheDef->getValueAsBit("hasLockPrefix") ||
      I.TheDef->getValueAsBit("hasREPPrefix"))
    return false;
  if (I.isReturn && B.OpMap == OB && B.Form == RawFrm)
    return (B.Opcode == 0xc3 && Ops.empty()) ||
           (B.Opcode == 0xc2 && Ops.size() == 1 &&
            (Ops[0].Encoding == ENCODING_IW ||
             (Ops[0].Encoding == ENCODING_Iv && B.OpSize == OpSize16)));
  if (!I.isBranch && !I.isCall) return false;
  if (B.OpMap == OB && B.Opcode == 0xff && Ops.size() == 1)
    return I.isCall ? B.Form == MRM2m || B.Form == MRM2r
                    : B.Form == MRM4m || B.Form == MRM4r;
  const bool Relative = !Ops.empty() && Ops[0].Type == TYPE_REL;
  if (!Relative) return false;
  if (B.Form == RawFrm && B.OpMap == OB)
    return (I.isCall ? B.Opcode == 0xe8 : B.Opcode == 0xe9) &&
           Ops.size() == 1 && Ops[0].Encoding != ENCODING_IB;
  return B.Form == AddCCFrm && Ops.size() == 2 && !I.isCall &&
      ((B.OpMap == OB && (B.Opcode & 0xf0) == 0x70) ||
       (B.OpMap == TB && (B.Opcode & 0xf0) == 0x80));
}

void emitXdaX86RepeatPolicy(RecordKeeper &RK, CodeGenTarget &Target,
                            const XdaX86DecodeModel &Model, raw_ostream &OS) {
  using namespace X86Local;
  using namespace X86Disassembler;
  if (!RK.getClass("XdaOptionalF3"))
    PrintFatalError("xda x86: use the pinned X86Xda.td input");
  std::set<const Record *> Optional;
  for (const auto *Rule : RK.getAllDerivedDefinitions("XdaOptionalF3")) {
    const auto *Record = Rule->getValueAsDef("Target");
    if (!Optional.insert(Record).second)
      PrintFatalError("xda x86: duplicate repeat annotation");
  }
  if (Optional.size() != 1)
    PrintFatalError("xda x86: expected one pinned optional repeat annotation");
  const auto &Instructions = Target.getInstructionsByEnumValue();
  const auto *Flags = RK.getDef("EFLAGS");
  OS << "func bounds_prefix(uid:USize):Bool {\nmatch uid do {\n";
  unsigned BoundsRows = 0;
  for (unsigned ID : Model.Decodable) {
    if (!xdaX86BoundsEligible(*Instructions[ID], Model.Operands[ID])) continue;
    OS << ID << "u => { true },\n";
    ++BoundsRows;
  }
  if (!BoundsRows) PrintFatalError("xda x86: no LLVM branches qualified for BND");
  OS << "_ => { false },\n}\n};\n";
  OS << "enum RepeatPolicy { Forbidden, MandatoryF2, MandatoryF3, RequiredF3, OptionalF3, StringF3, StringCompare, NearReturnHint };\n"
        "func repeat_policy(uid:USize):RepeatPolicy {\nmatch uid do {\n";
  for (unsigned ID : Model.Decodable) {
    const auto &I = *Instructions[ID];
    const auto *D = I.TheDef;
    const RecognizableInstrBase B(I);
    if (B.Encoding) continue;
    StringRef Policy;
    if (Optional.erase(D)) {
      if (B.OpMap != TB || B.OpPrefix || B.Form != MRM_C0 || B.Opcode != 0xa7 ||
          !Model.Operands[ID].empty() || D->getValueAsBit("hasREPPrefix"))
        PrintFatalError("xda x86: optional repeat annotation disagrees with the LLVM record");
      Policy = "OptionalF3";
    } else if (D->getValueAsBit("hasREPPrefix")) {
      Policy = "RequiredF3";
    } else if (B.OpPrefix == XS || B.OpPrefix == XD) {
      Policy = B.OpPrefix == XS ? "MandatoryF3" : "MandatoryF2";
    } else if (B.Form == RawFrmSrc || B.Form == RawFrmDst || B.Form == RawFrmDstSrc) {
      Policy = llvm::is_contained(D->getValueAsListOfDefs("Defs"), Flags)
                   ? "StringCompare" : "StringF3";
    } else if (I.isReturn && B.Form == RawFrm && B.Opcode == 0xc3) {
      // AMD single-byte near-return compatibility applies to this form only.
      Policy = "NearReturnHint";
    }
    if (!Policy.empty())
      OS << ID << "u => { RepeatPolicy." << Policy << " },\n";
  }
  if (!Optional.empty())
    PrintFatalError("xda x86: repeat annotation target is not an emitted decoder record");
  OS << "_ => { RepeatPolicy.Forbidden },\n}\n};\n"
        "func optional_repeat(policy:RepeatPolicy, repeat:p.Repeat):Bool {\n"
        "if repeat == p.Repeat.None then { return true; };\n"
        "if repeat == p.Repeat.Rep then {\n"
        "return policy == RepeatPolicy.OptionalF3 or policy == RepeatPolicy.StringF3 or policy == RepeatPolicy.StringCompare or policy == RepeatPolicy.NearReturnHint;\n};\n"
        "policy == RepeatPolicy.StringCompare\n};\n"
        "func valid_raw_repeat(policy:RepeatPolicy, repeat:p.Repeat):Bool {\n"
        "if policy == RepeatPolicy.RequiredF3 or policy == RepeatPolicy.MandatoryF3 then { return repeat == p.Repeat.Rep; };\n"
        "if policy == RepeatPolicy.MandatoryF2 then { return repeat == p.Repeat.Repne; };\n"
        "optional_repeat(policy, repeat)\n};\n";
  // Codegen-only LOCK variants carry the same binary memory form as the
  // public record. LOCK eligibility comes from that form, not LLVM IDs/names.
  using LockForm = std::tuple<unsigned, unsigned, unsigned>;
  auto lockForm = [](const RecognizableInstrBase &B) -> LockForm {
    return {B.OpMap, B.Opcode, B.Form};
  };
  std::set<LockForm> Explicit;
  for (const auto *I : Instructions) {
    if (!I->TheDef->isSubClassOf("X86Inst") ||
        !I->TheDef->getValueAsBit("hasLockPrefix"))
      continue;
    const RecognizableInstrBase B(*I);
    if (!B.Encoding) Explicit.insert(lockForm(B));
  }
  OS << "func locked_elision(uid:USize):Bool {\nmatch uid do {\n";
  for (unsigned ID : Model.Decodable) {
    const auto &I = *Instructions[ID];
    const RecognizableInstrBase B(I);
    if (B.Encoding) continue;
    const auto *D = I.TheDef;
    // These LLVM integer memory RMW classes include variants for which
    // the compiler has no separate LOCK record (ADC/SBB, NEG and NOT).
    const bool RMW =
        D->isSubClassOf("BinOpMR_RMW") || D->isSubClassOf("BinOpMR_RMW_FF") ||
        D->isSubClassOf("BinOpMI_RMW") || D->isSubClassOf("BinOpMI_RMW_FF") ||
        D->isSubClassOf("BinOpMI8_RMW") || D->isSubClassOf("BinOpMI8_RMW_FF") ||
        D->isSubClassOf("NegOpM") || D->isSubClassOf("NotOpM");
    const bool Exchange = B.OpMap == OB && B.Form == MRMSrcMem &&
                          (B.Opcode & 0xfe) == 0x86;
    if (Explicit.count(lockForm(B)) || RMW || Exchange)
      OS << ID << "u => { true },\n";
  }
  OS << "_ => { false },\n}\n};\n";
  OS << "func unlocked_elision(uid:USize, release:Bool):Bool {\nmatch uid do {\n";
  for (unsigned ID : Model.Decodable) {
    const RecognizableInstrBase B(*Instructions[ID]);
    if (B.Encoding || B.OpMap != OB) continue;
    const bool Store = (B.Form == MRMDestMem && (B.Opcode & 0xfe) == 0x88) ||
                       (B.Form == MRM0m && (B.Opcode & 0xfe) == 0xc6);
    const bool Exchange = B.Form == MRMSrcMem && (B.Opcode & 0xfe) == 0x86;
    if (Store || Exchange)
      OS << ID << "u => { " << (Exchange ? "true" : "release") << " },\n";
  }
  OS << "_ => { false },\n}\n};\n";

}

void emitXdaX86SegmentWritePolicy(CodeGenTarget &Target,
                                     const XdaX86DecodeModel &Model,
                                     Record *CodeSegment, raw_ostream &OS) {
  const auto &Instructions = Target.getInstructionsByEnumValue();
  const unsigned CS = Target.getRegBank().getReg(CodeSegment)->EnumValue;
  OS << "func writes_code_segment(uid:USize, dest:USize):Bool {\n"
        "if dest != " << CS << "u then { return false; };\nmatch uid do {\n";
  for (unsigned ID : Model.Decodable) {
    const auto &Operands = Instructions[ID]->Operands;
    if (Operands.NumDefs && Operands[0].Rec->getName() == "SEGMENT_REG")
      OS << ID << "u => { true },\n";
  }
  OS << "_ => { false },\n}\n};\n";
}

void EmitXdaX86Selector(RecordKeeper &RK, raw_ostream &OS) {
  using namespace X86Disassembler;
  CodeGenTarget T(RK);
  if (T.getName() != "X86")
    PrintFatalError("xda: X86 selector requires X86 records");
  XdaX86DecodeModel Model(T);
  OS << "# Generated by LLVM 17.0.6 -gen-xda-x86-selector. Do not edit.\n"
        "import p from \"../../isa/x86/prefix\";\n"
        "import s from \"../../isa/x86/selection\";\n";
  constexpr unsigned AttributeChunk = 4096;
  if (Model.Attributes.size() != ATTR_max)
    PrintFatalError("xda x86: incomplete attribute mapping");
  for (unsigned Offset = 0; Offset < Model.Attributes.size(); Offset += AttributeChunk) {
    OS << "const attr" << Offset / AttributeChunk << ":Array[USize] = [\n";
    for (unsigned I = Offset; I < std::min<size_t>(Offset + AttributeChunk, Model.Attributes.size()); ++I)
      OS << xdaX86Unsigned(Model.Attributes[I]) << ",\n";
    OS << "];\n";
  }

  // The values are from LLVM's attribute ABI. XS sees typed prefix facts at
  // the boundary and never needs to know the attribute bit assignments.
  OS << "func context(f:p.Frame, mode:p.Mode, operand16:Bool, address_override:Bool, force_w:Bool):USize {\n"
        "let bits = 0u;\n"
        "if mode == p.Mode.Long64 then { bits = bits | " << xdaX86Unsigned(ATTR_64BIT) << "; };\n"
        "if operand16 then { bits = bits | " << xdaX86Unsigned(ATTR_OPSIZE) << "; };\n"
        "if address_override then { bits = bits | " << xdaX86Unsigned(ATTR_ADSIZE) << "; };\n"
        "if f.extension.family == p.Family.Legacy then {\n"
        "if f.mandatory == p.Selector.PF3 then { bits = bits | " << xdaX86Unsigned(ATTR_XS) << "; };\n"
        "if f.mandatory == p.Selector.PF2 then { bits = bits | " << xdaX86Unsigned(ATTR_XD) << "; };\n"
        "} else {\n"
        "bits = bits | " << xdaX86Unsigned(ATTR_VEX) << ";\n"
        "if f.extension.selector == p.Selector.P66 then { bits = bits | " << xdaX86Unsigned(ATTR_OPSIZE) << "; };\n"
        "if f.extension.selector == p.Selector.PF3 then { bits = bits | " << xdaX86Unsigned(ATTR_XS) << "; };\n"
        "if f.extension.selector == p.Selector.PF2 then { bits = bits | " << xdaX86Unsigned(ATTR_XD) << "; };\n"
        "if f.extension.control == p.VectorControl.LL01 or f.extension.control == p.VectorControl.LL11 then { bits = bits | " << xdaX86Unsigned(ATTR_VEXL) << "; };\n"
        "if f.extension.family == p.Family.Evex then {\n"
        "bits = bits | " << xdaX86Unsigned(ATTR_EVEX) << ";\n"
        "if f.extension.control == p.VectorControl.LL10 or f.extension.control == p.VectorControl.LL11 then { bits = bits | " << xdaX86Unsigned(ATTR_EVEXL2) << "; };\n"
        "if f.extension.mask != 0u then { bits = bits | " << xdaX86Unsigned(ATTR_EVEXK) << "; };\n"
        "if f.extension.zeroing then { bits = bits | " << xdaX86Unsigned(ATTR_EVEXKZ) << "; };\n"
        "if f.extension.broadcast_or_rounding then { bits = bits | " << xdaX86Unsigned(ATTR_EVEXB) << "; };\n"
        "}; };\n"
        "if force_w or (mode == p.Mode.Long64 and (f.extension.w or (f.rex & 8u) != 0u)) then {\n"
        "bits = bits | " << xdaX86Unsigned(ATTR_REXW) << "; };\n"
        "if bits < 4096u then { attr0[bits] } else { attr1[bits - 4096u] }\n"
        "};\n";

  using Leaf = std::pair<ModRMDecisionType, std::vector<XdaX86DecodeModel::UID>>;
  std::map<Leaf, unsigned> LeafIDs;
  using Key = std::tuple<XdaX86DecodeModel::Map, uint8_t, XdaX86DecodeModel::Context>;
  std::map<Key, unsigned> Selectors;
  for (const auto &D : Model.Decisions) {
    auto [It, Added] = LeafIDs.try_emplace(Leaf{D.Type, D.Choices}, LeafIDs.size());
    if (!Selectors.emplace(Key{D.OpcodeMap, D.Opcode, D.Attributes}, It->second).second)
      PrintFatalError("xda x86: duplicate opcode selector");
    if (!Added)
      continue;
    const auto ID = It->second;
    // UID zero is LLVM's no-match sentinel; bytes 0..255 are actual ModRM.
    OS << "func leaf" << ID << "(modrm:USize):s.Decision {\n";
    if (D.Type == MODRM_ONEENTRY) {
      OS << "s.result(" << xdaX86Unsigned(D.Choices.front()) << ")\n};\n";
      continue;
    }
    OS << "if modrm == 256u then { return s.Decision.NeedModRM; };\n";
    switch (D.Type) {
    case MODRM_SPLITRM:
      OS << "if modrm < 192u then { s.result(" << xdaX86Unsigned(D.Choices[0])
         << ") } else { s.result(" << xdaX86Unsigned(D.Choices[1]) << ") }\n";
      break;
    case MODRM_SPLITREG:
    case MODRM_SPLITMISC:
    case MODRM_FULL: {
      OS << "let index = ";
      if (D.Type == MODRM_SPLITREG)
        OS << "((modrm >> 3u) & 7u) + (if modrm < 192u then { 0u } else { 8u })";
      else if (D.Type == MODRM_SPLITMISC)
        OS << "if modrm < 192u then { (modrm >> 3u) & 7u } else { modrm - 184u }";
      else
        OS << "modrm";
      OS << ";\n";
      // Each chunk stays below the XS branching limits even for a full leaf.
      OS << "s.result(leaf_values" << ID << "[index])\n";
      break;
    }
    case MODRM_ONEENTRY:
    case MODRM_max:
      llvm_unreachable("invalid X86 opcode decision");
    }
    OS << "};\n";
    if (D.Type != MODRM_SPLITRM) {
      OS << "const leaf_values" << ID << ":Array[USize] = [\n";
      for (auto Value : D.Choices)
        OS << xdaX86Unsigned(Value) << ",\n";
      OS << "];\n";
    }
  }

  using Buckets = std::map<unsigned, std::vector<std::pair<InstructionContext, unsigned>>>;
  std::map<OpcodeType, Buckets> Maps;
  for (const auto &[K, ID] : Selectors) {
    const auto &[Map, Opcode, Context] = K;
    Maps[Map][Opcode].emplace_back(Context, ID);
  }
  for (const auto &[Map, Opcodes] : Maps) {
    std::array<std::vector<unsigned>, 16> OpcodeGroups;
    for (const auto &[Opcode, Cases] : Opcodes) {
      OpcodeGroups[Opcode >> 4].push_back(Opcode);
      std::map<unsigned, std::vector<std::pair<InstructionContext, unsigned>>> ContextGroups;
      for (const auto &Case : Cases)
        ContextGroups[Case.first >> 4].push_back(Case);
      const std::string Name = "m" + std::to_string(Map) + "o" + std::to_string(Opcode);
      for (const auto &[Group, Matches] : ContextGroups) {
        OS << "func " << Name << "c" << Group << "(context:USize, modrm:USize):s.Decision {\n"
              "match context do {\n";
        for (const auto &[Context, ID] : Matches)
          OS << xdaX86Unsigned(Context) << " => { leaf" << ID << "(modrm) },\n";
        OS << "_ => { s.Decision.NoMatch },\n}\n};\n";
      }
      OS << "func " << Name << "(context:USize, modrm:USize):s.Decision {\n"
            "match context >> 4u do {\n";
      for (const auto &[Group, Matches] : ContextGroups)
        OS << xdaX86Unsigned(Group) << " => { " << Name << "c" << Group << "(context, modrm) },\n";
      OS << "_ => { s.Decision.NoMatch },\n}\n};\n";
    }
    for (unsigned Group = 0; Group < OpcodeGroups.size(); ++Group) {
      if (OpcodeGroups[Group].empty())
        continue;
      OS << "func map" << Map << "g" << Group << "(opcode:USize, context:USize, modrm:USize):s.Decision {\n"
            "match opcode do {\n";
      for (unsigned Opcode : OpcodeGroups[Group])
        OS << xdaX86Unsigned(Opcode) << " => { m" << Map << "o" << Opcode << "(context, modrm) },\n";
      OS << "_ => { s.Decision.NoMatch },\n}\n};\n";
    }
    OS << "func map" << Map << "(opcode:USize, context:USize, modrm:USize):s.Decision {\n"
          "match opcode >> 4u do {\n";
    for (unsigned Group = 0; Group < OpcodeGroups.size(); ++Group)
      if (!OpcodeGroups[Group].empty())
        OS << xdaX86Unsigned(Group) << " => { map" << Map << "g" << Group << "(opcode, context, modrm) },\n";
    OS << "_ => { s.Decision.NoMatch },\n}\n};\n";
  }
  OS << "func select(map:p.Map, opcode:USize, context:USize, modrm:USize):s.Decision {\n"
        "match map do {\n";
  constexpr std::array<const char *, 10> MapNames{
      "Primary", "Escape0F", "Escape0F38", "Escape0F3A", "Xop8",
      "Xop9", "XopA", "ThreeDNow", "Map5", "Map6"};
  for (const auto &[Map, Opcodes] : Maps)
    OS << "p.Map." << MapNames.at(Map) << " => { map" << Map << "(opcode, context, modrm) },\n";
  OS << "_ => { s.Decision.NoMatch },\n}\n};\n";
  emitXdaX86WidthPolicy(T, Model, OS);
  emitXdaX86SegmentWritePolicy(T, Model, RK.getDef("CS"), OS);
  emitXdaX86RepeatPolicy(RK, T, Model, OS);
  OS << "func contextual_prefix(uid:USize):USize {\nmatch uid do {\n";
  for (const auto &[Canonical, Alias] : Model.ContextualPrefixes)
    OS << Canonical << "u => { " << Alias << "u },\n";
  OS << "_ => { uid },\n}\n};\n"
        "export { writes_code_segment, bounds_prefix, RepeatPolicy, repeat_policy, optional_repeat, valid_raw_repeat, locked_elision, unlocked_elision, context, select, widths, supports, supports_operand, specifies, contextual_prefix };\n";
}
static TableGen::Emitter::Opt XdaX86SelectorRun(
    "gen-xda-x86-selector", EmitFormattedXS<EmitXdaX86Selector>,
    "Generate direct XS selections from the LLVM X86 decoder model");
} // namespace
