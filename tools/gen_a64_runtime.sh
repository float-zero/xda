#!/bin/sh
# Stage the directly generated AArch64 runtime and its exact dependencies.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
TBLGEN="${TBLGEN:-$BUILD/build-tblgen/llvm-tblgen}"
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
INSTALL=false
FEATURE_STAGE=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --install) INSTALL=true ;;
    --feature-stage)
      [ "$#" -ge 2 ] || exit 1
      FEATURE_STAGE=$(cd "$2" && pwd)
      shift ;;
    *) exit 1 ;;
  esac
  shift
done
mkdir -p "$BUILD/generated"
STAGE=$(mktemp -d "$BUILD/generated/a64-runtime.XXXXXX")
for part in dis emit matcher writer helpers; do
  case "$part" in
    dis) action=decoder ;;
    emit) action=encoder ;;
    helpers) action=metadata ;;
    *) action=$part ;;
  esac
  for output in "$part" "repeat-$part"; do
    "$TBLGEN" -gen-xda-a64-record-"$action" -I "$LLVM/include" -I "$LLVM/lib/Target/AArch64" \
      "$LLVM/lib/Target/AArch64/AArch64.td" -o "$STAGE/$output.xs"
  done
  cmp "$STAGE/$part.xs" "$STAGE/repeat-$part.xs"
done
for output in rules repeat-rules; do
  "$TBLGEN" -gen-xda-a64-rule-inventory -I "$LLVM/include" -I "$LLVM/lib/Target/AArch64" \
    "$LLVM/lib/Target/AArch64/AArch64.td" -o "$STAGE/$output.json"
done
cmp "$STAGE/rules.json" "$STAGE/repeat-rules.json"
for part in names regs features; do
  action=gen-xda-xs-names
  case "$part" in
    regs) action=gen-xda-xs-registers ;;
    features) action=gen-xda-features-xs ;;
  esac
  for output in "$part" "repeat-$part"; do
    "$TBLGEN" -"$action" -I "$LLVM/include" -I "$LLVM/lib/Target/AArch64" "$LLVM/lib/Target/AArch64/AArch64.td" -o "$STAGE/$output.xs"
  done
  cmp "$STAGE/$part.xs" "$STAGE/repeat-$part.xs"
done
for output in model repeat-model; do
  "$TBLGEN" -gen-xda-a64-llvm-model-audit -I "$LLVM/include" -I "$LLVM/lib/Target/AArch64" \
    "$LLVM/lib/Target/AArch64/AArch64.td" -o "$STAGE/$output.tsv"
done
cmp "$STAGE/model.tsv" "$STAGE/repeat-model.tsv"
mkdir -p "$STAGE/xs/tests"
cp -R "$ROOT/xs/xda" "$STAGE/xs/"
if [ -n "$FEATURE_STAGE" ]; then
  (cd "$FEATURE_STAGE" && sha256sum -c SHA256SUMS)
  cmp "$FEATURE_STAGE/aarch64.xs" "$STAGE/features.xs"
  for arch in arm riscv x86; do
    cp "$FEATURE_STAGE/$arch.xs" "$STAGE/xs/xda/gen/$arch/features.xs"
  done
  for arch in arm riscv x86; do
    for part in decode native; do
      cp "$FEATURE_STAGE/exec-$arch/$part.xs" "$STAGE/xs/xda/gen/$arch/$part.xs"
    done
  done
fi
(
  cd "$STAGE/xs/xda/gen"
  sha256sum \
    arm/features.xs arm/decode.xs arm/native.xs \
    riscv/features.xs riscv/decode.xs riscv/native.xs \
    x86/features.xs x86/decode.xs x86/native.xs
) > "$STAGE/DEPENDENCIES.sha256"
for part in features dis emit matcher writer names regs helpers; do cp "$STAGE/$part.xs" "$STAGE/xs/xda/gen/aarch64/$part.xs"; done
for test in a64_context a64_alias_rejection a64_words a64_helper_behavior a64_runtime_metadata a64_helpers a64_print_commands register_structure generated_a64 upstream_a64 a64_conversion_failures a64_features_profile; do
  cp "$ROOT/xs/tests/$test.xs" "$STAGE/xs/tests/"
done
LIBS="${XS_LIB_ROOT:-$ROOT/../xs/libs}"
cat > "$STAGE/xs/xs.toml" <<MANIFEST
[dependencies]
core = { path = "$LIBS/xs_core" }
std = { path = "$LIBS/xs_std" }
MANIFEST
"$XS_BIN" "$STAGE/xs/tests/generated_a64.xs"
"$XS_BIN" "$STAGE/xs/tests/a64_features_profile.xs"
(cd "$STAGE" && sha256sum features.xs dis.xs emit.xs matcher.xs writer.xs names.xs regs.xs helpers.xs rules.json model.tsv DEPENDENCIES.sha256 > SHA256SUMS)
if [ "$INSTALL" = true ]; then
  # All-or-nothing install via the shared publisher (tools/publish.sh).
  . "$ROOT/tools/publish.sh"
  publish_lock "$ROOT" || exit 1
  (cd "$STAGE" && sha256sum -c SHA256SUMS) &&
    (cd "$ROOT/xs/xda/gen" && sha256sum -c "$STAGE/DEPENDENCIES.sha256") || {
    publish_unlock
    exit 1
  }
  publish_begin "$STAGE/publish-backup" "$ROOT/xs/xda/gen/aarch64" || { publish_unlock; exit 1; }
  for part in features dis emit matcher writer names regs helpers; do
    publish_file "$STAGE/$part.xs" "$ROOT/xs/xda/gen/aarch64/$part.xs"
  done
  publish_commit
fi
printf 'validated direct A64 runtime modules: %s\n' "$STAGE"
