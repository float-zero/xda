// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Build-time inventory. Exported rows are not proof of successful ISA validation.
enum class XdaCoverageStage {
  Pseudo, ParserOnly, OperandCount, Predicate, Mode, RecordKind, Encoding,
  Form, Prefix, OperandLowering, Printer, Exported, LegacyBridge, NoRuntime
};
StringRef CoverageStageName(XdaCoverageStage Stage) {
  switch (Stage) {
  case XdaCoverageStage::Pseudo: return "pseudo";
  case XdaCoverageStage::ParserOnly: return "parser-only";
  case XdaCoverageStage::OperandCount: return "operand-count";
  case XdaCoverageStage::Predicate: return "predicate";
  case XdaCoverageStage::Mode: return "mode";
  case XdaCoverageStage::RecordKind: return "record-kind";
  case XdaCoverageStage::Encoding: return "encoding";
  case XdaCoverageStage::Form: return "form";
  case XdaCoverageStage::Prefix: return "prefix";
  case XdaCoverageStage::OperandLowering: return "operand-lowering";
  case XdaCoverageStage::Printer: return "printer";
  case XdaCoverageStage::Exported: return "exported-unverified";
  case XdaCoverageStage::LegacyBridge: return "legacy-bridge-unverified";
  case XdaCoverageStage::NoRuntime: return "no-runtime";
  }
  llvm_unreachable("invalid coverage stage");
}
struct XdaCoverageEntry {
  XdaCoverageStage Stage = XdaCoverageStage::OperandLowering;
  unsigned Rows = 0;
  std::vector<std::string> UnknownPredicates;
};
using XdaCoverage = std::vector<XdaCoverageEntry>;
void EmitCoverage(RecordKeeper &RK, CodeGenTarget &Target, const XdaCoverage &Entries,
                  raw_ostream &OS) {
  const auto &Insts = Target.getInstructionsByEnumValue();
  if (Insts.size() != Entries.size()) PrintFatalError("xda: coverage inventory mismatch");
  json::OStream J(OS, 2);
  J.object([&] {
    J.attribute("schema", 1);
    J.attribute("llvm", "17.0.6");
    J.attribute("target", Target.getName());
    J.attribute("meaning", "lowering disposition, not decode/format/assemble validation");
    J.attributeArray("instructions", [&] {
      for (unsigned ID = 0; ID < Insts.size(); ++ID) {
        const auto &I = *Insts[ID]; auto *R = I.TheDef;
        J.object([&] {
          J.attribute("id", ID); J.attribute("name", R->getName());
          J.attribute("asm", I.AsmString);
          J.attribute("stage", CoverageStageName(Entries[ID].Stage));
          J.attribute("rows", Entries[ID].Rows);
          J.attribute("codegen_only", R->getValueAsBit("isCodeGenOnly"));
          J.attributeArray("unknown_predicates", [&] {
            for (const auto &P : Entries[ID].UnknownPredicates) J.value(P);
          });
          J.attributeArray("predicates", [&] {
            for (auto *P : R->getValueAsListOfDefs("Predicates")) J.value(P->getName());
          });
          J.attributeArray("operands", [&] {
            for (const auto &O : I.Operands) J.object([&] {
              J.attribute("name", O.Name); J.attribute("record", O.Rec->getName());
              J.attribute("mc_index", O.MIOperandNo); J.attribute("mc_count", O.MINumOperands);
              J.attribute("printer", O.PrinterMethodName);
              if (O.Rec->getValue("DecoderMethod"))
                J.attribute("decoder", O.Rec->getValueAsString("DecoderMethod"));
            });
          });
        });
      }
    });
    J.attributeArray("aliases", [&] {
      for (auto *A : RK.getAllDerivedDefinitions("InstAlias")) J.object([&] {
        J.attribute("name", A->getName());
        J.attribute("asm", A->getValueAsString("AsmString"));
        auto *Result = A->getValueAsDag("ResultInst");
        auto *Base = dyn_cast<DefInit>(Result->getOperator());
        if (!Base) PrintFatalError("xda: invalid alias instruction reference");
        J.attribute("instruction", Base->getDef()->getName());
        J.attribute("stage", "alias-unverified");
      });
    });
  });
  OS << '\n';
}
