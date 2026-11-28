// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Restricted MVE comparison condition domains from LLVM ARMDisassembler.cpp.
namespace {
enum class XdaMveCompareDomain { Equality, Signed, Unsigned, Float };

std::optional<XdaMveCompareDomain> xdaMveCompareDomain(StringRef Helper) {
  if (Helper=="DecodeRestrictedIPredicateOperand") return XdaMveCompareDomain::Equality;
  if (Helper=="DecodeRestrictedSPredicateOperand") return XdaMveCompareDomain::Signed;
  if (Helper=="DecodeRestrictedUPredicateOperand") return XdaMveCompareDomain::Unsigned;
  if (Helper=="DecodeRestrictedFPPredicateOperand") return XdaMveCompareDomain::Float;
  return {};
}

void EmitArmMvePredicate(raw_ostream &OS, XdaMveCompareDomain Domain,
                         StringRef Value, StringRef Failure) {
  auto Emit=[&](unsigned Mask, ArrayRef<ArmCondition> Conditions) {
    OS << "let condition = match (" << Value << " & " << Mask << "u) do {\n";
    for (auto [I,Condition]:llvm::enumerate(Conditions))
      OS << I << "u => { " << unsigned(Condition) << "u },\n";
    OS << "_ => { return " << Failure << "; },\n};\nmi.push_unsigned_field(condition);\n";
  };
  if (Domain==XdaMveCompareDomain::Equality)
    Emit(1,{ArmCondition::EQ,ArmCondition::NE});
  else if (Domain==XdaMveCompareDomain::Unsigned)
    Emit(1,{ArmCondition::HS,ArmCondition::HI});
  else if (Domain==XdaMveCompareDomain::Signed)
    Emit(3,{ArmCondition::GE,ArmCondition::LT,ArmCondition::GT,ArmCondition::LE});
  else {
    OS << "let condition = match " << Value << " do {\n";
    for (auto [Index,Condition]:{std::pair<unsigned,ArmCondition>{0,ArmCondition::EQ},
         {1,ArmCondition::NE},{4,ArmCondition::GE},{5,ArmCondition::LT},
         {6,ArmCondition::GT},{7,ArmCondition::LE}})
      OS << Index << "u => { " << unsigned(Condition) << "u },\n";
    OS << "_ => { return " << Failure << "; },\n};\nmi.push_unsigned_field(condition);\n";
  }
}

struct XdaMveCompare { XdaMveCompareDomain Domain; bool Scalar; };
std::optional<XdaMveCompare> xdaMveCompare(StringRef Helper) {
  if (!Helper.consume_front("DecodeMVEVCMP<") || !Helper.consume_back(">")) return {};
  auto [Scalar, M] = Helper.split(',');
  auto Domain=xdaMveCompareDomain(M.trim());
  if (!Domain || (Scalar!="true" && Scalar!="false")) return {};
  return XdaMveCompare{*Domain,Scalar=="true"};
}
} // namespace
