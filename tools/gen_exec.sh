#!/bin/sh
# File orchestration only; the C++ backend and XS validator own all table content.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
TBLGEN="${TBLGEN:-$BUILD/build-tblgen/llvm-tblgen}"
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
case "${1:-}" in x86) TARGET=X86;; riscv) TARGET=RISCV;; arm) TARGET=ARM;; *) echo 'usage: gen_exec.sh x86|riscv|arm [--install | --feature-stage DIR]' >&2; exit 1;; esac
FEATURE_STAGE=
case "${2:-}" in
  ''|--install) [ "$#" -le 2 ] || exit 1;;
  --feature-stage)
    [ "$#" -eq 3 ] && [ -d "$3" ] || exit 1
    FEATURE_STAGE=$(cd "$3" && pwd);;
  *) exit 1;;
esac
mkdir -p "$BUILD/generated"
if [ -n "$FEATURE_STAGE" ]; then
  STAGE="$FEATURE_STAGE/exec-$1"
  mkdir "$STAGE"
else
  STAGE=$(mktemp -d "$BUILD/generated/exec-$1.XXXXXX")
  if [ -n "${XDA_COVERAGE_ALLOW:-}" ]; then
    cp "$XDA_COVERAGE_ALLOW" "$STAGE/coverage-allowances.json"
    export XDA_COVERAGE_ALLOW="$STAGE/coverage-allowances.json"
  fi
fi
# Refuse stale feature identities before validating or publishing execution tables.
"$TBLGEN" -gen-xda-features-xs -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/features.xs"
FEATURE_INPUT="$ROOT/xs/xda/gen/$1/features.xs"
if [ -n "$FEATURE_STAGE" ]; then FEATURE_INPUT="$FEATURE_STAGE/$1.xs"; fi
cmp "$STAGE/features.xs" "$FEATURE_INPUT" || {
  echo 'Feature modules are stale; regenerate with tools/gen_features.sh --install.' >&2
  exit 1
}
# The validator and the executable probe compile against the same snapshot.
mkdir -p "$STAGE/xs/xda/core" "$STAGE/xs/apps" "$STAGE/xs/tools/tbl"
for FEATURE_ARCH in aarch64 x86 riscv arm; do
  mkdir -p "$STAGE/xs/xda/gen/$FEATURE_ARCH"
  if [ "$FEATURE_ARCH" = "$1" ]; then
    FEATURE_INPUT="$STAGE/features.xs"
  elif [ -n "$FEATURE_STAGE" ]; then
    FEATURE_INPUT="$FEATURE_STAGE/$FEATURE_ARCH.xs"
  else
    FEATURE_INPUT="$ROOT/xs/xda/gen/$FEATURE_ARCH/features.xs"
  fi
  cp "$FEATURE_INPUT" "$STAGE/xs/xda/gen/$FEATURE_ARCH/features.xs"
done
cp "$ROOT/xs/xda/core/exec.xs" "$ROOT/xs/xda/core/operand.xs" "$ROOT/xs/xda/core/encoding.xs" \
  "$ROOT/xs/xda/core/syntax.xs" "$ROOT/xs/xda/core/regs.xs" "$ROOT/xs/xda/core/names.xs" "$STAGE/xs/xda/core/"
cp "$ROOT/xs/xda/stream.xs" "$STAGE/xs/xda/"
cp "$ROOT/xs/tools/validate_exec.xs" "$STAGE/xs/tools/"
cp "$ROOT/xs/tools/tbl/exec_pack.xs" "$ROOT/xs/tools/tbl/exec_wire.xs" "$ROOT/xs/tools/tbl/packv1.xs" "$STAGE/xs/tools/tbl/"
LIBS="${XS_LIB_ROOT:-$ROOT/../xs/libs}"
cat > "$STAGE/xs/xs.toml" <<MANIFEST
[dependencies]
core = { path = "$LIBS/xs_core" }
std = { path = "$LIBS/xs_std" }
MANIFEST
"$TBLGEN" -gen-xda-exec-pack -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/target.pack"
"$TBLGEN" -gen-xda-exec-pack -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/repeat.pack"
cmp "$STAGE/target.pack" "$STAGE/repeat.pack"
PACK_STATUS=$("$XS_BIN" "$STAGE/xs/tools/validate_exec.xs" < "$STAGE/target.pack")
[ "$PACK_STATUS" = "validated execution pack: $1" ] || {
  echo "Unexpected execution pack target for $1: $PACK_STATUS" >&2
  exit 1
}
printf '%s\n' "$PACK_STATUS"
for output in decode repeat-decode; do
  "$TBLGEN" -gen-xda-exec-xs -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/$output.xs"
done
cmp "$STAGE/decode.xs" "$STAGE/repeat-decode.xs"
[ -s "$STAGE/decode.xs" ]
# Keep the complete lowering inventory beside each generated snapshot.
for OUTPUT in coverage repeat-coverage; do
  "$TBLGEN" -gen-xda-coverage -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" \
    "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/$OUTPUT.json"
done
cmp "$STAGE/coverage.json" "$STAGE/repeat-coverage.json"
# Compile and initialize the generated module before it becomes runtime input.
cp "$STAGE/decode.xs" "$STAGE/xs/xda/gen/$1/decode.xs"
{
  "$TBLGEN" -gen-xda-native -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/native.xs"
  "$TBLGEN" -gen-xda-native -I "$LLVM/include" -I "$LLVM/lib/Target/$TARGET" "$LLVM/lib/Target/$TARGET/$TARGET.td" -o "$STAGE/repeat-native.xs"
  cmp "$STAGE/native.xs" "$STAGE/repeat-native.xs"
  cp "$STAGE/native.xs" "$STAGE/xs/xda/gen/$1/native.xs"
  cp "$ROOT/xs/xda/core/mc.xs" "$ROOT/xs/xda/core/rounding.xs" "$ROOT/xs/xda/core/target.xs" "$ROOT/xs/xda/core/features.xs" "$STAGE/xs/xda/core/"
  if [ "$1" = x86 ]; then
    mkdir -p "$STAGE/xs/xda/isa/x86"
    cp "$ROOT/xs/xda/isa/x86/machine.xs" "$STAGE/xs/xda/isa/x86/"
  elif [ "$1" = arm ]; then
    mkdir -p "$STAGE/xs/xda/isa/arm"
    cp "$ROOT/xs/xda/isa/arm/immediate.xs" "$ROOT/xs/xda/isa/arm/branch.xs" \
      "$ROOT/xs/xda/isa/arm/memory.xs" "$ROOT/xs/xda/isa/arm/shift.xs" "$STAGE/xs/xda/isa/arm/"
  fi
}
if [ "$1" = riscv ]; then
cat > "$STAGE/xs/apps/check.xs" <<CHECK
import generated from "../xda/gen/riscv/decode";
import native from "../xda/gen/riscv/native";
import feat from "../xda/gen/riscv/features";
import model from "../xda/core/mc";
func main():USize {
    let t = generated.build();
    let p = generated.predicate_cache(feat.initialize(Dsa[feat.Feature; 0u], feat.Profile.RV64I, false));
    assert(t.rows.len > 0u and t.arch == 4u, 1);
    assert(native.decode(t, model.mc(), 0x00100093u, 64u, 4u, p) == native.Status.Decoded, 2);
    write_str("execution module: OK\n"); 0u
};
CHECK
elif [ "$1" = arm ]; then
cat > "$STAGE/xs/apps/check.xs" <<CHECK
import generated from "../xda/gen/arm/decode";
import native from "../xda/gen/arm/native";
import model from "../xda/core/mc";
import feat from "../xda/gen/arm/features";
func main():USize {
    let t = generated.build();
    let none = Dsa[feat.Feature; 0u];
    let baseline = generated.predicate_cache(feat.initialize(none, feat.Profile.V4T, false));
    let v7 = generated.predicate_cache(feat.initialize(none, feat.Profile.V7A, false));
    assert(t.arch == 3u and t.rows.len > 0u, 1);
    assert(native.decode(t, model.mc(), 0xe0810002u, 1u, 4u, baseline) == native.Status.Decoded, 2);
    assert(native.decode(t, model.mc(), 0x1888u, 2u, 2u, baseline) == native.Status.Decoded, 3);
    assert(native.decode(t, model.mc(), 0xf2401034u, 2u, 4u, v7) == native.Status.Decoded, 4);
    assert(native.decode(t, model.mc(), 0xf2401034u, 2u, 4u, baseline) == native.Status.Unsupported, 5);
    assert(native.decode(t, model.mc(), 0xea000001u, 1u, 4u, v7) == native.Status.Decoded, 6);
    assert(native.decode(t, model.mc(), 0xe001u, 2u, 2u, v7) == native.Status.Decoded, 7);
    assert(native.decode(t, model.mc(), 0xf000f800u, 2u, 4u, v7) == native.Status.Decoded, 8);
    assert(native.decode(t, model.mc(), 0xe5910000u, 1u, 4u, v7) == native.Status.Decoded, 9);
    assert(native.decode(t, model.mc(), 0x6808u, 2u, 2u, v7) == native.Status.Decoded, 10);
    assert(native.decode(t, model.mc(), 0xf8d98000u, 2u, 4u, v7) == native.Status.Decoded, 11);
    assert(native.decode(t, model.mc(), 0xe0810182u, 1u, 4u, v7) == native.Status.Decoded, 12);
    assert(native.decode(t, model.mc(), 0xe0810312u, 1u, 4u, v7) == native.Status.Decoded, 13);
    assert(native.decode(t, model.mc(), 0xeb0100c2u, 2u, 4u, v7) == native.Status.Decoded, 14);
    write_str("ARM execution module: OK\n"); 0u
};
CHECK
else
cat > "$STAGE/xs/apps/check.xs" <<CHECK
import generated from "../xda/gen/x86/decode";
import native from "../xda/gen/x86/native";
import machine from "../xda/isa/x86/machine";
import model from "../xda/core/mc";
import encoding from "../xda/core/encoding";
import feat from "../xda/gen/x86/features";
func main():USize {
let t = generated.build(); assert(t.arch == 2u, 1);
let p = generated.predicate_cache(feat.initialize(Dsa[feat.Feature; 0u], feat.Profile.Baseline64, false));
let bytes = Dsa[UByte; 1u]; bytes[0u] = 0xd8ub;
let state = machine.State { t = t, cursor = machine.Cursor { data = bytes, start = 0u, pos = 0u, error = 0u },
mi = model.mc(), bits = 64u, mode = 2u, enabled = p, rex = 0x48u, operand16 = false, address32 = false,
repeat = encoding.Prefix.None, map = encoding.OpcodeMap.Primary, byte = 0x89u, start = 0u, width = 64u,
address = 0u, blocked = false, truncated = false, ip32 = native.ip32(), ip64 = native.ip64() };
assert(native.decode(state) and state.mi.used == 2u, 2); write_str("execution module: OK\n"); 0u };
CHECK
fi
"$XS_BIN" "$STAGE/xs/apps/check.xs"
if [ -z "$FEATURE_STAGE" ]; then
  node "$ROOT/tools/coverage_gate.mjs" --stage "$STAGE" --gen "$ROOT/xs/xda/gen" --arch "$1"
fi
cat > "$STAGE/manifest.txt" <<MANIFEST
format=xda-exec-2.1
llvm=17.0.6
abi=8
capability=decode,encode
source=$TARGET/$TARGET.td
files=target.pack,decode.xs,native.xs,coverage.json,features.xs
source-format=direct-xs-1
MANIFEST
(cd "$STAGE" && sha256sum target.pack decode.xs native.xs coverage.json features.xs > SHA256SUMS)
if [ -z "$FEATURE_STAGE" ]; then
  printf 'accepted-coverage=coverage-baseline.json\n' >> "$STAGE/manifest.txt"
  (cd "$STAGE" && sha256sum manifest.txt coverage-baseline.json COVERAGE-PUBLICATION.json >> SHA256SUMS)
  if [ -f "$STAGE/coverage-allowances.json" ]; then
    (cd "$STAGE" && sha256sum coverage-allowances.json >> SHA256SUMS)
  fi
fi
if [ "${2:-}" = --install ]; then
  MANIFEST_HASH=$(sha256sum "$STAGE/SHA256SUMS")
  mkdir -p "$ROOT/xs/xda/gen/$1"
  # All-or-nothing install via the shared publisher (tools/publish.sh).
  . "$ROOT/tools/publish.sh"
  publish_lock "$ROOT" || exit 1
  [ "$(sha256sum "$STAGE/SHA256SUMS")" = "$MANIFEST_HASH" ] && (cd "$STAGE" && sha256sum -c SHA256SUMS) || {
    echo 'Staged execution manifest changed during generation.' >&2
    publish_unlock
    exit 1
  }
  for FEATURE_ARCH in aarch64 x86 riscv arm; do
    cmp "$STAGE/xs/xda/gen/$FEATURE_ARCH/features.xs" "$ROOT/xs/xda/gen/$FEATURE_ARCH/features.xs" || {
      echo 'Feature modules changed during execution generation. Regenerate the execution snapshot.' >&2
      publish_unlock
      exit 1
    }
  done
  node "$ROOT/tools/coverage_gate.mjs" --stage "$STAGE" --gen "$ROOT/xs/xda/gen" --arch "$1" --locked || { publish_unlock; exit 1; }
  publish_begin "$STAGE/publish-backup" "$ROOT/xs/xda/gen/$1" || { publish_unlock; exit 1; }
  publish_file "$STAGE/decode.xs" "$ROOT/xs/xda/gen/$1/decode.xs"
  publish_file "$STAGE/native.xs" "$ROOT/xs/xda/gen/$1/native.xs"
  publish_file "$STAGE/coverage-baseline.json" "$ROOT/xs/xda/gen/$1/coverage.json"
  publish_commit
fi
printf 'validated execution pack: %s\n' "$STAGE"
