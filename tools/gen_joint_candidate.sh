#!/bin/sh
# Generate four backends in an external graph. Publication is a separate operation.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
TBLGEN="${TBLGEN:-$BUILD/build-tblgen/llvm-tblgen}"
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
LIBS="${XS_LIB_ROOT:-$ROOT/../xs/libs}"
PUBLIC_CHECK=0
ACCEPTANCE_INVENTORY=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --check-public) PUBLIC_CHECK=1 ;;
    --acceptance-inventory) ACCEPTANCE_INVENTORY=1 ;;
    *) break ;;
  esac
  shift
done
[ "$#" -le 1 ] || {
  echo 'usage: gen_joint_candidate.sh [--check-public] [--acceptance-inventory] [external-runtime-overlay.patch]' >&2
  exit 1
}
mkdir -p "$BUILD/generated"
STAGE=$(mktemp -d "$BUILD/generated/joint-candidate.XXXXXX")
printf '%s\n' "$STAGE"
cp -R "$ROOT/xs" "$STAGE/xs"
for source in patch tools tables tests; do
  if [ -d "$ROOT/$source" ]; then cp -R "$ROOT/$source" "$STAGE/$source"; fi
done
sha256sum "$TBLGEN" "$XS_BIN" > "$STAGE/TOOLS.sha256"
: > "$STAGE/MODULES.tsv"
cat > "$STAGE/xs/xs.toml" <<MANIFEST
[dependencies]
core = { path = "$LIBS/xs_core" }
std = { path = "$LIBS/xs_std" }
MANIFEST
if [ "$#" = 1 ]; then
  cp "$1" "$STAGE/runtime-overlay.patch"
  (cd "$STAGE" && git apply --check runtime-overlay.patch && git apply runtime-overlay.patch)
fi

generate() { # target, stem, action
  arch=$1
  name=$2
  action=$3
  case "$arch" in
    aarch64) target=AArch64 ;;
    arm) target=ARM ;;
    riscv) target=RISCV ;;
    x86) target=X86 ;;
    *) return 1 ;;
  esac
  mkdir -p "$STAGE/audit/$arch/repeat" "$STAGE/xs/xda/gen/$arch"
  case "$name" in
    *.xs)
      output="$STAGE/xs/xda/gen/$arch/$name"
      printf '%s\t%s\n' "$arch" "$name" >> "$STAGE/MODULES.tsv"
      ;;
    *) output="$STAGE/audit/$arch/$name" ;;
  esac
  repeat="$STAGE/audit/$arch/repeat/$name"
  input="$LLVM/lib/Target/$target/$target.td"
  if [ "$arch" = x86 ]; then
    input=$(sh "$STAGE/tools/x86_td_input.sh" "$LLVM" "$STAGE")
  fi
  for destination in "$output" "$repeat"; do
    "$TBLGEN" "-$action" -I "$LLVM/include" -I "$LLVM/lib/Target/$target" \
      "$input" -o "$destination"
  done
  cmp "$output" "$repeat"
}

for architecture in aarch64 arm riscv x86; do
  generate "$architecture" opcode.xs gen-xda-xs-opcode
  generate "$architecture" opcode_catalog.xs gen-xda-xs-opcode-catalog
done

if [ "$ACCEPTANCE_INVENTORY" = 1 ]; then
  for architecture in aarch64 arm riscv x86; do
    generate "$architecture" acceptance-inventory.json gen-xda-acceptance-inventory
  done
  generate aarch64 matcher-forms.json gen-xda-a64-matcher-forms
fi

generate aarch64 features.xs gen-xda-features-xs
generate aarch64 names.xs gen-xda-xs-names
generate aarch64 regs.xs gen-xda-xs-registers
generate aarch64 dis.xs gen-xda-a64-record-decoder
generate aarch64 matcher.xs gen-xda-a64-record-matcher
generate aarch64 emit.xs gen-xda-a64-record-encoder
generate aarch64 writer.xs gen-xda-a64-record-writer
generate aarch64 helpers.xs gen-xda-a64-record-metadata
generate aarch64 rules.json gen-xda-a64-rule-inventory
generate aarch64 llvm-model.json gen-xda-a64-llvm-model-audit

for fixed in arm riscv; do
  generate "$fixed" features.xs gen-xda-fixed-features-xs
  generate "$fixed" fixed_catalog.xs gen-xda-fixed-catalog
  generate "$fixed" fixed_native.xs gen-xda-fixed-native
  generate "$fixed" fixed_matcher.xs gen-xda-fixed-matcher
  generate "$fixed" fixed_writer.xs gen-xda-fixed-alias-writer
  generate "$fixed" fixed_encoder.xs gen-xda-fixed-record-encoder
  generate "$fixed" rules.json gen-xda-fixed-rules
done
generate riscv fixed_pseudo.xs gen-xda-riscv-numeric-pseudos
generate riscv fixed_compression.xs gen-xda-riscv-compression

for module in features predicates selector operands writer encoder; do
  generate x86 "$module.xs" "gen-xda-x86-$module"
done
generate x86 match_rules.xs gen-xda-x86-match
generate x86 target.pack gen-xda-x86-exec-pack
generate x86 rules.json gen-xda-x86-canonical-rules
generate x86 match-audit.json gen-xda-x86-match-audit
node "$ROOT/tools/verify_x86_bundle.mjs" "$STAGE/audit/x86/target.pack" "$STAGE/xs/xda/gen/x86"
"$XS_BIN" "$STAGE/xs/tools/validate_x86_exec.xs" < "$STAGE/audit/x86/target.pack"
"$XS_BIN" "$STAGE/xs/tools/x86_candidate_smoke.xs"
if [ -f "$STAGE/xs/tests/a64_features_profile.xs" ]; then
  "$XS_BIN" "$STAGE/xs/tests/a64_features_profile.xs"
fi
if [ -n "${XDA_FIXED_PRIVATE_PROBE:-}" ]; then
  # The existing private probes import the register catalog via decode.xs.
  # Give only the probe graph that spelling for the catalog-only module.
  mkdir "$STAGE/private"
  cp -R "$STAGE/xs" "$STAGE/private/xs"
  for fixed in arm riscv; do
    cp "$STAGE/xs/xda/gen/$fixed/fixed_catalog.xs" "$STAGE/private/xs/xda/gen/$fixed/decode.xs"
  done
  cp "$XDA_FIXED_PRIVATE_PROBE" "$STAGE/private/xs/tools/joint_fixed_probe.xs"
  "$XS_BIN" "$STAGE/private/xs/tools/joint_fixed_probe.xs"
fi
sha256sum -c "$STAGE/TOOLS.sha256"
printf '%s\n' 'fixed-public-adapters=pending' 'publication=disabled' > "$STAGE/STATUS"
if [ "$PUBLIC_CHECK" = 1 ]; then
  : > "$STAGE/RETIRED_MODULES.tsv"
  tab=$(printf '\t')
  for target in aarch64 arm riscv x86; do
    for path in "$STAGE/xs/xda/gen/$target/"*.xs; do
      [ -f "$path" ] || continue
      relative="xs/xda/gen/$target/${path##*/}"
      if ! grep -Fqx "$target$tab${path##*/}" "$STAGE/MODULES.tsv"; then
        printf '%s\n' "$relative" >> "$STAGE/RETIRED_MODULES.tsv"
        rm "$path"
      fi
    done
  done
  "$XS_BIN" "$STAGE/xs/tools/joint_public_smoke.xs"
  printf '%s\n' 'public-context-smoke=passed' >> "$STAGE/STATUS"
fi
(
  cd "$STAGE"
  set -- xs audit
  for source in patch tools tables tests; do
    if [ -d "$source" ]; then set -- "$@" "$source"; fi
  done
  find "$@" -type f -print | LC_ALL=C sort | xargs sha256sum > SHA256SUMS
  if [ -d private ]; then
    find private/xs -type f -print | LC_ALL=C sort | xargs sha256sum >> SHA256SUMS
  fi
  sha256sum TOOLS.sha256 STATUS MODULES.tsv >> SHA256SUMS
  if [ -f RETIRED_MODULES.tsv ]; then sha256sum RETIRED_MODULES.tsv >> SHA256SUMS; fi
  if [ -f runtime-overlay.patch ]; then sha256sum runtime-overlay.patch >> SHA256SUMS; fi
)
printf 'staged four backend artifacts with X86 bundle validation: %s\n' "$STAGE"
