// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Normalize the fixed instruction fields directly from the instantiated LLVM
// record. Target helpers may subsequently rearrange the operand field offsets.
// The legacy mask path used zeros for unbound ARM fields. This only
// reproduces its existing output. The full LLVM decoder path needs each
// table's don't-care, fallback and SoftFail rules instead.
enum class FixedUnsetBits { Reject, LegacyRequireZero };

class FixedFields {
  uint64_t Unset = 0;
  std::map<StringRef, std::vector<std::pair<unsigned, unsigned>>> Bindings;

public:
  FixedFields(const BitsInit &Bits, unsigned Width, RunInst &Row) {
    if (Width > 64 || Width > Bits.getNumBits())
      PrintFatalError("xda fixed fields: unsupported instruction width");
    for (unsigned Bit = 0; Bit < Width; ++Bit) {
      const Init *Value = Bits.getBit(Bit);
      const uint64_t Mask = uint64_t(1) << Bit;
      if (const auto *Literal = dyn_cast<BitInit>(Value)) {
        Row.Mask |= Mask;
        if (Literal->getValue()) Row.Value |= Mask;
      } else if (const auto *Part = dyn_cast<VarBitInit>(Value)) {
        if (const auto *Variable = dyn_cast<VarInit>(Part->getBitVar()))
          Bindings[Variable->getName()].push_back({Bit, Part->getBitNum()});
      } else if (isa<UnsetInit>(Value)) {
        Unset |= Mask;
      }
    }
  }

  void bind(StringRef Name, RunOp &Operand) const {
    auto It = Bindings.find(Name);
    if (It != Bindings.end()) Operand.Bits = It->second;
  }

  bool complete(RunInst &Row, FixedUnsetBits Policy) const {
    if (Policy == FixedUnsetBits::LegacyRequireZero) Row.Mask |= Unset;
    uint64_t Represented = Row.Mask;
    for (const auto &Operand : Row.Ops)
      for (auto [InstructionBit, OperandBit] : Operand.Bits)
        Represented |= uint64_t(1) << InstructionBit;
    if (Row.Size == 0 || Row.Size > 8) return false;
    const uint64_t Full = Row.Size == 8 ? ~uint64_t(0) :
                                        (uint64_t(1) << (Row.Size * 8)) - 1;
    return Represented == Full;
  }
};
