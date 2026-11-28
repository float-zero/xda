// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Lower complete LLVM AM immediate operand fields, then keep the addressing
// value as one typed memory operand in the shared execution row.
bool armMemoryPrinter(StringRef Method) {
  return Method=="printAddrModeImm12Operand<false>" ||
         Method=="printThumbAddrModeImm5S1Operand" ||
         Method=="printThumbAddrModeImm5S2Operand" ||
         Method=="printThumbAddrModeImm5S4Operand" ||
         Method=="printThumbAddrModeSPOperand";
}

bool lowerArmMemoryOperand(const CGIOperandList::OperandInfo &Operand,RunInst &D,
                           RunOp &O,CodeGenTarget &T,StringRef Encoder,
                           StringRef Decoder,StringRef Printer) {
  auto *R=Operand.Rec;
  if (!R->isSubClassOf("MemOperand") || Operand.MINumOperands!=2 ||
      !armMemoryPrinter(Printer)) return false;
  auto *Info=R->getValueAsDag("MIOperandInfo");
  if (Info->getNumArgs()!=2) return false;
  auto *Base=dyn_cast<DefInit>(Info->getArg(0));
  auto *Offset=dyn_cast<DefInit>(Info->getArg(1));
  if (!Base || !Offset || Offset->getDef()->getName()!="i32imm") return false;
  auto *Class=Base->getDef();
  if (!Class->isSubClassOf("RegisterClass")) return false;
  auto &Bank=T.getRegBank();
  const auto *GPR=Bank.getRegClass(R->getRecords().getDef("GPR"));
  O.Kind=RunKind::Memory;
  O.Allowed=0;
  for (auto *Reg:Bank.getRegClass(Class)->getOrder()) {
    if (!llvm::is_contained(GPR->getOrder(),Reg)) return false;
    auto E=runBits(Reg,"HWEncoding");
    if (E>=16) return false;
    O.Allowed|=1u<<E;
  }

  if (Encoder=="getAddrModeImm12OpValue" &&
      Printer=="printAddrModeImm12Operand<false>" && D.Size==4) {
    O.Width=17;
    if (Decoder=="DecodeAddrModeImm12Operand" && D.Modes==1) {
      O.Source=RunSource::ArmMemoryImmediate;
      return armBindingWidth(O,17);
    }
    if (Decoder=="DecodeT2AddrModeImm12" && D.Modes==2) {
      O.Source=RunSource::ThumbMemoryImmediate;
      // The decoder switches to literal addressing or rejects PC as a base.
      // Literal forms are separate records.
      O.Allowed&=~(1u<<15);
      unsigned Mask=0;
      for (auto Bit:O.Bits) {
        if (Bit.second>=17) return false;
        Mask|=1u<<Bit.second;
      }
      return Mask==0x1efff && O.Bits.size()==16;
    }
    return false;
  }

  if (D.Size!=2 || D.Modes!=2 || !armBindingWidth(O,8)) return false;
  O.Width=8;
  if (Encoder=="getAddrModeISOpValue" && Decoder=="DecodeThumbAddrModeIS") {
    O.Source=RunSource::ThumbMemoryScaled;
    if (Printer=="printThumbAddrModeImm5S1Operand") O.Shift=0;
    else if (Printer=="printThumbAddrModeImm5S2Operand") O.Shift=1;
    else if (Printer=="printThumbAddrModeImm5S4Operand") O.Shift=2;
    else return false;
    return O.Allowed==0xff;
  }
  if (Encoder=="getAddrModeThumbSPOpValue" && Decoder=="DecodeThumbAddrModeSP" &&
      Printer=="printThumbAddrModeSPOperand") {
    O.Source=RunSource::ThumbMemoryStack;
    O.Shift=2;
    O.Allowed=1u<<13;
    return true;
  }
  return false;
}

bool armWholeRegisterLoad(const CodeGenInstruction &I) {
  for (auto *P:I.TheDef->getValueAsListInit("Pattern")->getValues()) {
    auto *Set=dyn_cast<DagInit>(P);
    if (!Set || Set->getNumArgs()!=2) continue;
    auto *Load=dyn_cast<DagInit>(Set->getArg(1));
    auto *Frag=Load?dyn_cast<DefInit>(Load->getOperator()):nullptr;
    if (!Frag || !Frag->getDef()->isSubClassOf("PatFrag")) continue;
    auto *Full=dyn_cast<BitInit>(Frag->getDef()->getValueInit("IsNonExtLoad"));
    if (Full && Full->getValue() && Frag->getDef()->isValueUnset("MemoryVT")) return true;
  }
  return false;
}

bool lowerArmMemoryDecoder(const CodeGenInstruction &I,StringRef Method,RunInst &D,ArrayRef<unsigned> Conditions,
                           ArrayRef<unsigned> Flags) {
  if (Method!="DecodeT2LoadImm12" || D.Modes!=2 || D.Size!=4 ||
      Conditions.size()!=1 || Conditions.front()+1!=D.Ops.size() ||
      !D.Ops.back().Bits.empty() || !Flags.empty()) return false;
  if (D.Ops.size()!=2 && D.Ops.size()!=3) return false;
  if (D.Ops[D.Ops.size()-2].Source!=RunSource::ThumbMemoryImmediate) return false;
  if (D.Ops.size()==3) {
    auto &Reg=D.Ops.front();
    if (Reg.Kind!=RunKind::Register || !armBindingWidth(Reg,4)) return false;
    // Only the full-register load may target PC. In extending loads these
    // encodings are reserved or select the separately generated prefetch.
    if (!armWholeRegisterLoad(I)) Reg.Allowed&=~(1u<<15);
  }
  return true;
}
