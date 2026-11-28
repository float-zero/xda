// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compile LLVM's canonical writer operations and normalized alias priorities
// to direct XS call sites. Each program must lower completely.
#include "XdaRiscVFixedWriter.inc"
#include "XdaArmBranchAddress.inc"
#include "XdaRiscVAliasPredicate.inc"
#include "XdaArmFixedWriter.inc"
#include "XdaArmScalarPrinter.inc"
#include "XdaArmPreferredWriter.inc"

namespace {
class XdaFixedWriter {
  struct PrintProgram {
    std::string Body;
    unsigned Required = 0;
  };

  CodeGenTarget &Target;
  XdaFeatures &Features;
  const bool ARM;
  raw_ostream &OS;
  std::map<const Record *, unsigned> RegisterClasses;
  std::map<std::string, unsigned> Programs;

  unsigned regID(const Record *R) {
    return R? Target.getRegBank().getReg(const_cast<Record *>(R))->EnumValue : 0;
  }

  unsigned registerClass(const Record *R) {
    auto [At, New] = RegisterClasses.try_emplace(R, RegisterClasses.size());
    if (!New) return At->second;
    const auto *Class = Target.getRegBank().getRegClass(R);
    std::map<unsigned,uint32_t> Banks;
    for (const auto *Member : Class->getOrder()) {
      unsigned Reg = regID(Member);
      Banks[Reg / 32] |= 1u << (Reg % 32);
    }
    OS << "func reg_class" << At->second << "(reg:USize):Bool {\nmatch reg / 32u do {\n";
    for (const auto &[Bank,Mask] : Banks)
      OS << Bank << "u => { (" << Mask << "u & (1u << (reg % 32u))) != 0u },\n";
    OS << "_ => { false },\n}\n};\n";
    return At->second;
  }

  static std::string operand(unsigned Index) { return utostr(Index) + "u"; }

  std::optional<std::string> condition(const xda::AliasCondition &C, unsigned Count) {
    if (C.Operand>=Count) return {};
    const auto Slot = operand(C.Operand);
    const auto Value = "mi.val(" + Slot + ")";
    const auto IsReg = "mi.is_reg(" + Slot + ")";
    const auto Register = "mi.reg(" + Slot + ")";
    switch (C.Kind) {
    case xda::AliasConditionKind::RegisterClass:
      return IsReg + " and reg_class" + utostr(registerClass(C.Constraint)) + "(" + Register + ")";
    case xda::AliasConditionKind::TiedRegister: {
      if (C.Value<0 || uint64_t(C.Value)>=Count) return {};
      const auto Other = operand(C.Value);
      return IsReg + " and mi.is_reg(" + Other + ") and " + Register + " == mi.reg(" + Other + ")";
    }
    case xda::AliasConditionKind::Immediate:
      return "mi.is_imm(" + Slot + ") and " + Value + " == " +
             utostr(static_cast<uint64_t>(C.Value)) + "u64";
    case xda::AliasConditionKind::Register:
      return IsReg + " and " + Register + " == " + utostr(regID(C.Constraint)) + "u";
    case xda::AliasConditionKind::Target:
      if (!ARM) {
        const unsigned RV64=fixedRequireFeature(Features,C.Constraint->getRecords(),"Feature64Bit");
        auto Rule=lowerRiscVAliasPredicate(*C.Constraint,Value,RV64);
        if (Rule) return "mi.is_imm("+Slot+") and ("+*Rule+")";
      }
      return {};
    }
    llvm_unreachable("invalid LLVM alias condition");
  }

  static void literal(raw_ostream &Out, std::string Text) {
    std::replace(Text.begin(), Text.end(), '\t', ' ');
    Out << "out.push_str(";
    xsText(Out, Text);
    Out << "[..]);\n";
  }

  std::optional<std::pair<std::string,unsigned>> lowerPrint(const CodeGenInstruction &I,
                                                          StringRef Method, bool /*PCRel*/,
                                                          unsigned Index, bool /*Alias*/=false) {
    const auto Slot = operand(Index);
    if (ARM && Method=="printOperand") {
      if (const auto Branch=fixedArmBranchSlot(I,Index))
        return {{"print_branch(out, t, mi, "+Slot+", options.mode, options.address, op.Source."+Branch->Source.str()+");\n",1}};
    }
    const auto Plain="print_plain(out, t, mi, "+Slot+(ARM?")":", options.numeric)");
    if (Method=="printOperand" || (!ARM && Method=="printBranchOperand"))
      return {{Plain+";\n",1}};
    if (!ARM && Method=="printFenceArg")
      return {{"common_render.fence(out, mi.val(" + Slot + "));\n", 1}};
    if (!ARM && Method=="printFRMArg") {
      std::string Code = "out.push_str(\", \"); out.push_str(rounding.text(mi.val(" + Slot + ") as USize)[..]);";
      Code = "if not preferred or mi.val(" + Slot + ") != 7u64 then { " + Code + " };";
      return {{Code+"\n", 1}};
    }
    if (!ARM && Method=="printVMaskReg")
      return {{"if mi.reg(" + Slot + ") != 0u then { out.push_str(\", \"); "+Plain+
                "; out.push_str(\".t\"); };\n",1}};
    if (!ARM && Method=="printVTypeI")
      return {{"print_vtype(out, mi.val(" + Slot + ") as USize);\n", 1}};
    if (!ARM && Method=="printCSRSystemRegister")
      return {{"print_csr(out, predicates, mi.val(" + Slot + ") as USize);\n", 1}};
    if (!ARM && Method=="printFPImmOperand")
      return {{"out.push_str(floatimmediate_from_id(mi.val(" + Slot + ") as USize).name()[..]);\n", 1}};
    if (!ARM && Method=="printRlist")
      return {{"print_rlist(out, mi.val(" + Slot + ") as USize);\n", 1}};
    if (!ARM && Method=="printSpimm")
      return {{"print_spimm(out, predicates, mi, " + Slot + ", " +
               (I.mayStore ? "true" : "false") + ");\n", 1}};
    if (!ARM && Method=="printZeroOffsetMemOp")
      return {{"out.push_str(\"(\"); "+Plain+"; out.push_str(\")\");\n",1}};
    if (ARM && (Method=="printSORegImmOperand" || Method=="printT2SOOperand"))
      return {{"print_arm_shifter(out, t, mi, " + Slot + ", false);\n", 2}};
    if (ARM && Method=="printSORegRegOperand")
      return {{"print_arm_shifter(out, t, mi, " + Slot + ", true);\n", 3}};
    if (ARM && Method=="printPredicateOperand")
      return {{"print_arm_condition(out, mi.val(" + Slot + ") as USize, false, false);\n", 2}};
    if (ARM && (Method=="printMandatoryPredicateOperand" ||
                Method=="printMandatoryRestrictedPredicateOperand" ||
                Method=="printMandatoryInvertedPredicateOperand")) {
      auto Value="(mi.val("+Slot+") as USize)";
      if (Method=="printMandatoryInvertedPredicateOperand") Value="("+Value+" ^ 1u)";
      return {{"print_arm_condition(out, "+Value+", true, "+
               (Method=="printMandatoryRestrictedPredicateOperand"?"true":"false")+");\n",1}};
    }
    if (ARM && (Method=="printThumbITMask" || Method=="printVPTMask"))
      return {{"out.push_str(predicatemask_from_id(mi.val("+Slot+") as USize).name()[..]);\n",1}};
    if (ARM && Method=="printVPTPredicateOperand")
      return {{"out.push_str(vectorpredicate_from_id(mi.val("+Slot+") as USize).name()[..]);\n",1}};
    if (ARM && Method=="printSBitModifierOperand")
      return {{"if mi.reg(" + Slot + ") != 0u then { out.push_str(\"s\"); };\n", 1}};
    if (ARM) {
      auto *PC = fixedRegisterRecord(Target, "PC");
      if (!PC) PrintFatalError("xda ARM writer: missing PC register");
      if (auto Printed=lowerArmScalarPrinter(I,Method,Index,PC->EnumValue)) return Printed;
      return lowerArmAddressPrinter(Method, Slot, PC->EnumValue);
    }
    return {};
  }

  void header(RecordKeeper &RK) {
    OS << "# GENERATED by LLVM 17.0.6 -gen-xda-fixed-alias-writer. Do not edit.\n"
       << "import { U64 } from \"builtins\";\n"
       << "import numbers from \"../../core/number_format\";\n"
       << "import model from \"../../core/mc\";\n"
       << "import tables from \"../../core/exec\";\n"
       << "import features from \"../../core/features\";\n"
       << "import local_features from \"./features\";\n"
       << "import op from \"../../core/operand\";\n"
       << "import strbuf from \"std/strbuf\";\n"
       << "import common_render from \"../../core/render\";\n"
       << "import asm from \"../../core/asm\";\n"
       << "import rounding from \"../../core/rounding\";\n";
    if (!ARM) {
      OS << "import operand_tokens from \"../../isa/riscv/matcher_tokens\";\n"
         << "import compression from \"./fixed_compression\";\n";
      EmitRiscVPrinterHelpers(Target,Features,RK,OS);
    }
    if (ARM) {
      OS << "import arm_imm from \"../../isa/arm/immediate\";\n"
         << "import branch from \"../../isa/arm/branch\";\n";
      EmitArmAddressPrinterHelpers(Target,OS);
      EmitArmScalarPrinterHelpers(RK,Features,OS);
      std::vector<std::string> Names, Symbols;
      for (unsigned C = 0; C <= static_cast<unsigned>(ArmCondition::AL); ++C) {
        auto Text = armConditionName(static_cast<ArmCondition>(C));
        Names.push_back(Text.str());
        Symbols.push_back(Text.empty() ? "AL" : Text.upper());
      }
      Names.push_back("<und>");
      Symbols.push_back("Undefined");
      emitNamedEnum(OS, "Condition", Names, "", &Symbols);
      Names[unsigned(ArmCondition::AL)]=armConditionAlias(ArmCondition::AL).str();
      emitNamedEnum(OS, "MandatoryCondition", Names, "", &Symbols);
      Names[unsigned(ArmCondition::HS)]=armConditionAlias(ArmCondition::HS).str();
      emitNamedEnum(OS, "RestrictedCondition", Names, "", &Symbols);
      OS << "func print_arm_condition(out:strbuf.StrBuf, raw:USize, mandatory:Bool, restricted:Bool) {\n"
         << "if restricted then { out.push_str(restrictedcondition_from_id(raw).name()[..]); return; };\n"
         << "if mandatory then { out.push_str(mandatorycondition_from_id(raw).name()[..]); return; };\n"
         << "out.push_str(condition_from_id(raw).name()[..]);\n};\n";
      Names.clear();
      Symbols.clear();
      for (unsigned Mask=0;Mask<16;++Mask) {
        std::string Text;
        for (unsigned At=3;Mask && At>unsigned(llvm::countr_zero(Mask));--At)
          Text.push_back((Mask & (1u<<At))?'e':'t');
        Names.push_back(Text);
        Symbols.push_back("Mask"+utostr(Mask));
      }
      emitNamedEnum(OS, "PredicateMask", Names, "", &Symbols);
      const std::vector<std::string> VPTNames{"","t","e"}, VPTSymbols{"Unconditional","Then","Else"};
      emitNamedEnum(OS,"VectorPredicate",VPTNames,"",&VPTSymbols);
      OS << "func arm_shift_name(raw:USize):Str {\nmatch raw do {\n";
      for (auto Kind : {ARM_AM::lsl,ARM_AM::lsr,ARM_AM::asr,ARM_AM::ror})
        OS << unsigned(Kind) << "u => { local_features.arm_shift_kind_from_bits("
           << ARM_AM::getShiftOpcEncoding(Kind) << "u).name() },\n";
      OS << unsigned(ARM_AM::rrx) << "u => { local_features.arm_rrx() },\n"
         << "_ => { assert(false, 49); Str(\"\") },\n}\n};\n";
      OS << "func print_arm_shifter(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, slot:USize, by_register:Bool) {\n"
         << "print_plain(out, t, mi, slot);\n"
         << "let packed = mi.val(slot + (if by_register then { 2u } else { 1u })) as USize;\n"
         << "let raw = packed & 7u; let amount = packed >> 3u;\n"
         << "if not by_register and (raw == " << unsigned(ARM_AM::no_shift)
         << "u or (raw == " << unsigned(ARM_AM::lsl) << "u and amount == 0u)) then { return; };\n"
         << "out.push_str(\", \"); out.push_str(arm_shift_name(raw)[..]);\n"
         << "if raw == " << unsigned(ARM_AM::rrx) << "u then { return; };\n"
         << "if by_register then { out.push_str(\" \"); print_plain(out, t, mi, slot + 1u); }"
            " else { out.push_str(\" #\"); out.push_usize(if amount == 0u then { 32u } else { amount }); };\n};\n";
    }
    if (ARM)
      OS << "class PrintOptions { preferred:Bool, mode:branch.AddressMode, address:U64 };\n"
         << "func print_branch(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, slot:USize, mode:branch.AddressMode, address:U64, source:op.Source) {\n"
         << "if mode == branch.AddressMode.Absolute and mi.is_imm(slot) then {\n"
         << "out.push_str(\"0x\"); numbers.write_hex(out, branch.destination(source,address,mi.val(slot)));\n"
         << "} else { print_plain(out, t, mi, slot); };\n};\n";
    else OS << "class PrintOptions { preferred:Bool, numeric:Bool };\n";
    OS << "func print_plain(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, slot:USize"
       << (ARM?"":", numeric:Bool") << ") {\n"
       << "match mi.operands[slot] do {\n"
       << "op.Value.Register(reg) => { let name = "
       << (ARM?"t.names.get(reg)":"if numeric then { riscvnumericregister_from_id(reg).name() } else { riscvabiregister_from_id(reg).name() }")
       << "; out.push_str(name[..]); },\n"
       << "op.Value.Immediate(value) => {\n";
    if (ARM) OS << "out.push_str(\"#\");\n";
    OS << "numbers.write_signed(out, value.bits);\n"
       << "},\n_ => { assert(false, 49); },\n}\n};\n";
  }

  unsigned program(PrintProgram P) {
    auto [At, New] = Programs.try_emplace(std::move(P.Body), Programs.size());
    if (New)
      OS << "func print_program" << At->second
         << "(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache, options:PrintOptions) {\n"
         << "let preferred = options.preferred;\n" << At->first << "};\n";
    return At->second;
  }

public:
  XdaFixedWriter(CodeGenTarget &Target, XdaFeatures &Features, raw_ostream &OS)
      : Target(Target), Features(Features), ARM(Target.getName()=="ARM"), OS(OS) {}

  void emit(RecordKeeper &RK) {
    header(RK);
    const auto &Instructions = Target.getInstructionsByEnumValue();
    std::map<const Record *, unsigned> IDs;
    for (unsigned I=0; I<Instructions.size(); ++I) IDs.emplace(Instructions[I]->TheDef,I);
    struct CanonicalRow { unsigned Opcode, Program, Required; };
    std::vector<CanonicalRow> Canonical;
    std::set<unsigned> Lowered;
    const auto WriterModel = xda::collectWriterModel(RK, xda::WriterContents::Complete);
    for (unsigned Opcode=0; Opcode<Instructions.size(); ++Opcode) {
      const auto &Instruction = *Instructions[Opcode];
      if (Instruction.AsmString.empty() || Instruction.isPseudo) continue;
      PrintProgram P;
      raw_string_ostream Body(P.Body);
      bool Complete = true;
      for (const auto &Cmd : WriterModel.Canonical.at(Opcode)) {
        if (Cmd.Kind==xda::WriterCommandKind::Text)
          literal(Body, PrinterLiteral(Cmd.Text));
        else if (Cmd.Kind==xda::WriterCommandKind::Operand) {
          if (!Cmd.Modifier.empty()) { Complete=false; break; }
          auto Printer = lowerPrint(Instruction, Cmd.Helper, Cmd.PCRel, Cmd.Operand);
          if (!Printer) { Complete=false; break; }
          Body << Printer->first;
          P.Required = std::max(P.Required, Cmd.Operand + Printer->second);
        } else if (Cmd.Text!="return;") {
          Complete=false;
          break;
        }
      }
      if (!Complete || P.Body.empty()) continue;
      unsigned Required = P.Required;
      Canonical.push_back({Opcode,program(std::move(P)),Required});
      if (ARM) Lowered.insert(Opcode);
    }

    if (ARM) {
      requireArmNumericCoverage(Target,Lowered,ArmNumericStage::CanonicalPrinter);
      EmitArmPreferredAliases(RK,Target,OS);
    }
    std::map<unsigned,std::vector<unsigned>> AliasChoices;
    unsigned AliasID = 0;
    for (const auto &Alias : WriterModel.Aliases) {
      const auto &Instruction=*Instructions[IDs.at(Alias.Result)];
      PrintProgram P;
      std::string Requirements;
      raw_string_ostream Out(P.Body), Guards(Requirements);
      Guards << "mi.used == " << Alias.OperandCount << "u";
      bool Complete = true;
      for (const auto *Feature : Alias.Features) {
        auto Gate = Features.lower(Feature);
        if (Gate.size()!=1) { Complete=false; break; }
        Guards << " and predicates.enabled(" << Gate.front() << "u)";
      }
      if (!Complete) continue;
      for (const auto &Rule : Alias.Conditions) {
        auto Constraint = condition(Rule, Alias.OperandCount);
        if (!Constraint) { Complete=false; break; }
        Guards << " and (" << *Constraint << ")";
      }
      if (!Complete) continue;
      for (const auto &Cmd : Alias.Program) {
        if (Cmd.Kind==xda::AliasPrintKind::Text) {
          literal(Out, PrinterLiteral(Cmd.Text));
          continue;
        }
        auto Printer = lowerPrint(Instruction, Cmd.Helper, Cmd.PCRel, Cmd.Operand, true);
        if (!Printer || Cmd.Operand + Printer->second > Alias.OperandCount) { Complete=false; break; }
        Out << Printer->first;
      }
      if (!Complete || P.Body.empty()) continue;
      unsigned Print = program(std::move(P));
      OS << "func alias" << AliasID
         << "(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache, options:PrintOptions):Bool {\n"
         << "if not (" << Guards.str() << ") then { return false; };\n"
         << "print_program" << Print << "(out, t, mi, predicates, options); true\n};\n";
      AliasChoices[IDs.at(Alias.Result)].push_back(AliasID++);
    }

    std::vector<std::pair<unsigned,std::vector<unsigned>>> Entries(AliasChoices.begin(),AliasChoices.end());
    constexpr unsigned Chunk = 64;
    for (unsigned Start=0; Start<Entries.size(); Start+=Chunk) {
      OS << "func alias_group" << Start
         << "(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache, options:PrintOptions):Bool {\n"
         << "match mi.opcode do {\n";
      for (unsigned Index=Start; Index<Entries.size() && Index<Start+Chunk; ++Index) {
        const auto &[Opcode,Choices] = Entries[Index];
        OS << Opcode << "u => {\n";
        for (unsigned Choice : Choices)
          OS << "if alias" << Choice << "(out, t, mi, predicates, options) then { return true; };\n";
        OS << "false\n},\n";
      }
      OS << "_ => { false },\n}\n};\n";
    }
    for (unsigned Start=0; Start<Canonical.size(); Start+=Chunk) {
      OS << "func canonical_group" << Start
         << "(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache, options:PrintOptions):Bool {\nmatch mi.opcode do {\n";
      for (unsigned Index=Start; Index<Canonical.size() && Index<Start+Chunk; ++Index) {
        const auto &[Opcode,Program,Required] = Canonical[Index];
        OS << Opcode << "u => { if mi.used < " << Required
           << "u then { return false; }; print_program" << Program
           << "(out, t, mi, predicates, options); true },\n";
      }
      OS << "_ => { false },\n}\n};\n";
    }
    Features.emitCache(OS, ARM ? "ModeThumb" : "");
    OS << "func format_canonical_options(t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache, options:PrintOptions):Str {\n"
       << "let out = strbuf.StrBuf.create(64u);\n";
    for (unsigned Start=0; Start<Canonical.size(); Start+=Chunk) {
      const auto Limit = std::min<size_t>(Start+Chunk,Canonical.size()) - 1;
      OS << (Limit+1<Canonical.size()?"if mi.opcode <= "+utostr(Canonical[Limit].Opcode)+"u then {\n":"")
         << "if canonical_group" << Start << "(out, t, mi, predicates, options) then { return out.to_str(); };\n";
      if (Limit+1<Canonical.size()) OS << "return Str(\"\");\n};\n";
    }
    OS << "Str(\"\")\n};\n"
       << "func format_canonical_mode(t:tables.Tables, mi:model.Mc, active:local_features.Active, thumb:Bool, preferred:Bool):Str {\n"
       << "format_canonical_options(t, mi, predicate_cache(active" << (ARM?", thumb":"")
       << "), PrintOptions { preferred = preferred, " << (ARM?"mode = branch.AddressMode.Relative, address = 0u64":"numeric = false") << " })\n};\n"
       << "func format_canonical(t:tables.Tables, mi:model.Mc, active:local_features.Active, thumb:Bool):Str {\n"
       << "format_canonical_mode(t,mi,active,thumb,false)\n};\n";
    OS << "func format_alias_options(t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache, options:PrintOptions):Str {\n"
       << "let out = strbuf.StrBuf.create(64u);\n";
    if (ARM) OS << "if print_arm_preferred(out, t, mi) then { return out.to_str(); };\n";
    for (unsigned Start=0; Start<Entries.size(); Start+=Chunk) {
      const auto Limit = std::min<size_t>(Start+Chunk,Entries.size()) - 1;
      OS << (Limit+1<Entries.size()?"if mi.opcode <= "+utostr(Entries[Limit].first)+"u then {\n":"")
         << "if alias_group" << Start << "(out, t, mi, predicates, options) then { return out.to_str(); };\n";
      if (Limit+1<Entries.size()) OS << "return Str(\"\");\n};\n";
    }
    OS << "Str(\"\")\n};\n"
       << "func format_alias(t:tables.Tables, mi:model.Mc, active:local_features.Active, thumb:Bool):Str {\n"
       << "format_alias_options(t, mi, predicate_cache(active" << (ARM?", thumb":"")
       << "), PrintOptions { preferred = true, " << (ARM?"mode = branch.AddressMode.Relative, address = 0u64":"numeric = false") << " })\n};\n";
    if (ARM)
      OS << "func format_public(t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache, address:U64):Str {\n"
         << "let options = PrintOptions { preferred = true, mode = branch.AddressMode.Absolute, address = address };\n"
         << "let alias = format_alias_options(t, mi, predicates, options);\n"
         << "if alias.len != 0u then { alias } else { format_canonical_options(t, mi, predicates, options) }\n};\n";
    else
      OS << "func format_public(t:tables.Tables, mi:model.Mc, predicates:features.PredicateCache):Str {\n"
         << "format_canonical_options(t, mi, predicates, PrintOptions { preferred = false, numeric = true })\n};\n";
    if (!ARM)
      OS << "func format_default(t:tables.Tables, mi:model.Mc, active:local_features.Active):Str {\n"
         << "let value = match compression.uncompress(mi, active) do {\n"
         << "compression.Transform.Changed(expanded) => { expanded },\n"
         << "compression.Transform.NoMatch => { mi },\n};\n"
         << "let alias = format_alias(t, value, active, false);\n"
         << "if alias.len != 0u then { alias } else { format_canonical_mode(t, value, active, false, true) }\n};\n"
         << "export { format_default };\n";
    OS << "export { format_alias, format_canonical, format_public, predicate_cache };\n";
  }
};

void EmitXdaFixedAliasWriter(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  if (Target.getName()!="ARM" && Target.getName()!="RISCV")
    PrintFatalError("xda fixed writer supports ARM and RISCV");
  XdaFeatures Features(RK, Target.getName());
  std::string Text;
  raw_string_ostream Stream(Text);
  XdaFixedWriter(Target, Features, Stream).emit(RK);
  formatXS(Stream.str(), OS);
}
} // namespace

static TableGen::Emitter::Opt FixedAliasWriterRun("gen-xda-fixed-alias-writer", EmitXdaFixedAliasWriter,
  "Stage native ARM/RISC-V alias printing from LLVM's normalized writer");
