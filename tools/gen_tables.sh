#!/bin/sh
# Regenerate the official AArch64 llvm-tblgen .inc tables under tables/.
# Output is audit/reference material only: the runtime never parses this text
# (see AGENTS.md); execution data comes from the custom -gen-xda-* backend.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD_ROOT="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD_ROOT/llvm-src/llvm}"
TBLGEN="$BUILD_ROOT/build-tblgen/llvm-tblgen"
INC="-I $LLVM/include -I $LLVM/lib/Target/AArch64"
OUT="$ROOT/tables"

mkdir -p "$OUT"

gen() { # gen <action> <td> <out-name>
  echo "llvm-tblgen $1 -> tables/$3"
  "$TBLGEN" $INC "$1" "$LLVM/lib/Target/AArch64/$2" -o "$OUT/$3"
}

gen -gen-disassembler AArch64.td AArch64GenDisassemblerTables.inc
gen -gen-asm-matcher   AArch64.td AArch64GenAsmMatcher.inc
gen -gen-asm-writer    AArch64.td AArch64GenAsmWriter.inc
gen -gen-emitter       AArch64.td AArch64GenCodeEmitter.inc
gen -gen-register-info AArch64.td AArch64GenRegisterInfo.inc
gen -gen-instr-info    AArch64.td AArch64GenInstrInfo.inc
gen -gen-subtarget     AArch64.td AArch64GenSubtargetInfo.inc
gen -gen-searchable-tables AArch64.td AArch64GenSystemOperands.inc

echo "done"
