// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// ARMInstPrinter preferred aliases compiled from LLVM 17 record geometry.
namespace {
std::optional<unsigned> xdaArmFixedSelector(const Record &R, unsigned Start, unsigned Width) {
  const auto *Encoding=R.getValueAsBitsInit("Inst");
  unsigned Result=0;
  for (unsigned Bit=0;Bit<Width;++Bit) {
    auto *Value=dyn_cast<BitInit>(Encoding->getBit(Start+Bit));
    if (!Value) return {};
    Result|=unsigned(Value->getValue())<<Bit;
  }
  return Result;
}

std::optional<std::pair<unsigned,bool>> xdaArmMoveShift(const CodeGenInstruction &I) {
  const auto *R=I.TheDef;
  if (!R->isSubClassOf("UnaryDP") || I.isPseudo || I.Operands.size()!=4) return {};
  const auto &Operand=I.Operands[1];
  const auto Method=Operand.Rec->getValue("PrintMethod") ?
                    Operand.Rec->getValueAsString("PrintMethod") : StringRef();
  if (Method!="printSORegImmOperand" && Method!="printSORegRegOperand") return {};
  // A32 data-processing opcode 1101 is the non-negating move.
  if (xdaArmFixedSelector(*R,21,4)!=13) return {};
  return {{Operand.MIOperandNo,Method=="printSORegRegOperand"}};
}

struct XdaArmStackAlias {
  std::string Name;
  unsigned Root;
  unsigned Predicate;
  unsigned Operands;
  bool VariadicMinimum;
};

std::map<const Record *,XdaArmStackAlias> xdaArmStackAliases(RecordKeeper &RK) {
  std::map<const Record *,XdaArmStackAlias> Result;
  for (const auto *Alias:RK.getAllDerivedDefinitions("InstAlias")) {
    auto Assembly=Alias->getValueAsString("AsmString");
    auto Head=Assembly.split(' ').first;
    auto Mnemonic=Head.split('$').first;
    const bool Vector=Mnemonic=="vpush" || Mnemonic=="vpop";
    if (!Vector && Mnemonic!="push" && Mnemonic!="pop") continue;
    auto *Pattern=Alias->getValueAsDag("ResultInst");
    if (Pattern->getNumArgs()!=3) continue;
    auto *Base=dyn_cast<DefInit>(Pattern->getArg(0));
    auto *Condition=dyn_cast<DefInit>(Pattern->getArg(1));
    auto *List=dyn_cast<DefInit>(Pattern->getArg(2));
    auto *Target=dyn_cast<DefInit>(Pattern->getOperator());
    if (!Target || !Target->getDef()->isSubClassOf("Instruction") ||
        !Base || Base->getDef()!=RK.getDef("SP") ||
        !Condition || !Condition->getDef()->isSubClassOf("PredicateOperand") || !List) continue;
    const auto ListKind=List->getDef()->getName();
    if (ListKind!="reglist" && ListKind!="dpr_reglist" && ListKind!="spr_reglist") continue;
    const CodeGenInstruction I(Target->getDef());
    if (I.Operands.size()!=4 || I.Operands[3].Rec!=List->getDef()) continue;
    const bool Wide=!Vector && Head.ends_with(".w");
    auto Candidate=XdaArmStackAlias{Mnemonic.str()+(Wide?".w":""),I.Operands[0].MIOperandNo,
                            I.Operands[2].MIOperandNo,I.Operands[3].MIOperandNo,!Vector};
    auto [It,Inserted]=Result.try_emplace(Target->getDef(),Candidate);
    if (!Inserted && Wide) It->second=std::move(Candidate);
  }
  return Result;
}

std::map<const Record *,std::map<unsigned,std::string>> xdaArmBarrierAliases(RecordKeeper &RK) {
  std::map<const Record *,std::map<unsigned,std::string>> Result;
  for (const auto *Alias:RK.getAllDerivedDefinitions("InstAlias")) {
    auto *Pattern=Alias->getValueAsDag("ResultInst");
    auto *Target=dyn_cast<DefInit>(Pattern->getOperator());
    if (!Target || Pattern->getNumArgs()!=3 || !Target->getDef()->isSubClassOf("T2I")) continue;
    auto Text=Alias->getValueAsString("AsmString");
    if (Text.contains(' ') || Text.contains('$')) continue;
    const CodeGenInstruction I(Target->getDef());
    if (I.Operands.empty() || I.Operands[0].Rec!=RK.getDef("memb_opt")) continue;
    // The Thumb barrier encoding selector 0100 selects DSB. The printer
    // prefers the option zero and four aliases independently of the condition.
    if (xdaArmFixedSelector(*Target->getDef(),4,4)!=4) continue;
    const auto *Value=dyn_cast<IntInit>(Pattern->getArg(0));
    if (Value && (Value->getValue()==0 || Value->getValue()==4))
      Result[Target->getDef()].try_emplace(unsigned(Value->getValue()),Text.str());
  }
  return Result;
}

void EmitArmPreferredAliases(RecordKeeper &RK, CodeGenTarget &Target, raw_ostream &OS) {
  auto Stack=xdaArmStackAliases(RK);
  auto Barriers=xdaArmBarrierAliases(RK);
  const auto *SP=fixedRegisterRecord(Target,"SP");
  if (!SP) PrintFatalError("xda ARM writer: missing stack pointer");
  OS << "func print_arm_preferred(out:strbuf.StrBuf, t:tables.Tables, mi:model.Mc):Bool {\n"
     << "match mi.opcode do {\n";
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    if (auto Move=xdaArmMoveShift(*I)) {
      const auto [Source,ByRegister]=*Move;
      const unsigned Packed=Source+(ByRegister?2:1);
      const auto Pred=I->Operands[2].MIOperandNo;
      const auto Flags=I->Operands[3].MIOperandNo;
      OS << ID << "u => {\nif mi.used <= " << Flags << "u then { return false; };\n"
         << "let control = mi.val(" << Packed << "u) as USize;\nlet kind = control & 7u;\n"
         << "out.push_str(arm_shift_name(kind)[..]);\n"
         << "if mi.val(" << Flags << "u) != 0u64 then { out.push_str(\"s\"); };\n"
         << "out.push_str(condition_from_id(mi.val(" << Pred << "u) as USize).name()[..]);\n"
         << "out.push_str(\" \"); print_plain(out,t,mi,0u);\nout.push_str(\", \");\n"
         << "print_plain(out,t,mi," << Source << "u);\n";
      if (ByRegister)
        OS << "out.push_str(\", \"); print_plain(out,t,mi," << Source+1 << "u);\n";
      else
        OS << "if kind != " << unsigned(ARM_AM::rrx) << "u then {\n"
           << "out.push_str(\", #\"); let amount = control >> 3u;\n"
           << "out.push_usize(if amount == 0u then { 32u } else { amount });\n};\n";
      OS << "true\n},\n";
      continue;
    }
    if (auto At=Barriers.find(I->TheDef);At!=Barriers.end()) {
      OS << ID << "u => {\nif mi.used == 0u then { return false; };\nmatch mi.val(0u) do {\n";
      for (const auto &[Value,Text]:At->second) {
        OS << Value << "u64 => { out.push_str(";
        xsText(OS,Text);
        OS << "[..]); true },\n";
      }
      OS << "_ => { false },\n}\n},\n";
      continue;
    }
    if (I->TheDef->isSubClassOf("T1I") && I->Operands.size()==3 &&
        I->Operands[2].Rec==RK.getDef("reglist") && xdaArmFixedSelector(*I->TheDef,11,5)==25) {
      const auto List=I->Operands[2].MIOperandNo;
      const auto Cond=I->Operands[1].MIOperandNo;
      auto Text=StringRef(I->AsmString).split('$').first;
      OS << ID << "u => {\nif mi.used <= " << List << "u then { return false; };\n"
         << "let at = " << List << "u;\nlet wb = true;\nwhile at < mi.used do {\n"
         << "if mi.reg(at) == mi.reg(0u) then { wb = false; break; };\nat = at + 1u;\n};\n"
         << "out.push_str(";
      xsText(OS,Text);
      OS << "[..]); out.push_str(condition_from_id(mi.val(" << Cond << "u) as USize).name()[..]);\n"
         << "out.push_str(\" \"); print_plain(out,t,mi,0u);\n"
         << "if wb then { out.push_str(\"!\"); };\nout.push_str(\", \");\n"
         << "print_arm_register_list(out,t,mi," << List << "u);\ntrue\n},\n";
      continue;
    }
    auto R=Stack.find(I->TheDef);
    if (R==Stack.end()) continue;
    const auto &Plan=R->second;
    const auto [Root,Suffix]=StringRef(Plan.Name).split('.');
    const unsigned Minimum=Plan.Operands+(Plan.VariadicMinimum?2:1);
    OS << ID << "u => {\nif mi.used < " << Minimum << "u or mi.reg(" << Plan.Root
       << "u) != " << SP->EnumValue << "u then { return false; };\n"
       << "out.push_str(";
    xsText(OS,Root);
    OS << "[..]); out.push_str(condition_from_id(mi.val(" << Plan.Predicate << "u) as USize).name()[..]);\n";
    if (!Suffix.empty()) {
      OS << "out.push_str(";
      xsText(OS,"."+Suffix.str());
      OS << "[..]);\n";
    }
    OS << "out.push_str(\" \"); print_arm_register_list(out,t,mi," << Plan.Operands << "u);\ntrue\n},\n";
  }
  OS << "_ => { false },\n}\n};\n";
}
} // namespace
