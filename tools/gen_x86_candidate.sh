#!/bin/sh
# Stage the canonical X86 backend and verify its independent execution bundle.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD/llvm-src/llvm}"
TBLGEN="${TBLGEN:-$BUILD/build-tblgen/llvm-tblgen}"
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
LIBS="${XS_LIB_ROOT:-$ROOT/../xs/libs}"
[ "$#" -eq 0 ] || { echo 'usage: gen_x86_candidate.sh' >&2; exit 1; }
mkdir -p "$BUILD/generated"
STAGE=$(mktemp -d "$BUILD/generated/x86-canonical.XXXXXX")
printf '%s\n' "$STAGE"
mkdir -p "$STAGE/xs" "$STAGE/modules"
cp -R "$ROOT/xs/xda" "$ROOT/xs/tools" "$STAGE/xs/"
cat > "$STAGE/xs/xs.toml" <<MANIFEST
[dependencies]
core = { path = "$LIBS/xs_core" }
std = { path = "$LIBS/xs_std" }
MANIFEST
INPUT=$(sh "$ROOT/tools/x86_td_input.sh" "$LLVM" "$ROOT")
emit() {
  "$TBLGEN" "-gen-xda-x86-$1" -I "$LLVM/include" -I "$LLVM/lib/Target/X86" \
    "$INPUT" -o "$2"
}
for action in features predicates selector operands writer encoder; do
  emit "$action" "$STAGE/modules/$action.xs"
done
emit match "$STAGE/modules/match_rules.xs"
for suffix in opcode opcode-catalog; do
  case "$suffix" in opcode) file=opcode ;; *) file=opcode_catalog ;; esac
  for output in "$STAGE/modules/$file.xs" "$STAGE/repeat-$file.xs"; do
    "$TBLGEN" "-gen-xda-xs-$suffix" -I "$LLVM/include" -I "$LLVM/lib/Target/X86" "$INPUT" -o "$output"
  done
  cmp "$STAGE/modules/$file.xs" "$STAGE/repeat-$file.xs"
done
emit exec-pack "$STAGE/target.pack"
emit exec-pack "$STAGE/repeat.pack"
cmp "$STAGE/target.pack" "$STAGE/repeat.pack"
node "$ROOT/tools/verify_x86_bundle.mjs" "$STAGE/target.pack" "$STAGE/modules"
emit canonical-rules "$STAGE/rules.json"
cp "$STAGE/modules/"*.xs "$STAGE/xs/xda/gen/x86/"
"$XS_BIN" "$STAGE/xs/tools/validate_x86_exec.xs" < "$STAGE/target.pack"
"$XS_BIN" "$STAGE/xs/tools/x86_candidate_smoke.xs"
(
  cd "$STAGE"
  sha256sum modules/*.xs target.pack rules.json > SHA256SUMS
)
