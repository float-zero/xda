#!/bin/sh
# Target-local feature identities and dependency closure come from the custom backend.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
TBLGEN="${TBLGEN:-$BUILD/build-tblgen/llvm-tblgen}"
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
case "${1:-}" in ''|--stage-exec|--install) ;; *) echo 'usage: gen_features.sh [--stage-exec | --install]' >&2; exit 1;; esac
[ "$#" -le 1 ] || exit 1
mkdir -p "$BUILD/generated"
STAGE=$(mktemp -d "$BUILD/generated/features.XXXXXX")
ARCHES="aarch64 x86 riscv arm"
for ARCH in $ARCHES; do
  case "$ARCH" in aarch64) TARGET=AArch64;; x86) TARGET=X86;; riscv) TARGET=RISCV;; arm) TARGET=ARM;; esac
  for OUTPUT in "$ARCH" "repeat-$ARCH"; do
    "$TBLGEN" -gen-xda-features-xs -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" \
      "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/$OUTPUT.xs"
  done
  cmp "$STAGE/$ARCH.xs" "$STAGE/repeat-$ARCH.xs"
done
cat > "$STAGE/check.xs" <<'CHECK'
import x86 from "./x86";
import rv from "./riscv";
import arm from "./arm";
import a64 from "./aarch64";
func main():USize {
    let riscv = Dsa[rv.Feature; 1u]; riscv[0u] = rv.Feature.D;
    let enabled = rv.initialize(riscv, rv.Profile.RV64I, false);
    assert(enabled.has(rv.Feature.D) and enabled.has(rv.Feature.F) and not enabled.has(rv.Feature.M), 1);
    let intel = Dsa[x86.Feature; 1u]; intel[0u] = x86.Feature.SSE42;
    let extended = x86.initialize(intel, x86.Profile.Baseline64, false);
    assert(extended.has(x86.Feature.SSE42) and extended.has(x86.Feature.SSE41)
        and extended.has(x86.Feature.SSSE3) and extended.has(x86.Feature.SSE3)
        and extended.has(x86.Feature.SSE2) and extended.has(x86.Feature.SSE), 2);
    let none = Dsa[arm.Feature; 0u];
    assert(arm.initialize(none, arm.Profile.V7A, false).thumb2(), 3);
    assert(not arm.initialize(none, arm.Profile.V4T, true).thumb2(), 4);
    assert(a64.FEATURE_COUNT > 0u and a64.atom_from_id(1u).record_name()[..] != ""[..], 5);
    write_str("LLVM feature closure and identities: OK\n"); 0u
};
CHECK
"$XS_BIN" "$STAGE/check.xs"
(cd "$STAGE" && sha256sum aarch64.xs x86.xs riscv.xs arm.xs > SHA256SUMS)
if [ -n "${1:-}" ]; then
  if [ -n "${XDA_COVERAGE_ALLOW:-}" ]; then
    cp "$XDA_COVERAGE_ALLOW" "$STAGE/coverage-allowances.json"
    export XDA_COVERAGE_ALLOW="$STAGE/coverage-allowances.json"
  fi
  for ARCH in x86 riscv arm; do
    sh "$ROOT/tools/gen_exec.sh" "$ARCH" --feature-stage "$STAGE"
    (cd "$STAGE" && sha256sum "exec-$ARCH/target.pack" "exec-$ARCH/decode.xs" "exec-$ARCH/native.xs" "exec-$ARCH/coverage.json" >> SHA256SUMS)
  done
  node "$ROOT/tools/coverage_gate.mjs" --stage "$STAGE" --gen "$ROOT/xs/xda/gen"
  (cd "$STAGE" && sha256sum COVERAGE-PUBLICATION.json exec-x86/coverage-baseline.json exec-riscv/coverage-baseline.json exec-arm/coverage-baseline.json >> SHA256SUMS)
  if [ -f "$STAGE/coverage-allowances.json" ]; then
    (cd "$STAGE" && sha256sum coverage-allowances.json >> SHA256SUMS)
  fi
fi
if [ "${1:-}" = --install ]; then
  MANIFEST_HASH=$(sha256sum "$STAGE/SHA256SUMS")
  . "$ROOT/tools/publish.sh"
  publish_lock "$ROOT" || exit 1
  [ "$(sha256sum "$STAGE/SHA256SUMS")" = "$MANIFEST_HASH" ] && (cd "$STAGE" && sha256sum -c SHA256SUMS) || {
    echo 'Staged execution manifest changed during generation.' >&2
    publish_unlock
    exit 1
  }
  node "$ROOT/tools/coverage_gate.mjs" --stage "$STAGE" --gen "$ROOT/xs/xda/gen" --locked || { publish_unlock; exit 1; }
  publish_begin "$STAGE/publish-backup" "$ROOT/xs/xda/gen" || { publish_unlock; exit 1; }
  for ARCH in $ARCHES; do
    mkdir -p "$ROOT/xs/xda/gen/$ARCH"
    publish_file "$STAGE/$ARCH.xs" "$ROOT/xs/xda/gen/$ARCH/features.xs"
  done
  for ARCH in x86 riscv arm; do
    publish_file "$STAGE/exec-$ARCH/decode.xs" "$ROOT/xs/xda/gen/$ARCH/decode.xs"
    publish_file "$STAGE/exec-$ARCH/native.xs" "$ROOT/xs/xda/gen/$ARCH/native.xs"
    publish_file "$STAGE/exec-$ARCH/coverage-baseline.json" "$ROOT/xs/xda/gen/$ARCH/coverage.json"
  done
  publish_commit
fi
printf 'validated feature modules: %s\n' "$STAGE"
