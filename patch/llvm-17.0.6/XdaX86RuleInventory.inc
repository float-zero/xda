// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compare the full LLVM rule graph to the rows admitted by this backend.
void EmitXdaX86Rules(CodeGenTarget &Target,
                     const XdaCoverage &Coverage, raw_ostream &OS) {
  using State = XdaRuleState;
  const auto &Instructions = Target.getInstructionsByEnumValue();
  XdaX86DecodeModel Canonical(Target);
  XdaRuleInventory Audit;
  constexpr StringLiteral Records = "llvm/lib/Target/X86/X86InstrFormats.td";
  constexpr StringLiteral Recognizer = "llvm/utils/TableGen/X86RecognizableInstr.cpp";
  constexpr StringLiteral Decider = "llvm/utils/TableGen/X86DisassemblerTables.cpp";
  constexpr StringLiteral OperandRules = "llvm/include/llvm/Support/X86DisassemblerDecoderCommon.h";
  constexpr StringLiteral Printer = "llvm/utils/TableGen/AsmWriterEmitter.cpp";
  constexpr StringLiteral Matcher = "llvm/utils/TableGen/AsmMatcherEmitter.cpp";
  constexpr StringLiteral Encoder = "llvm/lib/Target/X86/MCTargetDesc/X86MCCodeEmitter.cpp";

  for (unsigned ID = 0; ID < Instructions.size(); ++ID) {
    const auto &I = *Instructions[ID];
    const auto &R = *I.TheDef;
    if (!R.isSubClassOf("X86Inst"))
      continue;
    const bool ParserOnly = R.getValueAsBit("isAsmParserOnly");
    const bool Internal = !ParserOnly && (I.isPseudo || R.getValueAsBit("isCodeGenOnly"));
    const bool Exported = Coverage[ID].Rows != 0;
    const auto Result = [&] {
      if (Exported)
        return State::Implemented;
      return Internal ? State::OutOfScope : State::Missing;
    }();
    const StringRef Reason = Exported ? StringRef() :
        (Internal ? "internal code generation record" : "execution row is not admitted");
    auto RecordRule = [&](StringRef Category, StringRef Field, StringRef Source,
                          StringRef Lowerer, StringRef Consumer) {
      if (const auto *Value = R.getValue(Field)) {
        if (const auto *Bit = dyn_cast<BitInit>(Value->getValue()); Bit && !Bit->getValue())
          return;
        Audit.use(ID, Category, (Field + "=" + Value->getValue()->getAsString()).str(),
                  Source, Lowerer, Consumer, Result, Reason);
      }
    };
    RecordRule("encoding-family", "OpEnc", Records, "EmitXdaExecImpl",
               "isa/x86/context.xs");
    RecordRule("form", "Form", Records, "EmitXdaExecImpl",
               "isa/x86/machine.xs");
    RecordRule("opcode-map", "OpMap", Records, "EmitXdaExecImpl",
               "XdaX86NativeEmitter.inc");
    RecordRule("mandatory-prefix", "OpPrefix", Records, "lowerX86PrefixPolicies",
               "isa/x86/machine.xs");
    RecordRule("operand-size", "OpSize", Records, "EmitXdaExecImpl",
               "isa/x86/machine.xs");
    RecordRule("address-size", "AdSize", Records, "EmitXdaExecImpl",
               "isa/x86/machine.xs");
    for (StringRef Field : {"hasVEX_W", "hasVEX_L", "hasEVEX_L2", "hasEVEX_K",
                            "hasEVEX_Z", "hasEVEX_B", "EVEX_CD8", "hasVEX_4V"})
      RecordRule("vector-prefix", Field, Encoder, "EmitXdaExecImpl",
                 "isa/x86/context.xs");
    for (const auto *Predicate : R.getValueAsListOfDefs("Predicates")) {
      const auto &Unknown = Coverage[ID].UnknownPredicates;
      const auto Available = Exported ||
          (Coverage[ID].Stage > XdaCoverageStage::Predicate &&
           !llvm::is_contained(Unknown, Predicate->getName().str()));
      Audit.use(ID, "predicate", Predicate->getName(), "llvm/lib/Target/X86/X86InstrInfo.td",
                "XdaFeatures.resolve", "features.PredicateCache.enabled",
                Available ? State::Implemented : Result,
                Available ? StringRef() : Reason);
    }
    for (const auto &O : I.Operands) {
      Audit.use(ID, "operand-record", O.Rec->getName(), Records, "EmitXdaExecImpl",
                "isa/x86/context.xs", Result, Reason);
      if (!O.PrinterMethodName.empty())
        Audit.use(ID, "printer", O.PrinterMethodName, Printer, "LowerExecPrinter",
                  "core/render.xs", Result, Reason);
      if (const auto *Class = O.Rec->getValue("ParserMatchClass"))
        Audit.use(ID, "matcher-class", Class->getValue()->getAsString(), Matcher,
                  "LowerExecPrinter", "isa/x86/context.xs",
                  Exported ? State::Partial : Result,
                  Exported ? "exported parser does not use the normalized LLVM matcher class" : Reason);
      for (const auto &EncoderMethod : O.EncoderMethodNames)
        if (!EncoderMethod.empty())
          Audit.use(ID, "encoder-helper", EncoderMethod, Encoder, "", "",
                    Internal ? State::OutOfScope : State::Missing,
                    Internal ? "internal code generation record" : "custom helper needs exact lowering");
    }
    for (const auto &O : Canonical.Operands[ID]) {
      Audit.use(ID, "decoder-field", xdaX86OperandEncodingName(O.Encoding),
                Recognizer, "XdaX86DecodeModel", "",
                State::Missing, "normalized LLVM operand source is not used by generated execution");
      Audit.use(ID, "decoder-value", xdaX86OperandTypeName(O.Type), OperandRules,
                "XdaX86DecodeModel", "", State::Missing,
                "normalized LLVM operand type is not used by generated execution");
    }
  }

  for (const auto &D : Canonical.Decisions) {
    StringRef Kind;
    switch (D.Type) {
#define ENUM_ENTRY(Name) case X86Disassembler::Name: Kind = #Name; break;
      MODRMTYPES
#undef ENUM_ENTRY
    case X86Disassembler::MODRM_max:
      llvm_unreachable("invalid X86 ModRM decision type");
    }
    for (unsigned ID : D.Choices)
      if (ID)
        Audit.use(ID, "decoder-decision", Kind, Decider, "XdaX86DecodeModel",
                  "", State::Missing, "canonical LLVM decisions are not used by generated execution");
  }
  Audit.emit(Target.getName(), Instructions.size(), OS);
}
