#!/bin/sh
# A failed primary backend must not modify published modules or fall back to inc.
set -eu
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
mkdir -p "$BUILD/tests"
STAGE=$(mktemp -d "$BUILD/tests/generation-failure.XXXXXX")
cd "$ROOT"
cksum xs/xda/gen/aarch64/*.xs > "$STAGE/before"
if TBLGEN=false sh tools/gen_custom.sh aarch64 --install > "$STAGE/log" 2>&1; then
  echo 'ERROR: failed backend was accepted' >&2
  exit 1
fi
cksum xs/xda/gen/aarch64/*.xs > "$STAGE/after"
cmp "$STAGE/before" "$STAGE/after"
echo 'generation failure preserves published modules: OK'
