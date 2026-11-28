#!/bin/sh
# Test-only reference executable; never linked into xda or accessed through XNI.
set -eu
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
CXX="${CXX:-$HOME/.harmonybrew/bin/g++}"
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
mkdir -p "$BUILD/tests/logical" "$BUILD/tests/logical/tmp"
export TMPDIR="$BUILD/tests/logical/tmp"
"$CXX" -std=c++17 -O2 -I "$BUILD/build-tblgen/include" -I "$LLVM/include" \
  -I "$LLVM/lib/Target/AArch64" "$ROOT/tools/tests/logical_oracle.cpp" \
  -o "$BUILD/tests/logical/oracle"
"$BUILD/tests/logical/oracle" > "$BUILD/tests/logical/expected.txt"
"$XS_BIN" "$ROOT/xs/tests/logical_imm.xs" < "$BUILD/tests/logical/expected.txt"
