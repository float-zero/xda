// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#include "XdaTableGenHooks.h"
#include "XdaArmNumericCoverage.inc"
#include <tuple>

namespace {
void EmitAcceptanceInventory(RecordKeeper &Records, raw_ostream &OS) {
  CodeGenTarget Target(Records);
  const auto &Instructions = Target.getInstructionsByEnumValue();
  const bool X86 = Target.getName() == "X86";
  const auto Matcher = xda::collectMatcherModel(Records);
  std::map<const Record *, unsigned> IDs;
  std::map<const Record *, std::vector<const xda::MatcherRow *>> Matchers;
  std::map<const Record *, std::set<unsigned>> Writers;
  std::set<const Record *> PublicResults;
  using EncodingKey = std::tuple<int64_t, std::string, std::vector<std::string>>;
  auto Form = [&](const CodeGenInstruction &Instruction) -> StringRef {
    if (!X86 || Instruction.Namespace != Target.getName()) return {};
    return Instruction.TheDef->getValueAsDef("Form")->getName();
  };
  std::map<Record *, std::string> OperandKeys;
  auto OperandKey = [&](Record *Operand) -> const std::string & {
    auto [At, Added] = OperandKeys.try_emplace(Operand);
    if (!Added) return At->second;
    raw_string_ostream Signature(At->second);
    if (Operand->isSubClassOf("RegisterClass")) {
      // TableGen value types differ between scalar and vector register classes.
      // The actual MC identities and hardware register encodings may coincide.
      std::vector<unsigned> Members;
      for (const auto *Reg : Target.getRegBank().getRegClass(Operand)->getMembers())
        Members.push_back(Reg->EnumValue);
      llvm::sort(Members);
      Signature << "register-class";
      for (unsigned ID : Members) Signature << ":" << ID;
    } else if (Operand->isSubClassOf("X86MemOperand")) {
      // Keep every machine operand and the target parser, encoder and printer
      // contracts. The scalar SelectionDAG value type is not an MC operand.
      Signature << "memory";
      for (StringRef Field : {"MIOperandInfo", "OperandType", "ParserMatchClass",
                              "EncoderMethod", "DecoderMethod", "PrintMethod",
                              "MCOperandPredicate"}) {
        Signature << ";" << Field << "=";
        if (const auto *Value = Operand->getValue(Field))
          Signature << Value->getValue()->getAsString();
      }
    } else {
      Signature << "record:" << Operand->getName();
    }
    return At->second;
  };
  auto OperandListKey = [&](const DagInit *List) {
    std::string Signature;
    raw_string_ostream Out(Signature);
    Out << List->getOperator()->getAsString();
    for (unsigned I = 0; I < List->getNumArgs(); ++I) {
      Out << ";" << List->getArgNameStr(I) << "=";
      if (const auto *Def = dyn_cast<DefInit>(List->getArg(I)))
        Out << OperandKey(Def->getDef());
      else
        Out << List->getArg(I)->getAsString();
    }
    return Signature;
  };
  auto Key = [&](const CodeGenInstruction &Instruction) -> std::optional<EncodingKey> {
    if (Instruction.AsmString.empty()) return std::nullopt;
    const auto *R = Instruction.TheDef;
    if (X86) {
      if (Form(Instruction).empty() || Form(Instruction) == "Pseudo" ||
          Form(Instruction) == "PrefixByte" || R->getValueAsBit("ForceDisassemble"))
        return std::nullopt;
      const auto *Flags = R->getValueAsBitsInit("TSFlags");
      for (unsigned I = 0; I < Flags->getNumBits(); ++I)
        if (!isa<BitInit>(Flags->getBit(I))) return std::nullopt;
      std::vector<std::string> Fields;
      for (StringRef Field : {"TSFlags", "Uses", "Defs", "Predicates", "Constraints"})
        Fields.push_back(R->getValueInit(Field)->getAsString());
      for (StringRef Field : {"InOperandList", "OutOperandList"})
        Fields.push_back(OperandListKey(R->getValueAsDag(Field)));
      return EncodingKey{R->getValueAsInt("Size"), Instruction.AsmString, std::move(Fields)};
    }
    const auto *Bits = R->getValue("Inst");
    if (!Bits || !isa<BitsInit>(Bits->getValue())) return std::nullopt;
    return EncodingKey{R->getValueAsInt("Size"), Instruction.AsmString,
                       {Bits->getValue()->getAsString()}};
  };
  auto Directive = [&](const CodeGenInstruction &Instruction) {
    return Instruction.Namespace == Target.getName() &&
           StringRef(Instruction.AsmString).ltrim().startswith(".");
  };
  std::map<EncodingKey, std::vector<unsigned>> CanonicalEncodings;
  for (unsigned ID = 0; ID < Instructions.size(); ++ID) {
    const auto &Instruction = *Instructions[ID];
    IDs.emplace(Instruction.TheDef, ID);
    if (Instruction.Namespace == Target.getName() &&
        !Instruction.isPseudo && !Instruction.isCodeGenOnly &&
        !Instruction.TheDef->getValueAsBit("isAsmParserOnly") && !Directive(Instruction))
      if (const auto Encoding = Key(Instruction))
        CanonicalEncodings[*Encoding].push_back(ID);
  }
  for (const auto &Row : Matcher.Rows) {
    Matchers[Row.Source].push_back(&Row);
    PublicResults.insert(Row.Result);
  }
  const auto WriterCount =
      Target.getTargetRecord()->getValueAsListOfDefs("AssemblyWriters").size();
  for (unsigned Variant = 0; Variant < WriterCount; ++Variant)
    for (const auto &Alias : xda::collectWriterModel(Records, Variant).Aliases)
      Writers[Alias.Source].insert(Variant);

  const auto ArmCodeGenCandidates = [&](const CodeGenInstruction &Source) {
    std::vector<unsigned> Results;
    if (Target.getName() != "ARM" || Source.Namespace != "ARM")
      return Results;
    const auto &R = *Source.TheDef;
    const auto *Field = R.getValue("Inst");
    const auto *Bits = Field ? dyn_cast<BitsInit>(Field->getValue()) : nullptr;
    const auto Size = R.getValueAsInt("Size");
    if (!Bits || (Size != 2 && Size != 4))
      return Results;
    // CodeEmitterGen initializes unset bits to zero and each operand deposits
    // only its declared bits. Preserve every public decoder pattern which
    // covers this narrower compiler-generated bit family.
    for (const auto *Candidate : Instructions) {
      const auto &C = *Candidate->TheDef;
      if (Candidate->Namespace != "ARM" || Candidate->isPseudo ||
          Candidate->isCodeGenOnly || !PublicResults.count(&C) ||
          C.getValueAsBit("isAsmParserOnly") || C.getValueAsInt("Size") != Size ||
          C.getValueAsString("DecoderNamespace") != R.getValueAsString("DecoderNamespace"))
        continue;
      const auto *Other = C.getValueAsBitsInit("Inst");
      if (Other->getNumBits() != Bits->getNumBits())
        continue;
      bool Covers = true;
      for (unsigned I = 0; I < Bits->getNumBits(); ++I) {
        const auto *Required = dyn_cast<BitInit>(Other->getBit(I));
        if (!Required) continue;
        const auto *Provided = Bits->getBit(I);
        const auto *Known = dyn_cast<BitInit>(Provided);
        if (Known ? Known->getValue() != Required->getValue()
                  : (!isa<UnsetInit>(Provided) || Required->getValue())) {
          Covers = false;
          break;
        }
      }
      if (Covers)
        Results.push_back(IDs.at(&C));
    }
    return Results;
  };

  const auto ArmUnencodedCodeGen = [&](const CodeGenInstruction &Instruction) {
    if (Target.getName() != "ARM" || Instruction.Namespace != "ARM" ||
        !Instruction.isCodeGenOnly || !Instruction.AsmString.empty() ||
        Matchers.count(Instruction.TheDef))
      return false;
    const auto *Field = Instruction.TheDef->getValue("Inst");
    const auto *Bits = Field ? dyn_cast<BitsInit>(Field->getValue()) : nullptr;
    if (!Bits)
      return false;
    for (unsigned I = 0; I < Bits->getNumBits(); ++I)
      if (!isa<UnsetInit>(Bits->getBit(I)))
        return false;
    return true;
  };

  json::OStream J(OS, 2);
  auto MatchRows = [&](const Record *Source) {
    J.attributeArray("matcher", [&] {
      const auto It = Matchers.find(Source);
      if (It == Matchers.end())
        return;
      for (const auto *Row : It->second) J.object([&] {
        J.attribute("variant", Row->Variant);
        J.attribute("syntax", Row->Asm);
        J.attribute("result", IDs.at(Row->Result));
        J.attributeArray("features", [&] {
          for (const auto *Feature : Row->Features)
            J.value(Feature->getName());
        });
      });
    });
  };
  auto Reference = [&](StringRef Field, const Record *Result) {
    const auto It = IDs.find(Result);
    if (It == IDs.end())
      PrintFatalError("xda acceptance: unknown instruction reference");
    J.attribute(Field, It->second);
  };
  J.object([&] {
    J.attribute("schema", 1);
    J.attribute("llvm", "17.0.6");
    J.attribute("target", Target.getName());
    J.attributeArray("instructions", [&] {
      for (const auto *Instruction : Instructions) J.object([&] {
        const auto *Def = Instruction->TheDef;
        const bool Parser = Def->getValueAsBit("isAsmParserOnly");
        // Parser-only relaxation records may be synthesized by the assembler
        // without accepting any direct source spelling.
        const bool Visible = PublicResults.count(Def) ||
                             (Parser && !Instruction->AsmString.empty());
        const bool Pseudo = Instruction->isPseudo;
        const bool CodeGen = Instruction->isCodeGenOnly;
        const bool UnencodedArm = !Visible && ArmUnencodedCodeGen(*Instruction);
        const std::vector<unsigned> *Equivalent = nullptr;
        if (CodeGen && !Pseudo && !Parser && (!X86 || !Visible) &&
            Instruction->Namespace == Target.getName())
          if (const auto Encoding = Key(*Instruction)) {
            const auto It = CanonicalEncodings.find(*Encoding);
            if (It != CanonicalEncodings.end())
              Equivalent = &It->second;
          }
        const auto ArmCandidates = CodeGen && !Visible && !UnencodedArm && !Pseudo && !Parser
            ? ArmCodeGenCandidates(*Instruction) : std::vector<unsigned>();
        if (!ArmCandidates.empty())
          Equivalent = &ArmCandidates;
        StringRef Scope = "unclassified";
        const auto EncodingForm = Form(*Instruction);
        if (Directive(*Instruction))
          Scope = "public-directive";
        else if (EncodingForm == "PrefixByte" && Visible)
          Scope = "public-prefix";
        else if ((Pseudo || Parser) && Visible)
          Scope = "public-pseudo";
        else if (UnencodedArm || (CodeGen && (Pseudo || (EncodingForm == "Pseudo" &&
                 !Visible && !Def->getValueAsBit("ForceDisassemble")))))
          Scope = "internal-pseudo";
        else if (Equivalent)
          Scope = "codegen-encoding";
        else if (X86 && !EncodingForm.empty() && !Pseudo && !Parser && !Visible &&
                 Def->getValueAsBit("ForceDisassemble"))
          Scope = "decoder-record";
        else if (X86 && !EncodingForm.empty() && !Pseudo && !Parser && !Visible &&
                 CodeGen && !Def->getValueAsBit("ForceDisassemble"))
          Scope = "codegen-lowering";
        else if (!Pseudo && Instruction->Namespace == Target.getName())
          Scope = "physical";
        J.attribute("id", IDs.at(Def));
        J.attribute("name", Def->getName());
        J.attribute("namespace", Instruction->Namespace);
        J.attribute("scope", Scope);
        if (UnencodedArm) {
          J.attribute("has_encoding_bits", false);
          J.attribute("assembler_visible", false);
          J.attribute("scope_reason", "codegen-only record has no spelling or encoding bits");
        }
        J.attribute("pseudo", Pseudo);
        J.attribute("codegen_only", CodeGen);
        J.attribute("parser_only", Parser);
        J.attribute("syntax", Instruction->AsmString);
        if (const auto Operand = riscvObjectOperand(*Instruction); !Operand.empty())
          J.attributeObject("object_assembly", [&] {
            J.attributeArray("operands", [&] { J.value(Operand); });
          });
        if (Scope == "physical" && Instruction->Namespace == "ARM") {
          if (armUserListWriteback(*Instruction) == ArmUserListWriteback::StoreReserved)
            J.attribute("numeric_assembly_rejection", "system-store-writeback");
          else if (armRequiresWindowsEnvironment(*Def))
            J.attribute("numeric_assembly_rejection", "compiler-environment");
          if (llvm::any_of(Instruction->Operands, [](const auto &Operand) {
                return llvm::is_contained(Operand.EncoderMethodNames, "getAdrLabelOpValue");
              }))
            J.attribute("canonical_address_decode", true);
        }
        if (!EncodingForm.empty()) {
          J.attribute("x86_form", EncodingForm);
          J.attribute("force_decode", Def->getValueAsBit("ForceDisassemble"));
          J.attribute("assembler_visible", Visible);
        }
        if (Scope == "codegen-encoding")
          J.attributeArray("canonical_candidates", [&] {
            for (unsigned Candidate : *Equivalent)
              J.value(Candidate);
          });
        if (Def->isSubClassOf("PseudoInstExpansion"))
          J.attribute("expansion", Def->getValueAsDag("ResultInst")->getAsString());
        MatchRows(Def);
      });
    });
    J.attributeArray("aliases", [&] {
      for (const auto *Alias : Records.getAllDerivedDefinitions("InstAlias"))
        J.object([&] {
          J.attribute("name", Alias->getName());
          J.attribute("kind", "instruction");
          J.attribute("syntax", Alias->getValueAsString("AsmString"));
          J.attribute("variant", Alias->getValueAsString("AsmVariantName"));
          J.attribute("emit_priority", Alias->getValueAsInt("EmitPriority"));
          const auto *Result = dyn_cast<DefInit>(Alias->getValueAsDag("ResultInst")->getOperator());
          if (!Result)
            PrintFatalError("xda acceptance: alias result is not an instruction");
          Reference("result", Result->getDef());
          MatchRows(Alias);
          J.attributeArray("writers", [&] {
            const auto It = Writers.find(Alias);
            if (It != Writers.end())
              for (unsigned Variant : It->second)
                J.value(Variant);
          });
        });
      for (const auto *Alias : Matcher.MnemonicAliases) J.object([&] {
        J.attribute("name", Alias->getName());
        J.attribute("kind", "mnemonic");
        J.attribute("syntax", Alias->getValueAsString("FromMnemonic"));
        J.attribute("result_mnemonic", Alias->getValueAsString("ToMnemonic"));
        J.attribute("variant", Alias->getValueAsString("AsmVariantName"));
        J.attributeArray("features", [&] {
          for (const auto *Predicate : Alias->getValueAsListOfDefs("Predicates"))
            J.value(Predicate->getName());
        });
      });
    });
    J.attributeArray("additional_encodings", [&] {
      for (const auto *Encoding : Records.getAllDerivedDefinitions("AdditionalEncoding"))
        J.object([&] {
          J.attribute("name", Encoding->getName());
          Reference("result", Encoding->getValueAsDef("AliasOf"));
          J.attribute("namespace", Encoding->getValueAsString("DecoderNamespace"));
        });
    });
  });
  OS << '\n';
}

static TableGen::Emitter::Opt AcceptanceInventory(
    "gen-xda-acceptance-inventory", EmitAcceptanceInventory,
    "Inventory target instruction, pseudo, alias and encoding acceptance obligations");
}
