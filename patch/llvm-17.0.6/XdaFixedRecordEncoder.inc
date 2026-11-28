// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compile CodeEmitterGen's operand names and Inst fields to bit deposits.
#include "XdaArmFixedEncoder.inc"
namespace {
enum class XdaFixedEncodeOperand { Plain, Immediate, Shift1, Shift2, LongThumb, MaskRegister, RList };
std::optional<XdaFixedEncodeOperand> xdaFixedEncodeOperand(StringRef Method, bool ARM) {
  using Kind=XdaFixedEncodeOperand;
  if (Method.empty()) return Kind::Plain;
  if (!ARM) {
    if (Method=="getImmOpValue") return Kind::Immediate;
    if (Method=="getImmOpValueAsr1") return Kind::Shift1;
    if (Method=="getVMaskReg") return Kind::MaskRegister;
    if (Method=="getRlistOpValue") return Kind::RList;
  } else {
    if (Method=="getARMBLXTargetOpValue" || Method=="getThumbBRTargetOpValue" ||
        Method=="getThumbBCCTargetOpValue" || Method=="getThumbCBTargetOpValue")
      return Kind::Shift1;
    if (Method=="getARMBranchTargetOpValue" || Method=="getARMBLTargetOpValue")
      return Kind::Shift2;
    if (Method=="getThumbBranchTargetOpValue" || Method=="getThumbBLTargetOpValue" ||
        Method=="getThumbBLXTargetOpValue")
      return Kind::LongThumb;
  }
  return {};
}

struct FixedEncodingProgram {
  uint64_t Fixed=0;
  std::string Code;
};

std::optional<FixedEncodingProgram> lowerFixedEncoding(CodeGenTarget &Target,
                                                        const CodeGenInstruction &I,
                                                        bool ARM, unsigned V0) {
  const auto *Def=I.TheDef;
  const int64_t Bytes=Def->getValueAsInt("Size");
  const bool InsnDirective=!ARM && StringRef(I.AsmString).startswith(".insn ");
  if (I.isPseudo || (I.isCodeGenOnly && !InsnDirective) || (Bytes!=2 && Bytes!=4) ||
      !Def->isValueUnset("EncodingInfos"))
    return {};
  const auto *Bits=Def->getValueAsBitsInit("Inst");
  if (Bits->getNumBits() < unsigned(Bytes)*8) return {};
  std::map<StringRef,std::vector<std::pair<unsigned,unsigned>>> Fields;
  FixedEncodingProgram Program;
  for (unsigned Destination=0; Destination<unsigned(Bytes)*8; ++Destination) {
    const auto *Bit=Bits->getBit(Destination);
    if (auto *Literal=dyn_cast<BitInit>(Bit)) {
      if (Literal->getValue()) Program.Fixed |= uint64_t(1)<<Destination;
      continue;
    }
    if (isa<UnsetInit>(Bit)) continue;
    unsigned Source=0;
    auto *Variable=dyn_cast<VarInit>(Bit);
    if (auto *Part=dyn_cast<VarBitInit>(Bit)) {
      Variable=dyn_cast<VarInit>(Part->getBitVar());
      Source=Part->getBitNum();
    }
    if (!Variable || Source>=64) return {};
    auto *Field=Def->getValue(Variable->getName());
    if (!Field || Field->isNonconcreteOK()) return {};
    Fields[Variable->getName()].push_back({Destination,Source});
  }
  raw_string_ostream Out(Program.Code);
  if (ARM) emitArmFutureBranchValidation(Out,I,"return Word.Invalid;");
  Out << "let word = base;\n";
  unsigned Step=0;
  for (const auto &[Name,Bindings]:Fields) {
    unsigned Operand=0;
    std::pair<unsigned,unsigned> Sub;
    if (I.Operands.hasSubOperandAlias(Name,Sub)) {
      Operand=I.Operands[Sub.first].MIOperandNo+Sub.second;
    } else if (I.Operands.hasOperandNamed(Name,Operand)) {
      Operand=I.Operands[Operand].MIOperandNo;
    } else {
      return {};
    }
    if (I.Operands.isFlatOperandNotEmitted(Operand)) return {};
    Sub=I.Operands.getSubOperandNumber(Operand);
    const auto Method=I.Operands[Sub.first].EncoderMethodNames[Sub.second];
    const auto Kind=xdaFixedEncodeOperand(Method,ARM);
    const std::string Slot = utostr(Operand)+"u";
    const std::string Raw = "raw"+utostr(Step++);
    if (!Kind) {
      if (!ARM) return {};
      unsigned FieldWidth=0;
      for (const auto &Binding:Bindings) FieldWidth=std::max(FieldWidth,Binding.second+1);
      auto Extra=lowerFixedArmOperand(Target,I.Operands[Sub.first],Method,Operand,FieldWidth,Raw);
      if (!Extra) return {};
      Out << *Extra;
    } else if (*Kind==XdaFixedEncodeOperand::Plain) {
      Out << "if not mi.is_reg(" << Slot << ") and not mi.is_imm(" << Slot
          << ") then { return Word.Invalid; };\n"
          << "if mi.is_reg(" << Slot << ") and mi.reg(" << Slot
          << ") >= hw_encoding.len then { return Word.Invalid; };\n"
          << "let " << Raw << " = operand_bit_value(mi, " << Slot << ", mve);\n";
    } else if (*Kind==XdaFixedEncodeOperand::MaskRegister) {
      Out << "if not mi.is_reg(" << Slot << ") then { return Word.Invalid; };\n"
          << "let " << Raw << " = mi.reg(" << Slot << ");\n"
          << "if " << Raw << " != 0u and " << Raw << " != " << V0
          << "u then { return Word.Invalid; };\n"
          << Raw << " = if " << Raw << " == 0u then { 1u } else { 0u };\n";
    } else {
      Out << "if not mi.is_imm(" << Slot << ") then { return Word.Invalid; };\n"
          << "let " << Raw << " = mi.val(" << Slot << ");\n";
      if (*Kind==XdaFixedEncodeOperand::RList)
        Out << "if " << Raw << " < 4u64 or " << Raw << " > 15u64 then { return Word.Invalid; };\n";
      if (*Kind==XdaFixedEncodeOperand::Shift1 || *Kind==XdaFixedEncodeOperand::LongThumb)
        Out << "if (" << Raw << " & 1u64) != 0u64 then { return Word.Invalid; };\n"
            << Raw << " = " << Raw << " >> 1u64;\n";
      if (*Kind==XdaFixedEncodeOperand::Shift2)
        Out << "if (" << Raw << " & 3u64) != 0u64 then { return Word.Invalid; };\n"
            << Raw << " = " << Raw << " >> 2u64;\n";
      if (*Kind==XdaFixedEncodeOperand::LongThumb)
        Out << "if (" << Raw << " & 8388608u64) == 0u64 then { "
            << Raw << " = " << Raw << " ^ 6291456u64; };\n";
    }
    std::map<int,uint64_t> Masks;
    for (auto [To,From]:Bindings) Masks[int(To)-int(From)] |= uint64_t(1)<<From;
    for (const auto &[Delta,Mask]:Masks) {
      Out << "word = word | (((" << Raw << " as U64) & " << Mask << "u64)";
      if (Delta>0) Out << " << " << Delta << "u64";
      if (Delta<0) Out << " >> " << -Delta << "u64";
      Out << ") as USize;\n";
    }
  }
  const auto Post=Def->getValueAsString("PostEncoderMethod");
  if (!Post.empty() && (!ARM || !lowerFixedArmPostEncoding(Post,Out))) return {};
  Out << "Word.Encoded(word)\n";
  return Program;
}

void EmitXdaFixedRecordEncoder(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  const bool ARM=Target.getName()=="ARM";
  if (!ARM && Target.getName()!="RISCV") PrintFatalError("xda fixed encoder requires ARM/RISCV");
  Target.reverseBitsForLittleEndianEncoding();
  unsigned V0=0;
  if (!ARM) {
    auto *Mask=fixedRegisterRecord(Target,"V0");
    if (!Mask) PrintFatalError("xda RISC-V encoder: missing vector mask register");
    V0=Mask->EnumValue;
  }
  OS << "# GENERATED by LLVM 17.0.6 -gen-xda-fixed-record-encoder. Do not edit.\n"
     << "import { U64 } from \"builtins\";\n"
     << "import model from \"../../core/mc\";\n";
  if (ARM) OS << "import arm_imm from \"../../isa/arm/immediate\";\n";
  OS << "union Word { Invalid, Encoded(USize) };\n";
  std::vector<unsigned> Encodings{0};
  for (const auto &Reg:Target.getRegBank().getRegisters()) {
    if (Reg.EnumValue!=Encodings.size()) PrintFatalError("xda: fixed register numbering is not contiguous");
    const auto *BitValue = Reg.TheDef->getValueAsBitsInit("HWEncoding");
    const auto *IntValue = dyn_cast_or_null<IntInit>(BitValue->convertInitializerTo(IntRecTy::get(RK)));
    if (!IntValue) PrintFatalError(Reg.TheDef->getLoc(), "xda: register without a numeric encoding");
    Encodings.push_back(IntValue->getValue());
  }
  OS << "const hw_encoding:Array[USize] = [";
  for (auto Value:Encodings) OS << Value << "u,";
  OS << "];\nfunc operand_bit_value(mi:model.Mc, slot:USize, mve:Bool):U64 {\n"
     << "if mi.is_imm(slot) then { return mi.val(slot); };\nlet value = mi.reg(slot);\n"
     << "if value >= " << Encodings.size() << "u then { return 0u64; };\n";
  if (ARM) {
    const auto *Q=RK.getDef("QPR");
    auto &Bank=Target.getRegBank();
    OS << "if not mve then {\nmatch value do {\n";
    for (auto *Reg:Bank.getRegClass(Q)->getOrder())
      OS << Bank.getReg(Reg)->EnumValue << "u => { return (hw_encoding[value] << 1u) as U64; },\n";
    OS << "_ => { },\n};\n};\n";
  }
  OS << "hw_encoding[value] as U64\n};\n";
  if (ARM) EmitFixedArmEncodingHelpers(OS);

  std::map<std::string,unsigned> Shapes;
  struct Entry { unsigned Opcode, Shape, Size; uint64_t Base; };
  std::vector<Entry> Rows;
  std::set<unsigned> Lowered;
  const auto &Instructions=Target.getInstructionsByEnumValue();
  for (unsigned ID=0; ID<Instructions.size(); ++ID) {
    const auto &I=*Instructions[ID];
    if (I.TheDef->getValueAsString("Namespace")!=Target.getName()) continue;
    auto Program=lowerFixedEncoding(Target,I,ARM,V0);
    if (!Program) continue;
    if (ARM) Lowered.insert(ID);
    const auto [Shape,New]=Shapes.try_emplace(Program->Code,Shapes.size());
    if (New)
      OS << "func shape" << Shape->second << "(mi:model.Mc, base:USize, mve:Bool, thumb:Bool):Word {\n"
         << Shape->first << "};\n";
    Rows.push_back({ID,Shape->second,unsigned(I.TheDef->getValueAsInt("Size")),Program->Fixed});
  }
  if (ARM) requireArmNumericCoverage(Target,Lowered,ArmNumericStage::Encoder);
  constexpr unsigned Page=64;
  for (unsigned Start=0; Start<Rows.size(); Start+=Page) {
    OS << "func encode_page" << Start << "(mi:model.Mc, mve:Bool, thumb:Bool):Word {\nmatch mi.opcode do {\n";
    for (unsigned Index=Start; Index<Rows.size() && Index<Start+Page; ++Index) {
      const auto &Row=Rows[Index];
      OS << Row.Opcode << "u => { shape" << Row.Shape << "(mi, " << Row.Base << "u, mve, thumb) },\n";
    }
    OS << "_ => { Word.Invalid },\n}\n};\n";
  }
  OS << "func encode(mi:model.Mc, mve:Bool" << (ARM?", thumb:Bool":"") << "):Word {\n";
  for (unsigned Start=0; Start<Rows.size(); Start+=Page)
    OS << "if mi.opcode <= " << Rows[std::min<size_t>(Start+Page,Rows.size())-1].Opcode
       << "u then { return encode_page" << Start << "(mi, mve, " << (ARM?"thumb":"false") << "); };\n";
  OS << "Word.Invalid\n};\n";
  OS << "func encoded_size(opcode:USize):USize {\n";
  for (unsigned Start=0; Start<Rows.size();) {
    unsigned End=Start+1;
    while (End<Rows.size() && Rows[End].Opcode==Rows[End-1].Opcode+1 &&
           Rows[End].Size==Rows[Start].Size)
      ++End;
    OS << "if opcode <= " << Rows[End-1].Opcode << "u then {\n"
       << "return if opcode >= " << Rows[Start].Opcode << "u then { "
       << Rows[Start].Size << "u } else { 0u };\n};\n";
    Start=End;
  }
  OS << "0u\n};\nexport { encode, encoded_size, Word };\n";
}
} // namespace
static TableGen::Emitter::Opt FixedRecordEncoding(
    "gen-xda-fixed-record-encoder", EmitFormattedXS<EmitXdaFixedRecordEncoder>,
    "Stage direct ARM/RV encoding from exact RecordKeeper fields");
