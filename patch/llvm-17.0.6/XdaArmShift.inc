// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Lower LLVM's composite shifter operand without flattening its MC suboperands.
bool armShiftPrinter(StringRef Method) {
  return Method=="printSORegImmOperand" || Method=="printSORegRegOperand" ||
         Method=="printT2SOOperand";
}

bool lowerArmShiftOperand(const CGIOperandList::OperandInfo &Operand,
                          const RunInst &D, RunOp &O, CodeGenTarget &T,
                          StringRef Encoder, StringRef Decoder, StringRef Printer) {
  auto *R=Operand.Rec;
  auto Name=R->getName();
  const bool ByRegister=Name=="so_reg_reg";
  const bool Thumb=Name=="t2_so_reg";
  if (Name!="so_reg_imm" && !ByRegister && !Thumb) return false;
  if (D.Size!=4 || D.Modes!=(Thumb?2u:1u)) return false;
  if (ByRegister) {
    if (Encoder!="getSORegRegOpValue" || Decoder!="DecodeSORegRegOperand" ||
        Printer!="printSORegRegOperand") return false;
    if ((D.Mask&0x90)!=0x90 || (D.Value&0x90)!=0x10) return false;
  } else {
    if (Encoder!=(Thumb?"getT2SORegOpValue":"getSORegImmOpValue") ||
        Decoder!="DecodeSORegImmOperand" ||
        Printer!=(Thumb?"printT2SOOperand":"printSORegImmOperand")) return false;
    if (!Thumb && ((D.Mask&0x10)==0 || (D.Value&0x10)!=0)) return false;
  }

  unsigned Count=ByRegister?3:2;
  auto *Info=R->getValueAsDag("MIOperandInfo");
  if (Operand.MINumOperands!=Count || Info->getNumArgs()!=Count) return false;
  auto *First=dyn_cast<DefInit>(Info->getArg(0));
  auto *Amount=dyn_cast<DefInit>(Info->getArg(Count-1));
  if (!First || !Amount || Amount->getDef()->getName()!="i32imm") return false;
  auto *Class=First->getDef();
  auto Expected=ByRegister?"GPRnopc":Thumb?"rGPR":"GPR";
  if (Class->getName()!=Expected || !Class->isSubClassOf("RegisterClass")) return false;
  if (ByRegister) {
    auto *Second=dyn_cast<DefInit>(Info->getArg(1));
    if (!Second || Second->getDef()!=Class) return false;
  }

  unsigned Binding=0;
  for (auto Bit:O.Bits) {
    if (Bit.second>=12 || (Binding&(1u<<Bit.second))) return false;
    Binding|=1u<<Bit.second;
  }
  if (Binding!=(ByRegister?0xf6f:0xfef)) return false;

  auto &Bank=T.getRegBank();
  unsigned Allowed=0;
  for (auto *Reg:Bank.getRegClass(Class)->getOrder()) {
    auto E=runBits(Reg,"HWEncoding");
    if (E>=16) return false;
    Allowed|=1u<<E;
  }
  // LLVM DecodeSORegImmOperand calls DecoderGPRRegisterClass: SP before v8
  // and PC are SoftFail. The public configurations here are A-profile <= v7.
  if (!ByRegister) Allowed&=~((1u<<13)|(1u<<15));
  if (!Allowed) return false;
  O.Kind=RunKind::ShiftedRegister;
  O.Source=ByRegister?RunSource::ArmShiftRegister:
    Thumb?RunSource::ThumbShiftImmediate:RunSource::ArmShiftImmediate;
  O.Width=12;
  O.Allowed=Allowed;
  return true;
}
