// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Scalar decoder contracts ported from LLVM 17.0.6 RISCVDisassembler.cpp and
// ARMDisassembler.cpp. The record-derived register-class maps are shared.
namespace {
enum class XdaImmediateDecode {
  Unsigned, Signed, SignedLsl1, UnsignedNonZero, SignedNonZero,
  Rounding, CompressedLui, ZcmpRegisterList, ThumbModified,
  WidthComplement, ThumbShiftControl, ThumbLongBranch, UnsignedLsl1, UnsignedLsl2,
  ExclusiveUpperBound, VPTMask, Coprocessor, SignedMagnitude7, SignedMagnitude8, NonzeroLongShift, ArmBitfieldMask
};
struct XdaDecodeImmediate {
  XdaImmediateDecode Kind;
  unsigned Width;
};
enum class XdaRegisterGate { None, RVReduced, ArmV8SP, ArmD32 };
struct XdaDecodeRegister {
  // Register ID at each encoded position. Zero denotes an absent encoding.
  std::vector<unsigned> Entries;
  XdaRegisterGate Gate = XdaRegisterGate::None;
  uint32_t SoftMask = 0;
};
enum class XdaArmStatusOperand { Condition, Flags };
struct XdaDecodeArmStatus { XdaArmStatusOperand Kind; unsigned CPSR; };
struct XdaDecodeVMask { unsigned V0; };
enum class XdaArmShiftForm { Immediate, Register };
struct XdaDecodeArmShift { XdaArmShiftForm Form; XdaDecodeRegister Register; };
enum class XdaArmAddressForm { ThumbPair, ThumbScaled, ThumbStack, ThumbRegisterShift, ArmRegisterShift,
                               ArmOffset12, ThumbOffset12, ArmMode5, ThumbSigned8,
                               ThumbSigned7, ThumbSigned7Compact, MveRegisterPair, ThumbUnsigned8, PostIndexedReg };
struct XdaDecodeArmAddress { XdaArmAddressForm Form; XdaDecodeRegister Base; unsigned Scale; };
enum class XdaArmListForm { Mask, SinglePrecision, DoublePrecision };
struct XdaDecodeArmList { XdaArmListForm Form; XdaDecodeRegister Register; };
struct XdaDecodeDeferredPredicate {};
enum class XdaArmSystem { Mask, Banked };
struct XdaDecodeArmSystem { XdaArmSystem Kind; };
struct XdaDecodePowerTwo { unsigned Minimum, Maximum; };
struct XdaDecodeMveCondition { XdaMveCompareDomain Domain; };
struct XdaDecodePlain {};
struct XdaDecodeBranchFuture { bool Signed, Negate, AllowZero; unsigned Width; };
struct XdaDecodeBranchAfter {};
using XdaScalarDecode = std::variant<XdaDecodePlain, XdaDecodeImmediate, XdaDecodeRegister,
                                    XdaDecodeArmStatus, XdaDecodeVMask, XdaDecodeArmShift,
                                    XdaDecodeArmAddress, XdaDecodeArmList,
                                    XdaDecodeDeferredPredicate, XdaDecodeArmSystem, XdaDecodeMveCondition, XdaDecodePowerTwo,
                                    XdaDecodeBranchFuture, XdaDecodeBranchAfter>;

std::optional<XdaDecodeImmediate> riscVImmediateDecoder(StringRef Helper) {
  if (Helper=="decodeZcmpRlist")
    return XdaDecodeImmediate{XdaImmediateDecode::ZcmpRegisterList, 4};
  if (Helper=="decodeZcmpSpimm")
    return XdaDecodeImmediate{XdaImmediateDecode::Unsigned, 2};
  if (Helper=="decodeFRMArg")
    return XdaDecodeImmediate{XdaImmediateDecode::Rounding, 3};
  if (Helper=="decodeCLUIImmOperand")
    return XdaDecodeImmediate{XdaImmediateDecode::CompressedLui, 6};
  auto [Method, Parameter] = Helper.split('<');
  unsigned Width = 0;
  if (!Parameter.consume_back(">") || Parameter.getAsInteger(10, Width) ||
      Width == 0 || Width > 64)
    return {};
  if (Method=="decodeUImmOperand")
    return XdaDecodeImmediate{XdaImmediateDecode::Unsigned, Width};
  if (Method=="decodeSImmOperand")
    return XdaDecodeImmediate{XdaImmediateDecode::Signed, Width};
  if (Method=="decodeSImmOperandAndLsl1")
    return XdaDecodeImmediate{XdaImmediateDecode::SignedLsl1, Width};
  if (Method=="decodeUImmNonZeroOperand")
    return XdaDecodeImmediate{XdaImmediateDecode::UnsignedNonZero, Width};
  if (Method=="decodeSImmNonZeroOperand")
    return XdaDecodeImmediate{XdaImmediateDecode::SignedNonZero, Width};
  return {};
}

enum class XdaRegisterProjection { Whole, FirstSubregister, AllocationIndex };
std::optional<XdaDecodeRegister> xdaRegisterDecodeMap(CodeGenTarget &Target,
                                                      StringRef ClassName,
                                                      unsigned Bias = 0,
                                                      XdaRegisterProjection Projection = XdaRegisterProjection::Whole) {
  auto &Bank = Target.getRegBank();
  const auto &Classes = Bank.getRegClasses();
  auto Class = llvm::find_if(Classes, [&](const CodeGenRegisterClass &Candidate) {
    return Candidate.getName()==ClassName;
  });
  if (Class==Classes.end()) return {};
  XdaDecodeRegister Map;
  Map.Entries.resize(32);
  unsigned ClassIndex = 0;
  for (auto *Member : Class->getOrder()) {
    const Record *Encoded = Member;
    if (Projection==XdaRegisterProjection::FirstSubregister) {
      auto Subs = Member->getValueAsListOfDefs("SubRegs");
      if (Subs.empty()) return {};
      Encoded = Subs.front();
    }
    const auto *Encoding = Encoded->getValueAsBitsInit("HWEncoding");
    unsigned Value = 0;
    for (unsigned Bit = 0; Bit < Encoding->getNumBits(); ++Bit) {
      const auto *Literal = dyn_cast<BitInit>(Encoding->getBit(Bit));
      if (!Literal || Bit >= 32) return {};
      if (Literal->getValue()) Value |= 1u << Bit;
    }
    if (Projection==XdaRegisterProjection::AllocationIndex) Value=ClassIndex;
    ++ClassIndex;
    if (Value < Bias || Value - Bias >= Map.Entries.size()) return {};
    auto &Slot = Map.Entries[Value - Bias];
    if (Slot) return {};
    Slot = Bank.getReg(Member)->EnumValue;
  }
  while (!Map.Entries.empty() && !Map.Entries.back())
    Map.Entries.pop_back();
  if (Map.Entries.empty()) return {};
  return Map;
}

// Map only the upstream register helpers that use the register class's actual
// hardware encodings directly. Pair, restricted, and operand-producing
// helpers own separate rules, even if their spelling ends in RegisterClass.
CodeGenRegister *fixedRegisterRecord(CodeGenTarget &Target, StringRef Name) {
  auto &Records=Target.getInstructionsByEnumValue().front()->TheDef->getRecords();
  auto *Reg=Records.getDef(Name);
  return Reg?Target.getRegBank().getReg(Reg):nullptr;
}

std::optional<XdaDecodeRegister> xdaScalarRegisterDecoder(CodeGenTarget &Target, StringRef Helper) {
  auto Class = Helper;
  if (!Class.consume_front("Decode") || !Class.consume_back("RegisterClass"))
    return {};
  if (Target.getName()=="RISCV") {
    if (Class=="GPR" || Class=="GPRNoX0" || Class=="GPRNoX0X2")
      if (auto Map = xdaRegisterDecodeMap(Target, Class)) {
        Map->Gate = XdaRegisterGate::RVReduced;
        return Map;
      }
    if (Class=="GPRC" || Class=="FPR32C" || Class=="FPR64C")
      return xdaRegisterDecodeMap(Target, Class, 8);
    if (Class=="FPR16" || Class=="FPR32" || Class=="FPR64" || Class=="VR" ||
        Class=="VRM2" || Class=="VRM4" || Class=="VRM8")
      return xdaRegisterDecodeMap(Target, Class);
    if (Class=="SR07")
      return xdaRegisterDecodeMap(Target, Class, 0, XdaRegisterProjection::AllocationIndex);
    if (Class=="GPRPF64") {
      auto Map = xdaRegisterDecodeMap(Target, "GPR");
      if (!Map) return {};
      for (unsigned I=1;I<Map->Entries.size();I+=2) Map->Entries[I]=0;
      return Map;
    }
  }
  if (Target.getName()!="ARM") return {};
  auto Direct = [&](StringRef Bank) { return xdaRegisterDecodeMap(Target, Bank); };
  if (Class=="HPR") return Direct("SPR"); // LLVM's HPR adds the corresponding S register.
  if (Class=="GPR" || Class=="tGPR" || Class=="SPR" || Class=="GPRsp" ||
      Class=="SPR_8" || Class=="DPR_VFP2" || Class=="DPR_8" ||
      Class=="MQPR" || Class=="MQQPR" || Class=="MQQQQPR")
    return Direct(Class);
  if (Class=="DPair")
    return xdaRegisterDecodeMap(Target, Class, 0, XdaRegisterProjection::FirstSubregister);
  if (Class=="QPR") {
    auto Map = Direct(Class);
    if (!Map || Map->Entries.size()>16) return {};
    std::vector<unsigned> Even(32);
    for (unsigned I=0;I<Map->Entries.size();++I) Even[I*2]=Map->Entries[I];
    Map->Entries=std::move(Even);
    return Map;
  }
  if (Class=="DPR") {
    auto Map = Direct(Class);
    if (Map) Map->Gate=XdaRegisterGate::ArmD32;
    return Map;
  }
  if (Class=="GPRPair" || Class=="GPRPairnosp") {
    auto Map = Direct("GPRPair");
    if (!Map || Map->Entries.size()!=13) return {};
    Map->Entries.resize(14);
    for (unsigned I=1;I<14;I+=2) Map->Entries[I]=Map->Entries[I-1];
    Map->SoftMask=0x2aaa; // Odd encoded first register.
    if (Class=="GPRPairnosp") Map->SoftMask|=0x3800; // First register above r10.
    return Map;
  }

  auto Map = Class=="GPRwithZR" || Class=="GPRwithZRnosp" ? Direct("GPRwithZR") : Direct("GPR");
  if (!Map || Map->Entries.size()!=16) return {};
  if (Class=="GPRnopc" || Class=="rGPR") Map->SoftMask=1u<<15;
  else if (Class=="GPRnosp" || Class=="GPRwithZR") Map->SoftMask=1u<<13;
  else if (Class=="GPRwithZRnosp") Map->Entries[13]=0;
  else if (Class=="tGPROdd") {
    Map->Entries.erase(Map->Entries.begin());
    Map->Entries.resize(11);
  } else if (Class=="tGPREven") {
    Map->Entries.resize(15);
  } else if (Class=="CLRMGPR" || Class=="GPRwithAPSR" || Class=="GPRwithAPSR_NZCV" || Class=="GPRwithAPSR_NZCVnosp") {
    StringRef Reg = Class=="CLRMGPR" ? "APSR" : "APSR_NZCV";
    auto *Special = fixedRegisterRecord(Target, Reg);
    if (!Special) return {};
    Map->Entries[15]=Special->EnumValue;
    if (Class=="CLRMGPR") Map->Entries[13]=0;
    if (Class=="GPRwithAPSR_NZCVnosp") Map->SoftMask=1u<<13;
  } else if (Class=="tcGPR") {
    // LLVM also admits r9 in this decoder although tcGPR excludes it.
    constexpr uint32_t Allowed=0x120f;
    for (unsigned I=0;I<Map->Entries.size();++I)
      if (!(Allowed & (1u<<I))) Map->Entries[I]=0;
  } else {
    return {};
  }
  if (Class=="rGPR") Map->Gate=XdaRegisterGate::ArmV8SP;
  return Map;
}

std::optional<XdaScalarDecode> xdaScalarDecoder(CodeGenTarget &Target, StringRef Helper) {
  if (Helper.empty()) return XdaDecodePlain{};
  if (Target.getName()=="RISCV") {
    if (auto Immediate = riscVImmediateDecoder(Helper)) return *Immediate;
    if (Helper=="decodeVMaskReg") {
      auto *V0 = fixedRegisterRecord(Target, "V0");
      if (!V0) PrintFatalError("xda RISC-V decoder: missing V0 register");
      return XdaDecodeVMask{V0->EnumValue};
    }
  }
  if (Target.getName()=="ARM") {
    if (Helper=="DecodeCoprocessor")
      return XdaDecodeImmediate{XdaImmediateDecode::Coprocessor,4};
    // LLVM deliberately leaves both forms for post-decode insertion, where
    // the stream predicate and the tied inactive register are available.
    if (Helper=="DecodeVpredROperand" || Helper=="DecodeVpredNOperand")
      return XdaDecodeDeferredPredicate{};
    using List = XdaArmListForm;
    auto RegisterList = [&](List Form, StringRef Register) -> std::optional<XdaScalarDecode> {
      if (auto Map = xdaScalarRegisterDecoder(Target, Register))
        return XdaDecodeArmList{Form, std::move(*Map)};
      return {};
    };
    if (Helper=="DecodeRegListOperand")
      return RegisterList(List::Mask, "DecodeGPRRegisterClass");
    if (Helper=="DecodeSPRRegListOperand")
      return RegisterList(List::SinglePrecision, "DecodeSPRRegisterClass");
    if (Helper=="DecodeDPRRegListOperand")
      return RegisterList(List::DoublePrecision, "DecodeDPRRegisterClass");
    using Address = XdaArmAddressForm;
    auto Memory = [&](Address Form, StringRef Register, unsigned Scale = 0)
        -> std::optional<XdaScalarDecode> {
      if (auto Base = xdaScalarRegisterDecoder(Target, Register))
        return XdaDecodeArmAddress{Form, std::move(*Base), Scale};
      return {};
    };
    if (auto Domain=xdaMveCompareDomain(Helper)) return XdaDecodeMveCondition{*Domain};
    if (Helper=="DecodeLongShiftOperand")
      return XdaDecodeImmediate{XdaImmediateDecode::NonzeroLongShift,5};
    if (Helper=="DecodeBitfieldMaskOperand")
      return XdaDecodeImmediate{XdaImmediateDecode::ArmBitfieldMask,10};
    auto Bounds=Helper;
    if (Bounds.consume_front("DecodePowerTwoOperand<") && Bounds.consume_back(">")) {
      auto [Minimum,Maximum]=Bounds.split(',');
      unsigned Low,High;
      if (Minimum.trim().getAsInteger(10,Low) || Maximum.trim().getAsInteger(10,High) ||
          Low>High || High>63) return {};
      return XdaDecodePowerTwo{Low,High};
    }
    if (Helper=="DecodeMSRMask") return XdaDecodeArmSystem{XdaArmSystem::Mask};
    if (Helper=="DecodeBankedReg") return XdaDecodeArmSystem{XdaArmSystem::Banked};
    if (Helper=="DecodePostIdxReg")
      return Memory(Address::PostIndexedReg, "DecodeGPRnopcRegisterClass");
    if (Helper=="DecodeThumbAddrModeRR")
      return Memory(Address::ThumbPair, "DecodetGPRRegisterClass");
    if (Helper=="DecodeThumbAddrModeIS")
      return Memory(Address::ThumbScaled, "DecodetGPRRegisterClass");
    if (Helper=="DecodeThumbAddrModeSP")
      return Memory(Address::ThumbStack, "DecodeGPRRegisterClass");
    if (Helper=="DecodeThumbAddrModePC")
      return XdaDecodeImmediate{XdaImmediateDecode::UnsignedLsl2,10};
    if (Helper=="DecodeAddrModeImm12Operand")
      return Memory(Address::ArmOffset12, "DecodeGPRRegisterClass");
    if (Helper=="DecodeAddrMode5Operand" || Helper=="DecodeAddrMode5FP16Operand")
      return Memory(Address::ArmMode5, "DecodeGPRRegisterClass");
    if (Helper=="DecodeAddrMode7Operand")
      if (auto Base = xdaScalarRegisterDecoder(Target, "DecodeGPRRegisterClass"))
        return *Base;
    if (Helper=="DecodeT2AddrModeImm12")
      return Memory(Address::ThumbOffset12, "DecodeGPRRegisterClass");
    if (Helper=="DecodeT2AddrModeSOReg")
      return Memory(Address::ThumbRegisterShift, "DecodeGPRRegisterClass");
    if (Helper=="DecodeSORegMemOperand")
      return Memory(Address::ArmRegisterShift, "DecodeGPRRegisterClass");
    if (Helper=="DecodeT2AddrModeImm8")
      return Memory(Address::ThumbSigned8, "DecodeGPRRegisterClass");
    if (Helper=="DecodeT2AddrModeImm8s4")
      return Memory(Address::ThumbSigned8, "DecodeGPRRegisterClass", 2);
    if (Helper=="DecodeT2Imm8S4")
      return XdaDecodeImmediate{XdaImmediateDecode::SignedMagnitude8,2};
    if (Helper=="DecodeT2Imm7S4")
      return XdaDecodeImmediate{XdaImmediateDecode::SignedMagnitude7,2};
    StringRef Imm7=Helper;
    if (Imm7.consume_front("DecodeT2Imm7<") && Imm7.consume_back(">")) {
      unsigned Shift;
      if (!Imm7.getAsInteger(10,Shift) && Shift<=3)
        return XdaDecodeImmediate{XdaImmediateDecode::SignedMagnitude7,Shift};
    }
    if (Helper=="DecodeT2AddrModeImm7s4")
      return Memory(Address::ThumbSigned7, "DecodeGPRnopcRegisterClass", 2);
    for (auto [Name, Register, Form] : {
           std::tuple<StringRef,StringRef,Address>{"DecodeTAddrModeImm7", "DecodetGPRRegisterClass", Address::ThumbSigned7Compact},
           {"DecodeT2AddrModeImm7", "DecodeGPRnopcRegisterClass", Address::ThumbSigned7},
           {"DecodeMveAddrModeQ", "DecodeMQPRRegisterClass", Address::ThumbSigned7Compact}}) {
      StringRef Arguments=Helper;
      if (!Arguments.consume_front(Name) || !Arguments.consume_front("<") ||
          !Arguments.consume_back(">")) continue;
      auto Parts=Arguments.split(',');
      unsigned Scale, Writeback=0;
      if (Parts.first.trim().getAsInteger(10,Scale) || Scale>3) return {};
      if (Name=="DecodeT2AddrModeImm7") {
        if (Parts.second.trim().getAsInteger(10,Writeback) || Writeback>1) return {};
      } else if (!Parts.second.empty()) {
        return {};
      }
      return Memory(Form,Writeback?"DecoderGPRRegisterClass":Register,Scale);
    }
    if (Helper=="DecodeMveAddrModeRQ")
      return Memory(Address::MveRegisterPair, "DecodeGPRnopcRegisterClass");
    if (Helper=="DecodeT2AddrModeImm0_1020s4")
      return Memory(Address::ThumbUnsigned8, "DecodeGPRnopcRegisterClass");
    if (Helper=="DecodeThumbBLTargetOperand" || Helper=="DecodeThumbBLXOffset")
      return XdaDecodeImmediate{XdaImmediateDecode::ThumbLongBranch,25};
    if (Helper=="DecodeVPTMaskOperand")
      return XdaDecodeImmediate{XdaImmediateDecode::VPTMask,4};
    if (Helper=="DecodeThumbBROperand")
      return XdaDecodeImmediate{XdaImmediateDecode::SignedLsl1,12};
    if (Helper=="DecodeThumbBCCTargetOperand")
      return XdaDecodeImmediate{XdaImmediateDecode::SignedLsl1,9};
    if (Helper=="DecodeT2BROperand")
      return XdaDecodeImmediate{XdaImmediateDecode::Signed,21};
    if (Helper=="DecodeThumbCmpBROperand")
      return XdaDecodeImmediate{XdaImmediateDecode::UnsignedLsl1,7};
    if (Helper=="DecodePredNoALOperand")
      return XdaDecodeImmediate{XdaImmediateDecode::ExclusiveUpperBound,14};
    if (Helper=="DecodeMemBarrierOption" || Helper=="DecodeInstSyncBarrierOption")
      return XdaDecodeImmediate{XdaImmediateDecode::ExclusiveUpperBound,16};
    if (Helper=="DecodeT2SOImm")
      return XdaDecodeImmediate{XdaImmediateDecode::ThumbModified,12};
    if (Helper=="DecodeT2ShifterImmOperand")
      return XdaDecodeImmediate{XdaImmediateDecode::ThumbShiftControl,7};
    if (Helper=="DecodeBFAfterTargetOperand") return XdaDecodeBranchAfter{};
    auto BranchFuture=Helper;
    if (BranchFuture.consume_front("DecodeBFLabelOperand<") && BranchFuture.consume_back(">")) {
      SmallVector<StringRef,4> Fields;
      BranchFuture.split(Fields,',', -1, true);
      if (Fields.size()!=4) return {};
      unsigned Width=0;
      if (Fields[3].trim().getAsInteger(10,Width) || Width==0 || Width>=31) return {};
      for (unsigned N=0;N!=3;++N)
        if (Fields[N].trim()!="true" && Fields[N].trim()!="false") return {};
      return XdaDecodeBranchFuture{Fields[0].trim()=="true", Fields[1].trim()=="true",
                                   Fields[2].trim()=="true", Width};
    }
    StringRef WidthText=Helper;
    if (WidthText.consume_front("DecodeShiftRight") && WidthText.consume_back("Imm")) {
      unsigned Width;
      if (!WidthText.getAsInteger(10,Width) && (Width==8 || Width==16 || Width==32 || Width==64))
        return XdaDecodeImmediate{XdaImmediateDecode::WidthComplement,Width};
    }
    if (Helper=="DecodeSORegImmOperand" || Helper=="DecodeSORegRegOperand") {
      bool ByRegister=Helper=="DecodeSORegRegOperand";
      auto Register=xdaScalarRegisterDecoder(Target,
          ByRegister?"DecodeGPRnopcRegisterClass":"DecoderGPRRegisterClass");
      if (!Register) return {};
      return XdaDecodeArmShift{ByRegister?XdaArmShiftForm::Register:XdaArmShiftForm::Immediate,
                               std::move(*Register)};
    }
  }
  if (Target.getName()=="ARM" &&
      (Helper=="DecodePredicateOperand" || Helper=="DecodeCCOutOperand")) {
    auto *CPSR = fixedRegisterRecord(Target, "CPSR");
    if (!CPSR) PrintFatalError("xda ARM decoder: missing CPSR register");
    auto Kind = Helper=="DecodePredicateOperand"? XdaArmStatusOperand::Condition : XdaArmStatusOperand::Flags;
    return XdaDecodeArmStatus{Kind, CPSR->EnumValue};
  }
  if (auto Register = xdaScalarRegisterDecoder(Target, Helper)) return *Register;
  return {};
}
} // namespace
