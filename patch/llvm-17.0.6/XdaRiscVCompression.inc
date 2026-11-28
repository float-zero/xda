// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#include "XdaCompressionHook.h"

namespace {
class XdaRiscVCompression {
  CodeGenTarget &Target;
  XdaFeatures &Features;
  std::map<const Record *,unsigned> IDs, Classes;
  raw_ostream &OS;
  unsigned RV64;

  unsigned reg(const Record *R) { return Target.getRegBank().getReg(const_cast<Record *>(R))->EnumValue; }

  unsigned regClass(Record *Class) {
    auto [At,New]=Classes.try_emplace(Class,Classes.size());
    if (!New) return At->second;
    const auto *RC=Target.getRegBank().getRegClass(Class);
    std::map<unsigned,uint32_t> Groups;
    for (auto *Member:RC->getOrder()) {
      const unsigned Id=reg(Member);
      Groups[Id/32] |= uint32_t(1)<<(Id%32);
    }
    OS << "func reg_class" << At->second << "(raw:USize):Bool {\nmatch raw / 32u do {\n";
    for (auto [Group,Mask]:Groups)
      OS << Group << "u => { (" << Mask << "u & (1u << (raw % 32u))) != 0u },\n";
    OS << "_ => { false },\n}\n};\n";
    return At->second;
  }

  void one(const xda::CompressRow &Row, bool Expand, std::string Function) {
    const auto *Source=Expand?Row.Dest:Row.Source;
    const auto *Dest=Expand?Row.Source:Row.Dest;
    const auto &DestI=*Target.getInstructionsByEnumValue()[IDs.at(Dest)];
    const auto &Input=Expand?Row.DestOperands:Row.SourceOperands;
    const auto &Output=Expand?Row.SourceOperands:Row.DestOperands;
    std::vector<unsigned> Gate{0};
    auto AddPredicate=[&](const Record *Predicate) {
      auto Rule=Features.lower(Predicate);
      if (Rule.size()!=1)
        PrintFatalError(Predicate->getLoc(), "xda: missing RISC-V compression predicate");
      Gate=Features.conjunction(Gate,Rule);
    };
    for (const auto *P:Row.Predicates) AddPredicate(P);
    for (const auto *P:Dest->getValueAsListOfDefs("Predicates"))
      if (P->getValueAsBit("AssemblerMatcherPredicate")) AddPredicate(P);
    if (Gate.size()!=1) PrintFatalError(Dest->getLoc(), "xda: invalid RISC-V compression feature set");
    std::string Body;
    raw_string_ostream Out(Body);
    Out << "func " << Function
        << "(mi:model.Mc, predicates:features.PredicateCache):Transform {\n"
        << "if mi.used != " << Input.size() << "u or not predicates.enabled(" << Gate.front()
        << "u) then { return Transform.NoMatch; };\n";
    auto Changed=[&](const std::string &Guard) {
      Out << "if not (" << Guard << ") then { return Transform.NoMatch; };\n";
    };
    auto Slot=[](unsigned I){return utostr(I)+"u";};
    auto Value=[&](unsigned I){return "mi.val("+Slot(I)+")";};
    auto Register=[&](unsigned I){return "mi.reg("+Slot(I)+")";};
    using Kind=xda::CompressOperandKind;
    const auto &SrcI=*Target.getInstructionsByEnumValue()[IDs.at(Source)];
    for (unsigned I=0;I<Input.size();++I) {
      if (SrcI.Operands[I].MINumOperands!=1)
        PrintFatalError(Source->getLoc(), "xda: compound RISC-V compression source");
      const auto &Rule=Input[I];
      if (Rule.Tied>=0) {
        auto Tied=unsigned(Rule.Tied);
        if (Tied>=Input.size()) PrintFatalError(Source->getLoc(), "xda: invalid compression tie");
        Changed("mi.is_reg("+Slot(I)+") and mi.is_reg("+Slot(Tied)+") and "+Register(I)+" == "+Register(Tied));
      }
      if (Rule.Kind==Kind::Immediate)
        Changed("mi.is_imm("+Slot(I)+") and "+Value(I)+" == "+utostr(uint64_t(Rule.Immediate))+"u64");
      else if (Rule.Kind==Kind::Register)
        Changed("mi.is_reg("+Slot(I)+") and "+Register(I)+" == "+utostr(reg(Rule.Reg))+"u");
    }
    std::string Change;
    raw_string_ostream Put(Change);
    for (unsigned I=0;I<Output.size();++I) {
      const auto &Rule=Output[I];
      const auto &Operand=DestI.Operands[I];
      auto *Record=Operand.Rec;
      if (Operand.MINumOperands!=1) PrintFatalError(Dest->getLoc(), "xda: compound RISC-V compression destination");
      if (Rule.Kind==Kind::Register) {
        Put << "out.push_reg(" << reg(Rule.Reg) << "u);\n";
        continue;
      }
      std::string Expr;
      if (Rule.Kind==Kind::Immediate) {
        Expr=utostr(uint64_t(Rule.Immediate))+"u64";
        Put << "out.push_imm(" << Expr << ");\n";
      } else {
        if (Rule.Operand>=Input.size()) PrintFatalError(Dest->getLoc(), "xda: invalid compression operand mapping");
        Expr=Value(Rule.Operand);
        Put << "out.push(mi.operands[" << Slot(Rule.Operand) << "]);\n";
      }
      if (Record->isSubClassOf("RegisterClass") || Record->isSubClassOf("RegisterOperand")) {
        if (Rule.Kind!=Kind::Copy) PrintFatalError(Dest->getLoc(), "xda: compressed register has immediate mapping");
        if (Operand.getTiedRegister()==-1) {
          auto *RC=Record->isSubClassOf("RegisterClass") ? Record : Record->getValueAsDef("RegClass");
          Changed("mi.is_reg("+Slot(Rule.Operand)+") and reg_class"+utostr(regClass(RC))+"("+Register(Rule.Operand)+")");
        }
      } else {
        auto Accepted=lowerRiscVAliasPredicate(*Record,Expr,RV64);
        if (!Accepted)
          PrintFatalError(Record->getLoc(), "xda: unimplemented RISC-V compression operand "+Record->getName());
        if (Rule.Kind==Kind::Copy) *Accepted="mi.is_imm("+Slot(Rule.Operand)+") and ("+*Accepted+")";
        Changed(*Accepted);
      }
    }
    Out << "let out = model.mc();\nout.opcode = " << IDs.at(Dest) << "u;\n"
        << Put.str() << "Transform.Changed(out)\n};\n";
    OS << Out.str();
  }

public:
  XdaRiscVCompression(CodeGenTarget &Target, XdaFeatures &Features, unsigned RV64, raw_ostream &OS)
      : Target(Target), Features(Features), OS(OS), RV64(RV64) {
    for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) IDs.emplace(I->TheDef,ID);
  }
  void emit(const std::vector<xda::CompressRow> &Rows, bool Expand) {
    // Expr emit order for each opcode is the original validated record order.
    // LLVM stable-sorts by source name only, which retains this precedence.
    std::map<unsigned,std::vector<std::string>> Cases;
    const StringRef Name=Expand?"uncompress":"compress";
    for (auto [I,Row]:llvm::enumerate(Rows)) {
      if (Expand && Row.CompressOnly) continue;
      auto Function=Name.str()+"_row"+utostr(I);
      Cases[IDs.at(Expand?Row.Dest:Row.Source)].push_back(Function);
      one(Row,Expand,std::move(Function));
    }
    for (const auto &[Op,Options]:Cases) {
      OS << "func " << Name << "_op" << Op
         << "(mi:model.Mc, predicates:features.PredicateCache):Transform {\n";
      for (unsigned I=0;I<Options.size();++I)
        OS << "let attempt" << I << " = " << Options[I] << "(mi, predicates);\n"
           << "match attempt" << I
           << " do { Transform.Changed(value) => { return Transform.Changed(value); }, _ => { }, };\n";
      OS << "Transform.NoMatch\n};\n";
    }
    OS << "func " << Name << "(mi:model.Mc, active:local_features.Active):Transform {\n"
       << "let predicates = predicate_cache(active);\nmatch mi.opcode do {\n";
    for (const auto &[Op,Options]:Cases)
      OS << Op << "u => { " << Name << "_op" << Op << "(mi, predicates) },\n";
    OS << "_ => { Transform.NoMatch },\n}\n};\n";
  }
};
void EmitRiscVCompression(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  if (Target.getName()!="RISCV") PrintFatalError("xda: compressed transformation requires RISCV");
  XdaFeatures Features(RK,Target.getName());
  OS << "# GENERATED by LLVM 17.0.6 from normalized CompressPat records. Do not edit.\n"
     << "import model from \"../../core/mc\";\n"
     << "import asm from \"../../core/asm\";\n"
     << "import features from \"../../core/features\";\n"
     << "import local_features from \"./features\";\n"
     << "union Transform { NoMatch, Changed(model.Mc) };\n";
  auto Rows=xda::collectCompressionModel(RK);
  XdaRiscVCompression Out(Target,Features,fixedRequireFeature(Features,RK,"Feature64Bit"),OS);
  Out.emit(Rows,false);
  Out.emit(Rows,true);
  Features.emitCache(OS);
  OS << "export { Transform, compress, uncompress };\n";
}
} // namespace
static TableGen::Emitter::Opt RiscVCompression(
  "gen-xda-riscv-compression",EmitFormattedXS<EmitRiscVCompression>,
  "Stage compression and uncompression from LLVM's validated RISC-V pattern model");
