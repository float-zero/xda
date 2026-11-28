// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Construction-time audit for the canonical X86 execution bundle.
namespace {
struct XdaX86AuditSection { unsigned Count = 0; Bytes Data; };
unsigned xdaX86HelperID(StringRef Helper, ArrayRef<StringLiteral> Names) {
  const auto It = llvm::find(Names, Helper);
  if (It == Names.end())
    PrintFatalError(Twine("xda x86: helper absent from execution ABI: ") + Helper);
  return It - Names.begin();
}
unsigned xdaX86RenderID(StringRef Helper) {
  constexpr StringLiteral Helpers[]{"<invalid>", "addRegOperands", "addAVX512RCOperands",
      "addImmOperands", "addMaskPairOperands", "addGR16orGR32orGR64Operands",
      "addGR32orGR64Operands", "addAbsMemOperands", "addDstIdxOperands",
      "addMemOffsOperands", "addSrcIdxOperands", "addMemOperands"};
  return xdaX86HelperID(Helper, Helpers);
}
unsigned xdaX86PrintID(StringRef Helper) {
  constexpr StringLiteral Helpers[]{"printOperand", "printPCRelImm", "printU8Imm",
      "printRoundingControl", "printSTiRegOperand", "printVKPair", "printCondCode",
      "printMemReference", "printbytemem", "printwordmem", "printdwordmem",
      "printqwordmem", "printtbytemem", "printxmmwordmem", "printymmwordmem",
      "printzmmwordmem", "printSrcIdx8", "printSrcIdx16", "printSrcIdx32", "printSrcIdx64",
      "printDstIdx8", "printDstIdx16", "printDstIdx32", "printDstIdx64",
      "printMemOffs8", "printMemOffs16", "printMemOffs32", "printMemOffs64"};
  return xdaX86HelperID(Helper, Helpers);
}
unsigned xdaX86ModeID(const Record *Predicate) {
  // These are the normalized matcher mode predicates, in wire order.
  constexpr StringLiteral Names[]{"Not64BitMode", "In64BitMode", "In32BitMode", "In16BitMode", "Not16BitMode"};
  xdaX86ModePredicate(Predicate);
  return xdaX86HelperID(Predicate->getName(), Names);
}

void EmitXdaX86BundlePack(RecordKeeper &RK, raw_ostream &OS) {
  using namespace X86Disassembler;
  CodeGenTarget Target(RK);
  if (Target.getName() != "X86")
    PrintFatalError("xda: canonical execution pack requires X86 records");
  const auto &Instructions = Target.getInstructionsByEnumValue();
  const XdaX86DecodeModel Decoder(Target);
  const XdaX86ExecutionPredicates Predicates(RK, Target, Decoder);
  const auto Executable = Decoder.executable();
  const auto Matcher = xda::collectMatcherModel(RK);
  std::map<const Record *, unsigned> UIDs;
  for (unsigned I = 0; I < Instructions.size(); ++I)
    UIDs.emplace(Instructions[I]->TheDef, I);
  std::array<XdaX86AuditSection, 12> Sections;

  // 1: bundle member checksums in a fixed role order.
  using Emit = void (*)(RecordKeeper &, raw_ostream &);
  constexpr Emit Members[]{EmitFormattedXS<EmitXdaX86Features>,
      EmitFormattedXS<EmitXdaX86Predicates>, EmitFormattedXS<EmitXdaX86Selector>,
      EmitFormattedXS<EmitXdaX86Operands>, EmitFormattedXS<EmitXdaX86Matcher>,
      EmitFormattedXS<EmitXdaX86Writer>, EmitFormattedXS<EmitXdaX86Encoder>};
  for (auto Member : Members) {
    std::string Contents;
    raw_string_ostream Source(Contents);
    Member(RK, Source);
    const auto Sum = SHA256::hash(ArrayRef<uint8_t>(
        reinterpret_cast<const uint8_t *>(Contents.data()), Contents.size()));
    Sections[0].Data.insert(Sections[0].Data.end(), Sum.begin(), Sum.end());
    ++Sections[0].Count;
  }

  // 2: feature atoms and the same ordered predicate model used by XS.
  Sections[1].Count = 1;
  Predicates.Features->emitWire(Sections[1].Data);

  // 3: source identities and hardware register encodings.
  auto &Bank = Target.getRegBank();
  Sections[2].Count = Bank.getRegisters().size();
  for (const auto &R : Bank.getRegisters()) {
    var(Sections[2].Data, R.EnumValue);
    runText(Sections[2].Data, R.TheDef->getValueAsString("AsmName"));
    var(Sections[2].Data, runBits(R.TheDef, "HWEncoding"));
  }

  // 4–5: prefix context and compact decoder choices.
  Sections[3].Count = Decoder.Attributes.size();
  for (auto Context : Decoder.Attributes) var(Sections[3].Data, Context);
  Sections[4].Count = Decoder.Decisions.size();
  for (const auto &D : Decoder.Decisions) {
    for (unsigned Field : {unsigned(D.OpcodeMap), unsigned(D.Attributes), unsigned(D.Opcode),
                           unsigned(D.Type), unsigned(D.Choices.size())})
      var(Sections[4].Data, Field);
    for (auto Choice : D.Choices) var(Sections[4].Data, Choice);
  }

  // 6: the shared record and ordered logical source/type bindings.
  Sections[5].Count = Executable.size();
  for (auto UID : Executable) {
    const auto &Inst = *Instructions[UID];
    const auto *R = Inst.TheDef;
    const RecognizableInstrBase Bits(Inst);
    auto &Out = Sections[5].Data;
    var(Out, UID);
    runText(Out, R->getName());
    var(Out, Decoder.AssemblyOnly.count(UID) ? 2u : 3u);
    const auto Pred = Predicates.Known.find(UID);
    var(Out, Pred == Predicates.Known.end() ? 0 : Pred->second + 1);
    for (unsigned Field : {unsigned(Bits.Encoding), unsigned(Bits.OpMap), unsigned(Bits.Opcode),
         unsigned(Bits.Form), unsigned(Bits.OpPrefix), unsigned(Bits.OpSize), unsigned(Bits.AdSize),
         unsigned(Bits.HasREX_W), unsigned(Bits.HasVEX_4V), unsigned(Bits.HasVEX_L), unsigned(Bits.HasEVEX_K),
         unsigned(Bits.HasEVEX_KZ), unsigned(Bits.HasEVEX_B), unsigned(Bits.HasEVEX_L2),
         unsigned(Bits.EncodeRC), unsigned(Bits.CD8_Scale),
         unsigned(R->getValueAsBit("ExplicitVEXPrefix")), unsigned(R->getValueAsBit("hasREPPrefix")),
         unsigned(R->getValueAsBit("hasLockPrefix")), unsigned(R->getValueAsBit("hasNoTrackPrefix"))})
      var(Out, Field);
    const auto &Ops = Decoder.Operands[UID];
    var(Out, Ops.size());
    for (const auto &O : Ops) {
      var(Out, unsigned(O.Encoding));
      var(Out, unsigned(O.Type));
    }
    const auto Slots = xdaX86Slots(Ops);
    var(Out, Slots.size());
    for (const auto &S : Slots) {
      var(Out, S.Index);
      var(Out, unsigned(S.Field));
    }
  }

  // 7: normalized matcher classes with LLVM register members and supers.
  Sections[6].Count = Matcher.Classes.size();
  for (const auto &C : Matcher.Classes) {
    auto &Out = Sections[6].Data;
    var(Out, unsigned(C.Kind));
    var(Out, xdaX86RenderID(C.Render));
    runText(Out, C.Kind == xda::MatcherClassKind::Token ? C.ValueName : C.ClassName);
    var(Out, C.SuperClasses.size());
    for (auto Super : C.SuperClasses) var(Out, Super);
    var(Out, C.Registers.size());
    for (auto Register : C.Registers) var(Out, Register);
  }

  // 8: accepted assembler conversions from the very same lowering used by XS.
  for (const auto &R : Matcher.Rows) {
    const unsigned UID = UIDs.at(R.Result);
    raw_null_ostream Ignore;
    if (!buildXdaX86MatchProgram(Ignore, Matcher, R, *Instructions[UID], Decoder.Operands[UID]))
      continue;
    ++Sections[7].Count;
    auto &Out = Sections[7].Data;
    var(Out, UID);
    var(Out, R.Variant);
    runText(Out, R.Source->getName());
    runText(Out, R.Mnemonic);
    var(Out, R.Features.size());
    for (auto *Mode : R.Features) var(Out, xdaX86ModeID(Mode));
    const auto Default = xdaX86PointerDefault(R, *Instructions[UID], Decoder.Operands[UID]);
    var(Out, unsigned(Default.Width));
    var(Out, Default.Immediate);
    var(Out, unsigned(xdaX86CommuteRule(*Instructions[UID], R.Mnemonic, Decoder.Operands[UID])));
    var(Out, R.Classes.size());
    for (auto Class : R.Classes) var(Out, Class);
    var(Out, R.Conversion.size());
    for (const auto &C : R.Conversion) {
      var(Out, unsigned(C.Kind));
      var(Out, C.Count);
      switch (C.Kind) {
      case xda::MatcherConversionKind::Render: var(Out, C.AsmIndex); break;
      case xda::MatcherConversionKind::Tied:
        var(Out, C.Tie.CopySource.value_or(~0u));
        var(Out, C.Tie.FirstToken);
        var(Out, C.Tie.SecondToken);
        break;
      case xda::MatcherConversionKind::Immediate: var(Out, uint64_t(C.Immediate)); break;
      case xda::MatcherConversionKind::Register: var(Out, C.Register); break;
      }
    }
  }

  // 9: mnemonic aliases retain LLVM's specific-dialect and mode facts.
  Sections[8].Count = Matcher.MnemonicAliases.size();
  for (auto *A : Matcher.MnemonicAliases) {
    auto &Out = Sections[8].Data;
    const auto Variant = A->getValueAsString("AsmVariantName");
    var(Out, Variant == "att" ? 1 : Variant == "intel" ? 2 : 0);
    runText(Out, A->getValueAsString("FromMnemonic"));
    runText(Out, A->getValueAsString("ToMnemonic"));
    const auto Features = A->getValueAsListOfDefs("Predicates");
    var(Out, Features.size());
    for (auto *F : Features) var(Out, xdaX86ModeID(F));
    var(Out, 0);
  }
  const auto X87Aliases = collectXdaX86X87Aliases(Matcher, Target, Decoder);
  for (const auto &Alias : X87Aliases.Rules) {
    ++Sections[8].Count;
    auto &Out = Sections[8].Data;
    var(Out, Alias.Variant + 1);
    runText(Out, Alias.From);
    runText(Out, Alias.To);
    var(Out, 0); // These lexical aliases preserve the matcher's own mode gates.
    var(Out, Alias.Wait ? 2u : 1u);
    var(Out, Alias.Result);
    if (Alias.Wait) var(Out, X87Aliases.WaitOpcode);
  }

  // 10: bounded canonical and alias writer programs, already bound to
  // logical operands by the shared projection map.
  const auto WriterRecords = Decoder.writerRecords();
  for (unsigned Variant : {0u, 1u}) {
    const auto Writer = xda::collectWriterModel(RK, Variant, xda::WriterContents::Complete);
    auto &Out = Sections[9].Data;
    for (unsigned UID : WriterRecords) {
      const auto &Record = *Instructions[UID];
      if (Record.AsmString.empty()) continue;
      const auto Slots = xdaX86Slots(Decoder.Operands[UID]);
      bool Complete = true;
      Bytes Program;
      unsigned Count = 0;
      for (const auto &Op : Writer.Canonical.at(UID)) {
        if (Op.Kind == xda::WriterCommandKind::Statement) {
          Complete &= Op.Text == "return;";
          continue;
        }
        if (Op.Kind == xda::WriterCommandKind::Text) {
          var(Program, 0);
          runText(Program, PrinterLiteral(Op.Text));
        } else {
          if (Op.Operand >= Slots.size() || !Op.Modifier.empty()) {
            Complete = false;
            break;
          }
          raw_null_ostream Ignore;
          if (!emitXdaX86PrintCommand(Ignore, Op.Helper, Slots[Op.Operand], false)) {
            Complete = false;
            break;
          }
          var(Program, 1);
          var(Program, xdaX86PrintID(Op.Helper));
          var(Program, Op.Operand);
        }
        ++Count;
      }
      if (!Complete) continue;
      ++Sections[9].Count;
      var(Out, Variant);
      var(Out, UID);
      var(Out, 0);
      var(Out, Count);
      Out.insert(Out.end(), Program.begin(), Program.end());
    }
    for (const auto &Alias : Writer.Aliases) {
      const auto UID = UIDs.at(Alias.Result);
      if (!WriterRecords.count(UID)) continue;
      ++Sections[9].Count;
      var(Out, Variant);
      var(Out, UID);
      var(Out, 1);
      var(Out, Alias.Conditions.size());
      for (const auto &C : Alias.Conditions) {
        if (C.Kind != xda::AliasConditionKind::Immediate)
          PrintFatalError("xda x86: unsupported alias condition in bundle");
        var(Out, C.Operand);
        var(Out, uint64_t(C.Value));
      }
      var(Out, Alias.Program.size());
      for (const auto &Op : Alias.Program) {
        var(Out, unsigned(Op.Kind));
        if (Op.Kind == xda::AliasPrintKind::Text) runText(Out, Op.Text);
        else {
          var(Out, xdaX86PrintID(Op.Helper));
          var(Out, Op.Operand);
        }
      }
    }
  }

  // 11: additional decoder predicates are backed by a parser-only record
  // with the same physical fields and logical projection.
  auto DecoderAliases = Decoder.AdditionalDecodePredicates;
  DecoderAliases.insert(Decoder.ContextualPrefixes.begin(), Decoder.ContextualPrefixes.end());
  Sections[10].Count = DecoderAliases.size();
  for (const auto &[Canonical, Alias] : DecoderAliases) {
    var(Sections[10].Data, Canonical);
    var(Sections[10].Data, Alias);
  }
  Sections[11].Count = Decoder.ImmediateAliases.size();
  for (const auto &Alias : Decoder.ImmediateAliases) {
    var(Sections[11].Data, Alias.Source);
    var(Sections[11].Data, Alias.Destination);
    var(Sections[11].Data, Alias.Value);
  }

  constexpr unsigned DirectoryEntryBytes = 20;
  Bytes Payload;
  u32(Payload, Sections.size());
  u32(Payload, Instructions.size());
  unsigned Offset = 8 + DirectoryEntryBytes * Sections.size();
  for (unsigned I = 0; I < Sections.size(); ++I) {
    const auto &Section = Sections[I];
    for (auto V : {I + 1, Section.Count, unsigned(Offset), unsigned(Section.Data.size()), hash(Section.Data)})
      u32(Payload, V);
    Offset += Section.Data.size();
  }
  for (const auto &Section : Sections)
    Payload.insert(Payload.end(), Section.Data.begin(), Section.Data.end());
  if (Payload.size() + 48 > 16777216)
    PrintFatalError("xda x86: execution bundle exceeds published wire size bound");

  std::string Source;
  raw_string_ostream Records(Source);
  for (const auto &R : RK.getDefs()) Records << *R.second;
  const uint32_t RecordHash = hash(ArrayRef<uint8_t>(
      reinterpret_cast<const uint8_t *>(Source.data()), Source.size()));
  Bytes Packet{'X','D','A','E','X','E','C','2'};
  for (uint32_t Value : {2u, 3u, 2u, 0x110006u, 9u, 7u, uint32_t(Sections[5].Count),
                         uint32_t(Payload.size()), hash(Payload), RecordHash})
    u32(Packet, Value);
  Packet.insert(Packet.end(), Payload.begin(), Payload.end());
  OS.write(reinterpret_cast<const char *>(Packet.data()), Packet.size());
}

static TableGen::Emitter::Opt XdaX86PackRun("gen-xda-x86-exec-pack", EmitXdaX86BundlePack,
    "Generate the bounded X86 canonical execution audit bundle");
} // namespace

namespace {
void EmitXdaX86CanonicalRules(RecordKeeper &RK, raw_ostream &OS) {
  using State = XdaRuleState;
  CodeGenTarget Target(RK);
  if (Target.getName() != "X86")
    PrintFatalError("xda: canonical rule audit requires X86 records");
  const auto &Records = Target.getInstructionsByEnumValue();
  const XdaX86DecodeModel Decoder(Target);
  const XdaX86ExecutionPredicates Predicates(RK, Target, Decoder);
  const auto Executable = Decoder.executable();
  const auto Matcher = xda::collectMatcherModel(RK);
  const auto WriterRecords = Decoder.writerRecords();
  const auto Writers=std::array{
      xda::collectWriterModel(RK,0,xda::WriterContents::Complete),
      xda::collectWriterModel(RK,1,xda::WriterContents::Complete)};
  std::map<const Record *, unsigned> IDs;
  for (unsigned I = 0; I < Records.size(); ++I)
    IDs.emplace(Records[I]->TheDef, I);
  XdaRuleInventory Audit;
  for (unsigned UID = 0; UID < Records.size(); ++UID) {
    if (Executable.count(UID)) continue;
    const auto &I = *Records[UID];
    const auto &Def = *I.TheDef;
    const bool TargetRecord = Def.isSubClassOf("X86Inst");
    const bool ParserOnly = TargetRecord && Def.getValueAsBit("isAsmParserOnly");
    const bool Internal = !TargetRecord ||
        (!ParserOnly && (I.isPseudo || Def.getValueAsBit("isCodeGenOnly")));
    Audit.use(UID, "coverage", "record admission", "llvm/utils/TableGen/X86RecognizableInstr.cpp",
              "XdaX86DecodeModel", "isa/x86/canonical.xs",
              Internal ? State::OutOfScope : State::Missing,
              !TargetRecord ? "target-independent LLVM opcode" :
              Internal ? "internal LLVM pseudo or code generation opcode" :
              "no executable decoder decision or parser-only operand projection");
  }
  for (auto UID : Executable) {
    const auto &I = *Records[UID];
    const auto &Ops = Decoder.Operands[UID];
    const bool Known = Predicates.Known.count(UID);
    auto rule = [&](StringRef Category, StringRef Identity, StringRef Source,
                    StringRef Lowering, StringRef Consumer) {
      Audit.use(UID, Category, Identity, Source, Lowering, Consumer,
                Known ? State::Implemented : State::Partial,
                Known ? StringRef{} : "lowered field has an unresolved instruction predicate");
    };
    rule("coverage", "record admission", "llvm/utils/TableGen/X86RecognizableInstr.cpp",
         "XdaX86DecodeModel", "isa/x86/canonical.xs");
    if (Decoder.AdditionalDecodePredicates.count(UID))
      rule("decoder-mode", "matching parser-only mode predicate", "llvm/lib/Target/X86/X86InstrSSE.td",
           "XdaX86DecodeModel", "isa/x86/canonical.xs");
    if (llvm::any_of(Decoder.ImmediateAliases, [&](auto Alias) { return Alias.Source == UID; })) {
      if (Ops.size() == 1)
        rule("matcher-optimization", "typed literal intrinsic alias",
             "llvm/lib/Target/X86/X86InstrSystem.td", "XdaX86DecodeModel::collectImmediateAliases",
             "gen/x86/encoder.xs::encode_source");
      else
        rule("matcher-optimization", "implicit shift count",
             "llvm/lib/Target/X86/X86InstrShiftRotate.td", "XdaX86DecodeModel::collectImplicitShiftCounts",
             "gen/x86/encoder.xs::encode_source");
    }
    if (xdaX86BoundsEligible(I, Ops))
      rule("prefix-policy", "Intel BND control-flow prefix", "Intel SDM 253665, Volume 1 E.5.3 Table E-4",
           "xdaX86BoundsEligible", "gen/x86/selector.xs::bounds_prefix");
    if (I.TheDef->getValueAsBit("ExplicitVEXPrefix"))
      rule("encoding-constraint", "ExplicitVEXPrefix",
           "llvm/lib/Target/X86/AsmParser/X86AsmParser.cpp", "buildXdaX86MatchProgram",
           "isa/x86/match_support.xs");
    for (auto Op : Ops) {
      auto Physical = xdaX86OperandEncodingName(Op.Encoding);
      auto Value = xdaX86OperandTypeName(Op.Type);
      if (Decoder.Decodable.count(UID)) {
        rule("decoder-field", Physical, "llvm/utils/TableGen/X86RecognizableInstr.cpp",
             "emitX86ExtractOperand", "isa/x86/decode_fields.xs");
        rule("decoder-value", Value, "llvm/include/llvm/Support/X86DisassemblerDecoderCommon.h",
             "emitX86ExtractOperand", "isa/x86/decode_fields.xs");
      }
      rule("encoder-field", Physical, "llvm/lib/Target/X86/MCTargetDesc/X86MCCodeEmitter.cpp",
           "buildXdaX86Encoder", "isa/x86/encode_fields.xs");
    }
    for (auto *P : I.TheDef->getValueAsListOfDefs("Predicates")) {
      const auto Unknown = Predicates.Unknown.find(UID);
      const bool Missing = Unknown != Predicates.Unknown.end() &&
                           llvm::is_contained(Unknown->second, P->getName().str());
      Audit.use(UID, "predicate", P->getName(), "llvm/lib/Target/X86/X86InstrInfo.td",
                "XdaX86PredicateModel::lower", "features.PredicateCache.enabled",
                Missing ? State::Missing : State::Implemented,
                Missing ? "no exact getter or optimizer semantics" : "");
    }
    if (!WriterRecords.count(UID))
      continue;
    for (unsigned Variant : {0u, 1u}) {
      if (I.AsmString.empty())
        continue;
      const auto Slots = xdaX86Slots(Ops);
      const auto &Commands=Writers[Variant].Canonical.at(UID);
      raw_null_ostream DiscardAlias;
      if (emitXdaX86CompareAlias(DiscardAlias, Commands, Slots, Ops, false))
        rule("printer-alias", "printVecCompareInstr", "llvm/lib/Target/X86/MCTargetDesc/X86InstPrinterCommon.cpp",
             "emitXdaX86CompareAlias", "isa/x86/printing.xs");
      for (const auto &O : Commands) {
        if (O.Kind != xda::WriterCommandKind::Operand)
          continue;
        raw_null_ostream Ignore;
        const bool Bound = O.Operand < Slots.size() && O.Modifier.empty() &&
                           emitXdaX86PrintCommand(Ignore, O.Helper, Slots[O.Operand], false);
        Audit.use(UID, "printer", O.Helper, "llvm/utils/TableGen/AsmWriterInst.cpp",
                  "emitXdaX86PrintCommand", "isa/x86/printing.xs",
                  Bound ? State::Implemented : State::Missing,
                  Bound ? "" : "unresolved printer helper, modifier or logical slot");
      }
    }
  }
  for (const auto &R : Matcher.Rows) {
    const auto UID = IDs.at(R.Result);
    raw_null_ostream Ignore;
    const bool Bound = buildXdaX86MatchProgram(Ignore, Matcher, R, *Records[UID], Decoder.Operands[UID]);
    auto rule = [&](StringRef Category, StringRef Identity, StringRef Lowering) {
      Audit.use(UID, Category, Identity, "llvm/utils/TableGen/AsmMatcherEmitter.cpp",
                Lowering, "isa/x86/match_support.xs",
                Bound ? State::Implemented : State::Missing,
                Bound ? "" : "no exact logical matcher conversion");
    };
    for (auto CID : R.Classes) {
      const auto &C = Matcher.Classes.at(CID);
      rule("matcher-class", C.Name, "emitXdaX86MatchClass");
      if (R.Variant == 0 && C.Kind == xda::MatcherClassKind::Register && C.ClassName == "DX" &&
          C.Registers.size() == 1)
        rule("matcher-lexical-alias", "parenthesized DX port", "buildXdaX86MatchProgram");
    }
    if (xdaX86PointerDefault(R, *Records[UID], Decoder.Operands[UID]).Width != XdaX86PointerWidth::None)
      rule("matcher-default", "implicit pointer operand width", "xdaX86PointerDefault");
    if (xdaX86CommuteRule(*Records[UID], R.Mnemonic, Decoder.Operands[UID]) != XdaX86Commute::None)
      rule("matcher-optimization", "commute VEX register sources", "xdaX86CommuteRule");
    for (const auto &Conversion : R.Conversion) {
      StringRef Kind;
      switch (Conversion.Kind) {
      case xda::MatcherConversionKind::Render:
        Kind = Matcher.Classes.at(R.Classes.at(Conversion.AsmIndex)).Render;
        break;
      case xda::MatcherConversionKind::Tied: Kind = "Tied"; break;
      case xda::MatcherConversionKind::Immediate: Kind = "FixedImmediate"; break;
      case xda::MatcherConversionKind::Register: Kind = "FixedRegister"; break;
      }
      rule("matcher-conversion", Kind, "buildXdaX86MatchProgram");
    }
  }
  for (const auto &D : Decoder.Decisions) {
    constexpr StringLiteral Kinds[]{"Constant", "RegisterOrMemory", "GroupOrFullRegister",
                                    "RegisterGroup", "ExactByte"};
    const auto Kind = Kinds[unsigned(D.Type)];
    for (auto UID : D.Choices)
      if (UID)
        Audit.use(UID, "decoder-decision", Kind, "llvm/utils/TableGen/X86DisassemblerTables.cpp",
                  "EmitXdaX86Selector", "isa/x86/canonical.xs::select", State::Implemented);
  }
  for (const auto &Alias : collectXdaX86X87Aliases(Matcher, Target, Decoder).Rules)
    Audit.use(Alias.Result, "matcher-lexical-alias", Alias.Wait ? "x87 wait spelling" : "implicit x87 stack operands",
              "llvm/lib/Target/X86/AsmParser/X86AsmParser.cpp",
              "collectXdaX86X87Aliases", "gen/x86/match_rules.xs", State::Implemented);
  for (const auto &[Canonical, Alias] : Decoder.ContextualPrefixes)
    Audit.use(Alias, "decoder-prefix", "contextual HLE record", "llvm/lib/Target/X86/Disassembler/X86Disassembler.cpp",
              "XdaX86DecodeModel", "isa/x86/canonical.xs", State::Implemented);
  Audit.emit(Target.getName(), Records.size(), OS);
}

static TableGen::Emitter::Opt XdaX86CanonicalRulesRun(
    "gen-xda-x86-canonical-rules", EmitXdaX86CanonicalRules,
    "Audit canonical X86 execution rule lowering by LLVM record and consumer");
} // namespace
