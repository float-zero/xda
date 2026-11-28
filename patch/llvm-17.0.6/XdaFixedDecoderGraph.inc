// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Lower the LLVM DecoderEmitter's private data at build time. Runtime
// consumers receive generated branches, with no LLVM bytecode interpreter.
#include "XdaTableGenHooks.h"
#include "llvm/MC/MCDecoderOps.h"
#include <variant>

namespace {
struct XdaFixedField {
  unsigned Start, Width;
};

struct XdaFixedExtract { XdaFixedField Field; };
struct XdaFixedFilter { uint64_t Value; };
struct XdaFixedCheckField { XdaFixedField Field; uint64_t Value; };
struct XdaFixedCheckPredicate { unsigned Index; };
struct XdaFixedDecode { unsigned Opcode, Program; bool Retry; };
struct XdaFixedSoftFail { uint64_t PositiveMask, NegativeMask; };
struct XdaFixedFail {};

using XdaFixedDecision = std::variant<XdaFixedExtract, XdaFixedFilter,
                                      XdaFixedCheckField, XdaFixedCheckPredicate,
                                      XdaFixedDecode, XdaFixedSoftFail, XdaFixedFail>;

struct XdaFixedDecoderNode {
  XdaFixedDecision Decision;
  // Edge indices after translation. Next is absent for terminal decisions.
  std::optional<unsigned> Next, Miss;
};

std::vector<XdaFixedDecoderNode>
xdaFixedDecoderGraph(const xda::DecoderTable &Table, unsigned PredicateCount,
                     unsigned ProgramCount, unsigned OpcodeCount) {
  if (!Table.Width || Table.Width > 64)
    PrintFatalError("xda fixed decoder: table width must be between 1 and 64");
  std::map<size_t, unsigned> Offsets;
  std::vector<XdaFixedDecoderNode> Nodes;
  std::vector<std::pair<std::optional<size_t>, std::optional<size_t>>> ByteEdges;
  const auto &Data = Table.Bytes;
  size_t Pos = 0;

  auto Error = [&](StringRef Message) {
    PrintFatalError(Twine("xda fixed decoder: ") + Table.Namespace + "." +
                    Twine(Table.Width) + " at " + Twine(Pos) + ": " + Message);
  };
  auto Byte = [&]() {
    if (Pos >= Data.size()) Error("truncated bytecode");
    return Data[Pos++];
  };
  auto Number = [&]() -> uint64_t {
    uint64_t Value = 0;
    for (unsigned I = 0; I != 10; ++I) {
      uint8_t Part = Byte();
      if (I == 9 && Part > 1) Error("overflow in unsigned LEB128");
      Value |= uint64_t(Part & 127) << (7 * I);
      if (!(Part & 128)) return Value;
    }
    llvm_unreachable("unterminated decoder number was rejected");
  };
  auto ReadField = [&]() -> XdaFixedField {
    XdaFixedField Field{Byte(), Byte()};
    if (Field.Start > Table.Width || Field.Width > Table.Width - Field.Start)
      Error("bit field outside instruction");
    return Field;
  };
  auto WithinWidth = [](uint64_t Value, unsigned Width) {
    return Width == 64 || (Value >> Width) == 0;
  };
  auto Skip = [&]() {
    uint32_t Delta = Byte();
    Delta |= uint32_t(Byte()) << 8;
    Delta |= uint32_t(Byte()) << 16;
    if (Delta >= Data.size() - Pos) Error("edge outside decoder table");
    return Pos + Delta;
  };

  while (Pos < Data.size()) {
    // DecoderEmitter's C++ printer appends a zero after the terminal Fail.
    // Its collection hook supplies the program body before that sentinel.
    if (Pos + 1 == Data.size() && Data[Pos] == 0 && !Nodes.empty() &&
        std::holds_alternative<XdaFixedFail>(Nodes.back().Decision))
      break;
    Offsets.emplace(Pos, Nodes.size());
    XdaFixedDecision Decision;
    std::optional<size_t> Miss;
    bool Continue = true;
    const auto Operation = Byte();
    switch (Operation) {
    case MCD::OPC_ExtractField:
      Decision = XdaFixedExtract{ReadField()};
      break;
    case MCD::OPC_FilterValue:
      Decision = XdaFixedFilter{Number()};
      Miss = Skip();
      break;
    case MCD::OPC_CheckField: {
      auto Field = ReadField();
      uint64_t Value = Number();
      if (!WithinWidth(Value, Field.Width)) Error("comparison value exceeds bit field");
      Decision = XdaFixedCheckField{Field, Value};
      Miss = Skip();
      break;
    }
    case MCD::OPC_CheckPredicate: {
      uint64_t Index = Number();
      if (Index >= PredicateCount) Error("predicate index outside model");
      Decision = XdaFixedCheckPredicate{static_cast<unsigned>(Index)};
      Miss = Skip();
      break;
    }
    case MCD::OPC_Decode:
    case MCD::OPC_TryDecode: {
      uint64_t Opcode = Number(), Program = Number();
      if (Opcode >= OpcodeCount || Program >= ProgramCount)
        Error("decode instruction or operand program outside model");
      const bool Retry = Operation == MCD::OPC_TryDecode;
      Decision = XdaFixedDecode{static_cast<unsigned>(Opcode), static_cast<unsigned>(Program), Retry};
      if (Retry) Miss = Skip();
      Continue = false;
      break;
    }
    case MCD::OPC_SoftFail: {
      uint64_t Positive = Number(), Negative = Number();
      if (!WithinWidth(Positive | Negative, Table.Width) || (Positive & Negative))
        Error("invalid soft-fail bit masks");
      Decision = XdaFixedSoftFail{Positive, Negative};
      break;
    }
    case MCD::OPC_Fail:
      Decision = XdaFixedFail{};
      Continue = false;
      break;
    default:
      Error("unknown LLVM decoder operation");
    }
    Nodes.push_back({Decision, {}, {}});
    ByteEdges.push_back({Continue ? std::optional<size_t>(Pos) : std::nullopt, Miss});
  }
  if (Nodes.empty() || !std::holds_alternative<XdaFixedFail>(Nodes.back().Decision))
    Error("missing terminal Fail");
  for (unsigned I = 0; I < Nodes.size(); ++I) {
    auto Resolve = [&](std::optional<size_t> Offset) -> std::optional<unsigned> {
      if (!Offset) return {};
      auto It = Offsets.find(*Offset);
      if (It == Offsets.end() || It->second <= I) Error("decoder edge is not a forward instruction boundary");
      return It->second;
    };
    Nodes[I].Next = Resolve(ByteEdges[I].first);
    Nodes[I].Miss = Resolve(ByteEdges[I].second);
  }
  return Nodes;
}
} // namespace
