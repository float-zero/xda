// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// RISC-V operand writer helpers ported from LLVM 17.0.6 RISCVInstPrinter.cpp
// and RISCVBaseInfo.{h,cpp}. CSR identities and requirements are TableGen data.
#include <cmath>
#include "llvm/Support/Format.h"
#include "XdaRiscVFloatImmediate.inc"

namespace {
void EmitRiscVRegisterNames(CodeGenTarget &Target, raw_ostream &OS) {
  const auto &Registers=Target.getRegBank().getRegisters();
  std::vector<std::string> Names(Registers.size()+1), Numeric(Registers.size()+1), Symbols(Registers.size()+1);
  Names[0]="?";
  Numeric[0]="?";
  Symbols[0]="NoRegister";
  for (const auto &Reg:Registers) {
    auto *Record=Reg.TheDef;
    const auto Index=Reg.EnumValue;
    auto Name=Record->getValueAsString("AsmName");
    Numeric[Index]=(Name.empty()?Reg.getName():Name).str();
    auto Indices=Record->getValueAsListOfDefs("RegAltNameIndices");
    auto Alternate=Record->getValueAsListOfStrings("AltNames");
    for (unsigned I=0;I<Indices.size();++I) {
      if (Indices[I]->getName()!="ABIRegAltName") continue;
      if (I>=Alternate.size())
        PrintFatalError(Record->getLoc(),"xda RISC-V writer: missing ABI register spelling");
      if (!Alternate[I].empty()) Name=Alternate[I];
    }
    Names[Index]=(Name.empty()?Reg.getName():Name).str();
    Symbols[Index]=Reg.getName().str();
  }
  emitNamedEnum(OS,"RiscVABIRegister",Names,"",&Symbols);
  emitNamedEnum(OS,"RiscVNumericRegister",Numeric,"",&Symbols);
}

void EmitRiscVFloatImmediateNames(raw_ostream &OS) {
  std::vector<std::string> Names{"-1.0","min"}, Symbols;
  for (auto [Exponent,Fraction] : RiscVFloatImmediateIEEE) {
    const auto Value=std::ldexp(1.0+Fraction*0.25, int(Exponent)-127);
    std::string Text;
    raw_string_ostream Out(Text);
    Out << format(Value==std::floor(Value)?"%.1f":"%.12g", Value);
    Names.push_back(Out.str());
  }
  Names.push_back("inf");
  Names.push_back("nan");
  for (unsigned I=0;I<Names.size();++I) Symbols.push_back("Entry"+utostr(I));
  emitNamedEnum(OS,"FloatImmediate",Names,"",&Symbols);
}

unsigned RiscVCSRRequiredFeature(const Record &Record, RecordKeeper &RK, XdaFeatures &Features) {
  auto Required=Record.getValueAsString("FeaturesRequired").trim();
  if (!Required.consume_front("{") || !Required.consume_back("}"))
    PrintFatalError(Record.getLoc(),"xda RISC-V CSR: invalid feature list");
  Required=Required.trim();
  std::vector<unsigned> Gates{0};
  while (!Required.empty()) {
    auto [Token,Rest]=Required.split(',');
    Token=Token.trim();
    if (!Token.consume_front("RISCV::"))
      PrintFatalError(Record.getLoc(),"xda RISC-V CSR: unrecognized feature reference");
    auto ID=fixedRequireFeature(Features,RK,Token);
    Gates=Features.conjunction(Gates,{ID});
    Required=Rest.trim();
  }
  if (Gates.size()!=1) PrintFatalError(Record.getLoc(),"xda RISC-V CSR: invalid feature gate");
  return Gates.front();
}

void EmitRiscVCSRNames(RecordKeeper &RK, XdaFeatures &Features, raw_ostream &OS) {
  struct Choice {
    unsigned Name, Gate;
    bool Only32;
  };
  std::map<unsigned,std::vector<Choice>> Encodings;
  std::vector<std::string> Names, Symbols;
  // SearchableTableEmitter sorts all table columns before stable primary-key
  // sorting. The first name among equal encodings wins in each lookup.
  for (bool Vendor : {true,false}) {
    std::set<unsigned> Collected;
    auto Records=RK.getAllDerivedDefinitions(Vendor?"SiFiveReg":"SysReg");
    auto Columns=[](const Record *R) {
      return std::tuple{R->getValueAsString("Name").upper(),R->getValueAsString("DeprecatedName").upper(),
                        runBits(const_cast<Record *>(R),"Encoding"),R->getValueAsString("FeaturesRequired"),
                        R->getValueAsBit("isRV32Only")};
    };
    llvm::sort(Records,[&](const Record *Left,const Record *Right) {
      return Columns(Left)<Columns(Right);
    });
    for (const auto *R : Records) {
      unsigned Encoding=runBits(const_cast<Record *>(R),"Encoding");
      if (!Collected.insert(Encoding).second) continue;
      unsigned Gate=RiscVCSRRequiredFeature(*R,RK,Features);
      if (Vendor && !Gate) continue;
      unsigned Index=Names.size();
      Names.push_back(R->getValueAsString("Name").str());
      Symbols.push_back("Entry"+utostr(Index));
      Encodings[Encoding].push_back({Index,Gate,R->getValueAsBit("isRV32Only")});
    }
  }
  unsigned RV64=fixedRequireFeature(Features,RK,"Feature64Bit");
  emitNamedEnum(OS,"CsrName",Names,"",&Symbols);
  std::vector<std::pair<unsigned,std::vector<Choice>>> Rows(Encodings.begin(),Encodings.end());
  constexpr unsigned Chunk=64;
  for (unsigned Start=0;Start<Rows.size();Start+=Chunk) {
    OS << "func csr_group" << Start
       << "(out:strbuf.StrBuf, predicates:features.PredicateCache, raw:USize):Bool {\n"
       << "match raw do {\n";
    for (unsigned I=Start;I<Rows.size() && I<Start+Chunk;++I) {
      OS << Rows[I].first << "u => {\n";
      for (const auto &Plan:Rows[I].second) {
        OS << "if predicates.enabled(" << Plan.Gate << "u)";
        if (Plan.Only32) OS << " and not predicates.enabled(" << RV64 << "u)";
        OS << " then { out.push_str(CsrName.Entry" << Plan.Name
           << ".name()[..]); return true; };\n";
      }
      OS << "false\n},\n";
    }
    OS << "_ => { false },\n}\n};\n";
  }
  OS << "func print_csr(out:strbuf.StrBuf, predicates:features.PredicateCache, raw:USize) {\n";
  for (unsigned Start=0;Start<Rows.size();Start+=Chunk) {
    OS << "if raw <= " << Rows[std::min<size_t>(Start+Chunk,Rows.size())-1].first << "u then {\n"
       << "if not csr_group" << Start << "(out, predicates, raw) then { out.push_usize(raw); };\n"
       << "return;\n};\n";
  }
  OS << "out.push_usize(raw);\n};\n";
}

void EmitRiscVPrinterHelpers(CodeGenTarget &Target, XdaFeatures &Features, RecordKeeper &RK,
                            raw_ostream &OS) {
  EmitRiscVRegisterNames(Target,OS);
  EmitRiscVFloatImmediateNames(OS);
  EmitRiscVCSRNames(RK,Features,OS);
  OS << "func print_vtype(out:strbuf.StrBuf, raw:USize) {\n"
     << "let lmul = raw & 7u; let width = (raw >> 3u) & 7u;\n"
     << "if lmul == 4u or width > 3u or (raw >> 8u) != 0u then { out.push_usize(raw); return; };\n"
     << "out.push_str(\"e\"); out.push_usize(8u << width);\n"
     << "if lmul > 4u then { out.push_str(\", mf\"); out.push_usize(1u << (8u - lmul)); }"
        " else { out.push_str(\", m\"); out.push_usize(1u << lmul); };\n"
     << "out.push_str(if (raw & 64u) == 0u then { \", tu\"[..] } else { \", ta\"[..] });\n"
     << "out.push_str(if (raw & 128u) == 0u then { \", mu\"[..] } else { \", ma\"[..] });\n};\n";

  auto Reg = [&](unsigned Hardware) {
    auto *R=fixedRegisterRecord(Target,"X"+utostr(Hardware));
    if (!R) PrintFatalError("xda RISC-V writer: missing register list member");
    return R->EnumValue;
  };
  auto Abi=[&](unsigned Raw) {
    return "riscvabiregister_from_id("+utostr(Reg(Raw))+"u).name()[..]";
  };
  OS << "func print_rlist(out:strbuf.StrBuf, raw:USize) {\n"
     << "out.push_str(\"{\"); out.push_str(" << Abi(1) << ");\n"
     << "if raw >= 5u then { out.push_str(\", \"); out.push_str(" << Abi(8) << "); };\n"
     << "if raw >= 6u then { out.push_str(\"-\");\nmatch raw do {\n";
  for (unsigned Code=6;Code<=15;++Code)
    OS << Code << "u => { out.push_str(" << Abi(Code==6?9:Code==15?27:Code+11) << "); },\n";
  OS << "_ => { assert(false, 49); },\n}\n};\nout.push_str(\"}\");\n};\n";
  auto RV64=fixedRequireFeature(Features,RK,"Feature64Bit");
  auto RVE=fixedRequireFeature(Features,RK,"FeatureRVE");
  OS << "func print_spimm(out:strbuf.StrBuf, predicates:features.PredicateCache, mi:model.Mc,"
        " slot:USize, push:Bool) {\n"
     << "let base = operand_tokens.stack_base(mi.val(0u) as USize, predicates.enabled(" << RV64
     << "u), predicates.enabled(" << RVE << "u));\n"
     << "let amount = (mi.val(slot) as USize) + base;\nif push then { out.push_str(\"-\"); };\n"
     << "out.push_usize(amount);\n};\n";
}
} // namespace
