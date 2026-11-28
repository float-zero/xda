// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Inventory the full fixed-encoding rule graph before any execution filter.
// RecordKeeper strings here are audit data and never enter generated XS.
#include "XdaFixedDecoderGraph.inc"
#include "XdaArmNumericCoverage.inc"
namespace {
void fixedAuditField(json::OStream &J, const Record &R, StringRef Name) {
  const auto *Value = R.getValue(Name);
  if (!Value) return;
  if (const auto *String = dyn_cast<StringInit>(Value->getValue())) {
    if (!String->getValue().empty()) J.attribute(Name, String->getValue());
  } else {
    J.attribute(Name, Value->getValue()->getAsString());
  }
}

void fixedAuditFields(json::OStream &J, const Record &R, ArrayRef<StringRef> Names) {
  for (StringRef Name : Names) fixedAuditField(J, R, Name);
}

void fixedAuditOperand(const Record &R, std::map<StringRef, const Record *> &Records) {
  if (!Records.emplace(R.getName(), &R).second) return;
  if (const auto *MC = R.getValue("MIOperandInfo"))
    if (const auto *Dag = dyn_cast<DagInit>(MC->getValue()))
      for (const auto *Part : Dag->getArgs())
        if (const auto *Operand = dyn_cast<DefInit>(Part))
          fixedAuditOperand(*Operand->getDef(), Records);
  if (const auto *RC = R.getValue("RegClass"))
    if (const auto *Class = dyn_cast<DefInit>(RC->getValue()))
      fixedAuditOperand(*Class->getDef(), Records);
}

void EmitXdaFixedRules(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  if (Target.getName() != "ARM" && Target.getName() != "RISCV")
    PrintFatalError("xda fixed-rule inventory supports ARM and RISCV");
  const auto &Instructions = Target.getInstructionsByEnumValue();
  const auto Decoder = xda::collectDecoderModel(RK, Target.getName());
  std::map<StringRef, const Record *> OperandRecords, Predicates;
  json::OStream J(OS, 2);
  J.object([&] {
    J.attribute("llvm", "17.0.6");
    J.attribute("target", Target.getName());
    J.attribute("decoder_operand_program_count", Decoder.Programs.size());
    J.attribute("decoder_predicate_count", Decoder.PredicateEncodings.size());
    if (Target.getName()=="RISCV") {
      J.attributeArray("decoder_predicates", [&] {
        for (unsigned Index=0; Index<Decoder.PredicateEncodings.size(); ++Index) {
          const auto *Encoding=Decoder.PredicateEncodings[Index];
          J.object([&] {
            J.attribute("index", Index);
            J.attribute("encoding", Encoding->getName());
            J.attributeArray("terms", [&] {
              for (const auto *Predicate : Encoding->getValueAsListOfDefs("Predicates")) {
                const bool Declared = Predicate->getValue("AssemblerMatcherPredicate");
                const auto *Condition = Predicate->getValue("AssemblerCondDag");
                const bool HasDag = Condition && isa<DagInit>(Condition->getValue());
                J.object([&] {
                  J.attribute("record", Predicate->getName());
                  J.attribute("lowering", Declared && HasDag ? "decoder-conjunct" :
                              !Declared ? "selection-only" : "unknown");
                  fixedAuditFields(J, *Predicate, {"CondString", "AssemblerMatcherPredicate",
                                                  "AssemblerCondDag"});
                });
              }
            });
          });
        }
      });
    }
    J.attributeArray("decoder_tables", [&] {
      for (const auto &Table : Decoder.Tables) {
        auto Graph = xdaFixedDecoderGraph(Table, Decoder.PredicateEncodings.size(),
                                          Decoder.Programs.size(), Instructions.size());
        J.object([&] {
          J.attribute("namespace", Table.Namespace);
          J.attribute("width", Table.Width);
          J.attribute("nodes", Graph.size());
          if (Target.getName()=="RISCV") {
            J.attributeArray("predicate_sites", [&] {
              for (unsigned Index=0; Index<Graph.size(); ++Index) {
                const auto &Node=Graph[Index];
                const auto *Check=std::get_if<XdaFixedCheckPredicate>(&Node.Decision);
                if (!Check) continue;
                J.object([&] {
                  J.attribute("node", Index);
                  J.attribute("predicate", Check->Index);
                  if (Node.Next) J.attribute("pass", *Node.Next);
                  if (Node.Miss) J.attribute("fail", *Node.Miss);
                });
              }
            });
          }
        });
      }
    });
    J.attributeArray("instructions", [&] {
      for (unsigned ID = 0; ID < Instructions.size(); ++ID) {
        const auto &I = *Instructions[ID];
        const Record &R = *I.TheDef;
        J.object([&] {
          J.attribute("id", ID);
          J.attribute("name", R.getName());
          if (Target.getName()=="ARM" && isArmPublicNumeric(I)) {
            if (armRequiresWindowsEnvironment(R))
              J.attribute("arm_assembly_environment","compiler_windows");
            const auto UserList=armUserListWriteback(I);
            if (UserList==ArmUserListWriteback::StoreReserved)
              J.attribute("arm_assembly_disposition","reserved_user_store_writeback");
            if (UserList==ArmUserListWriteback::LoadRequiresPC)
              J.attribute("arm_assembly_disposition","user_load_writeback_requires_pc");
            if (UserList!=ArmUserListWriteback::Ordinary)
              J.attribute("arm_assembly_constraint_source","ARMAsmParser::validateInstruction");
          }
          fixedAuditFields(J, R, {"AsmString", "AsmVariantName", "Size", "DecoderNamespace",
                                  "DecoderMethod", "EncoderMethod", "PostEncoderMethod",
                                  "hasCompleteDecoder", "EncodingInfos", "Inst",
                                  "Constraints", "DisableEncoding", "SoftFail",
                                  "AsmMatchConverter", "UseNamedOperandTable",
                                  "HasPositionOrder", "Uses", "Defs",
                                  "isPseudo", "isAsmParserOnly", "isCodeGenOnly"});
          J.attributeArray("predicates", [&] {
            for (const auto *P : R.getValueAsListOfDefs("Predicates")) {
              Predicates.emplace(P->getName(), P);
              J.value(P->getName());
            }
          });
          J.attributeArray("operands", [&] {
            for (const auto &O : I.Operands) {
              fixedAuditOperand(*O.Rec, OperandRecords);
              J.object([&] {
                J.attribute("name", O.Name);
                J.attribute("record", O.Rec->getName());
                J.attribute("mc_index", O.MIOperandNo);
                J.attribute("mc_count", O.MINumOperands);
                J.attribute("printer", O.PrinterMethodName);
                J.attributeArray("encoders", [&] {
                  for (const auto &Encoder : O.EncoderMethodNames) J.value(Encoder);
                });
                J.attributeArray("suboperands", [&] {
                  for (const auto &Sub : O.SubOpNames) J.value(Sub);
                });
                J.attributeArray("constraints", [&] {
                  for (const auto &Constraint : O.Constraints) J.object([&] {
                    if (Constraint.isTied()) J.attribute("tied_to", Constraint.getTiedOperand());
                    else if (Constraint.isEarlyClobber()) J.attribute("early_clobber", true);
                  });
                });
              });
            }
          });
        });
      }
    });
    J.attributeArray("aliases", [&] {
      for (const auto *Alias : RK.getAllDerivedDefinitions("InstAlias")) {
        J.object([&] {
          J.attribute("name", Alias->getName());
          fixedAuditFields(J, *Alias, {"AsmString", "ResultInst", "EmitPriority", "AsmVariantName",
                                      "UseInstAsmMatchConverter", "Predicates"});
          if (Alias->getValue("Predicates"))
            for (const auto *P : Alias->getValueAsListOfDefs("Predicates"))
              Predicates.emplace(P->getName(), P);
        });
      }
    });
    J.attributeArray("additional_encodings", [&] {
      for (const auto *Variant : RK.getAllDerivedDefinitions("AdditionalEncoding")) J.object([&] {
        J.attribute("name", Variant->getName());
        fixedAuditFields(J, *Variant, {"AliasOf", "Inst", "Size", "DecoderNamespace",
                                       "DecoderMethod", "hasCompleteDecoder", "SoftFail",
                                       "Predicates"});
        for (const auto *P : Variant->getValueAsListOfDefs("Predicates"))
          Predicates.emplace(P->getName(), P);
      });
    });
    J.attributeArray("hardware_encoding_modes", [&] {
      for (const auto *Mode : RK.getAllDerivedDefinitions("HwMode")) J.object([&] {
        J.attribute("name", Mode->getName());
        fixedAuditFields(J, *Mode, {"Features", "Predicates"});
      });
      for (const auto *Variant : RK.getAllDerivedDefinitions("EncodingByHwMode")) J.object([&] {
        J.attribute("name", Variant->getName());
        fixedAuditFields(J, *Variant, {"Modes", "Objects"});
      });
    });
    J.attributeArray("compression", [&] {
      for (const auto *Pattern : RK.getAllDerivedDefinitions("CompressPat")) J.object([&] {
        J.attribute("name", Pattern->getName());
        fixedAuditFields(J, *Pattern, {"Input", "Output", "Predicates", "isCompressOnly"});
        for (const auto *P : Pattern->getValueAsListOfDefs("Predicates"))
          Predicates.emplace(P->getName(), P);
      });
    });
    J.attributeArray("pseudo_expansions", [&] {
      for (const auto *Pseudo : RK.getAllDerivedDefinitions("PseudoInstExpansion")) J.object([&] {
        J.attribute("name", Pseudo->getName());
        fixedAuditField(J, *Pseudo, "ResultInst");
      });
    });
    J.attributeArray("operands", [&] {
      for (const auto &[Name, Record] : OperandRecords) J.object([&] {
        J.attribute("name", Name);
        fixedAuditFields(J, *Record, {"DecoderMethod", "EncoderMethod", "PrintMethod",
                                      "ParserMatchClass", "MIOperandInfo", "RegClass",
                                      "OperandType", "DefaultOps", "hasCompleteDecoder"});
      });
    });
    auto &Registers = Target.getRegBank();
    J.attributeArray("registers", [&] {
      for (const auto &Reg : Registers.getRegisters()) J.object([&] {
        J.attribute("name", Reg.getName());
        fixedAuditFields(J, *Reg.TheDef, {"HWEncoding", "AsmName", "AltNames",
                                         "SubRegs", "SubRegIndices", "Aliases"});
      });
    });
    J.attributeArray("register_classes", [&] {
      for (const auto &Class : Registers.getRegClasses()) J.object([&] {
        J.attribute("name", Class.getName());
        J.attributeArray("members", [&] {
          for (const auto *Member : Class.getOrder()) J.value(Member->getName());
        });
      });
    });
    J.attributeArray("parser_classes", [&] {
      for (const auto *Class : RK.getAllDerivedDefinitions("AsmOperandClass")) J.object([&] {
        J.attribute("name", Class->getName());
        fixedAuditFields(J, *Class, {"Name", "SuperClasses", "PredicateMethod", "ParserMethod",
                                     "RenderMethod", "DefaultMethod", "IsOptional",
                                     "DiagnosticType", "DiagnosticString"});
      });
    });
    J.attributeArray("predicates", [&] {
      for (const auto &[Name, Record] : Predicates) J.object([&] {
        J.attribute("name", Name);
        fixedAuditFields(J, *Record, {"CondString", "AssemblerCondDag",
                                      "AssemblerMatcherPredicate", "RecomputePerFunction"});
      });
    });
    J.attributeArray("features", [&] {
      for (const auto *Feature : RK.getAllDerivedDefinitions("SubtargetFeature")) J.object([&] {
        J.attribute("name", Feature->getName());
        fixedAuditFields(J, *Feature, {"Name", "FieldName", "Value", "Implies"});
      });
    });
  });
  OS << '\n';
}
} // namespace

static TableGen::Emitter::Opt FixedRulesAudit("gen-xda-fixed-rules", EmitXdaFixedRules,
                                             "Audit all fixed ARM/RISC-V rule references");
