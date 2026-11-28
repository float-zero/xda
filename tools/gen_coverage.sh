#!/bin/sh
# Build-time audit only. No runtime support is inferred from record counts.
set -eu
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
TBLGEN="${TBLGEN:-$BUILD/build-tblgen/llvm-tblgen}"
[ "$#" -eq 0 ] || { echo 'usage: gen_coverage.sh' >&2; exit 1; }
mkdir -p "$BUILD/generated"
STAGE=$(mktemp -d "$BUILD/generated/coverage.XXXXXX")
for TARGET in AArch64 X86 ARM RISCV; do
  for OUTPUT in "$TARGET" "repeat-$TARGET"; do
    "$TBLGEN" -gen-xda-coverage -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" \
      "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/$OUTPUT.json"
  done
  cmp "$STAGE/$TARGET.json" "$STAGE/repeat-$TARGET.json"
done
cat > "$STAGE/manifest.txt" <<MANIFEST
format=xda-coverage-1
llvm=17.0.6
meaning=lowering-disposition-not-ISA-validation
sources=AArch64/AArch64.td,X86/X86.td,ARM/ARM.td,RISCV/RISCV.td
files=AArch64.json,X86.json,ARM.json,RISCV.json
MANIFEST
(cd "$STAGE" && sha256sum AArch64.json X86.json ARM.json RISCV.json > SHA256SUMS)
printf 'deterministic backend coverage: %s\n' "$STAGE"
