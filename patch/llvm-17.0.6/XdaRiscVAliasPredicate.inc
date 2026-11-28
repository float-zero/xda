// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compile the LLVM 17 RISC-V alias predicates over constant MC operands.
namespace {
class XdaRiscVConstantPredicate {
  StringRef Input, Value;
  unsigned VTypeWidth;

  bool take(StringRef Prefix) {
    Input=Input.ltrim();
    return Input.consume_front(Prefix);
  }

  std::optional<std::string> primary() {
    if (take("(")) {
      auto Inside=expression();
      if (!Inside || !take(")")) return {};
      return "("+*Inside+")";
    }
    bool Sign, Shift;
    if (take("isShiftedInt<")) { Sign=true; Shift=true; }
    else if (take("isShiftedUInt<")) { Sign=false; Shift=true; }
    else if (take("isInt<")) { Sign=true; Shift=false; }
    else if (take("isUInt<")) { Sign=false; Shift=false; }
    else if (take("Imm")) {
      StringRef Op;
      for (StringRef Candidate : {"==","!=",">=","<=",">","<"})
        if (take(Candidate)) { Op=Candidate; break; }
      if (Op.empty()) return {};
      auto Num=Input.ltrim().take_while([](char Ch){
        return isDigit(Ch) || (Ch>='a' && Ch<='f') || Ch=='x' || Ch=='-';
      });
      int64_t Constant;
      if (Num.empty() || Num.getAsInteger(0,Constant) || !take(Num)) return {};
      if (Op=="==" || Op=="!=")
        return Value.str()+" "+Op.str()+" "+utostr(uint64_t(Constant))+"u64";
      constexpr uint64_t High = uint64_t(1)<<63;
      return "("+Value.str()+" ^ "+utostr(High)+"u64) "+Op.str()+" "+
             utostr(uint64_t(Constant)^High)+"u64";
    } else {
      return {};
    }
    unsigned Width=0, Alignment=0;
    if (!Shift && VTypeWidth && take("VTypeINum")) {
      Width=VTypeWidth;
    } else {
      auto WidthText=Input.ltrim().take_while(isDigit);
      if (WidthText.empty() || WidthText.getAsInteger(10,Width) || !take(WidthText)) return {};
    }
    if (Shift) {
      if (!take(",")) return {};
      auto ShiftText=Input.ltrim().take_while(isDigit);
      if (ShiftText.empty() || ShiftText.getAsInteger(10,Alignment) || !take(ShiftText)) return {};
    }
    if (!take(">") || !take("(") || !take("Imm") || !take(")") ||
        Width==0 || Width>64 || Alignment>=64 || Width>64-Alignment)
      return {};
    std::string Code="asm.fits("+Value.str()+", "+utostr(Width+Alignment)+"u, "+
                     (Sign?"true":"false")+")";
    if (Alignment)
      Code="("+Code+" and ("+Value.str()+" & "+utostr((uint64_t(1)<<Alignment)-1)+"u64) == 0u64)";
    return Code;
  }

  std::optional<std::string> conjunction() {
    auto Part=primary();
    while (Part && take("&&")) {
      auto Next=primary();
      if (!Next) return {};
      Part="("+*Part+" and "+*Next+")";
    }
    return Part;
  }
  std::optional<std::string> expression() {
    auto Part=conjunction();
    while (Part && take("||")) {
      auto Next=conjunction();
      if (!Next) return {};
      Part="("+*Part+" or "+*Next+")";
    }
    return Part;
  }
public:
  XdaRiscVConstantPredicate(StringRef Code, StringRef Value, unsigned VTypeWidth)
      : Input(Code), Value(Value), VTypeWidth(VTypeWidth) {}
  std::optional<std::string> lower() {
    auto Result=expression();
    return Input.trim().empty() ? Result : std::nullopt;
  }
};

std::optional<std::string> lowerRiscVAliasPredicate(const Record &Operand, StringRef Value,
                                                   unsigned RV64) {
  if (!Operand.getValue("MCOperandPredicate")) return {};
  auto Code=Operand.getValueAsString("MCOperandPredicate").ltrim();
  auto Take=[&](StringRef Prefix) { Code=Code.ltrim(); return Code.consume_front(Prefix); };
  auto Statement=[&]() -> std::optional<StringRef> {
    if (!Take("return ")) return {};
    const auto End=Code.find(';');
    if (End==StringRef::npos) return {};
    auto Expr=Code.take_front(End);
    Code=Code.drop_front(End+1);
    return Expr;
  };
  if (!Take("int64_t Imm;")) return {};
  unsigned VType=0;
  if (auto Name=Operand.getName(); Name.consume_front("VTypeIOp"))
    if (Name.getAsInteger(10,VType)) return {};
  auto Lower=[&](StringRef Expr) { return XdaRiscVConstantPredicate(Expr,Value,VType).lower(); };
  if (Take("if (MCOp.evaluateAsConstantImm(Imm))")) {
    auto Numeric=Statement();
    if (!Numeric || !Take("return MCOp.isBareSymbolRef();") || !Code.trim().empty()) return {};
    return Lower(*Numeric);
  }
  if (!Take("if (!MCOp.evaluateAsConstantImm(Imm))") || !Take("return false;")) return {};
  if (Take("if (STI.getTargetTriple().isArch64Bit())")) {
    auto Wide=Statement(), Narrow=Statement();
    if (!Wide || !Narrow || !Code.trim().empty()) return {};
    auto WideCode=Lower(*Wide), NarrowCode=Lower(*Narrow);
    if (!WideCode || !NarrowCode) return {};
    return "(if predicates.enabled("+utostr(RV64)+"u) then { "+*WideCode+" } else { "+*NarrowCode+" })";
  }
  std::optional<std::string> Initial;
  if (Take("if (!")) {
    auto Check=Code.split(") return false;");
    if (Check.second.empty()) return {};
    Initial=Lower(Check.first);
    if (!Initial) return {};
    Code=Check.second;
  }
  if (Take("//")) Code=Code.split('\n').second;
  auto Numeric=Statement();
  if (!Numeric || !Code.trim().empty()) return {};
  auto Result=Lower(*Numeric);
  if (!Result || !Initial) return Result;
  return "("+*Initial+" and "+*Result+")";
}
} // namespace
