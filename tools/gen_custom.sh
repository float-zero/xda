#!/bin/sh
# Primary path only. No inc parsing and no implicit fallback.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
TBLGEN="${TBLGEN:-$BUILD/build-tblgen/llvm-tblgen}"
ARCH="${1:-aarch64}"
case "${2:-}" in ""|--install) ;; *) echo "usage: gen_custom.sh <arch> [--install]" >&2; exit 1;; esac
[ "$#" -le 2 ] || { echo "too many arguments" >&2; exit 1; }
case "$ARCH" in
  aarch64) TARGET=AArch64; PREFIX=aarch64 ;;
  x86) TARGET=X86; PREFIX=x86 ;;
  arm) TARGET=ARM; PREFIX=arm ;;
  riscv) TARGET=RISCV; PREFIX=riscv ;;
  *) echo "unknown architecture: $ARCH" >&2; exit 1 ;;
esac
[ -f "$LLVM/lib/Target/$TARGET/$TARGET.td" ] || { echo "missing LLVM $TARGET source" >&2; exit 1; }
mkdir -p "$BUILD/generated"
STAGE=$(mktemp -d "$BUILD/generated/$ARCH.XXXXXX")
# Keep the complete lowering inventory beside each generated snapshot.
for OUTPUT in coverage repeat-coverage; do
  "$TBLGEN" -gen-xda-coverage -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" \
    "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/$OUTPUT.json"
done
cmp "$STAGE/coverage.json" "$STAGE/repeat-coverage.json"
# Stage is deliberately retained on failure for diagnosis; never touch old tables.
"$TBLGEN" -gen-xda-pack -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" \
  "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/target.pack"
"$XS_BIN" "$ROOT/xs/tools/validate_pack.xs" < "$STAGE/target.pack"
mkdir -p "$STAGE/xs/xda/gen/$PREFIX"
for PART in names regs opcode opcode_catalog; do
  case "$PART" in
    names) ACTION=gen-xda-xs-names ;;
    regs) ACTION=gen-xda-xs-registers ;;
    opcode) ACTION=gen-xda-xs-opcode ;;
    opcode_catalog) ACTION=gen-xda-xs-opcode-catalog ;;
  esac
  "$TBLGEN" -"$ACTION" -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/xs/xda/gen/$PREFIX/$PART.xs"
  "$TBLGEN" -"$ACTION" -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/repeat-$PART.xs"
  cmp "$STAGE/xs/xda/gen/$PREFIX/$PART.xs" "$STAGE/repeat-$PART.xs"
done
cat > "$STAGE/manifest.txt" <<MANIFEST
format=direct-xs-metadata-1
llvm=17.0.6
arch=$ARCH
files=xs/xda/gen/$PREFIX/names.xs,xs/xda/gen/$PREFIX/regs.xs,xs/xda/gen/$PREFIX/opcode.xs,xs/xda/gen/$PREFIX/opcode_catalog.xs,coverage.json
MANIFEST
(cd "$STAGE" && sha256sum "xs/xda/gen/$PREFIX/names.xs" "xs/xda/gen/$PREFIX/regs.xs" "xs/xda/gen/$PREFIX/opcode.xs" "xs/xda/gen/$PREFIX/opcode_catalog.xs" coverage.json > SHA256SUMS)
# Temporary validation snapshot of runtime primitives only (not maintained source).
# XS resolves imports by logical path; mixed symlinks create duplicate modules.
mkdir -p "$STAGE/xs/xda/core"
cp "$ROOT/xs/xda/core/regs.xs" "$STAGE/xs/xda/core/"
cp "$ROOT/xs/xda/core/names.xs" "$STAGE/xs/xda/core/names.xs"
mkdir -p "$STAGE/xs/apps" "$STAGE/xs/tools/tbl"
cp "$ROOT/xs/tools/tbl/packv1.xs" "$STAGE/xs/tools/tbl/"
cp "$ROOT/xs/xda/stream.xs" "$STAGE/xs/xda/"
LIBS="${XS_LIB_ROOT:-$ROOT/../xs/libs}"
cat > "$STAGE/xs/xs.toml" <<MANIFEST
[dependencies]
core = { path = "$LIBS/xs_core" }
std = { path = "$LIBS/xs_std" }
MANIFEST
# Entry template only substitutes module filenames, not table content.
sed "s/@PREFIX@/$PREFIX/g" "$ROOT/xs/tools/tbl/generated_test.xs.in" > "$STAGE/xs/apps/generated_test.xs"
"$XS_BIN" "$STAGE/xs/apps/generated_test.xs" < "$STAGE/target.pack"
# Generate a second time to check deterministic bytes before publishing.
"$TBLGEN" -gen-xda-pack -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" \
  "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/repeat.pack"
cmp "$STAGE/target.pack" "$STAGE/repeat.pack"
# Publishing into the repository is explicit; default is a reviewable staged result.
if [ "${2:-}" = "--install" ]; then
  mkdir -p "$ROOT/xs/xda/gen/$PREFIX"
  # All-or-nothing install via the shared publisher (tools/publish.sh).
  . "$ROOT/tools/publish.sh"
  publish_lock "$ROOT" || exit 1
  publish_begin "$STAGE/publish-backup" "$ROOT/xs/xda/gen/$PREFIX" || { publish_unlock; exit 1; }
  for PART in names regs opcode opcode_catalog; do
    publish_file "$STAGE/xs/xda/gen/${PREFIX}/$PART.xs" "$ROOT/xs/xda/gen/${PREFIX}/$PART.xs"
  done
  publish_commit
fi
printf 'validated %s pack and XS modules: %s\n' "$ARCH" "$STAGE"
