// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#pragma once
#include "llvm/ADT/APInt.h"
namespace {
// LLVM 17 RISCVBaseInfo.cpp LoadFP32ImmArr, the numeric Zfa FLI domain.
// Each pair holds the IEEE single exponent and the two high fraction bits.
constexpr std::pair<unsigned,unsigned> RiscVFloatImmediateIEEE[] = {
  {111,0}, {112,0}, {119,0}, {120,0}, {123,0}, {124,0},
  {125,0}, {125,1}, {125,2}, {125,3}, {126,0}, {126,1},
  {126,2}, {126,3}, {127,0}, {127,1}, {127,2}, {127,3},
  {128,0}, {128,1}, {128,2}, {129,0}, {130,0}, {131,0},
  {134,0}, {135,0}, {142,0}, {143,0},
};

std::pair<std::string,int> xdaFloatLiteralBound(uint64_t Significand, int Exponent, bool Binary) {
  if (Binary) {
    std::string Digits;
    const int Width=APInt(64,Significand).getActiveBits();
    for (int I=Width-1; I>=0; --I) Digits.push_back('0'+((Significand>>I)&1));
    return {std::move(Digits),Exponent+Width};
  }
  // For an exact negative binary exponent, n/2^k = (n*5^k)/10^k.
  APInt Integer(384,Significand);
  if (Exponent>=0) Integer<<=Exponent;
  else for (int I=0; I < -Exponent; ++I) Integer*=5;
  SmallString<80> Digits;
  Integer.toString(Digits,10,false);
  return {Digits.str().str(),int(Digits.size())+std::min(Exponent,0)};
}

void EmitRiscVFloatImmediateMatcher(raw_ostream &OS) {
  OS << "func float_immediate_token(token:StrView):asm.Number {\n"
     << "let spelling = asm.trim(token);\n"
     << "if asm.equal(spelling[..], \"min\"[..]) then { return asm.Number { ok = true, value = 1u64 }; };\n"
     << "if asm.equal(spelling[..], \"inf\"[..]) then { return asm.Number { ok = true, value = 30u64 }; };\n"
     << "if asm.equal(spelling[..], \"nan\"[..]) then { return asm.Number { ok = true, value = 31u64 }; };\n"
     << "let real = real_literal.parse(token);\n"
     << "if not real.valid then { return asm.Number { ok = false, value = 0u64 }; };\n";
  auto Compare=[&](uint64_t Significand,int Scale,bool Binary) {
    const auto [Digits,Position]=xdaFloatLiteralBound(Significand,Scale,Binary);
    OS << "real_literal.less(real, ";
    xsText(OS,Digits);
    OS << "[..], ";
    if (Position<0) OS << "0u - " << -Position << "u)";
    else OS << Position << "u)";
  };
  for (bool Binary:{true,false}) {
    OS << "if " << (Binary?"":"not ") << "real.binary then {\n";
    unsigned Index=2;
    for (auto [Exponent,Fraction]:RiscVFloatImmediateIEEE) {
      const uint64_t Significand=(4ull+Fraction)<<50;
      const int Scale=int(Exponent)-127-52;
      OS << "if not ";
      Compare(Significand,Scale,Binary);
      OS << " and ";
      Compare(Significand+1,Scale,Binary);
      // LLVM 17's positive-domain lookup returns zero for a negative
      // matching magnitude, including its explicit -1.0 encoding.
      OS << " then { return asm.Number { ok = true, value = if real.negative then { 0u64 } else { "
         << Index++ << "u64 } }; };\n";
    }
    OS << "};\n";
  }
  OS << "asm.Number { ok = false, value = 0u64 }\n};\n";
}
} // namespace
