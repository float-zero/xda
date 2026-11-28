// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Match ARMAsmParser's numeric NEON operand transformations by method identity.
#include "llvm/ADT/APFloat.h"
namespace {
struct XdaArmNeonImmediate {
  const char *Shape;
  bool Invert=false;
  unsigned Total=0;
};
std::optional<XdaArmNeonImmediate> xdaArmNeonImmediateClass(const xda::MatcherClass &C) {
  if (C.Optional || !C.Parser.empty()) return {};
  auto Name=StringRef(C.Predicate);
  if (!Name.consume_front("isNEON")) return {};
  if (C.Render=="addNEON"+Name.str()+"Operands") {
    if (Name=="i8splat") return XdaArmNeonImmediate{"Byte"};
    if (Name=="i16splat") return XdaArmNeonImmediate{"HalfWord"};
    if (Name=="i16splatNot") return XdaArmNeonImmediate{"HalfWord",true};
    if (Name=="i32splat") return XdaArmNeonImmediate{"Word"};
    if (Name=="i32splatNot") return XdaArmNeonImmediate{"Word",true};
    if (Name=="i64splat") return XdaArmNeonImmediate{"Mask64"};
    if (Name=="i32vmov") return XdaArmNeonImmediate{"MoveWord"};
    if (Name=="i32vmovNeg") return XdaArmNeonImmediate{"MoveWord",true};
  }
  const bool Invert=Name.consume_front("invReplicate<");
  if (!Invert && !Name.consume_front("movReplicate<")) return {};
  if (!Name.consume_back(">")) return {};
  const auto [Element,Total]=Name.split(',');
  unsigned ElementWidth, TotalWidth;
  if (Element.trim().getAsInteger(10,ElementWidth) || Total.trim().getAsInteger(10,TotalWidth) ||
      ElementWidth>=TotalWidth || (TotalWidth!=16 && TotalWidth!=32 && TotalWidth!=64))
    return {};
  const auto Render="addNEON"+std::string(Invert?"inv":"vmov")+"i"+utostr(ElementWidth)+"ReplicateOperands";
  if (C.Render!=Render) return {};
  if (ElementWidth==8) return XdaArmNeonImmediate{"ReplicateByte",Invert,TotalWidth};
  if (ElementWidth==16 && !Invert) return XdaArmNeonImmediate{"ReplicateHalf",false,TotalWidth};
  if (ElementWidth==32 && !Invert) return XdaArmNeonImmediate{"ReplicateWord",false,TotalWidth};
  return {};
}
} // namespace

namespace {
void EmitArmFloatImmediateMatcher(raw_ostream &OS) {
  constexpr unsigned PageSize=16, Magnitudes=128;
  for (bool Binary:{false,true}) {
    for (unsigned Base=0;Base<Magnitudes;Base+=PageSize) {
      OS << "func arm_" << (Binary?"binary":"decimal") << "_float" << Base
         << "(real:real_literal.RealLiteral):USize {\n";
      for (unsigned Index=Base;Index<Base+PageSize;++Index) {
        const unsigned Bits=APFloat(ARM_AM::getFPImmFloat(Index)).bitcastToAPInt().getZExtValue();
        const unsigned Fraction=Bits & ((1u<<23)-1);
        const unsigned Significand=(1u<<23)|Fraction;
        const int Exponent=int((Bits>>23)&255)-127-23;
        const auto Compare=[&](uint64_t Significant,int Scale,StringRef Test) {
          const auto [Digits,Position]=xdaFloatLiteralBound(Significant,Scale,Binary);
          OS << "real_literal." << Test << "(real, ";
          xsText(OS,Digits);
          OS << "[..], " << (Position<0?"0u - ":"") << std::abs(Position) << "u)";
        };
        // These expanded FP immediates have even significands. Both midpoint
        // ties round to the represented single-precision value.
        OS << "if not ";
        Compare(Fraction?Significand*2u-1:Significand*4u-1,Exponent-(Fraction?1:2),"less");
        OS << " and not ";
        Compare(Significand*2u+1,Exponent-1,"greater");
        OS << " then { return " << Index << "u; };\n";
      }
      OS << "256u\n};\n";
    }
  }
  OS << "func arm_float_immediate(token:StrView, raw:Bool):asm.Number {\n"
     << "let text = asm.trim(token);\n"
     << "if text.len < 2u or (text[0u] != 35ub and text[0u] != 36ub) then { "
        "return asm.Number { ok = false, value = 0u64 }; };\n"
     << "if raw then { return operand_tokens.small_option(text[..], 255u); };\n"
     << "let real = real_literal.parse(text[1u..text.len]);\n"
     << "if not real.valid then { return asm.Number { ok = false, value = 0u64 }; };\n";
  for (unsigned Base=0;Base<Magnitudes;Base+=PageSize) {
    OS << "let value" << Base << " = if real.binary then { arm_binary_float" << Base
       << "(real) } else { arm_decimal_float" << Base << "(real) };\n"
       << "if value" << Base << " < 256u then { return asm.Number { ok = true, value = "
       << "(value" << Base << " | (if real.negative then { 128u } else { 0u })) as U64 }; };\n";
  }
  OS << "asm.Number { ok = false, value = 0u64 }\n};\n";
}
} // namespace

namespace {
struct ArmFloatBounds {
  std::pair<uint64_t,int> Lower, Upper;
};

ArmFloatBounds armFloatBounds(unsigned Bits) {
  const unsigned Fraction=Bits & ((1u<<23)-1);
  const int RawExponent=(Bits>>23)&255u;
  const unsigned Significand=(RawExponent?1u<<23:0u)|Fraction;
  const int Exponent=std::max(RawExponent,1)-150;
  const bool Asymmetric=RawExponent>1 && !Fraction;
  const unsigned Lower=Bits?Significand*(Asymmetric?4u:2u)-1u:0u;
  return {{Lower, Exponent-(Asymmetric?2:1)}, {Significand*2u+1u,Exponent-1}};
}

void EmitArmNeonFloatMatcher(raw_ostream &OS) {
  std::set<unsigned> Allowed;
  // LLVM's MoveWord parse class accepts 32-bit VMOV immediate expansion
  // modes with one populated byte, with or without low ones.
  for (unsigned CMode=0;CMode<14;++CMode) {
    if (CMode>=8 && CMode<12) continue;
    for (unsigned Value=0;Value<256;++Value) {
      unsigned Width=0;
      const unsigned Bits=ARM_AM::decodeVMOVModImm(ARM_AM::createVMOVModImm(CMode,Value),Width);
      assert(Width==32);
      const unsigned Magnitude=Bits & 0x7fffffff;
      if ((Magnitude>>23)!=255) Allowed.insert(Magnitude);
    }
  }
  const std::vector<unsigned> Values(Allowed.begin(),Allowed.end());
  constexpr unsigned Page=16, Missing=0x7f800000;
  constexpr unsigned NoPage=~0u;
  for (bool Binary:{false,true}) {
    const std::string Name=Binary?"arm_neon_binary":"arm_neon_decimal";
    const auto Test=[&](std::pair<uint64_t,int> Boundary,StringRef Compare) {
      const auto [Digits,Position]=xdaFloatLiteralBound(Boundary.first,Boundary.second,Binary);
      OS << "real_literal." << Compare << "(real, ";
      xsText(OS,Digits);
      OS << "[..], " << (Position<0?"0u - ":"") << std::abs(Position) << "u)";
    };
    const auto Emit=[&](auto &Self,unsigned Start,unsigned End,unsigned LeafPage)->void {
      if (End-Start==1) {
        if (LeafPage!=NoPage) {
          OS << Name << Start*Page << "(real)";
          return;
        }
        const auto Bits=Values[Start];
        const auto Bounds=armFloatBounds(Bits);
        const bool Odd=Bits & 1u;
        OS << "if ";
        if (Bits) {
          if (!Odd) OS << "not ";
          Test(Bounds.Lower,Odd?"greater":"less");
          OS << " and ";
        }
        if (!Odd) OS << "not ";
        Test(Bounds.Upper,Odd?"less":"greater");
        OS << " then { " << Bits << "u } else { " << Missing << "u }";
        return;
      }
      const unsigned Middle=Start+(End-Start)/2;
      const auto Bits=Values[LeafPage==NoPage?Middle:Middle*Page];
      const bool Odd=Bits & 1u;
      OS << "if ";
      if (Odd) OS << "not ";
      Test(armFloatBounds(Bits).Lower,Odd?"greater":"less");
      OS << " then {\n";
      Self(Self,Start,Middle,LeafPage);
      OS << "\n} else {\n";
      Self(Self,Middle,End,LeafPage);
      OS << "\n}";
    };
    for (unsigned Start=0;Start<Values.size();Start+=Page) {
      OS << "func " << Name << Start << "(real:real_literal.RealLiteral):USize {\n";
      Emit(Emit,Start,std::min(Start+Page,unsigned(Values.size())),NoPage);
      OS << "\n};\n";
    }
    OS << "func " << Name << "(real:real_literal.RealLiteral):USize {\n";
    Emit(Emit,0,(Values.size()+Page-1)/Page,Page);
    OS << "\n};\n";
  }
  OS << "func arm_neon_float(token:StrView):asm.Number {\n"
     << "let text = asm.trim(token);\n"
     << "if text.len < 2u or (text[0u] != 35ub and text[0u] != 36ub) then { "
        "return asm.Number { ok = false, value = 0u64 }; };\n"
     << "let real = real_literal.parse_signed(text[1u..text.len]);\n"
     << "if not real.valid then { return asm.Number { ok = false, value = 0u64 }; };\n"
     << "let magnitude = if real.zero then { 0u } else { "
        "if real.binary then { arm_neon_binary(real) } else { arm_neon_decimal(real) } };\n"
     << "asm.Number { ok = magnitude != " << Missing << "u, value = "
        "magnitude as U64 | (if real.negative then { 2147483648u64 } else { 0u64 }) }\n};\n";
}
} // namespace
