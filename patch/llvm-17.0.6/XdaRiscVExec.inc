// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// RISC-V adapter for normalized fixed encoding rows.

enum class RVCBinding {
  Plain, RdRs1ImmZero, FixedRdSImm, FixedRdRs1UImm, FixedRdRs2, FixedRdRs1Rs2, Missing
};
RVCBinding rvcBindings(StringRef Method) {
  if (Method.empty()) return RVCBinding::Plain;
  if (Method=="decodeRVCInstrRdRs1ImmZero") return RVCBinding::RdRs1ImmZero;
  if (Method=="decodeRVCInstrRdSImm") return RVCBinding::FixedRdSImm;
  if (Method=="decodeRVCInstrRdRs1UImm") return RVCBinding::FixedRdRs1UImm;
  if (Method=="decodeRVCInstrRdRs2") return RVCBinding::FixedRdRs2;
  if (Method=="decodeRVCInstrRdRs1Rs2") return RVCBinding::FixedRdRs1Rs2;
  return RVCBinding::Missing;
}
bool rvcBindingComplete(RVCBinding Binding, const RunInst &D) {
  if (Binding==RVCBinding::Plain) return true;
  if (D.Size!=2) return false;
  auto Register=[&](unsigned I) {
    return I<D.Ops.size() && D.Ops[I].Kind==RunKind::Register && D.Ops[I].Bits.size()==5;
  };
  auto ZeroRegister=[&](unsigned I) {
    return I<D.Ops.size() && D.Ops[I].Kind==RunKind::Register &&
           D.Ops[I].Source==RunSource::Constant && D.Ops[I].Width==0;
  };
  auto Immediate=[&](unsigned I, unsigned Fields) {
    return I<D.Ops.size() && D.Ops[I].Kind==RunKind::Immediate && D.Ops[I].Bits.size()==Fields;
  };
  switch (Binding) {
  case RVCBinding::RdRs1ImmZero:
    return D.Ops.size()==3 && D.Ops[0].Source==RunSource::Tied &&
           D.Ops[0].Width==1 && Register(1) && Immediate(2,0) &&
           D.Ops[2].Source==RunSource::Constant && D.Ops[2].Width==0;
  case RVCBinding::FixedRdSImm:
    return D.Ops.size()==2 && ZeroRegister(0) && Immediate(1,6);
  case RVCBinding::FixedRdRs1UImm:
    return D.Ops.size()==3 && ZeroRegister(0) && ZeroRegister(1) && Immediate(2,6);
  case RVCBinding::FixedRdRs2:
    return D.Ops.size()==2 && ZeroRegister(0) && Register(1);
  case RVCBinding::FixedRdRs1Rs2:
    return D.Ops.size()==3 && ZeroRegister(0) && ZeroRegister(1) && Register(2);
  case RVCBinding::Plain: return true;
  case RVCBinding::Missing: return false;
  }
  llvm_unreachable("invalid RISC-V decoder binding");
}
bool LowerRiscVOperands(const CodeGenInstruction &I, RunInst &D, CodeGenTarget &T) {
  const auto *R=I.TheDef;
  const auto Binding=rvcBindings(R->getValueAsString("DecoderMethod"));
  if (Binding==RVCBinding::Missing) return false;
  bool OK=true;
  auto *B=R->getValueAsBitsInit("Inst");
  const FixedFields Fields(*B,B->getNumBits(),D);
  for(const auto &Operand:I.Operands) {
    RunOp O; auto *OR=Operand.Rec;
    Record *RC=OR->isSubClassOf("RegisterClass")?OR:OR->isSubClassOf("RegisterOperand")?OR->getValueAsDef("RegClass"):nullptr;
    if(RC) {
      StringRef Name=RC->getName();
      if(Name.starts_with("GPR")||Name=="SP") O.Bank=5;
      else if(Name.starts_with("FPR32")) O.Bank=6;
      else if(Name.starts_with("FPR64")) O.Bank=7;
      else { OK=false; break; }
      O.Kind=RunKind::Register; O.Width=32; O.Allowed=0;
      auto *Class=T.getRegBank().getRegClass(RC);
      for(auto *Reg:Class->getOrder()) { unsigned E=runBits(Reg,"HWEncoding"); if(E<32) O.Allowed|=1u<<E; }
      if(Name=="GPRC"||Name=="FPR32C"||Name=="FPR64C") O.Bias=8;
    } else if (Binding==RVCBinding::RdRs1ImmZero && OR->getValue("ParserMatchClass") &&
               OR->getValueAsDef("ParserMatchClass")==R->getRecords().getDef("ImmZeroAsmOperand")) {
      O.Kind=RunKind::Immediate;
      O.Source=RunSource::Constant;
    } else {
      if(!OR->getValue("DecoderMethod")) { OK=false; break; }
      StringRef M=OR->getValueAsString("DecoderMethod"); O.Kind=RunKind::Immediate;
      O.Signed=M.starts_with("decodeSImm"); O.NonZero=M.contains("NonZero");
      O.Shift=M.starts_with("decodeSImmOperandAndLsl1")?1:0;
      if(M=="decodeFRMArg") { O.Source=RunSource::Rounding; O.Width=3; }
      else if(M=="decodeCLUIImmOperand") { O.Source=Binding==RVCBinding::FixedRdSImm?RunSource::CompressedLuiHint:RunSource::CompressedLui; O.Width=20; O.NonZero=1; }
      else {
        if(!O.Signed&&!M.starts_with("decodeUImm")) { OK=false; break; }
        size_t L=M.find('<'), E=M.find('>'); unsigned W=0;
        if(L==StringRef::npos||E==StringRef::npos||M.slice(L+1,E).getAsInteger(10,W)||!W||W>64) { OK=false; break; }
        O.Width=W;
      }
      if(OR->getName().starts_with("uimmlog2xlen")) O.Source=RunSource::XLenImmediate;
    }
    Fields.bind(Operand.Name,O);
    if(O.Bits.empty() && O.Source!=RunSource::Constant) {
      bool Bound=false; unsigned J=0;
      if(O.Kind==RunKind::Register&&O.Allowed&&!(O.Allowed&(O.Allowed-1))) { O.Source=RunSource::Constant; O.Width=__builtin_ctz(O.Allowed); O.Bias=0; Bound=true; }
      if(!Bound) for(const auto &Other:I.Operands) {
        if(Other.getTiedRegister()==int(Operand.MIOperandNo)) { O.Source=RunSource::Tied; O.Kind=RunKind::Tied; O.Width=J; Bound=true; break; }
        ++J;
      }
      if(!Bound&&Operand.getTiedRegister()>=0) { O.Source=RunSource::Tied; O.Kind=RunKind::Tied; O.Width=Operand.getTiedRegister(); Bound=true; }
      if(!Bound&&O.Kind==RunKind::Register&&O.Allowed&&!(O.Allowed&(O.Allowed-1))) {
        O.Source=RunSource::Constant; O.Width=__builtin_ctz(O.Allowed); O.Bias=0; Bound=true;
      }
      if(!Bound) OK=false;
    }
    D.Ops.push_back(O);
  }
  if (!Fields.complete(D,FixedUnsetBits::Reject)) OK=false;
  return OK && rvcBindingComplete(Binding,D);
}
