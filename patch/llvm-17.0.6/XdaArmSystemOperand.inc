// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARM 17 system operand tables come from ARMSystemRegister.td. The
// architecture-specific validity and printing rules are from
// ARMDisassembler.cpp and ARMInstPrinter.cpp.
namespace {
unsigned fixedRequireFeature(XdaFeatures &,RecordKeeper &,StringRef);
unsigned armSystemEncoding(const Record &R, StringRef Field) {
  auto *Bits=R.getValueAsBitsInit(Field);
  unsigned Value=0;
  for (unsigned B=0;B<Bits->getNumBits();++B) {
    auto *Bit=dyn_cast<BitInit>(Bits->getBit(B));
    if (!Bit) PrintFatalError(R.getLoc(),"xda ARM: variable system-register selector");
    Value|=unsigned(Bit->getValue())<<B;
  }
  return Value;
}

void EmitArmBankedDecoder(RecordKeeper &RK, raw_ostream &OS) {
  OS << "func arm_banked_valid(raw:USize):Bool {\nmatch raw do {\n";
  for (auto *Reg:RK.getAllDerivedDefinitions("BankedReg"))
    OS << armSystemEncoding(*Reg,"Encoding") << "u => { true },\n";
  OS << "_ => { false },\n}\n};\n";
}

void EmitArmSystemPrinter(RecordKeeper &RK, XdaFeatures &Features, raw_ostream &OS) {
  std::vector<std::string> Names, Symbols;
  std::map<unsigned,unsigned> Read, Write, Extended, Banked;
  auto Add=[&](StringRef Name) {
    unsigned Id=Names.size();
    Names.push_back(Name.str());
    Symbols.push_back("Selector"+utostr(Id));
    return Id;
  };
  for (auto *Reg:RK.getAllDerivedDefinitions("MClassSysReg")) {
    const unsigned Id=Add(Reg->getValueAsString("Name"));
    auto Raw=armSystemEncoding(*Reg,"M2M3Encoding8");
    if ((Raw>>8)==1) Read.try_emplace(Raw & 255,Id);
    if ((Raw>>8)==2) Write.try_emplace(Raw & 255,Id);
    if (Reg->getValueAsString("Requires").contains("ARM::FeatureDSP"))
      Extended.try_emplace(armSystemEncoding(*Reg,"M1Encoding12"),Id);
  }
  for (auto *Reg:RK.getAllDerivedDefinitions("BankedReg"))
    Banked.try_emplace(armSystemEncoding(*Reg,"Encoding"),Add(Reg->getValueAsString("Name")));
  emitNamedEnum(OS,"ArmSystemName",Names,"",&Symbols);
  auto Lookup=[&](StringRef Function,const auto &Entries) {
    OS << "func " << Function << "(raw:USize):ArmSystemName {\nmatch raw do {\n";
    for (auto [Key,Id]:Entries)
      OS << Key << "u => { ArmSystemName." << Symbols[Id] << " },\n";
    OS << "_ => { ArmSystemName.Unknown },\n}\n};\n";
  };
  Lookup("arm_system_read",Read);
  Lookup("arm_system_write",Write);
  Lookup("arm_system_extended",Extended);
  Lookup("arm_banked_name",Banked);
  OS << "func print_msr_mask(out:strbuf.StrBuf, raw:USize, write:Bool, predicates:features.PredicateCache) {\n"
     << "if predicates.enabled(" << fixedRequireFeature(Features,RK,"FeatureMClass") << "u) then {\n"
     << "let low = raw & 255u;\nlet name = ArmSystemName.Unknown;\n"
     << "if write and predicates.enabled(" << fixedRequireFeature(Features,RK,"FeatureDSP")
     << "u) then { name = arm_system_extended(raw & 4095u); };\n"
     << "if name == ArmSystemName.Unknown and write and predicates.enabled("
     << fixedRequireFeature(Features,RK,"HasV7Ops") << "u) then { name = arm_system_write(low); };\n"
     << "if name == ArmSystemName.Unknown then { name = arm_system_read(low); };\n"
     << "if name == ArmSystemName.Unknown then { out.push_usize(low); } else { out.push_str(name.name()[..]); };\n"
     << "return;\n};\n"
     << "let mask = raw & 15u;\n"
     << "if raw < 16u then {\n"
     << "if mask == 4u then { out.push_str(\"APSR_g\"); return; };\n"
     << "if mask == 8u then { out.push_str(\"APSR_nzcvq\"); return; };\n"
     << "if mask == 12u then { out.push_str(\"APSR_nzcvqg\"); return; };\n};\n"
     << "out.push_str(if raw >= 16u then { \"SPSR\" } else { \"CPSR\" });\n"
     << "if mask != 0u then {\n"
     << "out.push_str(\"_\");\nif (mask & 8u) != 0u then { out.push_str(\"f\"); };\n"
     << "if (mask & 4u) != 0u then { out.push_str(\"s\"); };\n"
     << "if (mask & 2u) != 0u then { out.push_str(\"x\"); };\n"
     << "if (mask & 1u) != 0u then { out.push_str(\"c\"); };\n};\n};\n";
}
} // namespace
