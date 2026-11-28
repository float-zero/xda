// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Read the canonical LLVM 17 X86 decoder decisions directly from CodeGen.
namespace {
struct XdaX86DecodeModel {
  using Map = X86Disassembler::OpcodeType;
  using Context = X86Disassembler::InstructionContext;
  using UID = X86Disassembler::InstrUID;
  using DecisionType = X86Disassembler::ModRMDecisionType;

  struct Decision {
    Map OpcodeMap;
    Context Attributes;
    uint8_t Opcode;
    DecisionType Type;
    std::vector<UID> Choices;
  };

  struct Operand {
    X86Disassembler::OperandEncoding Encoding;
    X86Disassembler::OperandType Type;
  };
  struct ImmediateAlias {
    unsigned Source, Destination, Value;
  };

  std::vector<Context> Attributes;
  std::vector<Decision> Decisions;
  std::vector<std::vector<Operand>> Operands;
  std::set<unsigned> Decodable;
  std::set<unsigned> AssemblyOnly;
  std::map<unsigned, unsigned> AdditionalDecodePredicates;
  std::map<unsigned, unsigned> ContextualPrefixes;
  std::vector<ImmediateAlias> ImmediateAliases;

  explicit XdaX86DecodeModel(CodeGenTarget &Target) {
    using namespace X86Disassembler;
    const auto &Records = Target.getInstructionsByEnumValue();
    if (Records.size() > std::numeric_limits<UID>::max())
      PrintFatalError("xda x86: LLVM decoder instruction ID exceeds its ABI");
    DisassemblerTables Tables;
    for (unsigned ID = 0; ID < Records.size(); ++ID) {
      RecognizableInstr::processInstr(Tables, *Records[ID], ID);
      RecognizableInstr::collectParserOnlyOperands(Tables, *Records[ID], ID);
    }
    if (Tables.hasConflicts())
      PrintFatalError("xda x86: LLVM primary decoder conflict");

    Tables.visitContexts([&](unsigned Index, Context Value) {
      if (Index != Attributes.size())
        PrintFatalError("xda x86: decoder attributes are not ordered");
      Attributes.push_back(Value);
    });
    Operands.resize(Records.size());
    for (unsigned ID = 0; ID < Records.size(); ++ID) {
      if (const auto *Specifier = Tables.lookupSpecifier(ID)) {
        if (Records[ID]->TheDef->getValueAsBit("isAsmParserOnly"))
          AssemblyOnly.insert(ID);
        for (const auto &Op : Specifier->operands) {
          if (!Op.encoding && !Op.type)
            break;
          if (Op.encoding >= ENCODING_max || Op.type >= TYPE_max)
            PrintFatalError("xda x86: invalid LLVM decoder operand");
          Operands[ID].push_back({OperandEncoding(Op.encoding), OperandType(Op.type)});
        }
      }
    }
    Tables.visitDecisions([&](Map OpcodeMap, Context Attributes, uint8_t Opcode,
                              DecisionType Type, const ModRMDecision &Raw) {
      Decision D{OpcodeMap, Attributes, Opcode, Type, {}};
      auto Add = [&](unsigned Index) {
        const UID Choice = Raw.instructionIDs[Index];
        if (Choice >= Records.size())
          PrintFatalError("xda x86: decoder choice is out of bounds");
        if (Choice)
          Decodable.insert(Choice);
        D.Choices.push_back(Choice);
      };
      switch (Type) {
      case MODRM_ONEENTRY:
        Add(0);
        break;
      case MODRM_SPLITRM:
        Add(0);
        Add(0xc0);
        break;
      case MODRM_SPLITREG:
      case MODRM_SPLITMISC:
        for (unsigned Index = 0; Index < 64; Index += 8)
          Add(Index);
        for (unsigned Index = 0xc0; Index < 256;
             Index += Type == MODRM_SPLITREG ? 8 : 1)
          Add(Index);
        break;
      case MODRM_FULL:
        for (unsigned Index = 0; Index < 256; ++Index)
          Add(Index);
        break;
      }
      Decisions.push_back(std::move(D));
    });

    // LLVM may admit only one of two identical VEX encodings to its decode
    // table when their implicit register widths differ by mode. Keep LLVM's
    // canonical result ID and use the parser sibling's exact ISA predicate
    // for the additional mode only after proving the encoding/slot contract.
    auto predicates = [&](unsigned ID) {
      const auto R = Records[ID]->TheDef->getValueAsListOfDefs("Predicates");
      return std::set<Record *>(R.begin(), R.end());
    };
    for (unsigned Alias : AssemblyOnly) {
      const auto &From = *Records[Alias];
      const RecognizableInstrBase Bits(From);
      if (Bits.Form == X86Local::PrefixByte && Operands[Alias].empty()) {
        for (unsigned Canonical : Decodable) {
          const auto *Base = Records[Canonical]->TheDef;
          if (Base->getValueInit("TSFlags") != From.TheDef->getValueInit("TSFlags") ||
              predicates(Canonical) != predicates(Alias) || !Operands[Canonical].empty())
            continue;
          if (!ContextualPrefixes.emplace(Canonical, Alias).second)
            PrintFatalError("xda x86: ambiguous contextual prefix alias");
        }
      }
      if (Bits.Encoding != X86Local::VEX) continue;
      const auto Required = predicates(Alias);
      const auto &A = Operands[Alias];
      for (unsigned Canonical : Decodable) {
        const auto &To = *Records[Canonical];
        if (From.AsmString != To.AsmString ||
            From.TheDef->getValueInit("TSFlags") != To.TheDef->getValueInit("TSFlags") ||
            From.TheDef->getValueAsListOfDefs("Defs") != To.TheDef->getValueAsListOfDefs("Defs"))
          continue;
        const auto Uses = From.TheDef->getValueAsListOfDefs("Uses");
        const auto CanonicalUses = To.TheDef->getValueAsListOfDefs("Uses");
        if (Uses.empty() || Uses == CanonicalUses || Uses.size() != CanonicalUses.size() ||
            !std::equal(Uses.begin(), Uses.end(), CanonicalUses.begin(),
                         [](const Record *X, const Record *Y) {
                           return X->getValueInit("HWEncoding") == Y->getValueInit("HWEncoding");
                         }))
          continue;
        auto ModePredicates = predicates(Canonical);
        if (ModePredicates.size() != Required.size() + 1 ||
            !llvm::any_of(ModePredicates, [](const Record *R) { return R->getName() == "In64BitMode"; }))
          continue;
        if (!llvm::all_of(Required, [&](Record *R) { return ModePredicates.count(R); }))
          continue;
        const auto &B = Operands[Canonical];
        if (A.size() != B.size() ||
            !std::equal(A.begin(), A.end(), B.begin(),
                        [](const Operand &X, const Operand &Y) {
                          return X.Encoding == Y.Encoding && X.Type == Y.Type;
                        }))
          continue;
        if (!AdditionalDecodePredicates.emplace(Canonical, Alias).second)
          PrintFatalError("xda x86: ambiguous mode-specific decoder sibling");
      }
    }
    collectImmediateAliases(Records);
    collectImplicitShiftCounts(Records);
  }

  void collectImmediateAliases(ArrayRef<const CodeGenInstruction *> Records) {
    using namespace X86Disassembler;
    // I8 intrinsic calls with a typed literal can also have a dedicated
    // one-byte form. Bind the short form to its operand-taking peer through
    // the exact LLVM intrinsic DAG rather than through instruction names.
    using Pair = std::pair<unsigned, unsigned>;
    std::map<const Init *, unsigned> Variable;
    std::map<const Init *, std::vector<Pair>> Constants;
    for (unsigned ID : Decodable) {
      const auto &I = *Records[ID];
      const auto &R = *I.TheDef;
      const RecognizableInstrBase B(I);
      if (B.Form != X86Local::RawFrm || B.Encoding || B.OpMap || B.OpPrefix ||
          B.OpSize || B.AdSize || B.HasREX_W ||
          R.getValueAsBit("hasREPPrefix") || R.getValueAsBit("hasLockPrefix") ||
          R.getValueAsBit("hasNoTrackPrefix"))
        continue;
      const auto *Pattern = R.getValueAsListInit("Pattern");
      if (Pattern->size() != 1) continue;
      const auto *D = dyn_cast<DagInit>(Pattern->getElement(0));
      if (!D || D->getNumArgs() != 1) continue;
      const auto *Operator = dyn_cast<DefInit>(D->getOperator());
      if (!Operator || !Operator->getDef()->isSubClassOf("Intrinsic")) continue;
      if (Operands[ID].size() == 1 && Operands[ID].front().Encoding == ENCODING_IB &&
          (Operands[ID].front().Type == TYPE_IMM || Operands[ID].front().Type == TYPE_UIMM8) &&
          I.Operands.size() == 1 && D->getArgNameStr(0) == I.Operands[0].Name) {
        // Competing dynamic forms need an independent priority rule.
        if (!Variable.emplace(Operator, ID).second)
          Variable[Operator] = 0;
      } else if (Operands[ID].empty()) {
        const auto *Value = dyn_cast<DagInit>(D->getArg(0));
        const auto *Type = Value ? dyn_cast<DefInit>(Value->getOperator()) : nullptr;
        const auto *Literal = Value && Value->getNumArgs() == 1 ? dyn_cast<IntInit>(Value->getArg(0)) : nullptr;
        if (Type && Type->getDef()->getName() == "i8" && Literal &&
            Literal->getValue() >= 0 && Literal->getValue() <= 255)
          Constants[Operator].emplace_back(ID, Literal->getValue());
      }
    }
    const auto same = [&](unsigned A, unsigned B, StringRef Field) {
      return Records[A]->TheDef->getValueAsListOfDefs(Field) ==
             Records[B]->TheDef->getValueAsListOfDefs(Field);
    };
    for (const auto &[Op, Source] : Variable) {
      if (Source == 0) continue;
      std::set<unsigned> Seen;
      for (const auto &[Destination, Value] : Constants[Op]) {
        if (!same(Source, Destination, "Predicates") || !same(Source, Destination, "Defs") ||
            !same(Source, Destination, "Uses"))
          continue;
        if (!Seen.insert(Value).second)
          PrintFatalError("xda x86: duplicate constant immediate alias");
        ImmediateAliases.push_back({Source, Destination, Value});
      }
    }
  }

  void collectImplicitShiftCounts(ArrayRef<const CodeGenInstruction *> Records) {
    using namespace X86Disassembler;
    // Legacy group 2 encodes an explicit imm8 at C0/C1 and an implicit
    // count of one at D0/D1. Discover peers from the physical encoding and
    // retained TableGen operand classes, constraints and predicates.
    std::vector<unsigned> Sources, Destinations;
    for (unsigned ID : Decodable) {
      const RecognizableInstrBase B(*Records[ID]);
      if (B.Encoding || B.OpMap ||
          !((B.Form >= X86Local::MRM0r && B.Form <= X86Local::MRM7r) ||
            (B.Form >= X86Local::MRM0m && B.Form <= X86Local::MRM7m)))
        continue;
      if ((B.Opcode & 0xfe) == 0xc0 && Operands[ID].size() >= 2 &&
          Operands[ID].back().Encoding == ENCODING_IB &&
          Operands[ID].back().Type == TYPE_UIMM8)
        Sources.push_back(ID);
      if ((B.Opcode & 0xfe) == 0xd0)
        Destinations.push_back(ID);
    }
    for (unsigned Source : Sources) {
      const auto &A = *Records[Source];
      const RecognizableInstrBase From(A);
      const auto &Full = Operands[Source];
      unsigned Peer = 0;
      for (unsigned Destination : Destinations) {
        const auto &B = *Records[Destination];
        const RecognizableInstrBase To(B);
        const auto &Short = Operands[Destination];
        if (To.Opcode != From.Opcode + 0x10 || To.Form != From.Form ||
            To.OpPrefix != From.OpPrefix || To.OpSize != From.OpSize ||
            To.AdSize != From.AdSize || To.HasREX_W != From.HasREX_W ||
            A.Operands.size() != B.Operands.size() + 1 ||
            Full.size() != Short.size() + 1 ||
            StringRef(A.AsmString).split('	').first !=
                StringRef(B.AsmString).split('	').first)
          continue;
        const auto same = [&](StringRef Field) {
          return A.TheDef->getValueInit(Field) == B.TheDef->getValueInit(Field);
        };
        if (!same("Predicates") || !same("Defs") || !same("Uses") ||
            !same("Constraints") || !same("hasLockPrefix") || !same("hasREPPrefix") ||
            !same("hasNoTrackPrefix"))
          continue;
        if (!std::equal(Short.begin(), Short.end(), Full.begin(),
                        [](const Operand &L, const Operand &R) {
                          return L.Encoding == R.Encoding && L.Type == R.Type;
                        }))
          continue;
        bool SameClasses = true;
        for (unsigned Index = 0; Index < B.Operands.size(); ++Index)
          SameClasses &= A.Operands[Index].Rec == B.Operands[Index].Rec;
        if (!SameClasses) continue;
        if (Peer) PrintFatalError("xda x86: ambiguous implicit shift count form");
        Peer = Destination;
      }
      if (Peer) ImmediateAliases.push_back({Source, Peer, 1});
    }
    llvm::sort(ImmediateAliases, [](const auto &A, const auto &B) {
      return std::tie(A.Source, A.Value) < std::tie(B.Source, B.Value);
    });
  }

  std::set<unsigned> executable() const {
    auto Result = Decodable;
    Result.insert(AssemblyOnly.begin(), AssemblyOnly.end());
    return Result;
  }
  std::set<unsigned> writerRecords() const {
    auto Result = Decodable;
    for (const auto &[Canonical, Alias] : ContextualPrefixes)
      Result.insert(Alias);
    return Result;
  }
};
} // namespace

namespace {
StringRef xdaX86OperandEncodingName(X86Disassembler::OperandEncoding Value) {
  using namespace X86Disassembler;
  switch (Value) {
#define ENUM_ENTRY(Name, Description) case Name: return #Name;
    ENCODINGS
#undef ENUM_ENTRY
  case ENCODING_max:
    break;
  }
  llvm_unreachable("invalid X86 operand encoding");
}

StringRef xdaX86OperandTypeName(X86Disassembler::OperandType Value) {
  using namespace X86Disassembler;
  switch (Value) {
#define ENUM_ENTRY(Name, Description) case Name: return #Name;
    TYPES
#undef ENUM_ENTRY
  case TYPE_max:
    break;
  }
  llvm_unreachable("invalid X86 operand type");
}
} // namespace

namespace {
enum class XdaX86SlotField { Whole, Base, Scale, Index, Displacement, Segment };
struct XdaX86Slot {
  unsigned Index;
  XdaX86SlotField Field;
};
using XdaX86Slots = std::vector<XdaX86Slot>;

unsigned xdaX86TiedSource(ArrayRef<XdaX86DecodeModel::Operand> Ops, unsigned Slot) {
  using namespace X86Disassembler;
  unsigned Hops = 0;
  while (Slot < Ops.size() && Ops[Slot].Encoding == ENCODING_DUP) {
    if (++Hops >= Ops.size() || Ops[Slot].Type < TYPE_DUP0 || Ops[Slot].Type > TYPE_DUP4)
      PrintFatalError("xda x86: cyclic or invalid tied operand");
    Slot = Ops[Slot].Type - TYPE_DUP0;
  }
  if (Slot >= Ops.size())
    PrintFatalError("xda x86: invalid tied operand source");
  return Slot;
}

XdaX86Slots xdaX86Slots(ArrayRef<XdaX86DecodeModel::Operand> Ops) {
  using namespace X86Disassembler;
  using Field = XdaX86SlotField;
  XdaX86Slots Result;
  for (unsigned I = 0; I < Ops.size(); ++I) {
    const auto &O = Ops[xdaX86TiedSource(Ops, I)];
    switch (O.Type) {
    case TYPE_M:
    case TYPE_MSIB:
    case TYPE_MVSIBX:
    case TYPE_MVSIBY:
    case TYPE_MVSIBZ:
      for (auto Part : {Field::Base, Field::Scale, Field::Index, Field::Displacement,
                        Field::Segment})
        Result.push_back({I, Part});
      break;
    case TYPE_MOFFS:
      Result.push_back({I, Field::Displacement});
      Result.push_back({I, Field::Segment});
      break;
    case TYPE_SRCIDX:
      Result.push_back({I, Field::Base});
      Result.push_back({I, Field::Segment});
      break;
    case TYPE_DSTIDX:
      Result.push_back({I, Field::Base});
      break;
    default:
      Result.push_back({I, Field::Whole});
      break;
    }
  }
  return Result;
}
} // namespace
