// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#ifndef LLVM_TABLEGEN_XDACOMPRESSIONHOOK_H
#define LLVM_TABLEGEN_XDACOMPRESSIONHOOK_H
#include <cstdint>
#include <vector>

namespace llvm {
class Record;
class RecordKeeper;
namespace xda {
enum class CompressOperandKind { Copy, Immediate, Register };
struct CompressOperand {
  CompressOperandKind Kind;
  unsigned Operand = 0;
  int64_t Immediate = 0;
  const Record *Reg = nullptr;
  int Tied = -1;
};
struct CompressRow {
  const Record *Source;
  const Record *Dest;
  bool CompressOnly;
  std::vector<const Record *> Predicates;
  std::vector<CompressOperand> SourceOperands, DestOperands;
};
std::vector<CompressRow> collectCompressionModel(RecordKeeper &RK);
} // namespace xda
} // namespace llvm
#endif
