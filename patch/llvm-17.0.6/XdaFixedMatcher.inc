// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compile normalized LLVM matcher classes and conversion steps to XS.
// Target-specific token parsers can supply richer operands to this path.
#include <limits>
#include "XdaRiscVMatcherTokens.inc"
#include "XdaRiscVFloatImmediate.inc"
#include "XdaArmMatcherMemory.inc"
#include "XdaArmMatcherWideMemory.inc"
#include "XdaArmMatcherOmittedOffset.inc"
#include "XdaArmMatcherPostIndex.inc"
#include "XdaArmMatcherSystem.inc"
#include "XdaArmMatcherSystemRegister.inc"
#include "XdaArmMatcherVector.inc"
#include "XdaArmMatcherNeonTransfer.inc"
#include "XdaArmMatcherShiftAlias.inc"
#include "XdaArmMatcherThumbShift.inc"
#include "XdaArmMatcherThumbArith.inc"
#include "XdaArmMatcherScalar.inc"
#include "XdaArmMatcherRegList.inc"
#include "XdaArmMatcherMnemonic.inc"
#include "XdaArmMatcherLiteral.inc"
#include "XdaArmMatcherConstantPool.inc"
#include "XdaArmMatcherPair.inc"
#include "XdaArmMatcherImmediate.inc"
#include "XdaArmMatcherBranch.inc"
#include "XdaArmBranchAddress.inc"
#include "XdaArmBranchFuture.inc"
#include "XdaRiscVMatcherConstraints.inc"

namespace {
enum class XdaFixedTokenKind { Literal, Register, Integer, Rounding, Fence,
                               VectorMask, ZeroMemory, CSR, VectorType,
                               ArmCondition, ArmCCOut, ArmVectorPredicate, ArmVectorPredicateTied, ArmMSRMask, ArmBankedRegister, ArmInterruptFlags, ArmMemoryBarrier, ArmInstructionBarrier, ArmTraceBarrier, ArmCoprocessor, ArmCoprocessorRegister, ArmCoprocessorOption, ArmEndian, ArmAlignedAddress, ArmVectorList, ArmNeonImmediate, ArmFloatImmediate, ArmBlockMask, ArmLaneIndex, ArmPredicateImmediate, ArmSaturate, RegisterList, StackAdjustment, FloatImmediate, ArmModified, ArmScalar, ArmRegList, ArmGPRPair, ThumbModified, ArmMemory, ArmPostIndex, ArmShiftImmediate, ArmShiftRegister, GPRFloatView, ArmAdr, ArmConstantPool };
enum class ArmImmediateTransform { None, Complement, Negate };
enum class ArmImmediateDomain { ArmModified, ThumbModified, Interval };
enum class ArmCoprocessorBank { Any, CDE, GenericThumb };
enum class RiscVSymbolKind { None, Bare, Call, Jump, ThreadOffset };
StringRef riscVSymbolName(RiscVSymbolKind Kind) {
  switch (Kind) {
  case RiscVSymbolKind::Bare: return "Bare";
  case RiscVSymbolKind::Call: return "Call";
  case RiscVSymbolKind::Jump: return "Jump";
  case RiscVSymbolKind::ThreadOffset: return "ThreadOffset";
  case RiscVSymbolKind::None: break;
  }
  llvm_unreachable("not a symbolic operand");
}
enum class XdaTokenDefault { None, DynamicRounding, NoRegister };
enum class XdaIntegerDomain { Width, Interval, XLen, XLenLog2, XLenLog2Half, CompressedLui };
struct XdaFixedTokenRule {
  XdaFixedTokenKind Kind;
  ArmImmediateTransform ArmTransform=ArmImmediateTransform::None;
  ArmImmediateDomain ArmDomain=ArmImmediateDomain::Interval;
  bool ArmWideAliasFallback=false;
  bool LiteralRange=false;
  unsigned Width=0;
  bool Signed=false, NonZero=false;
  bool InsnOpcode=false, CompressedInsnOpcode=false;
  RiscVSymbolKind Symbol=RiscVSymbolKind::None;
  unsigned Alignment=0, Bias=0, OutputScale=0;
  bool OutputNegate=false, PowerOfTwo=false;
  unsigned Complement=0, Divisor=1, DivisorBias=0;
  int64_t Minimum=0, Maximum=0;
  bool NormalizeRV32=false;
  XdaIntegerDomain Domain=XdaIntegerDomain::Width;
  XdaTokenDefault Default=XdaTokenDefault::None;
  std::optional<XdaArmMatcherMemory> Memory;
  std::optional<ArmPostIndex> PostIndex;
  std::optional<ArmBranchAddress> Branch;
  std::optional<ArmScalarClass> Scalar;
  unsigned ScalarThumbPredicate=0;
  std::optional<ArmListClass> RegList;
  uint64_t RegListMask=0;
  unsigned RegListSlot=0, APSR=0, VPR=0;
  std::optional<XdaArmVectorList> VectorList;
  std::optional<XdaArmNeonImmediate> NeonImm;
  uint64_t ArmAlignments=0;
  unsigned ArmConditions=0;
  ArmCoprocessorBank Bank=ArmCoprocessorBank::Any;
  unsigned QualifiedStackRegister=0, StackPredicate=0;
};

std::optional<XdaFixedTokenRule> fixedTokenRule(const xda::MatcherClass &C, bool RISCV) {
  if (!RISCV)
    if (auto Memory=xdaArmMatcherMemory(C)) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmMemory};
      Rule.Memory=Memory;
      return Rule;
    }
  if (!RISCV && !C.Optional) {
    if (C.Parser=="parseSetEndImm" && C.Render=="addImmOperands")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmEndian};
    if (auto List=armListClass(C)) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmRegList};
      Rule.RegList=List;
      return Rule;
    }
    if (auto Scalar=armScalarClass(C)) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmScalar};
      Rule.Scalar=Scalar;
      return Rule;
    }
    if (auto PostIndex=armPostIndexClass(C)) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmPostIndex};
      Rule.PostIndex=PostIndex;
      return Rule;
    }
    if (C.Parser=="parseFPImm" && C.Render=="addFPImmOperands" && C.Predicate=="isFPImm")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmFloatImmediate};
    if (auto Immediate=xdaArmNeonImmediateClass(C)) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmNeonImmediate};
      Rule.NeonImm=Immediate;
      return Rule;
    }
    auto Lane=StringRef(C.Predicate);
    if (C.Parser.empty() && Lane.consume_front("isVectorIndex") &&
        C.Render=="addVectorIndex"+Lane.str()+"Operands") {
      unsigned Width;
      if (!Lane.getAsInteger(10,Width) && (Width==8 || Width==16 || Width==32 || Width==64)) {
        XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmLaneIndex};
        Rule.Width=64/Width;
        return Rule;
      }
    }
    if (C.Parser.empty() && C.Render=="addMVEVectorIndexOperands") {
      auto Lane=StringRef(C.Predicate);
      unsigned Width;
      if (Lane.consume_front("isVectorIndexInRange<") && Lane.consume_back(">") &&
          !Lane.getAsInteger(10,Width) && (Width==4 || Width==8 || Width==16)) {
        XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmLaneIndex};
        Rule.Width=Width;
        return Rule;
      }
    }
    if (C.Parser.empty()) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::Integer};
      Rule.Domain=XdaIntegerDomain::Interval;
      const auto Predicate=StringRef(C.Predicate);
      const auto OffsetClass=Predicate.starts_with("is") ? Predicate.drop_front(2) : StringRef();
      if ((OffsetClass=="Imm7Shift0" || OffsetClass=="Imm7Shift1" || OffsetClass=="Imm7Shift2" ||
           OffsetClass=="Imm7s4" || OffsetClass=="Imm8s4") &&
          C.Render=="add"+OffsetClass.str()+"Operands") {
        Rule.Alignment=OffsetClass=="Imm7Shift0"?0:OffsetClass=="Imm7Shift1"?1:2;
        Rule.Maximum=OffsetClass=="Imm8s4"?1020:127u<<Rule.Alignment;
        Rule.Minimum=-Rule.Maximum;
        return Rule;
      }
      if (C.Predicate=="isFBits16" && C.Render=="addFBits16Operands") {
        Rule.Maximum=17;
        Rule.Complement=16;
        return Rule;
      }
      if (C.Predicate=="isFBits32" && C.Render=="addFBits32Operands") {
        Rule.Minimum=1;
        Rule.Maximum=33;
        Rule.Complement=32;
        return Rule;
      }
      if ((C.Predicate=="isComplexRotation<90, 0>" && C.Render=="addComplexRotationEvenOperands") ||
          (C.Predicate=="isComplexRotation<180, 90>" && C.Render=="addComplexRotationOddOperands")) {
        Rule.Maximum=270;
        Rule.Divisor=C.Render=="addComplexRotationEvenOperands"?90:180;
        Rule.Minimum=Rule.DivisorBias=Rule.Divisor==90?0:90;
        return Rule;
      }
      auto Range=Predicate;
      if (C.Render=="addPowerTwoOperands" && Range.consume_front("isPowerTwoInRange<") &&
          Range.consume_back(">")) {
        const auto [Minimum,Maximum]=Range.split(',');
        if (!Minimum.trim().getAsInteger(10,Rule.Minimum) &&
            !Maximum.trim().getAsInteger(10,Rule.Maximum) &&
            Rule.Minimum>0 && Rule.Minimum<=Rule.Maximum) {
          Rule.PowerOfTwo=true;
          return Rule;
        }
      }
    }
    if (C.Parser.empty() && C.Render=="addMVEPairVectorIndexOperands") {
      auto Lane=StringRef(C.Predicate);
      unsigned Minimum,Maximum;
      if (Lane.consume_front("isMVEPairVectorIndex<") && Lane.consume_back(">")) {
        const auto [Low,High]=Lane.split(',');
        if (!Low.trim().getAsInteger(10,Minimum) && !High.trim().getAsInteger(10,Maximum) &&
            Minimum<=Maximum && Maximum<4) {
          XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmLaneIndex};
          Rule.Width=Maximum+1;
          Rule.Bias=Minimum;
          return Rule;
        }
      }
    }
    if (C.Render=="addITMaskOperands" && C.Predicate=="isITMask")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmBlockMask};
    if (C.Render=="addMveSaturateOperands" && C.Predicate=="isMveSaturateOp")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmSaturate};
    if (C.Parser=="parseITCondCode" &&
        (C.Render=="addITCondCodeOperands" || C.Render=="addITCondCodeInvOperands")) {
      constexpr unsigned Integer=(1u<<unsigned(ArmCondition::EQ))|(1u<<unsigned(ArmCondition::NE));
      constexpr unsigned Signed=(1u<<unsigned(ArmCondition::LT))|(1u<<unsigned(ArmCondition::GT))|
                                (1u<<unsigned(ArmCondition::LE))|(1u<<unsigned(ArmCondition::GE));
      constexpr unsigned Unsigned=(1u<<unsigned(ArmCondition::HS))|(1u<<unsigned(ArmCondition::HI));
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmPredicateImmediate};
      Rule.OutputNegate=C.Render=="addITCondCodeInvOperands";
      if (C.Predicate=="isITCondCode") Rule.ArmConditions=(1u<<15)-1;
      else if (C.Predicate=="isITCondCodeNoAL") Rule.ArmConditions=(1u<<14)-1;
      else if (C.Predicate=="isITCondCodeRestrictedI") Rule.ArmConditions=Integer;
      else if (C.Predicate=="isITCondCodeRestrictedS") Rule.ArmConditions=Signed;
      else if (C.Predicate=="isITCondCodeRestrictedU") Rule.ArmConditions=Unsigned;
      else if (C.Predicate=="isITCondCodeRestrictedFP") Rule.ArmConditions=Integer|Signed;
      else return {};
      return Rule;
    }
    if (auto Align=xdaArmAlignmentClass(C)) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmAlignedAddress};
      Rule.ArmAlignments=*Align;
      return Rule;
    }
    if (auto Vector=xdaArmVectorListClass(C)) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmVectorList};
      Rule.VectorList=Vector;
      return Rule;
    }
    if (auto System=xdaArmSystemClass(C)) {
      switch (*System) {
      case XdaArmSystemClass::Mask: return XdaFixedTokenRule{XdaFixedTokenKind::ArmMSRMask};
      case XdaArmSystemClass::BankedRegister: return XdaFixedTokenRule{XdaFixedTokenKind::ArmBankedRegister};
      case XdaArmSystemClass::InterruptFlags: return XdaFixedTokenRule{XdaFixedTokenKind::ArmInterruptFlags};
      }
    }
    if (C.Parser=="parseMemBarrierOptOperand" && C.Render=="addMemBarrierOptOperands")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmMemoryBarrier};
    if (C.Parser=="parseInstSyncBarrierOptOperand" && C.Render=="addInstSyncBarrierOptOperands")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmInstructionBarrier};
    if (C.Parser=="parseTraceSyncBarrierOptOperand" && C.Render=="addTraceSyncBarrierOptOperands")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmTraceBarrier};
    if (C.Parser=="parseCoprocNumOperand" && C.Render=="addCoprocNumOperands")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmCoprocessor};
    if (C.Parser=="parseCoprocRegOperand" && C.Render=="addCoprocRegOperands")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmCoprocessorRegister};
    if (C.Parser=="parseCoprocOptionOperand" && C.Render=="addCoprocOptionOperands")
      return XdaFixedTokenRule{XdaFixedTokenKind::ArmCoprocessorOption};
  }
  if (!RISCV && C.Render=="addConstPoolAsmImmOperands" &&
      C.Predicate=="isConstPoolAsmImm" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ArmConstantPool};
  if (!RISCV && C.Render=="addRegShiftedImmOperands" && C.Predicate=="isRegShiftedImm" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ArmShiftImmediate};
  if (!RISCV && C.Render=="addRegShiftedRegOperands" && C.Predicate=="isRegShiftedReg" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ArmShiftRegister};
  if (!RISCV && !C.Optional) {
    auto Transformed=[&](ArmImmediateTransform Transform, ArmImmediateDomain Domain,
                         unsigned Min=0, unsigned Max=0, unsigned Scale=1) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::ArmModified};
      Rule.ArmTransform=Transform;
      Rule.ArmDomain=Domain;
      Rule.Minimum=Min;
      Rule.Maximum=Max;
      Rule.Divisor=Scale;
      return Rule;
    };
    using Transform=ArmImmediateTransform;
    using Domain=ArmImmediateDomain;
    if (C.Predicate=="isModImmNot" && C.Render=="addModImmNotOperands")
      return Transformed(Transform::Complement,Domain::ArmModified);
    if (C.Predicate=="isModImmNeg" && C.Render=="addModImmNegOperands")
      return Transformed(Transform::Negate,Domain::ArmModified);
    if (C.Predicate=="isT2SOImmNot" && C.Render=="addT2SOImmNotOperands")
      return Transformed(Transform::Complement,Domain::ThumbModified);
    if (C.Predicate=="isT2SOImmNeg" && C.Render=="addT2SOImmNegOperands")
      return Transformed(Transform::Negate,Domain::ThumbModified);
    if (C.Predicate=="isThumbModImmNeg1_7" && C.Render=="addThumbModImmNeg1_7Operands")
      return Transformed(Transform::Negate,Domain::Interval,1,7);
    if (C.Predicate=="isThumbModImmNeg8_255" && C.Render=="addThumbModImmNeg8_255Operands")
      return Transformed(Transform::Negate,Domain::Interval,8,255);
    if (C.Predicate=="isImm0_4095Neg" && C.Render=="addImm0_4095NegOperands")
      return Transformed(Transform::Negate,Domain::Interval,1,4095);
    if (C.Predicate=="isImm0_508s4Neg" && C.Render=="addImm0_508s4NegOperands")
      return Transformed(Transform::Negate,Domain::Interval,1,508,4);
  }
  if (!RISCV && C.Render=="addModImmOperands" && C.Predicate=="isModImm" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ArmModified};
  if (!RISCV && C.Render=="addImmOperands" && C.Predicate=="isT2SOImm" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ThumbModified};
  if (!RISCV && C.Predicate=="isVPTPred" && C.Parser.empty() && !C.Optional) {
    if (C.Render=="addVPTPredNOperands") return XdaFixedTokenRule{XdaFixedTokenKind::ArmVectorPredicate};
    if (C.Render=="addVPTPredROperands") return XdaFixedTokenRule{XdaFixedTokenKind::ArmVectorPredicateTied};
    return {};
  }
  if (!RISCV && C.Render=="addCondCodeOperands" && C.Predicate=="isCondCode" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ArmCondition};
  if (!RISCV && C.Render=="addCCOutOperands" && C.Predicate=="isCCOut" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ArmCCOut};
  if (RISCV && C.Parser=="parseFRMArg" && C.Render=="addFRMArgOperands") {
    XdaFixedTokenRule Result{XdaFixedTokenKind::Rounding};
    if (C.Optional) {
      if (C.Default!="defaultFRMArgOp") return {};
      Result.Default=XdaTokenDefault::DynamicRounding;
    }
    return Result;
  }
  if (RISCV && C.Parser=="parseMaskReg" && C.Predicate=="isV0Reg" && C.Optional &&
      C.Render=="addRegOperands" && C.Default=="defaultMaskRegOp") {
    XdaFixedTokenRule Result{XdaFixedTokenKind::VectorMask};
    Result.Default=XdaTokenDefault::NoRegister;
    return Result;
  }
  if (RISCV && C.Parser=="parseGPRAsFPR" && C.Render=="addRegOperands" && !C.Optional) {
    const auto Predicate=StringRef(C.Predicate);
    if (Predicate=="isGPRAsFPR" || Predicate=="isGPRF64AsFPR" || Predicate=="isGPRPF64AsFPR")
      return XdaFixedTokenRule{XdaFixedTokenKind::GPRFloatView};
  }
  if (RISCV && C.Parser=="parseFPImm" && C.Predicate=="isLoadFPImm" &&
      C.Render=="addFPImmOperands" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::FloatImmediate};
  if (RISCV && C.Parser=="parseFenceArg" && C.Render=="addFenceArgOperands" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::Fence};
  if (RISCV && C.Parser=="parseZeroOffsetMemOp" && C.Predicate=="isGPR" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::ZeroMemory};
  if (RISCV && C.Parser=="parseCSRSystemRegister" && C.Render=="addCSRSystemRegisterOperands" &&
      !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::CSR};
  if (RISCV && C.Parser=="parseReglist" && C.Render=="addRlistOperands" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::RegisterList};
  if (RISCV && C.Parser=="parseZcmpSpimm" && C.Render=="addSpimmOperands" && !C.Optional)
    return XdaFixedTokenRule{XdaFixedTokenKind::StackAdjustment};
  if (RISCV && C.Parser=="parseVTypeI" && C.Render=="addVTypeIOperands" && !C.Optional) {
    auto Width=StringRef(C.Predicate);
    XdaFixedTokenRule Result{XdaFixedTokenKind::VectorType};
    if (Width.consume_front("isVTypeI") && !Width.getAsInteger(10,Result.Width) &&
        (Result.Width==10 || Result.Width==11))
      return Result;
    return {};
  }
  if (C.Optional) return {};
  if (C.Kind==xda::MatcherClassKind::Token) return XdaFixedTokenRule{XdaFixedTokenKind::Literal};
  if (C.Kind==xda::MatcherClassKind::Register) {
    return XdaFixedTokenRule{XdaFixedTokenKind::Register};
  }
  if (!RISCV && C.Parser.empty() && C.Predicate=="isAdrLabel" &&
      C.Render=="addAdrLabelOperands")
    return XdaFixedTokenRule{XdaFixedTokenKind::ArmAdr};
  const bool ArmBranch = !RISCV &&
      (C.Render=="addARMBranchTargetOperands" || C.Render=="addThumbBranchTargetOperands");
  if (!RISCV && !C.Optional && C.Parser.empty()) {
    XdaFixedTokenRule Rule{XdaFixedTokenKind::Integer};
    if (C.Render=="addUnsignedOffset_b8s2Operands" && C.Predicate=="isUnsignedOffset<8, 2>") {
      Rule.Width=10;
      Rule.Alignment=2;
      Rule.OutputScale=2;
      return Rule;
    }
    const bool Negative=C.Render=="addImm0_508s4NegOperands" && C.Predicate=="isImm0_508s4Neg";
    if (Negative || (C.Render=="addImm0_508s4Operands" && C.Predicate=="isImm0_508s4") ||
        (C.Render=="addImm0_1020s4Operands" && C.Predicate=="isImm0_1020s4")) {
      Rule.Domain=XdaIntegerDomain::Interval;
      Rule.Minimum=Negative?-508:0;
      Rule.Maximum=Negative?0:C.Predicate=="isImm0_508s4"?508:1020;
      Rule.Alignment=2;
      Rule.OutputScale=2;
      Rule.OutputNegate=Negative;
      return Rule;
    }
  }
  if (C.Render!="addImmOperands" && !ArmBranch) return {};
  if (RISCV) {
    const auto Symbol=StringSwitch<RiscVSymbolKind>(C.Predicate)
        .Case("isBareSymbol",RiscVSymbolKind::Bare)
        .Case("isCallSymbol",RiscVSymbolKind::Call)
        .Case("isPseudoJumpSymbol",RiscVSymbolKind::Jump)
        .Case("isTPRelAddSymbol",RiscVSymbolKind::ThreadOffset)
        .Default(RiscVSymbolKind::None);
    if (Symbol!=RiscVSymbolKind::None) {
      XdaFixedTokenRule Rule{XdaFixedTokenKind::Integer};
      Rule.Symbol=Symbol;
      return Rule;
    }
  }
  if (RISCV && C.Predicate=="isImm" &&
      (C.Parser=="parseInsnDirectiveOpcode" || C.Parser=="parseInsnCDirectiveOpcode")) {
    XdaFixedTokenRule Rule{XdaFixedTokenKind::Integer};
    Rule.InsnOpcode=true;
    Rule.CompressedInsnOpcode=C.Parser=="parseInsnCDirectiveOpcode";
    Rule.Domain=XdaIntegerDomain::Interval;
    Rule.Maximum=Rule.CompressedInsnOpcode?2:127;
    return Rule;
  }
  if (!C.Parser.empty() && (!RISCV || C.Parser!="parseJALOffset")) return {};
  XdaFixedTokenRule Rule{XdaFixedTokenKind::Integer};
  StringRef Predicate=C.Predicate;
  if (Predicate=="isImm") return Rule;
  if (RISCV) {
    if (Predicate=="isImmXLenLI" || Predicate=="isImmXLenLI_Restricted") {
      Rule.Domain=XdaIntegerDomain::XLen;
      return Rule;
    }
    if (Predicate=="isUImmLog2XLenHalf") {
      Rule.Domain=XdaIntegerDomain::XLenLog2Half;
      return Rule;
    }
    if (Predicate=="isUImmLog2XLen" || Predicate=="isUImmLog2XLenNonZero") {
      Rule.Domain=XdaIntegerDomain::XLenLog2;
      Rule.NonZero=Predicate.ends_with("NonZero");
      return Rule;
    }
    if (Predicate=="isCLUIImm") {
      Rule.Domain=XdaIntegerDomain::CompressedLui;
      return Rule;
    }
    if (Predicate=="isSImm5Plus1") {
      Rule.Width=5;
      Rule.Signed=true;
      Rule.NormalizeRV32=true;
      Rule.Bias=1;
      return Rule;
    }
    if (Predicate=="isUImm20LUI" || Predicate=="isUImm20AUIPC") {
      Rule.Width=20;
      return Rule;
    }
    Rule.Domain=XdaIntegerDomain::Interval;
    if (Predicate=="isImmZero") return Rule;
    if (Predicate=="isRnumArg" || Predicate=="isRnumArg_1_10") {
      Rule.Minimum=Predicate=="isRnumArg_1_10"?1:0;
      Rule.Maximum=10;
      return Rule;
    }
    if (Predicate=="isRnumArg_0_7") {
      Rule.Maximum=7;
      return Rule;
    }
    if (Predicate=="isRnumArg_2_14" || Predicate=="isUImm8GE32") {
      Rule.Minimum=Predicate=="isRnumArg_2_14"?2:32;
      Rule.Maximum=Predicate=="isRnumArg_2_14"?14:255;
      return Rule;
    }
    Rule.Domain=XdaIntegerDomain::Width;
    if (Predicate=="isSImm21Lsb0JAL") Predicate="isSImm21Lsb0";
  } else {
    if (Predicate=="isImm0_255Expr" || Predicate=="isImm0_65535Expr" || Predicate=="isImm256_65535Expr") {
      Rule.Domain=XdaIntegerDomain::Interval;
      Rule.Minimum=Predicate=="isImm256_65535Expr"?256:0;
      Rule.Maximum=Predicate=="isImm0_255Expr"?255:65535;
      Rule.LiteralRange=true;
      return Rule;
    }
    auto [Method, Parameters] = Predicate.split('<');
    if ((Method=="isImmediate" || Method=="isImmediateS2" || Method=="isImmediateS4") &&
        Parameters.consume_back(">")) {
      auto [Min,Max] = Parameters.split(',');
      if (Min.trim().getAsInteger(10,Rule.Minimum) || Max.trim().getAsInteger(10,Rule.Maximum) ||
          Rule.Minimum > Rule.Maximum)
        return {};
      Rule.Domain=XdaIntegerDomain::Interval;
      Rule.Alignment=Method=="isImmediateS4" ? 2 : Method=="isImmediateS2" ? 1 : 0;
      return Rule;
    }
    if ((Method=="isSignedOffset" || Method=="isUnsignedOffset") && Parameters.consume_back(">")) {
      auto [Width,Scale] = Parameters.split(',');
      if (Width.trim().getAsInteger(10,Rule.Width) ||
          Scale.trim().getAsInteger(10,Rule.Alignment) ||
          Rule.Width==0 || Rule.Width>64 || Rule.Alignment>63 || Rule.Width>64-Rule.Alignment)
        return {};
      Rule.Width += Rule.Alignment;
      Rule.Signed=Method=="isSignedOffset";
      return Rule;
    }
    if (Predicate=="isARMBranchTarget" || Predicate=="isThumbBranchTarget") {
      Rule.Alignment=Predicate=="isARMBranchTarget" ? 2 : 1;
      return Rule;
    }
    if (Predicate=="isMVELongShift") {
      Rule.Domain=XdaIntegerDomain::Interval;
      Rule.Minimum=1;
      Rule.Maximum=32;
      return Rule;
    }
    if (Predicate=="isLEOffset") {
      Rule.Domain=XdaIntegerDomain::Interval;
      Rule.Minimum=-4094;
      Rule.Maximum=-2;
      Rule.Alignment=1;
      return Rule;
    }
  }

  Rule.Signed=Predicate.consume_front("isSImm");
  if (!Rule.Signed && !Predicate.consume_front("isUImm")) return {};
  Rule.NonZero=Predicate.consume_back("NonZero");
  auto [Width,Alignment]=Predicate.split("Lsb");
  if (Width.getAsInteger(10,Rule.Width) || !Rule.Width || Rule.Width>64) return {};
  if (!Alignment.empty() &&
      (!RISCV || Alignment.size()>=Rule.Width || !llvm::all_of(Alignment,[](char Bit) { return Bit=='0'; })))
    return {};
  Rule.Alignment=Alignment.size();
  Rule.NormalizeRV32=RISCV && Rule.Signed && Alignment.empty() &&
                     (Rule.Width==5 || Rule.Width==6 || Rule.Width==12);
  return Rule;
}

void emitFixedMatchStatement(raw_ostream &Body, const xda::MatcherClass &C,
                             const XdaFixedTokenRule &Rule, unsigned I, std::optional<unsigned> RV64,
                             std::optional<unsigned> RVE,
                             std::optional<unsigned> RVF, std::optional<unsigned> ArmMVE, bool RawArmFloat,
                             unsigned RequiredPredicate) {
  const auto Slot=utostr(I)+"u";
  const auto Token="tokens["+Slot+"][..]";
  if (Rule.Kind==XdaFixedTokenKind::Literal) {
    Body << "if " << Token << " != ";
    xsText(Body,C.ValueName);
    Body << "[..] then { return MatchStatus.OperandMismatch; };\n";
    return;
  }
  const auto Variable="arg"+utostr(I);
  if (Rule.Symbol!=RiscVSymbolKind::None) {
    Body << "if not lexer.symbol(" << Token << ", lexer.SymbolKind." << riscVSymbolName(Rule.Symbol)
         << ") then { return MatchStatus.OperandMismatch; };\n";
    return;
  }
  if (const auto &Shape=Rule.NeonImm) {
    const char *Parse=!RawArmFloat && StringRef(Shape->Shape)=="MoveWord" && !Shape->Invert
        ? "arm_neon_float(" : "operand_tokens.immediate(";
    Body << "let " << Variable << " = " << Parse << Token << ");\n"
         << "if not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "let neon" << I << " = neon_immediate.encode(" << Variable << ".value, neon_immediate.Shape."
         << Shape->Shape << ", " << (Shape->Invert?"true":"false") << ", " << Shape->Total << "u);\n"
         << "if not neon" << I << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(neon" << I << ".value as U64);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmAdr) {
    Body << "let " << Variable << " = operand_tokens.immediate(" << Token << ");\n"
         << "if not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "let relative = operand_tokens.adr_offset(options, " << Token << ", " << Variable << ".value);\n"
         << "if not relative.ok or arm_imm.encode_adr(relative.value) >= 16384u64 then { "
         << "if predicates.enabled(" << RequiredPredicate << "u) then { branch.note_range(options); }; "
         << "return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.Value.ArmDisplacement(relative.value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmPredicateImmediate) {
    Body << "let " << Variable << " = arm_condition_token(" << Token << ");\n"
         << "if " << Token << ".len == 0u or not " << Variable << ".ok or ((" << Rule.ArmConditions
         << "u64 >> " << Variable << ".value) & 1u64) == 0u64 then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable
         << ".value" << (Rule.OutputNegate?" ^ 1u64":"") << ");\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmEndian) {
    Body << "if asm.equal(" << Token << ", \"be\"[..]) then { operands[" << Slot
         << "] = op.immediate(1u64); } else if asm.equal(" << Token
         << ", \"le\"[..]) then { operands[" << Slot
         << "] = op.immediate(0u64); } else { return MatchStatus.OperandMismatch; };\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmLaneIndex) {
    Body << "let " << Variable << " = operand_tokens.vector_lane(" << Token << ");\n"
         << "if not " << Variable << ".ok or " << Variable << ".value >= " << Rule.Width << "u64";
    if (Rule.Bias) Body << " or " << Variable << ".value < " << Rule.Bias << "u64";
    Body << " then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmSaturate) {
    Body << "let " << Variable << " = operand_tokens.immediate(" << Token << ");\n"
         << "if not " << Variable << ".ok or (" << Variable << ".value != 48u64 and "
         << Variable << ".value != 64u64) then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(if " << Variable
         << ".value == 48u64 then { 1u64 } else { 0u64 });\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmCoprocessor && Rule.Bank!=ArmCoprocessorBank::Any) {
    const bool CDE=Rule.Bank==ArmCoprocessorBank::CDE;
    Body << "let " << Variable << " = "
         << (CDE?"operand_tokens.coprocessor("+Token+", 112ub)"
                :"arm_coprocessor_token("+Token+", predicates)") << ";\n"
         << "if not " << Variable << ".ok";
    if (CDE) Body << " or " << Variable << ".value >= 8u64";
    Body << " then { return MatchStatus.OperandMismatch; };\n"
         << "operand_disabled = operand_disabled or " << (CDE?"not ":"")
         << "arm_cde_bank(" << Variable << ".value as USize, predicates);\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  std::string SystemToken;
  switch (Rule.Kind) {
  case XdaFixedTokenKind::ArmFloatImmediate:
    SystemToken="arm_float_immediate("+Token+", "+(RawArmFloat?"true":"false")+")"; break;
  case XdaFixedTokenKind::ArmBlockMask:
    SystemToken="operand_tokens.block_mask("+Token+")"; break;
  case XdaFixedTokenKind::ArmMSRMask:
    SystemToken="arm_msr_mask_token("+Token+", predicates)"; break;
  case XdaFixedTokenKind::ArmBankedRegister:
    SystemToken="arm_banked_register_token("+Token+")"; break;
  case XdaFixedTokenKind::ArmInterruptFlags:
    SystemToken="system_operands.interrupt_flags("+Token+")"; break;
  case XdaFixedTokenKind::ArmMemoryBarrier:
    SystemToken="arm_memory_barrier_token("+Token+", predicates)"; break;
  case XdaFixedTokenKind::ArmInstructionBarrier:
    SystemToken="arm_instruction_barrier_token("+Token+")"; break;
  case XdaFixedTokenKind::ArmTraceBarrier:
    SystemToken="arm_trace_barrier_token("+Token+")"; break;
  case XdaFixedTokenKind::ArmCoprocessor:
    SystemToken="arm_coprocessor_token("+Token+", predicates)"; break;
  case XdaFixedTokenKind::ArmCoprocessorRegister:
    SystemToken="operand_tokens.coprocessor("+Token+", 99ub)"; break;
  case XdaFixedTokenKind::ArmCoprocessorOption:
    SystemToken="operand_tokens.coprocessor_option("+Token+")"; break;
  default: break;
  }
  if (!SystemToken.empty()) {
    Body << "let " << Variable << " = " << SystemToken << ";\n"
         << "if not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmCondition || Rule.Kind==XdaFixedTokenKind::ArmCCOut) {
    const bool Condition=Rule.Kind==XdaFixedTokenKind::ArmCondition;
    Body << "let " << Variable << " = " << (Condition?"arm_condition_token(":"arm_flags_token(")
         << Token << ");\nif not " << Variable
         << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = " << (Condition?"op.immediate":"op.Value.Register")
         << "(" << Variable
         << (Condition?".value":".value as USize") << ");\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::Register) {
    Body << "let " << Variable << " = register_token" << C.Name << "(" << Token << ");\n"
         << "if " << Variable << " == 0u";
    if (RV64) Body << " or not register_available(" << Variable << ", predicates)";
    Body << " then { return MatchStatus.OperandMismatch; };\n";
    if (Rule.QualifiedStackRegister)
      Body << "operand_disabled = operand_disabled or (" << Variable << " == "
           << Rule.QualifiedStackRegister << "u and not predicates.enabled("
           << Rule.StackPredicate << "u));\n";
    Body << "operands[" << Slot << "] = op.Value.Register(" << Variable << ");\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::GPRFloatView) {
    Body << "let " << Variable << " = register_tokenMCK_GPR(" << Token << ");\n"
         << "if " << Variable << " == 0u or not register_available(" << Variable
         << ", predicates) or predicates.enabled(" << *RVF
         << "u) then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.Value.Register(" << Variable << ");\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmVectorPredicate ||
      Rule.Kind==XdaFixedTokenKind::ArmVectorPredicateTied) {
    // A standalone assemble_one has no preceding VPT block. The LLVM
    // parser supplies the unpredicated operand in this case.
    Body << "if " << Token << ".len != 0u then { return MatchStatus.OperandMismatch; };\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::CSR) {
    Body << "match csr_token(" << Token << ", predicates) do {\n"
         << "Csr.Encoded(value) => { operands[" << Slot << "] = op.immediate(value as U64); },\n"
         << "Csr.Disabled => { operand_disabled = true; },\n"
         << "Csr.Unknown => { return MatchStatus.OperandMismatch; },\n};\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmAlignedAddress) {
    Body << "let " << Variable << " = memory.aligned(t, " << Token << ");\n"
         << "if not " << Variable << ".ok or ((" << Rule.ArmAlignments << "u64 >> ("
         << Variable << ".alignment as U64)) & 1u64) == 0u64 then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.Value.Register(" << Variable << ".base);\n";
    return;
  }
  if (const auto &Vector=Rule.VectorList) {
    const auto Lane=Vector->Lane;
    const auto *Bank=Vector->MVE ? (Vector->Count==2 ? "mve_pair":"mve_quad") :
       (Vector->Count!=2 || Lane==XdaArmListLane::Indexed ? "neon_single" :
        Vector->Spacing==1 ? "neon_pair":"neon_spaced_pair");
    Body << "let " << Variable << " = arm_vector_list.parse(" << Token << ", predicates.enabled("
         << *ArmMVE << "u));\n"
         << "if not " << Variable << ".ok or " << Variable << ".count != " << Vector->Count
         << "u or " << Variable << ".spacing != " << Vector->Spacing << "u or "
         << Variable << ".lane.kind != arm_vector_list.LaneKind."
         << (Lane==XdaArmListLane::None?"None":Lane==XdaArmListLane::All?"All":"One");
    if (Lane==XdaArmListLane::Indexed) Body << " or " << Variable << ".lane.index >= " << Vector->LaneLimit << "u";
    Body << " then { return MatchStatus.OperandMismatch; };\n"
         << "if " << Variable << ".first >= " << Bank << ".len then { return MatchStatus.OperandMismatch; };\n"
         << "let vector" << I << " = " << Bank << "[" << Variable << ".first];\n"
         << "if vector" << I << " == 0u then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.Value.Register(vector" << I << ");\n";
    return;
  }
  if (Rule.PostIndex) {
    emitArmPostIndexMatch(Body,*Rule.PostIndex,Slot,Token);
    return;
  }
  if (Rule.Memory) {
    const auto &Memory=*Rule.Memory;
    if (Memory.Output==XdaArmMemoryOutput::MveVectorIndex) {
      Body << "let " << Variable << " = memory.parse_mve_index(t, " << Token << ", " << Memory.Scale << "u);\n"
           << "if " << Variable << ".base == 0u then { return MatchStatus.OperandMismatch; };\n"
           << "operands[" << Slot << "] = op.Value.Register(" << Variable << ".base);\n";
      return;
    }
    Body << "let " << Variable << " = memory."
         << (Memory.Output==XdaArmMemoryOutput::LiteralPC?"parse_pc_literal":
             StringRef(Memory.Base)=="MveVector"?"parse_mve_vector":"parse")
         << "(t, " << Token << ");\n"
         << "if not memory.accepted_base(t, " << Variable << ".base, memory.BaseRule." << Memory.Base
         << ") then { return MatchStatus.OperandMismatch; };\n";
    const auto OffsetArgs=Variable+", memory.OffsetRule."+Memory.Offset+", "+
        utostr(Memory.Maximum)+"u, "+utostr(Memory.Scale)+"u";
    Body << "if not memory.fits_offset(" << OffsetArgs << ") then {\n"
         << "if memory.offset_out_of_range(" << OffsetArgs << ") then { branch.note_range(options); };\n"
         << "return MatchStatus.OperandMismatch;\n};\n"
         << "operands[" << Slot << "] = op.Value.Register(" << Variable << ".base);\n";
    if (Memory.Index)
      Body << "let index" << I << " = memory.index_plan(t, " << Variable << ", memory.IndexRule." << Memory.Index
           << ");\nif not index" << I << ".ok then { return MatchStatus.OperandMismatch; };\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmShiftImmediate || Rule.Kind==XdaFixedTokenKind::ArmShiftRegister) {
    Body << "let " << Variable << " = operand_tokens.shifted(t, " << Token << ", "
         << (Rule.Kind==XdaFixedTokenKind::ArmShiftRegister?"true":"false") << ");\n"
         << "if not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmGPRPair) {
    Body << "let " << Variable << " = arm_pair_token(t, " << Token << ");\n"
         << "if not (";
    for (auto [Index,Member]:llvm::enumerate(C.Registers)) {
      if (Index) Body << " or ";
      Body << Variable << " == " << Member << "u";
    }
    Body << ") then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.Value.Register(" << Variable << ");\n";
    return;
  }
  if (Rule.RegList) {
    emitArmListMatch(Body,*Rule.RegList,Variable,Token,Slot,Rule.RegListMask,Rule.APSR,Rule.VPR);
    return;
  }
  if (Rule.Scalar) {
    emitArmScalarMatch(Body,*Rule.Scalar,Variable,Token,Slot,Rule.ScalarThumbPredicate);
    return;
  }
  if (Rule.ArmTransform!=ArmImmediateTransform::None) {
    const bool Negate=Rule.ArmTransform==ArmImmediateTransform::Negate;
    const auto Domain=Rule.ArmDomain;
    const std::string Input=Variable+"_source";
    const std::string Encoded=Variable+"_encoded";
    Body << "let " << Input << " = operand_tokens.immediate(" << Token << ");\n"
         << "if not " << Input << ".ok or not arm_imm.value32(" << Input
         << ".value) then { return MatchStatus.OperandMismatch; };\n"
         << "let " << Variable << " = (" << (Negate?"0u64 - ":"~") << Input
         << ".value) & 0xffffffffu64;\n";
    if (Domain==ArmImmediateDomain::Interval) {
      if (Rule.ArmWideAliasFallback)
        Body << "if arm_imm.encode_thumb(" << Input
             << ".value) < 4096u64 or arm_imm.encode_thumb(" << Variable
             << ") < 4096u64 then { return MatchStatus.OperandMismatch; };\n";
      Body << "if " << Variable << " < " << Rule.Minimum << "u64 or " << Variable
           << " > " << Rule.Maximum << "u64";
      if (Rule.Divisor>1) Body << " or (" << Variable << " & " << Rule.Divisor-1 << "u64) != 0u64";
      Body << " then { return MatchStatus.OperandMismatch; };\n"
           << "operands[" << Slot << "] = op.immediate(" << Variable << " / "
           << Rule.Divisor << "u64);\n";
    } else {
      const char *Encoder=Domain==ArmImmediateDomain::ArmModified?"encode_arm":"encode_thumb";
      if (Negate || Domain==ArmImmediateDomain::ThumbModified)
        Body << "if arm_imm." << Encoder << "(" << Input
             << ".value) < 4096u64 then { return MatchStatus.OperandMismatch; };\n";
      Body << "let " << Encoded << " = arm_imm." << Encoder << "(" << Variable << ");\n"
           << "if " << Encoded << " >= 4096u64 then { return MatchStatus.OperandMismatch; };\n"
           << "operands[" << Slot << "] = op.immediate("
           << (Domain==ArmImmediateDomain::ArmModified?Encoded:Variable) << ");\n";
    }
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmConstantPool) {
    Body << "if " << Token << ".len == 0u or " << Token
         << "[0u] != 61ub then { return MatchStatus.OperandMismatch; };\n"
         << "let " << Variable << " = asm.number(asm.trim(" << Token << "[1u..])[..]);\n"
         << "if not " << Variable << ".ok or not arm_imm.value32(" << Variable
         << ".value) then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::ArmModified || Rule.Kind==XdaFixedTokenKind::ThumbModified) {
    const bool Thumb=Rule.Kind==XdaFixedTokenKind::ThumbModified;
    Body << "let " << Variable << " = operand_tokens." << (Thumb?"thumb_modified":"arm_modified") << "(" << Token
         << ");\nif not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::FloatImmediate) {
    Body << "let " << Variable << " = float_immediate_token(" << Token
         << ");\nif not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::VectorType) {
    Body << "let " << Variable << " = operand_tokens.vector_type(" << Token << ", " << Rule.Width
         << "u);\nif not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::RegisterList || Rule.Kind==XdaFixedTokenKind::StackAdjustment) {
    Body << "let " << Variable << " = ";
    if (Rule.Kind==XdaFixedTokenKind::RegisterList)
      Body << "register_list_token(" << Token << ", predicates);\n";
    else
      Body << "operand_tokens.stack_adjust(" << Token << ", op.scalar(operands[" << I-1
           << "u]) as USize, predicates.enabled(" << *RV64 << "u), predicates.enabled(" << *RVE << "u));\n";
    Body << "if not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::Rounding || Rule.Kind==XdaFixedTokenKind::Fence) {
    Body << "let " << Variable << " = operand_tokens."
         << (Rule.Kind==XdaFixedTokenKind::Rounding?"rounding_mode":"fence")
         << "(" << Token << ");\nif not " << Variable << ".ok";
    if (C.Predicate=="isRTZArg") Body << " or " << Variable << ".value != 1u64";
    Body << " then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.immediate(" << Variable << ".value);\n";
    return;
  }
  if (Rule.Kind==XdaFixedTokenKind::VectorMask || Rule.Kind==XdaFixedTokenKind::ZeroMemory) {
    Body << "let " << Variable << " = ";
    if (Rule.Kind==XdaFixedTokenKind::VectorMask)
      Body << "parse_mask_register(" << Token << ");\nif " << Variable << " == 0u";
    else
      Body << "register_tokenMCK_GPR(operand_tokens.base_register(" << Token
           << "));\nif " << Variable << " == 0u or not register_available(" << Variable
           << ", predicates)";
    Body << " then { return MatchStatus.OperandMismatch; };\n"
         << "operands[" << Slot << "] = op.Value.Register(" << Variable << ");\n";
    return;
  }
  const StringRef Number=Rule.InsnOpcode
      ? (Rule.CompressedInsnOpcode?"compressed_insn_opcode(":"insn_opcode(")
      : (RV64?"asm.number(":"operand_tokens.immediate(");
  Body << "let " << Variable << " = " << Number
       << Token << ");\n"
       << "if not " << Variable << ".ok then { return MatchStatus.OperandMismatch; };\n";
  if (const auto &Branch=Rule.Branch) {
    Body << "let offset" << I << " = operand_tokens.match_offset(options, " << Token << ", " << Variable
         << ".value, op.Source." << Branch->Source << ", " << Branch->Alignment << "u);\n"
         << "if not offset" << I << ".ok or not operand_tokens.accepted_offset(options, offset"
         << I << ".value, " << Branch->Width << "u, " << (Branch->Signed?"true":"false")
         << ") then { return MatchStatus.OperandMismatch; };\n"
         << Variable << ".value = offset" << I << ".value;\n";
  }
  const auto Raw=Variable+".value";
  auto Normalized=Raw;
  std::string IsRV64;
  if (RV64) {
    IsRV64="predicates.enabled("+utostr(*RV64)+"u)";
    Normalized="normalized"+utostr(I);
    Body << "let " << Normalized << " = if not " << IsRV64 << " and " << Raw
         << " <= 0xffffffffu64 then { tables.sign(" << Raw << ", 32u) } else { " << Raw << " };\n";
  }
  auto Value=Rule.NormalizeRV32?Normalized:Raw;
  std::string Valid;
  switch (Rule.Domain) {
  case XdaIntegerDomain::Width:
    Valid="asm.fits("+Value+" - "+utostr(Rule.Bias)+"u64, "+utostr(Rule.Width)+"u, "+
          (Rule.Signed?"true":"false")+")";
    break;
  case XdaIntegerDomain::Interval: {
    constexpr uint64_t Sign = uint64_t(1)<<63;
    const auto Sorted = "("+Value+" ^ "+utostr(Sign)+"u64)";
    Valid=Sorted+" >= "+utostr(uint64_t(Rule.Minimum)^Sign)+"u64 and "+
          Sorted+" <= "+utostr(uint64_t(Rule.Maximum)^Sign)+"u64";
    break;
  }
  case XdaIntegerDomain::XLen:
    Valid=IsRV64+" or asm.fits("+Value+", 32u, true) or "+Value+" <= 0xffffffffu64";
    break;
  case XdaIntegerDomain::XLenLog2:
  case XdaIntegerDomain::XLenLog2Half: {
    bool Half=Rule.Domain==XdaIntegerDomain::XLenLog2Half;
    Valid=Value+" < (if "+IsRV64+" then { "+(Half?"32u64":"64u64")+" } else { "+(Half?"16u64":"32u64")+" })";
    break;
  }
  case XdaIntegerDomain::CompressedLui:
    Valid="("+Value+" >= 1u64 and "+Value+" <= 31u64) or ("+Value+
          " >= 0xfffe0u64 and "+Value+" <= 0xfffffu64)";
    break;
  }
  Body << "if not (" << Valid << ")";
  if (!RV64) {
    if (Rule.PowerOfTwo) Body << " or (" << Value << " & (" << Value << " - 1u64)) != 0u64";
    if (Rule.Divisor!=1) Body << " or tables.remainder(" << Value << " - " << Rule.DivisorBias << "u64, " << Rule.Divisor << "u64) != 0u64";
    if (Rule.NonZero) Body << " or " << Value << " == 0u64";
  }
  if (Rule.Alignment) Body << " or (" << Value << " & " << ((uint64_t(1)<<Rule.Alignment)-1) << "u64) != 0u64";
  if (RV64 || Rule.LiteralRange) {
    Body << " then { range_error = true; } else {\n";
    if (Rule.NonZero)
      Body << "if " << Value << " == 0u64 then { return MatchStatus.OperandMismatch; };\n";
  } else {
    Body << " then { return MatchStatus.OperandMismatch; };\n";
  }
  Body << "operands[" << Slot << "] = op.immediate(";
  if (Rule.Complement) Body << Rule.Complement << "u64 - " << Normalized;
  else if (Rule.Divisor!=1) Body << "(" << Normalized << " - " << Rule.DivisorBias << "u64) / " << Rule.Divisor << "u64";
  else if (Rule.OutputNegate) Body << "(0u64 - " << Normalized << ")";
  else Body << Normalized;
  if (Rule.OutputScale) Body << " >> " << Rule.OutputScale << "u64";
  Body << ");\n";
  if (RV64 || Rule.LiteralRange) Body << "};\n";
}

bool fixedConversion(raw_ostream &Body, const xda::MatcherRow &Row,
                     MutableArrayRef<XdaFixedTokenRule> Rules, unsigned CPSR,
                     const CodeGenInstruction &Instruction) {
  unsigned OutputCount=0;
  for (const auto &Step : Row.Conversion) {
    if (Step.Kind!=xda::MatcherConversionKind::Render && Step.Count!=1) return false;
    switch (Step.Kind) {
    case xda::MatcherConversionKind::Render: {
      if (Step.AsmIndex>=Rules.size() || Rules[Step.AsmIndex].Kind==XdaFixedTokenKind::Literal)
        return false;
      if (Rules[Step.AsmIndex].Kind==XdaFixedTokenKind::ArmCondition) {
        if (Step.Count!=2 || !CPSR) return false;
        Body << "mi.push(operands[" << Step.AsmIndex << "u]);\n"
             << "mi.push_reg(if op.scalar(operands[" << Step.AsmIndex
             << "u]) == " << unsigned(ArmCondition::AL)
             << "u64 then { 0u } else { " << CPSR << "u });\n";
        OutputCount+=2;
        continue;
      }
      auto Kind=Rules[Step.AsmIndex].Kind;
      if (auto List=Rules[Step.AsmIndex].RegList) {
        auto &Rule=Rules[Step.AsmIndex];
        if (Step.Count!=1 || &Step!=&Row.Conversion.back()) return false;
        Rule.RegListSlot=OutputCount;
        Rule.RegListMask=armGeneralList(*List)?armListMask(Instruction,OutputCount):0xffffffffu;
        if (!Rule.RegListMask) return false;
        emitArmListConversion(Body,Step.AsmIndex);
        ++OutputCount;
        continue;
      }
      if (Kind==XdaFixedTokenKind::ArmVectorPredicate || Kind==XdaFixedTokenKind::ArmVectorPredicateTied) {
        const unsigned Count=Kind==XdaFixedTokenKind::ArmVectorPredicate ? 3 : 4;
        if (Step.Count!=Count) return false;
        Body << "mi.push_imm(0u64);\n";
        for (unsigned I=1;I<Count;++I) Body << "mi.push_reg(0u);\n";
        OutputCount+=Count;
        continue;
      }
      if (Kind==XdaFixedTokenKind::ArmShiftImmediate || Kind==XdaFixedTokenKind::ArmShiftRegister) {
        const unsigned Count=Kind==XdaFixedTokenKind::ArmShiftRegister?3:2;
        if (Step.Count!=Count) return false;
        Body << "push_arm_shifted_register(mi, arg" << Step.AsmIndex << ".value);\n";
        OutputCount+=Count;
        continue;
      }
      if (Kind==XdaFixedTokenKind::ArmAlignedAddress) {
        if (Step.Count!=2) return false;
        Body << "mi.push(operands[" << Step.AsmIndex << "u]);\nmi.push_imm(arg"
             << Step.AsmIndex << ".alignment as U64);\n";
        OutputCount+=2;
        continue;
      }
      if (const auto &List=Rules[Step.AsmIndex].VectorList) {
        const bool Indexed=List->Lane==XdaArmListLane::Indexed;
        if (Step.Count!=(Indexed?2u:1u)) return false;
        Body << "mi.push(operands[" << Step.AsmIndex << "u]);\n";
        if (Indexed) Body << "mi.push_imm(arg" << Step.AsmIndex << ".lane.index as U64);\n";
        OutputCount+=Step.Count;
        continue;
      }
      if (const auto &PostIndex=Rules[Step.AsmIndex].PostIndex) {
        if (!emitArmPostIndexConversion(Body,*PostIndex,Step.AsmIndex,Step.Count)) return false;
        OutputCount+=Step.Count;
        continue;
      }
      if (const auto &Memory=Rules[Step.AsmIndex].Memory) {
        const auto Base=utostr(Step.AsmIndex);
        using Output=XdaArmMemoryOutput;
        const auto Shape=Memory->Output;
        const bool Literal=Shape==Output::LiteralPC || Shape==Output::LiteralPCMemory;
        const unsigned Count=Shape==Output::Base || Literal ? 1 : Shape==Output::Mode2 ||
            Shape==Output::Mode3 || Shape==Output::BaseIndexShift ? 3 : 2;
        if (Step.Count!=Count) return false;
        const std::string Address="arg"+Base, Index="index"+Base;
        if (Literal) {
          Body << "mi.push_imm(memory.signed_value(" << Address << "));\n";
          ++OutputCount;
          continue;
        }
        Body << "mi.push_reg(" << Address << ".base);\n";
        if (Shape==Output::BaseIndex || Shape==Output::BaseIndexShift ||
            Shape==Output::Mode2 || Shape==Output::Mode3)
          Body << "mi.push_reg(" << Index << ".register);\n";
        if (Shape==Output::MveVectorIndex)
          Body << "mi.push_reg(" << Address << ".index);\n";
        if (Shape==Output::BaseIndexShift)
          Body << "mi.push_imm(memory.shift_amount(" << Index << ".shift));\n";
        if (Shape==Output::Bytes || Shape==Output::Scaled) {
          Body << "mi.push_imm(memory.signed_value(" << Address << ")";
          if (Shape==Output::Scaled) Body << " >> " << Memory->Scale << "u64";
          Body << ");\n";
        }
        if (Shape==Output::Mode2) {
          Body << "mi.push_imm((if " << Index << ".negative then { "
               << ARM_AM::getAM2Opc(ARM_AM::sub,0,ARM_AM::no_shift)
               << "u64 } else { 0u64 }) | (if " << Index << ".register == 0u then { memory.magnitude("
               << Address << ") } else { (arm_address_shift(" << Index
               << ".shift) as U64) | memory.shift_amount(" << Index << ".shift) }));\n";
        } else if (Shape==Output::Mode3 || Shape==Output::Mode5) {
          const auto Sign=Shape==Output::Mode3?ARM_AM::getAM3Opc(ARM_AM::sub,0):
                                                ARM_AM::getAM5Opc(ARM_AM::sub,0);
          Body << "mi.push_imm((if " << Index << ".negative then { " << Sign
               << "u64 } else { 0u64 }) | (memory.magnitude(" << Address << ") >> " << Memory->Scale << "u64));\n";
        }
        OutputCount+=Count;
        continue;
      }
      if (Step.Count!=1) return false;
      if (CPSR && Kind==XdaFixedTokenKind::Integer && Instruction.Operands.size()) {
        Rules[Step.AsmIndex].Branch=fixedArmBranchSlot(Instruction,OutputCount);
        const auto &Last=Instruction.Operands[Instruction.Operands.size()-1];
        if (OutputCount>=Last.MIOperandNo+Last.MINumOperands) return false;
        const auto Slot=Instruction.Operands.getSubOperandNumber(OutputCount);
        const auto Encoder=StringRef(Instruction.Operands[Slot.first].EncoderMethodNames[Slot.second]);
        if (Encoder=="getT2AddrModeImm8OffsetOpValue" || Encoder.starts_with("getT2ScaledImmOpValue<")) {
          const auto Input=utostr(Step.AsmIndex)+"u";
          Body << "mi.push_imm(operand_tokens.postindex_immediate(tokens[" << Input
               << "][..], op.scalar(operands[" << Input << "])));\n";
          break;
        }
      }
      Body << "mi.push(operands[" << Step.AsmIndex << "u]);\n";
      break;
    }
    case xda::MatcherConversionKind::Tied:
      if (!Step.Tie.CopySource) continue;
      if (*Step.Tie.CopySource>=OutputCount) return false;
      Body << "mi.push(mi.operands[" << *Step.Tie.CopySource << "u]);\n";
      break;
    case xda::MatcherConversionKind::Immediate:
      Body << "mi.push_imm(" << static_cast<uint64_t>(Step.Immediate) << "u64);\n";
      break;
    case xda::MatcherConversionKind::Register:
      Body << "mi.push_reg(" << Step.Register << "u);\n";
      break;
    }
    ++OutputCount;
  }
  return true;
}

bool fixedThumbMultiply(raw_ostream &Convert, raw_ostream &Guard,
                        ArrayRef<XdaFixedTokenRule> Rules, unsigned CPSR) {
  using Kind=XdaFixedTokenKind;
  if ((Rules.size()!=4 && Rules.size()!=5) || Rules[0].Kind!=Kind::ArmCCOut ||
      Rules[1].Kind!=Kind::ArmCondition || !llvm::all_of(Rules.drop_front(2),
          [](const auto &Rule) { return Rule.Kind==Kind::Register; }))
    return false;
  Guard << "if op.scalar(operands[0u]) == 0u64 then { return MatchStatus.OperandMismatch; };\n";
  if (Rules.size()==5)
    Guard << "let copy = op.scalar(operands[2u]) == op.scalar(operands[3u]);\n"
          << "if not copy and op.scalar(operands[2u]) != op.scalar(operands[4u]) then { return MatchStatus.OperandMismatch; };\n";
  Convert << "mi.push(operands[2u]);\nmi.push(operands[0u]);\nmi.push(operands[";
  if (Rules.size()==5) Convert << "if copy then { 4u } else { 3u }";
  else Convert << "3u";
  Convert << "]);\nmi.push(operands[2u]);\nmi.push(operands[1u]);\n"
          << "mi.push_reg(if op.scalar(operands[1u]) == " << unsigned(ArmCondition::AL)
          << "u64 then { 0u } else { " << CPSR << "u });\n";
  return true;
}

bool fixedMveMovePair(raw_ostream &Convert, ArrayRef<XdaFixedTokenRule> Rules, unsigned CPSR) {
  using Kind=XdaFixedTokenKind;
  if (Rules.size()!=7 || Rules[0].Kind!=Kind::ArmCondition ||
      Rules[4].Kind!=Kind::ArmLaneIndex || Rules[6].Kind!=Kind::ArmLaneIndex)
    return false;
  Convert << "mi.push(operands[1u]); mi.push(operands[2u]); mi.push(operands[3u]);\n"
          << "mi.push(operands[4u]); mi.push(operands[6u]); mi.push(operands[0u]);\n"
          << "mi.push_reg(if op.scalar(operands[0u]) == " << unsigned(ArmCondition::AL)
          << "u64 then { 0u } else { " << CPSR << "u });\n";
  return true;
}
void fixedMveMovePairGuards(raw_ostream &OS, ArrayRef<XdaFixedTokenRule> Rules) {
  std::vector<unsigned> Lanes;
  for (unsigned I=0;I<Rules.size();++I)
    if (Rules[I].Kind==XdaFixedTokenKind::ArmLaneIndex && Rules[I].Width<=4)
      Lanes.push_back(I);
  if (Lanes.size()!=2 || Lanes[0]==0 || Lanes[1]==0 ||
      Rules[Lanes[0]].Bias!=2 || Rules[Lanes[1]].Bias!=0 ||
      Rules[Lanes[0]-1].Kind!=XdaFixedTokenKind::Register ||
      Rules[Lanes[1]-1].Kind!=XdaFixedTokenKind::Register)
    return;
  OS << "if op.scalar(operands[" << Lanes[0]-1 << "u]) != op.scalar(operands[" << Lanes[1]-1
     << "u]) or op.scalar(operands[" << Lanes[0] << "u]) != op.scalar(operands[" << Lanes[1]
     << "u]) + 2u64 then { return MatchStatus.OperandMismatch; };\n";
}

bool fixedTiedChecks(raw_ostream &Body, const xda::MatcherRow &Row,
                     ArrayRef<XdaFixedTokenRule> Rules) {
  for (const auto &Step : Row.Conversion) {
    if (Step.Kind!=xda::MatcherConversionKind::Tied || !Step.Tie.checksEquality()) continue;
    unsigned First=Step.Tie.FirstToken, Second=Step.Tie.SecondToken;
    auto RegisterLike=[](const auto &Rule) {
      return Rule.Kind==XdaFixedTokenKind::Register || Rule.Memory.has_value() ||
             Rule.Kind==XdaFixedTokenKind::ArmAlignedAddress || Rule.VectorList.has_value();
    };
    if (First>=Rules.size() || Second>=Rules.size() ||
        !RegisterLike(Rules[First]) || !RegisterLike(Rules[Second]))
      return false;
    Body << "if op.scalar(operands[" << First << "u]) != op.scalar(operands[" << Second
         << "u]) then { return MatchStatus.OperandMismatch; };\n";
  }
  return true;
}

void emitFixedRegisterTokens(raw_ostream &OS, const xda::MatcherClass &C,
                             CodeGenTarget &Target, unsigned AdditionalRegister=0) {
  std::map<StringRef,unsigned> Names;
  auto Remember = [&](StringRef Name, unsigned Id) {
    if (Name.empty()) return;
    auto [At, New] = Names.try_emplace(Name, Id);
    if (!New && At->second != Id) At->second = 0;
  };
  for (const auto &Reg : Target.getRegBank().getRegisters()) {
    if (Reg.EnumValue!=AdditionalRegister && !llvm::is_contained(C.Registers, Reg.EnumValue)) continue;
    Remember(Reg.TheDef->getValueAsString("AsmName"), Reg.EnumValue);
    for (const auto &Name : Reg.TheDef->getValueAsListOfStrings("AltNames"))
      Remember(Name, Reg.EnumValue);
  }
  OS << "func register_token" << C.Name << "(text:StrView):USize {\n";
  for (const auto &[Name, Id] : Names) {
    if (!Id) continue;
    const bool ARM=Target.getName()=="ARM";
    OS << (ARM?"if asm.equal(text, ":"if text == ");
    xsText(OS, Name);
    OS << (ARM?"[..])":"[..]") << " then { return " << Id << "u; };\n";
  }
  OS << "0u\n};\n";
}

void EmitXdaFixedMatcherImpl(RecordKeeper &RK, raw_ostream &OS) {
  CodeGenTarget Target(RK);
  bool ARM=Target.getName()=="ARM";
  if (!ARM && Target.getName()!="RISCV")
    PrintFatalError("xda fixed matcher supports ARM and RISCV");
  auto Model=xda::collectMatcherModel(RK);
  if (!ARM) {
    // RISCVOperand::isAnyReg/::isAnyRegC accept these LLVM register classes.
    const StringRef FullClasses[]={"GPR","FPR64","VR"};
    const StringRef CompactClasses[]={"GPRC","FPR64C"};
    auto &Bank=Target.getRegBank();
    for (auto &Class:Model.Classes) {
      if (Class.Render!="addRegOperands" ||
          (Class.Predicate!="isAnyReg" && Class.Predicate!="isAnyRegC")) continue;
      Class.Kind=xda::MatcherClassKind::Register;
      const auto Classes=Class.Predicate=="isAnyReg"
          ? ArrayRef<StringRef>(FullClasses)
          : ArrayRef<StringRef>(CompactClasses);
      for (auto Name:Classes)
        for (auto *Reg:Bank.getRegClass(RK.getDef(Name))->getOrder())
          Class.Registers.push_back(Bank.getReg(Reg)->EnumValue);
    }
  }
  const auto ArmPairClasses=ARM?armPairClasses(Model,Target,RK):std::set<unsigned>{};
  const StringRef AddressParam=ARM ? ", options:branch.MatchOptions" : "";
  const StringRef AddressArg=ARM ? ", options" : "";
  XdaFeatures Features(RK,Target.getName());
  std::map<const Record *,unsigned> IDs;
  const auto &Instructions=Target.getInstructionsByEnumValue();
  for (unsigned I=0;I<Instructions.size();++I) IDs.emplace(Instructions[I]->TheDef,I);

  OS << "# GENERATED by LLVM 17.0.6 -gen-xda-fixed-matcher. Do not edit.\n"
     << "import { U64 } from \"builtins\";\n"
     << "import model from \"../../core/mc\";\n"
     << "import tables from \"../../core/exec\";\n"
     << "import asm from \"../../core/asm\";\n"
     << "import op from \"../../core/operand\";\n"
     << "import features from \"../../core/features\";\n"
     << "import local_features from \"./features\";\n";

  std::optional<unsigned> RV64,RVE,RVF,ArmMVE;
  unsigned GPRClass=0;
  unsigned CPSR=0, SP=0, ArmV8=0;
  const CodeGenRegister *Mask=nullptr;
  if (!ARM) {
    RV64=fixedRequireFeature(Features,RK,"Feature64Bit");
    RVE=fixedRequireFeature(Features,RK,"FeatureRVE");
    RVF=fixedRequireFeature(Features,RK,"FeatureStdExtF");
    Mask=fixedRegisterRecord(Target,"V0");
    if (!Mask) PrintFatalError("xda matcher: missing RISC-V vector mask register");
    auto Class=llvm::find_if(Model.Classes,[](const auto &C){ return C.Name=="MCK_GPR"; });
    if (Class==Model.Classes.end()) PrintFatalError("xda matcher: missing GPR operand class");
    GPRClass=Class-Model.Classes.begin();
    OS << "import operand_tokens from \"../../isa/riscv/matcher_tokens\";\n"
       << "import real_literal from \"../../core/real_literal\";\n"
       << "import lexer from \"../../isa/riscv/lexer\";\n";
    OS << "func insn_opcode(text:StrView):asm.Number {\n";
    for (const auto *Opcode:RK.getAllDerivedDefinitions("RISCVOpcode")) {
      OS << "if asm.equal(text, ";
      xsText(OS,Opcode->getValueAsString("Name"));
      OS << "[..]) then { return asm.Number { ok = true, value = "
         << fixedRiscVConstant(*Opcode,"Value",0,7) << "u64 }; };\n";
    }
    OS << "asm.number(text)\n};\n"
       << "func compressed_insn_opcode(text:StrView):asm.Number {\n";
    // RISCVAsmParser exposes these three named compressed encoding quadrants.
    for (unsigned I=0;I<3;++I)
      OS << "if text == \"C" << I << "\"[..] then { return asm.Number { ok = true, value = "
         << I << "u64 }; };\n";
    OS << "asm.number(text)\n};\n";
  } else {
    OS << "import operand_tokens from \"../../isa/arm/matcher_tokens\";\n"
       << "import reglist_operands from \"../../isa/arm/matcher_reglist\";\n"
       << "import scalar_operands from \"../../isa/arm/matcher_scalar\";\n"
       << "import system_operands from \"../../isa/arm/matcher_system\";\n"
       << "import memory from \"../../isa/arm/matcher_memory\";\n"
       << "import arm_imm from \"../../isa/arm/immediate\";\n"
       << "import branch from \"../../isa/arm/branch\";\n"
       << "import thumb_stream from \"../../isa/arm/thumb_stream\";\n"
       << "import arm_vector_list from \"../../isa/arm/vector_list\";\n"
       << "import neon_immediate from \"../../isa/arm/neon_immediate\";\n"
       << "import real_literal from \"../../core/real_literal\";\n"
       << "import width_text from \"std/strbuf\";\n";
    auto *Status=fixedRegisterRecord(Target,"CPSR");
    if (!Status) PrintFatalError("xda ARM matcher: missing CPSR");
    CPSR=Status->EnumValue;
    EmitArmMatcherAddressShift(OS);
    emitArmListBanks(OS,Target,RK);
    emitArmPairToken(OS,Target);
    const auto *Stack=fixedRegisterRecord(Target,"SP");
    if (!Stack) PrintFatalError("xda ARM matcher: missing SP");
    SP=Stack->EnumValue;
    ArmV8=fixedRequireFeature(Features,RK,"HasV8Ops");
    const auto V81M=fixedRequireFeature(Features,RK,"HasV8_1MMainlineOps");
    EmitArmNamedSystemTokens(OS,ArmV8,V81M);
    EmitArmMatcherCdeBankPolicy(RK,Features,OS);
    EmitArmSystemRegisterMatcher(RK,Features,OS);
    ArmMVE=fixedRequireFeature(Features,RK,"HasMVEIntegerOps");
    EmitArmVectorListMatcher(Target,OS);
    EmitArmFloatImmediateMatcher(OS);
    EmitArmNeonFloatMatcher(OS);
  }
  OS << "enum MatchStatus { Matched, OperandMismatch, Unsupported, Unimplemented" << (ARM?", ModeMismatch":", RangeError, RelocationRequired") << " };\n";
  auto TokenAliases = ARM ? armTokenAliases(RK) : ArmTokenAliases{};
  std::map<std::string,std::vector<unsigned>> Choices;
  std::set<unsigned> EmittedRegisters;
  if (ARM) {
    OS << "func arm_condition_token(text:StrView):asm.Number {\n";
    for (unsigned C=0;C<=unsigned(ArmCondition::AL);++C) {
      auto Condition=static_cast<ArmCondition>(C);
      OS << "if asm.equal(text, ";
      xsText(OS,armConditionName(Condition));
      OS << "[..])";
      auto Alias=armConditionAlias(Condition);
      if (!Alias.empty()) { OS << " or asm.equal(text, "; xsText(OS,Alias); OS << "[..])"; }
      OS << " then { return asm.Number { ok = true, value = " << C << "u64 }; };\n";
    }
    OS << "asm.Number { ok = false, value = 0u64 }\n};\n"
       << "func arm_flags_token(text:StrView):asm.Number {\n"
       << "if text.len == 0u then { return asm.Number { ok = true, value = 0u64 }; };\n"
       << "asm.Number { ok = asm.equal(text, \"s\"[..]), value = " << CPSR << "u64 }\n};\n";
  }
  std::set<unsigned> Lowered;
  if (ARM) {
    EmitArmMatcherWidth(OS);
    EmitArmThumbBranchMatcher(Target,Features,CPSR,OS,Lowered);
  }
  if (!ARM) {
    emitFixedRegisterTokens(OS,Model.Classes[GPRClass],Target);
    EmitRiscVMatcherCSR(RK,Features,*RV64,OS);
    EmitRiscVFloatImmediateMatcher(OS);
    auto GPR=xdaRegisterDecodeMap(Target,"GPR");
    if (!GPR || GPR->Entries.size()!=32) PrintFatalError("xda RISC-V matcher: unexpected GPR bank");
    EmitRiscVMatcherRegisterList(Target,GPR->Entries,*RVE,OS);
    OS << "func register_available(reg:USize, predicates:features.PredicateCache):Bool {\n"
       << "if not predicates.enabled(" << *RVE << "u) then { return true; };\nmatch reg do {\n";
    for (unsigned I=16;I<GPR->Entries.size();++I) OS << GPR->Entries[I] << "u => { false },\n";
    OS << "_ => { true },\n}\n};\n";
    EmittedRegisters.insert(GPRClass);
    OS << "func parse_mask_register(text:StrView):USize {\nif text == ";
    xsText(OS, Mask->TheDef->getValueAsString("AsmName").str()+".t");
    OS << "[..] then { " << Mask->EnumValue << "u } else { 0u }\n};\n";
  }
  const auto ArmTransfers=ARM ? collectArmTransferRecords(Instructions) : std::map<ArmTransferKey,unsigned>{};
  unsigned MaxOperands=0;
  std::set<unsigned> GroupTail, RelocationRows;
  std::map<unsigned,std::pair<unsigned,RiscVSymbolKind>> ObjectRows;
  std::set<const Record *> ObjectRecords;
  std::set<std::string> ArmOrders, ArmInterruptMnemonics;
  std::set<unsigned> CompactScaledRows;
  std::set<unsigned> TransformedImmediateRows, CompactTransformedRows, WideIntervalAliasRows;
  std::map<std::string,std::set<unsigned>> BlockMasks;
  for (unsigned Index=0;Index<Model.Rows.size();++Index) {
    const auto &Row=Model.Rows[Index];
    auto &Options=Choices[Row.Mnemonic];
    // The public ARM configuration describes ISA features and profile only.
    // A compiler OS predicate cannot authorize an explicit assembly form.
    if (ARM && armRequiresWindowsEnvironment(*Row.Result))
      continue;
    const bool ThumbMultiply=ARM && Row.CustomConversion=="cvtThumbMultiply";
    const bool MveMovePair=ARM && Row.CustomConversion=="cvtMVEVMOVQtoDReg";
    if (!Row.CustomConversion.empty() && !ThumbMultiply && !MveMovePair) continue;
    const bool InsnDirective=!ARM &&
        Row.Result->getValueAsString("AsmString").startswith(".insn ");
    if (Row.Result->getValueAsBit("isCodeGenOnly") && !InsnDirective) continue;
    const auto DecoderNamespace=ARM?Row.Result->getValueAsString("DecoderNamespace"):StringRef();
    std::vector<XdaFixedTokenRule> Rules;
    for (auto Class:Row.Classes) {
      auto Rule=fixedTokenRule(Model.Classes[Class], !ARM);
      if (!Rule) break;
      Rule->ArmWideAliasFallback=ARM &&
          Rule->ArmTransform!=ArmImmediateTransform::None &&
          Rule->ArmDomain==ArmImmediateDomain::Interval && Rule->Maximum==4095 &&
          !StringRef(Row.Mnemonic).endswith("w");
      if (ArmPairClasses.count(Class)) Rule->Kind=XdaFixedTokenKind::ArmGPRPair;
      // Mirrors ARMAsmParser::validateTargetOperandClass for rGPR.
      if (ARM && Rule->Kind==XdaFixedTokenKind::Register && Model.Classes[Class].Name=="MCK_rGPR") {
        Rule->QualifiedStackRegister=SP;
        Rule->StackPredicate=ArmV8;
      }
      if (Rule->Kind==XdaFixedTokenKind::ArmCoprocessor) {
        if (DecoderNamespace=="Thumb2CDE") Rule->Bank=ArmCoprocessorBank::CDE;
        if (DecoderNamespace=="Thumb2CoProc") Rule->Bank=ArmCoprocessorBank::GenericThumb;
      }
      Rules.push_back(*Rule);
    }
    if (Rules.size()!=Row.Classes.size()) continue;
    const bool NeedsRelocation=llvm::any_of(Rules,[](const auto &Rule) {
      return Rule.Symbol!=RiscVSymbolKind::None;
    });
    if (ARM && llvm::any_of(Rules,[](const auto &Rule) { return Rule.Kind==XdaFixedTokenKind::ArmInterruptFlags; }))
      ArmInterruptMnemonics.insert(Row.Mnemonic);
    // A mask followed by an explicit scratch register is part of the
    // required spelling. VMask's ordinary omission applies only at the tail.
    if (!ARM && !Rules.empty()) {
      bool Trailing=true;
      for (auto &Rule:llvm::reverse(Rules)) {
        if (Rule.Default==XdaTokenDefault::None) Trailing=false;
        else if (!Trailing && Rule.Kind==XdaFixedTokenKind::VectorMask)
          Rule.Default=XdaTokenDefault::None;
      }
    }
    unsigned RequiredCount=Rules.size();
    for (unsigned I=0;I<Rules.size();++I)
      if (Rules[I].Default!=XdaTokenDefault::None) { RequiredCount=I; break; }
    if (llvm::any_of(ArrayRef<XdaFixedTokenRule>(Rules).drop_front(RequiredCount),[](const auto &Rule) {
          return Rule.Default==XdaTokenDefault::None;
        })) continue;
    std::string Conversion;
    raw_string_ostream Convert(Conversion);
    std::string Tied;
    raw_string_ostream Guard(Tied);
    if (ThumbMultiply) {
      if (!fixedThumbMultiply(Convert,Guard,Rules,CPSR)) continue;
    } else if (MveMovePair) {
      if (!fixedMveMovePair(Convert,Rules,CPSR)) continue;
    } else if (!fixedConversion(Convert,Row,Rules,CPSR,*Instructions[IDs.at(Row.Result)]) ||
               !fixedTiedChecks(Guard,Row,Rules)) continue;

    if (ARM) {
      fixedMveMovePairGuards(Guard,Rules);
      emitArmFutureBranchValidation(Convert,*Instructions[IDs.at(Row.Result)],
          "mi.clear(); branch.note_range(options); return MatchStatus.OperandMismatch;");
    }
    unsigned NumericOpcode=IDs.at(Row.Result);
    const auto &Instruction=*Instructions[NumericOpcode];
    const auto UserList=ARM?armUserListWriteback(Instruction):ArmUserListWriteback::Ordinary;
    if (UserList==ArmUserListWriteback::StoreReserved) continue;
    if (ARM && Row.Result->isSubClassOf("NEONDataTypeAsmPseudoInst")) {
      auto Vector=llvm::find_if(Rules,[](const auto &Rule) {
        return Rule.VectorList && !Rule.VectorList->MVE;
      });
      if (Vector!=Rules.end()) {
        const auto &List=*Vector->VectorList;
        const auto Asm=Row.Result->getValueAsString("AsmString");
        const bool Writeback=Asm.contains('!') || llvm::any_of(Instruction.Operands,[](const auto &O) {
          return O.Rec->getName()=="rGPR";
        });
        const auto Target=ArmTransfers.find({Asm.split('\t').first,List.Lane,List.Count,List.Spacing,Writeback});
        if (Target!=ArmTransfers.end()) {
          Convert << "let first_member = arg" << std::distance(Rules.begin(),Vector) << ".first;\n";
          if (!emitArmTransferConversion(Convert,Instruction,*Instructions[Target->second],Target->second,List))
            PrintFatalError(Row.Source->getLoc(),"xda ARM structure transfer: cannot bind physical operands");
          NumericOpcode=Target->second;
        }
      }
    }

    if (ARM) {
      emitArmWideMemoryRedirect(Convert,Instruction,Instructions);
      emitArmShiftAlias(Convert,Instruction,RK,IDs);
      emitArmOmittedOffset(Convert,Instruction,Instructions);
      const bool WideQualifier=llvm::any_of(Row.Classes,[&](unsigned Class) {
        return Model.Classes[Class].Kind==xda::MatcherClassKind::Token &&
               Model.Classes[Class].ValueName==".w";
      });
      const auto Shift=llvm::find_if(Rules,[](const auto &Rule) {
        return Rule.Kind==XdaFixedTokenKind::ArmShiftImmediate ||
               Rule.Kind==XdaFixedTokenKind::ArmShiftRegister;
      });
      if (Shift!=Rules.end())
        emitArmThumbShiftAlias(Convert,Target,Instruction,std::distance(Rules.begin(),Shift),
                               WideQualifier,CPSR);
      emitArmNarrowRotate(Convert,Target,Instruction,WideQualifier,IDs);
      const bool ExplicitBase=llvm::count_if(Row.Classes,[&](unsigned Class) {
        return Model.Classes[Class].Kind==xda::MatcherClassKind::Register;
      })>1;
      emitArmThumbAddSub(Convert,Target,Instruction,Row.Mnemonic,WideQualifier,ExplicitBase,CPSR,IDs);
      emitArmLiteralLoad(Convert,Target,Instruction,WideQualifier,IDs);
      emitArmConstantFold(Convert,Target,Features,Instruction);
      for (const auto &Rule:Rules)
        if (Rule.RegList && armGeneralList(*Rule.RegList)) {
          const bool Writeback=llvm::any_of(Row.Classes,[&](unsigned Class) {
            return Model.Classes[Class].Kind==xda::MatcherClassKind::Token &&
                   Model.Classes[Class].ValueName=="!";
          });
          if (UserList==ArmUserListWriteback::LoadRequiresPC) {
            const auto *PC=fixedRegisterRecord(Target,"PC");
            if (!PC) PrintFatalError(Row.Source->getLoc(),"xda ARM: missing user transfer PC register");
            Convert << "if not reglist_operands.contains(mi, " << Rule.RegListSlot
                    << "u, " << PC->EnumValue
                    << "u) then { mi.clear(); return MatchStatus.OperandMismatch; };\n";
          } else {
            emitArmListConstraints(Convert,Target,Features,RK,Instruction,Row,
                                   Rule.RegListSlot,Writeback,WideQualifier);
            emitArmSingletonList(Convert,Target,Instruction,Row.Mnemonic,Rule.RegListSlot,IDs);
          }
        }
    }

    std::vector<unsigned> Required{0};
    for (const auto *P:Row.Features) {
      auto Gate=Features.lower(P);
      if (Gate.empty()) { Required.clear(); break; }
      Required=Features.conjunction(Required,Gate);
    }
    // An InstAlias can omit the mode even when its physical result is valid
    // only in ARM or only in Thumb (for example the operandless barriers).
    if (ARM && Row.Source!=Row.Result && !Required.empty())
      for (const auto *Predicate:Row.Result->getValueAsListOfDefs("Predicates")) {
        const auto Name=Predicate->getName();
        if (Name=="IsARM" || Name=="IsThumb")
          Required=Features.conjunction(Required,Features.lower(Predicate));
      }
    if (Required.size()!=1) continue;
    const bool InA32=ARM && Features.satisfiable(Required.front(),{{"ModeThumb",false}});
    const bool InThumb=ARM && Features.satisfiable(Required.front(),{{"ModeThumb",true}});
    for (auto [Slot,Class]:llvm::enumerate(Row.Classes))
      if (Model.Classes[Class].Kind==xda::MatcherClassKind::Register &&
          EmittedRegisters.insert(Class).second)
        emitFixedRegisterTokens(OS,Model.Classes[Class],Target,Rules[Slot].QualifiedStackRegister);

    const bool Scalar=llvm::any_of(Rules,[](const auto &R){return R.Scalar.has_value();});
    const bool List=llvm::any_of(Rules,[](const auto &R){return R.RegList.has_value();});
    const bool Pair=llvm::any_of(Rules,[](const auto &R){return R.Kind==XdaFixedTokenKind::ArmGPRPair;});
    OS << "func match_row" << Index << "(t:tables.Tables, mi:model.Mc, "
       << ((Scalar||List||Pair)?"raw_tokens":"tokens") << ":Dsa[Str],"
       << " predicates:features.PredicateCache, variant:USize" << AddressParam
       << (NeedsRelocation?", bind_object:Bool":"") << "):MatchStatus {\n";
    if (Scalar || List || Pair) {
      OS << "let tokens = raw_tokens;\n";
      if (Pair)
        for (unsigned Slot=0;Slot<Rules.size();++Slot)
          if (Rules[Slot].Kind==XdaFixedTokenKind::ArmGPRPair)
            OS << "tokens = scalar_operands.merge_pair(tokens, " << Slot
               << "u, " << Rules.size() << "u);\n";
      if (List) {
        const auto *APSR=fixedRegisterRecord(Target,"APSR"), *VPR=fixedRegisterRecord(Target,"VPR");
        if (!APSR || !VPR) PrintFatalError("xda ARM: missing register-list companion register");
        for (unsigned Slot=0;Slot<Rules.size();++Slot) {
          auto &Rule=Rules[Slot];
          if (Rule.RegList) { Rule.APSR=APSR->EnumValue; Rule.VPR=VPR->EnumValue; }
          const auto &Spec=Model.Classes[Row.Classes[Slot]];
          if (Spec.Kind==xda::MatcherClassKind::Token && (Spec.ValueName=="!" || Spec.ValueName=="^"))
            OS << "tokens = reglist_operands.separate_suffix(tokens, " << Slot
               << "u, " << Rules.size() << "u, " << unsigned(Spec.ValueName.front()) << "ub);\n";
        }
      }
      for (unsigned Slot=0;Slot<Rules.size();++Slot)
        if (Rules[Slot].Scalar) {
          Rules[Slot].ScalarThumbPredicate=fixedRequireFeature(Features,RK,"ModeThumb");
          emitArmScalarTokens(OS,*Rules[Slot].Scalar,Slot,Rules.size());
        }
    }
    OS << "if tokens.len < " << RequiredCount << "u or tokens.len > " << Rules.size()
       << "u or variant != " << Row.Variant
       << "u then { return MatchStatus.OperandMismatch; };\n";
    if (ARM) {
      const StringRef Mode=InA32==InThumb?(InA32?"true":"false"):
                           InA32?"not options.thumb":"options.thumb";
      OS << "let active_mode = " << Mode << ";\n";
      // Count and explicit syntax distinguish an operand error in a
      // current-mode form from a spelling available only in another mode.
      for (const auto [I,Rule]:llvm::enumerate(Rules)) {
        if (Rule.Kind!=XdaFixedTokenKind::Literal) continue;
        const auto &Class = Model.Classes[Row.Classes[I]];
        const auto Alias = TokenAliases.find(Class.ValueName);
        if (Alias == TokenAliases.end()) {
          emitFixedMatchStatement(OS,Class,Rule,I,RV64,RVE,RVF,
                                  ArmMVE,false,Required.front());
          continue;
        }
        OS << "if tokens[" << I << "u][..] != ";
        xsText(OS,Class.ValueName);
        OS << "[..]";
        for (const auto &Source : Alias->second) {
          OS << " and tokens[" << I << "u][..] != ";
          xsText(OS,Source);
          OS << "[..]";
        }
        OS << " then { return MatchStatus.OperandMismatch; };\n";
      }
      OS << "options.range_candidate_active = active_mode;\n"
         << "if active_mode then { options.active_operand_form = true; };\n";
    }
    OS << "let operands = Dsa[op.Value; " << Rules.size() << "u];\n";
    const bool MayDisable=llvm::any_of(Rules,[](const XdaFixedTokenRule &R) {
      return R.Kind==XdaFixedTokenKind::CSR || R.Bank!=ArmCoprocessorBank::Any ||
             R.QualifiedStackRegister!=0;
    });
    const bool LiteralRange = ARM && llvm::any_of(Rules, [](const auto &Rule) {
      return Rule.LiteralRange || Rule.Scalar == ArmScalarClass::Bitfield;
    });
    if (!ARM || LiteralRange) OS << "let range_error = false;\n";
    if (MayDisable) OS << "let operand_disabled = false;\n";
    for (unsigned I=0;I<Rules.size();++I) {
      const auto &R=Rules[I];
      if (ARM && R.Kind==XdaFixedTokenKind::Literal) continue;
      if (R.Kind==XdaFixedTokenKind::StackAdjustment &&
          (I==0 || Rules[I-1].Kind!=XdaFixedTokenKind::RegisterList))
        PrintFatalError(Row.Source->getLoc(),"xda RISC-V matcher: missing stack adjustment register list");
      if (R.Default!=XdaTokenDefault::None)
        OS << "if tokens.len <= " << I << "u then { operands[" << I << "u] = "
           << (R.Default==XdaTokenDefault::NoRegister?"op.Value.Register(0u)":"op.immediate(7u64)") << "; } else {\n";
      const bool RawArmFloat=ARM && llvm::none_of(Row.Classes,[&](unsigned Class) {
        return StringRef(Model.Classes[Class].ValueName).starts_with(".f");
      });
      if (R.Symbol!=RiscVSymbolKind::None) OS << "if not bind_object then {\n";
      emitFixedMatchStatement(OS,Model.Classes[Row.Classes[I]],R,I,RV64,RVE,RVF,ArmMVE,RawArmFloat,Required.front());
      if (R.Symbol!=RiscVSymbolKind::None) OS << "};\n";
      if (R.Default!=XdaTokenDefault::None) OS << "};\n";
    }
    if (ARM && Row.Result->getValueAsString("DecoderMethod")=="DecodeIT") {
      std::optional<unsigned> Mask, Condition;
      for (unsigned Slot=0;Slot<Rules.size();++Slot) {
        if (Rules[Slot].Kind==XdaFixedTokenKind::ArmBlockMask) Mask=Slot;
        if (Rules[Slot].Kind==XdaFixedTokenKind::ArmPredicateImmediate) Condition=Slot;
      }
      if (Mask && Condition)
        OS << "let it_mask = op.scalar(operands[" << *Mask << "u]);\n"
           << "if op.scalar(operands[" << *Condition << "u]) == 14u64 and (it_mask & (it_mask - 1u64)) != 0u64"
           << " then { return MatchStatus.OperandMismatch; };\n";
    }
    if (LiteralRange)
      OS << "if range_error then { branch.note_range(options); return MatchStatus.OperandMismatch; };\n";
    if (!ARM) OS << "if range_error then { return MatchStatus.RangeError; };\n";
    OS << Guard.str();
    if (NeedsRelocation) {
      if (riscvObjectOperand(*Instructions[IDs.at(Row.Result)]).empty())
        PrintFatalError(Row.Source->getLoc(),"xda RISC-V matcher: symbolic form is absent from the object inventory");
      ObjectRecords.insert(Row.Result);
      for (const auto [Slot,Rule]:llvm::enumerate(Rules)) {
        if (Rule.Symbol==RiscVSymbolKind::None) continue;
        if (!ObjectRows.emplace(Index,std::make_pair(Slot,Rule.Symbol)).second)
          PrintFatalError(Row.Source->getLoc(),"xda RISC-V: multiple symbols in object form");
      }
      for (const auto [Slot,Rule]:llvm::enumerate(Rules)) {
        if (Rule.Symbol!=RiscVSymbolKind::ThreadOffset) continue;
        // RISCVAsmParser::checkPseudoAddTPRel requires tp/x4 as the second input.
        if (!Slot || Rules[Slot-1].Kind!=XdaFixedTokenKind::Register)
          PrintFatalError(Row.Source->getLoc(),"xda RISC-V: missing thread-pointer operand");
        const auto *TP=fixedRegisterRecord(Target,"X4");
        if (!TP) PrintFatalError(Row.Source->getLoc(),"xda RISC-V: missing thread-pointer register");
        OS << "if op.scalar(operands[" << Slot-1 << "u]) != " << TP->EnumValue
           << "u64 then { return MatchStatus.OperandMismatch; };\n";
      }
      OS << "if not predicates.enabled(" << Required.front()
         << "u) then { return MatchStatus.Unsupported; };\n"
         << "if bind_object then {\nmi.clear();\n"
         << "operands[" << ObjectRows.at(Index).first << "u] = op.immediate(0u64);\n"
         << "mi.opcode = " << IDs.at(Row.Result) << "u;\n" << Convert.str()
         << "};\nMatchStatus.RelocationRequired\n};\n";
      Options.push_back(Index);
      RelocationRows.insert(Index);
      MaxOperands=std::max<unsigned>(MaxOperands,Rules.size());
      continue;
    }
    if (!ARM || List) {
      OS << "mi.opcode = " << IDs.at(Row.Result) << "u;\n" << Convert.str();
      if (!ARM) emitFixedRiscVConstraints(OS,Target,*Instructions[IDs.at(Row.Result)],*RV64,Mask->EnumValue);
    }
    if (ARM) {
      OS << "if not active_mode then { ";
      if (List) OS << "mi.clear(); ";
      OS << "return MatchStatus.ModeMismatch; };\n";
    }
    OS << "if " << (MayDisable?"operand_disabled or ":"") << "not predicates.enabled("
       << Required.front() << "u) then { ";
    if (!ARM || List) OS << "mi.clear(); ";
    OS << "return MatchStatus.Unsupported; };\n";
    if (ARM && !List) OS << "mi.opcode = " << IDs.at(Row.Result) << "u;\n" << Convert.str();
    // ThumbSBit encodings update CPSR when assembled outside an IT block.
    // The single-instruction API has no incoming IT state.
    unsigned Flags;
    if (ARM && DecoderNamespace=="ThumbSBit" &&
        Instruction.Operands.hasOperandNamed("s",Flags) &&
        Instruction.Operands[Flags].Rec->getName()=="s_cc_out")
      OS << "if mi.reg(" << Instruction.Operands[Flags].MIOperandNo
         << "u) != " << CPSR
         << "u then { mi.clear(); return MatchStatus.OperandMismatch; };\n";
    OS << "MatchStatus.Matched\n};\n";
    Options.push_back(Index);
    if (InA32 || InThumb) Lowered.insert(NumericOpcode);
    MaxOperands=std::max<unsigned>(MaxOperands,Rules.size());
    if (ARM) {
      for (const auto &Rule:Rules) {
        if (Rule.ArmTransform==ArmImmediateTransform::None) continue;
        TransformedImmediateRows.insert(Index);
        if (Row.Result->getValueAsInt("Size")==2) CompactTransformedRows.insert(Index);
        if (Rule.ArmDomain==ArmImmediateDomain::Interval && Rule.Maximum==4095)
          WideIntervalAliasRows.insert(Index);
      }
      if (Row.Result->getValueAsInt("Size")==2 &&
          llvm::any_of(Rules,[](const auto &Rule){ return Rule.OutputScale!=0; }))
        CompactScaledRows.insert(Index);
      for (unsigned Slot=0;Slot<Rules.size();++Slot)
        if (Rules[Slot].Kind==XdaFixedTokenKind::ArmBlockMask) BlockMasks[Row.Mnemonic].insert(Slot);
      std::string Order;
      for (const auto &Rule:Rules) {
        if (Rule.Kind==XdaFixedTokenKind::ArmCondition) Order+="Condition";
        else if (Rule.Kind==XdaFixedTokenKind::ArmCCOut) Order+="Flags";
        else if (Rule.Kind==XdaFixedTokenKind::ArmVectorPredicate ||
                 Rule.Kind==XdaFixedTokenKind::ArmVectorPredicateTied) Order+="Vector";
        else break;
      }
      if (Order.empty()) Order="None";
      ArmOrders.insert(std::move(Order));
    }
    if (!Rules.empty() && Rules.back().Kind==XdaFixedTokenKind::VectorType)
      GroupTail.insert(Rules.size()-1);
  }

  if (ARM) requireArmNumericCoverage(Target,Lowered,ArmNumericStage::Matcher);
  constexpr unsigned Page=48;
  std::vector<std::pair<std::string,std::vector<unsigned>>> Ordered(Choices.begin(),Choices.end());
  for (unsigned I=0;I<Ordered.size();++I) {
    if (Ordered[I].second.empty()) continue;
    // In Thumb, a matching scaled immediate selects its compact encoding
    // before the general modified-immediate form. A .w literal has its own
    // operand signature and will not match a compact row.
    if (ARM) {
      auto &Candidates=Ordered[I].second;
      const auto FirstAlias=std::stable_partition(Candidates.begin(),Candidates.end(),
        [&](unsigned Row) { return !TransformedImmediateRows.count(Row); });
      std::stable_partition(Candidates.begin(),FirstAlias,
        [&](unsigned Row) { return CompactScaledRows.count(Row)!=0; });
      // Prefer a transformed Thumb modified immediate to its wide-interval
      // fallback. Explicit addw/subw rows have their own operand signature.
      const auto WideInterval=std::stable_partition(FirstAlias,Candidates.end(),
        [&](unsigned Row) { return !WideIntervalAliasRows.count(Row); });
      std::stable_partition(FirstAlias,WideInterval,
        [&](unsigned Row) { return CompactTransformedRows.count(Row)!=0; });
    }
    OS << "func match_name" << I << "(t:tables.Tables, mi:model.Mc, tokens:Dsa[Str],"
       << " predicates:features.PredicateCache, variant:USize" << AddressParam << "):MatchStatus {\n"
       << "let disabled = false;\n";
    if (ARM) OS << "let mode_mismatch = false;\n";
    else OS << "let range_error = false;\n";
    const bool MayRelocate=!ARM && llvm::any_of(Ordered[I].second,[&](unsigned Row) {
      return RelocationRows.count(Row)!=0;
    });
    if (MayRelocate) OS << "let relocation = false;\n";
    for (auto Row:Ordered[I].second)
      OS << "match match_row" << Row << "(t, mi, tokens, predicates, variant" << AddressArg
         << (RelocationRows.count(Row)?", false":"") << ") do {\n"
         << "MatchStatus.Matched => { return MatchStatus.Matched; },\n"
         << "MatchStatus.Unsupported => { disabled = true; },\n"
         << (ARM?"MatchStatus.ModeMismatch => { mode_mismatch = true; },\n":
                    "MatchStatus.RangeError => { range_error = true; },\n")
         << (MayRelocate?"MatchStatus.RelocationRequired => { relocation = true; },\n":"")
         << "_ => { },\n};\n";
    if (ARM) {
      OS << "if disabled then { return MatchStatus.Unsupported; };\n"
         << "if mode_mismatch then { return MatchStatus.ModeMismatch; };\n"
         << "MatchStatus.OperandMismatch\n};\n";
    } else {
      if (MayRelocate) OS << "if relocation then { return MatchStatus.RelocationRequired; };\n";
      OS << "if disabled then { return MatchStatus.Unsupported; };\n"
         << "if range_error then { return MatchStatus.RangeError; };\nMatchStatus.OperandMismatch\n};\n";
    }
  }
  for (unsigned Start=0;Start<Ordered.size();Start+=Page) {
    OS << "func match_page" << Start << "(t:tables.Tables, mi:model.Mc, mnemonic:StrView,"
       << " tokens:Dsa[Str], predicates:features.PredicateCache, variant:USize" << AddressParam << "):MatchStatus {\n";
    for (unsigned I=Start;I<Ordered.size()&&I<Start+Page;++I) {
      OS << "if mnemonic == ";
      xsText(OS,Ordered[I].first);
      OS << "[..] then { ";
      if (Ordered[I].second.empty()) OS << "return MatchStatus.Unimplemented;";
      else OS << "return match_name" << I << "(t, mi, tokens, predicates, variant" << AddressArg << ");";
      OS << " };\n";
    }
    OS << "MatchStatus.Unimplemented\n};\n";
  }
  std::optional<unsigned> Thumb, NoARM;
  if (ARM) {
    Thumb=fixedRequireFeature(Features,RK,"HasV4TOps");
    NoARM=fixedRequireFeature(Features,RK,"FeatureNoARM");
  }
  if (ARM) {
    emitArmMnemonicAliases(OS,RK,Features,Choices);
    emitArmVectorPredication(OS,Target);
    emitArmVptBreakpoints(OS,RK,Target);
  }
  else {
    OS << "func riscv_mnemonic_alias(name:StrView, predicates:features.PredicateCache):StrView {\n";
    for (const auto *Alias:Model.MnemonicAliases) {
      if (!Alias->getValueAsString("AsmVariantName").empty()) continue;
      std::vector<unsigned> Predicates{0};
      for (const auto *Predicate:Alias->getValueAsListOfDefs("Predicates"))
        Predicates=Features.conjunction(Predicates,Features.lower(Predicate));
      for (unsigned Predicate:Predicates) {
        OS << "if name == ";
        xsText(OS,Alias->getValueAsString("FromMnemonic"));
        OS << "[..] and predicates.enabled(" << Predicate << "u) then { return ";
        xsText(OS,Alias->getValueAsString("ToMnemonic"));
        OS << "[..]; };\n";
      }
    }
    OS << "name\n};\n";
  }
  Features.emitCache(OS,ARM?"ModeThumb":"");
  if (ARM)
    OS << "func mode_allowed(predicates:features.PredicateCache, thumb:Bool):Bool {\n"
       << "if thumb then { predicates.enabled(" << *Thumb << "u) }"
          " else { not predicates.enabled(" << *NoARM << "u) }\n};\n";
  OS << "func match_dispatch(t:tables.Tables, mi:model.Mc, mnemonic:StrView, tokens:Dsa[Str],"
     << " predicates:features.PredicateCache, variant:USize" << AddressParam
     << (ARM ? ", split_suffix:Bool" : "") << "):MatchStatus {\n";
  if (ARM) OS << "let name = arm_mnemonic_alias(mnemonic, predicates, true, split_suffix);\n";
  else OS << "let name = riscv_mnemonic_alias(mnemonic, predicates);\n";
  for (unsigned Start=0;Start<Ordered.size();Start+=Page) {
    OS << "let result" << Start << " = match_page" << Start << "(t, mi, name, tokens, predicates, variant" << AddressArg << ");\n"
       << "if result" << Start << " != MatchStatus.Unimplemented then { return result"
       << Start << "; };\n";
  }
  OS << "MatchStatus.Unimplemented\n};\n";
  OS << "func match_tokens(t:tables.Tables, mi:model.Mc, mnemonic:StrView, tokens:Dsa[Str],"
     << " active:local_features.Active, thumb:Bool, variant:USize):MatchStatus {\n"
     << "mi.clear();\nlet predicates = predicate_cache(active" << (ARM?", thumb":"") << ");\n";
  if (ARM)
    OS << "if not mode_allowed(predicates, thumb) then { return MatchStatus.ModeMismatch; };\n";
  if (ARM)
    OS << "let options = branch.relative_options(thumb);\n"
       << "let result = match_dispatch(t, mi, mnemonic, tokens, predicates, variant, options, true);\n"
       << "if result == MatchStatus.ModeMismatch then { "
          "if options.active_operand_form then { MatchStatus.OperandMismatch } else { MatchStatus.ModeMismatch } "
          "} else { result }\n};\n";
  else OS << "match_dispatch(t, mi, mnemonic, tokens, predicates, variant)\n};\n";
  if (ARM) {
    OS << "func match_source(t:tables.Tables, mi:model.Mc, source:StrView, predicates:features.PredicateCache, thumb:Bool, variant:USize, options:branch.MatchOptions, position:thumb_stream.Predicate):MatchStatus {\n"
       << "mi.clear();\nlet line = operand_tokens.split_text(source, " << MaxOperands+4 << "u);\n"
       << "if not line.ok or not apply_width_qualifier(line, thumb) then { return MatchStatus.OperandMismatch; };\n"
       << "let mnemonic = arm_mnemonic_alias(line.mnemonic[..], predicates, false, true);\n"
       << "if mnemonic != line.mnemonic[..] and not operand_tokens.set_mnemonic(line, mnemonic) then { return MatchStatus.OperandMismatch; };\n"
       << "line.operands = operand_tokens.split_lanes(operand_tokens.combine_shifts(line.operands));\n"
       << "if not mode_allowed(predicates, thumb) then { return MatchStatus.ModeMismatch; };\n"
       << "match position do {\n"
       << "thumb_stream.Predicate.Vector(condition) => {\n"
       << "if not thumb then { return MatchStatus.OperandMismatch; };\n"
       << "if vpt_breakpoint_mnemonic(line.base[..]) then {\n"
       << "let view = operand_tokens.suffixes(line, false, false);\n"
       << "let tokens = operand_tokens.decorated(view, operand_tokens.SuffixOrder.None);\n"
       << "let status = match_dispatch(t, mi, view.base[..], tokens, predicates, variant, options, false);\n"
       << "if status == MatchStatus.Matched and not vpt_breakpoint_opcode(mi.opcode) then { return MatchStatus.OperandMismatch; };\n"
       << "return status;\n};\n"
       << "if not operand_tokens.strip_vector_suffix(line, condition) then { return MatchStatus.OperandMismatch; };\n"
       << "let view = operand_tokens.suffixes(line, false, false);\n"
       << "let tokens = operand_tokens.decorated(view, operand_tokens.SuffixOrder.Vector);\n"
       << "let status = match_dispatch(t, mi, view.base[..], tokens, predicates, variant, options, false);\n"
       << "if status == MatchStatus.Matched and not apply_vpt(mi, condition) then { return MatchStatus.OperandMismatch; };\n"
       << "return status;\n},\n"
       << "_ => { },\n};\n"
       << "let disabled = false;\nlet mismatch = false;\nlet mode_mismatch = false;\n"
       << "if thumb then {\nlet direct = match_thumb_branch(mi, line, predicates, options);\n"
       << "if direct != MatchStatus.Unimplemented then { return direct; };\n};\n";
    for (const auto &Stem:ArmInterruptMnemonics) EmitArmInterruptMnemonic(OS,Stem);
    for (const auto &[Name,Slots]:BlockMasks) {
      OS << "if thumb and line.base.len >= " << Name.size() << "u and line.base[0u.." << Name.size()
         << "u] == ";
      xsText(OS,Name);
      OS << "[..] then {\n";
      for (unsigned Slot:Slots)
        OS << "let block" << Slot << " = operand_tokens.block_operands(line, " << Name.size()
           << "u, " << Slot << "u);\nlet block_result" << Slot
           << " = match_dispatch(t, mi, line.base[0u.." << Name.size() << "u], block" << Slot
           << ", predicates, variant, options, true);\n"
           << "if block_result" << Slot << " == MatchStatus.Matched then { return MatchStatus.Matched; };\n"
           << "disabled = disabled or block_result" << Slot << " == MatchStatus.Unsupported;\n"
           << "mode_mismatch = mode_mismatch or block_result" << Slot << " == MatchStatus.ModeMismatch;\n"
           << "mismatch = mismatch or block_result" << Slot << " == MatchStatus.OperandMismatch;\n";
      OS << "};\n";
    }
    if (ArmOrders.count("None"))
      OS << "if thumb and line.base.len > 0u and (line.base[line.base.len - 1u] | 32ub) == 115ub then {\n"
         << "let raw = operand_tokens.suffixes(line, false, false);\n"
         << "let tokens = operand_tokens.decorated(raw, operand_tokens.SuffixOrder.None);\n"
         << "let status = match_dispatch(t, mi, raw.base[..], tokens, predicates, variant, options, false);\n"
         << "if status == MatchStatus.Matched then { return status; };\n"
         << "disabled = disabled or status == MatchStatus.Unsupported;\n"
         << "mode_mismatch = mode_mismatch or status == MatchStatus.ModeMismatch;\n"
         << "mismatch = mismatch or status == MatchStatus.OperandMismatch;\n};\n";
    if (ArmOrders.count("Vector"))
      OS << "if thumb then {\n"
         << "let view = operand_tokens.suffixes(line, false, false);\n"
         << "let tokens = operand_tokens.decorated(view, operand_tokens.SuffixOrder.Vector);\n"
         << "let status = match_dispatch(t, mi, view.base[..], tokens, predicates, variant, options, false);\n"
         << "if status == MatchStatus.Matched then { return status; };\n"
         << "disabled = disabled or status == MatchStatus.Unsupported;\n"
         << "mode_mismatch = mode_mismatch or status == MatchStatus.ModeMismatch;\n"
         << "mismatch = mismatch or status == MatchStatus.OperandMismatch;\n};\n";
    // LLVM handles flags-bearing syntax before trying the non-setting form.
    const std::array<StringRef,5> PreferredOrders{"FlagsCondition","ConditionFlags","Flags","Condition","None"};
    // LLVM splits the condition from the remaining mnemonic, then the flag
    // suffix. Keep the original spelling as a separate lexical candidate.
    for (bool Condition:{true,false})
      for (bool Flags:{true,false}) {
        const unsigned SuffixSize=(Condition?2:0)+(Flags?1:0);
        OS << "if line.base.len > " << SuffixSize << "u then {\n"
           << "let view = operand_tokens.suffixes(line, " << (Flags?"true":"false") << ", "
           << (Condition?"true":"false") << ");\n";
        if (Condition) OS << "if arm_condition_token(view.condition[..]).ok then {\n";
        if (Flags) OS << "if arm_flags_token(view.flags[..]).ok then {\n";
        const auto EmitOrder=[&](StringRef Order) {
          if (!ArmOrders.count(Order.str())) return;
          if (Condition && !Order.contains("Condition")) return;
          if (Flags && !Order.contains("Flags")) return;
          OS << "let tokens" << Order << " = operand_tokens.decorated(view, operand_tokens.SuffixOrder."
             << Order << ");\n"
             << "let status" << Order << " = match_dispatch(t, mi, view.base[..], tokens"
             << Order << ", predicates, variant, options, " << (Condition || Flags ? "true" : "false") << ");\n"
             << "if status" << Order << " == MatchStatus.Matched then { return status" << Order << "; };\n"
             << "disabled = disabled or status" << Order << " == MatchStatus.Unsupported;\n"
             << "mode_mismatch = mode_mismatch or status" << Order << " == MatchStatus.ModeMismatch;\n"
             << "mismatch = mismatch or status" << Order << " == MatchStatus.OperandMismatch;\n";
        };
        // The Thumb parser tries the no-CCOut narrow form before defaulting
        // the flags operand for wide forms. Explicit flags keep global order.
        if (!Flags && ArmOrders.count("Condition")) {
          OS << "if thumb then {\n";
          EmitOrder("Condition");
          OS << "};\n";
        }
        for (const auto Order:PreferredOrders) EmitOrder(Order);
        if (Flags) OS << "};\n";
        if (Condition) OS << "};\n";
        OS << "};\n";
      }
    OS << "if disabled then { return MatchStatus.Unsupported; };\n"
       << "if mode_mismatch and not options.active_operand_form then { return MatchStatus.ModeMismatch; };\n"
       << "if mismatch or options.active_operand_form then { MatchStatus.OperandMismatch }"
          " else { MatchStatus.Unimplemented }\n};\n"
       << "class AddressMatch { status:MatchStatus, range_error:Bool };\n"
       << "func match_session(t:tables.Tables, mi:model.Mc, source:StrView, predicates:features.PredicateCache, thumb:Bool, address:U64, position:thumb_stream.Predicate):AddressMatch {\n"
       << "let options = branch.MatchOptions { mode = branch.AddressMode.Absolute, address = address, thumb = thumb, active_operand_form = false, range_error = false, range_candidate_active = true };\n"
       << "let status = match_source(t, mi, source, predicates, thumb, 0u, options, position);\n"
       << "AddressMatch { status = status, range_error = options.range_error and status == MatchStatus.OperandMismatch }\n};\n"
       << "func match_public(t:tables.Tables, mi:model.Mc, source:StrView, predicates:features.PredicateCache, thumb:Bool, address:U64):AddressMatch {\n"
       << "match_session(t, mi, source, predicates, thumb, address, thumb_stream.Predicate.Unconditional)\n};\n"
       << "func match_text(t:tables.Tables, mi:model.Mc, source:StrView, active:local_features.Active, thumb:Bool, variant:USize):MatchStatus {\n"
       << "match_source(t, mi, source, predicate_cache(active,thumb), thumb, variant, branch.relative_options(thumb), thumb_stream.Predicate.Unconditional)\n};\n"
       << "export { MatchStatus, match_tokens, match_text, match_public, match_session, vpt_mask, predicate_cache };\n";
    return;
  }
  for (const auto *Instruction:Instructions)
    if (!riscvObjectOperand(*Instruction).empty() && !ObjectRecords.count(Instruction->TheDef))
      PrintFatalError(Instruction->TheDef->getLoc(),"xda RISC-V object inventory: symbolic form has no matcher");
  OS << "class ObjectMatch { status:MatchStatus, symbol:Str, addend:U64 };\n"
     << "func match_object(t:tables.Tables, mi:model.Mc, source:StrView, predicates:features.PredicateCache):ObjectMatch {\n"
     << "let result = ObjectMatch { status = MatchStatus.Unimplemented, symbol = Str(\"\"), addend = 0u64 };\n"
     << "let parsed = lexer.split_source(source, " << MaxOperands+4 << "u);\n"
     << "if not parsed.ok then { return result; };\n"
     << "let name = riscv_mnemonic_alias(parsed.mnemonic[..], predicates);\n";
  for (const auto &[Name,Rows]:Ordered) {
    if (!llvm::any_of(Rows,[&](unsigned Row){ return ObjectRows.count(Row)!=0; })) continue;
    OS << "if name == ";
    xsText(OS,Name);
    OS << "[..] then {\n";
    for (unsigned Row:Rows) {
      auto Candidate=ObjectRows.find(Row);
      if (Candidate==ObjectRows.end()) continue;
      const auto &[Slot,Kind]=Candidate->second;
      OS << "if parsed.operands.len > " << Slot << "u then {\n"
         << "let token = parsed.operands[" << Slot << "u];\n"
         << "match lexer.object_symbol(token[..], lexer.SymbolKind." << riscVSymbolName(Kind) << ") do {\n"
         << "lexer.ParsedSymbol.Symbol(symbol) => {\n"
         << "let status = match_row" << Row << "(t, mi, parsed.operands, predicates, 0u, true);\n"
         << "if status == MatchStatus.RelocationRequired then {\n"
         << "return ObjectMatch { status = status, symbol = symbol.name, addend = symbol.addend };\n};\n"
         << "if status == MatchStatus.Unsupported then { result.status = status; };\n"
         << "},\nlexer.ParsedSymbol.Invalid => { },\n};\n};\n";
    }
    OS << "return result;\n};\n";
  }
  OS << "result\n};\n"
     << "func match_cached(t:tables.Tables, mi:model.Mc, source:StrView, predicates:features.PredicateCache, variant:USize):MatchStatus {\n"
     << "mi.clear();\nlet parsed = lexer.split_source(source, " << MaxOperands+4 << "u);\n"
     << "if not parsed.ok then { return MatchStatus.OperandMismatch; };\n"
     << "let base = match_dispatch(t, mi, parsed.mnemonic[..], parsed.operands, predicates, variant);\n"
     << "if base == MatchStatus.Matched or base == MatchStatus.Unimplemented then { return base; };\n"
     << "let disabled = base == MatchStatus.Unsupported;\n"
     << "let range_error = base == MatchStatus.RangeError;\n"
     << "let relocation = base == MatchStatus.RelocationRequired;\n"
     << "let explicit = lexer.split_addresses(parsed.operands, false);\n"
     << "let result = match_dispatch(t, mi, parsed.mnemonic[..], explicit, predicates, variant);\n"
     << "if result == MatchStatus.Matched then { return result; };\n"
     << "range_error = range_error or result == MatchStatus.RangeError;\nrelocation = relocation or result == MatchStatus.RelocationRequired;\ndisabled = disabled or result == MatchStatus.Unsupported;\n"
     << "let implicit = lexer.split_addresses(parsed.operands, true);\n"
     << "result = match_dispatch(t, mi, parsed.mnemonic[..], implicit, predicates, variant);\n"
     << "if result == MatchStatus.Matched then { return result; };\n"
     << "range_error = range_error or result == MatchStatus.RangeError;\nrelocation = relocation or result == MatchStatus.RelocationRequired;\ndisabled = disabled or result == MatchStatus.Unsupported;\n";
  for (unsigned Slot:GroupTail)
    OS << "if parsed.operands.len > " << Slot+1 << "u then {\n"
       << "let operands = lexer.join_tail(parsed.operands, " << Slot << "u);\n"
       << "result = match_dispatch(t, mi, parsed.mnemonic[..], operands, predicates, variant);\n"
       << "if result == MatchStatus.Matched then { return result; };\n"
       << "range_error = range_error or result == MatchStatus.RangeError;\nrelocation = relocation or result == MatchStatus.RelocationRequired;\ndisabled = disabled or result == MatchStatus.Unsupported;\n};\n";
  OS << "if relocation then { return MatchStatus.RelocationRequired; };\nif disabled then { return MatchStatus.Unsupported; };\nif range_error then { return MatchStatus.RangeError; };\nMatchStatus.OperandMismatch\n};\n"
     << "func match_text(t:tables.Tables, mi:model.Mc, source:StrView, active:local_features.Active, variant:USize):MatchStatus {\n"
     << "match_cached(t, mi, source, predicate_cache(active), variant)\n};\n"
     << "export { MatchStatus, ObjectMatch, match_object, match_tokens, match_text, match_cached, predicate_cache };\n";
}

void EmitXdaFixedMatcher(RecordKeeper &RK, raw_ostream &OS) {
  std::string Text;
  raw_string_ostream Stream(Text);
  EmitXdaFixedMatcherImpl(RK,Stream);
  formatXS(Stream.str(),OS);
}
} // namespace

static TableGen::Emitter::Opt FixedMatcherRun("gen-xda-fixed-matcher", EmitXdaFixedMatcher,
  "Stage native fixed ARM/RISC-V matcher class and conversion lowering");
