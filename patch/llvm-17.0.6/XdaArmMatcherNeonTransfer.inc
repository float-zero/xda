// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Lower the vector-list pseudos expanded by ARMAsmParser::processInstruction.
// Operand count, stride, addressing form and element type identify each real
// record. TableGen supplies every encoding bit and physical operand slot.
namespace {
using ArmTransferKey=std::tuple<StringRef,XdaArmListLane,unsigned,unsigned,bool>;

unsigned armTransferFixedBit(const Record &Record, unsigned Index) {
  const auto *Bit=dyn_cast<BitInit>(Record.getValueAsBitsInit("Inst")->getBit(Index));
  if (!Bit) PrintFatalError(Record.getLoc(),"xda ARM structure transfer: expected fixed mode bit");
  return Bit->getValue();
}

std::map<ArmTransferKey,unsigned> collectArmTransferRecords(
    ArrayRef<const CodeGenInstruction *> Instructions) {
  std::map<ArmTransferKey,unsigned> Transfers;
  for (unsigned ID=0;ID<Instructions.size();++ID) {
    const auto &I=*Instructions[ID];
    const auto &Record=*I.TheDef;
    if (I.isPseudo || I.isCodeGenOnly || Record.getValueAsInt("Size")!=4)
      continue;
    const auto Helper=Record.getValueAsString("DecoderMethod");
    auto Lane=xdaNeonLane(Helper);
    auto Dup=xdaNeonDupCount(Helper);
    auto Whole=xdaNeonStructureCount(Helper);
    XdaArmListLane Form;
    unsigned Count, Stride;
    if (Lane) {
      Form=XdaArmListLane::Indexed;
      Count=Lane->Members;
      const unsigned Width=armTransferFixedBit(Record,10)|(armTransferFixedBit(Record,11)<<1);
      Stride=Count>1 && Width>0 ? 1+armTransferFixedBit(Record,4+Width) : 1;
    } else if (Dup>=3 || Whole>=3) {
      Form=Dup ? XdaArmListLane::All : XdaArmListLane::None;
      Count=Dup ? Dup : Whole;
      Stride=1+armTransferFixedBit(Record,Dup?5:8);
    } else {
      continue;
    }
    unsigned Offset;
    const bool Writeback=I.Operands.hasOperandNamed("Rm",Offset) &&
        I.Operands[Offset].Rec->getName()=="am6offset";
    const auto Name=Record.getValueAsString("AsmString").split('\t').first;
    if (!Transfers.try_emplace({Name,Form,Count,Stride,Writeback},ID).second)
      PrintFatalError(Record.getLoc(),"xda ARM structure transfer: ambiguous real record");
  }
  return Transfers;
}

bool emitArmTransferConversion(raw_ostream &OS, const CodeGenInstruction &Pseudo,
    const CodeGenInstruction &Real, unsigned Opcode, const XdaArmVectorList &List) {
  std::optional<unsigned> Vector, Address, Offset, Condition;
  for (const auto &O:Pseudo.Operands) {
    if (O.Rec->getName().starts_with("VecList")) Vector=O.MIOperandNo;
    else if (O.PrinterMethodName=="printAddrMode6Operand") Address=O.MIOperandNo;
    else if (O.Rec->getName()=="rGPR") Offset=O.MIOperandNo;
    else if (O.Rec->getName()=="pred") Condition=O.MIOperandNo;
    else return false;
  }
  if (!Vector || !Address || !Condition) return false;
  const auto Value=[](unsigned Slot) { return "original["+utostr(Slot)+"u]"; };
  std::string Body;
  raw_string_ostream Conversion(Body);
  unsigned Member=0;
  for (const auto &O:Real.Operands) {
    const auto Kind=O.Rec->getName();
    if (Kind=="DPR" && O.MINumOperands==1) {
      if (const int Tied=O.getTiedRegister(); Tied>=0) {
        Conversion << "mi.push(mi.operands[" << Tied << "u]);\n";
      } else {
        Conversion << "mi.push_reg(neon_single[first_member + " << Member++ * List.Spacing
                   << "u]);\n";
      }
    } else if (O.Name=="wb" && Kind=="GPR" && O.MINumOperands==1) {
      Conversion << "mi.push(" << Value(*Address) << ");\n";
    } else if (O.PrinterMethodName=="printAddrMode6Operand" && O.MINumOperands==2) {
      Conversion << "mi.push(" << Value(*Address) << ");\n"
                 << "mi.push(" << Value(*Address+1) << ");\n";
    } else if (Kind=="am6offset" && O.MINumOperands==1) {
      if (Offset) Conversion << "mi.push(" << Value(*Offset) << ");\n";
      else Conversion << "mi.push_reg(0u);\n";
    } else if (Kind=="nohash_imm" && O.MINumOperands==1 && List.Lane==XdaArmListLane::Indexed) {
      Conversion << "mi.push(" << Value(*Vector+1) << ");\n";
    } else if (Kind=="pred" && O.MINumOperands==2) {
      Conversion << "mi.push(" << Value(*Condition) << ");\n"
                 << "mi.push(" << Value(*Condition+1) << ");\n";
    } else {
      return false;
    }
  }
  if (Member!=List.Count) return false;
  OS << "let original = mi.operands;\nmi.operands = Dsa[op.Value; 16u];\nmi.clear();\nmi.opcode = " << Opcode << "u;\n" << Conversion.str();
  return true;
}
} // namespace
