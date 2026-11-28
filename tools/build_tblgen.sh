#!/bin/sh
# Build llvm-tblgen (LLVM 17.0.6) from source without cmake.
# Sources and artifacts live under XS_OHOS_BUILD (default ~/projs/xda).
# Repo build/ only holds local documentation; no build output is written there.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD_ROOT="${XS_OHOS_BUILD:-$HOME/projs/xda}"
LLVM="${LLVM_SRC:-$BUILD_ROOT/llvm-src/llvm}"
OUT="$BUILD_ROOT/build-tblgen"
mkdir -p "$OUT/tmp"
export TMPDIR="$OUT/tmp"
CXX="${CXX:-$HOME/.harmonybrew/bin/g++}"
CC="${CC:-$HOME/.harmonybrew/bin/gcc}"

[ -d "$LLVM" ] || { echo "missing LLVM source at $LLVM (see build/OHOS_BUILD.md)"; exit 1; }
LLVM=$(cd "$LLVM" && pwd)
mkdir -p "$OUT/include/llvm/Config" "$OUT/include/llvm/CodeGen" "$OUT/include/llvm/IR" "$OUT/obj"

PATCH_ROOT="$ROOT/patch/llvm-17.0.6"
TBLGEN_DIR="$LLVM/utils/TableGen"
tree_checksums() (
  cd "$1"
  files=$(find . -type f -print | LC_ALL=C sort)
  printf '%s\n' "$files" | while IFS= read -r source; do
    sha256sum "$source" || exit 1
  done
)
if [ "${1:-}" != min ]; then
  HOOKS="$PATCH_ROOT/tblgen-hooks"
  if ! (cd "$TBLGEN_DIR" && sha256sum -c "$HOOKS/upstream.sha256"); then
    echo "TableGen hooks require clean LLVM 17.0.6 sources at $TBLGEN_DIR" >&2
    exit 1
  fi
  inputs=$(mktemp "$OUT/tmp/hook-inputs.XXXXXX")
  patched=$(mktemp "$OUT/tmp/hook-output.XXXXXX")
  staged=
  trap 'if [ -n "$staged" ]; then rm -rf "$staged"; fi; rm -f "$inputs" "$patched"' EXIT
  (
    printf '%s\n' "$LLVM"
    tree_checksums "$TBLGEN_DIR"
    cd "$HOOKS"
    sha256sum SERIES upstream.sha256
    while IFS= read -r hook; do
      sha256sum "$hook" || exit 1
    done < SERIES
    cd "$PATCH_ROOT"
    sha256sum Xda*.h
  ) > "$inputs"
  overlay_key=$(sha256sum "$inputs")
  overlay="$OUT/hooks-${overlay_key%% *}"
  if [ ! -d "$overlay" ]; then
    staged=$(mktemp -d "$OUT/tmp/hooks.XXXXXX")
    mkdir -p "$staged/utils"
    ln -s "$LLVM/lib" "$staged/lib"
    ln -s "$LLVM/include" "$staged/include"
    cp -R "$TBLGEN_DIR" "$staged/utils/TableGen"
    while IFS= read -r hook; do
      (cd "$staged/utils/TableGen" && git -c apply.ignoreWhitespace=no apply "$HOOKS/$hook")
    done < "$HOOKS/SERIES"
    tree_checksums "$staged/utils/TableGen" > "$staged/PATCHED_SHA256SUMS"
    mv "$inputs" "$staged/SHA256SUMS"
    mv "$staged" "$overlay"
  else
    tree_checksums "$overlay/utils/TableGen" > "$patched"
    if [ "$(readlink "$overlay/lib")" != "$LLVM/lib" ] ||
       [ "$(readlink "$overlay/include")" != "$LLVM/include" ] ||
       ! cmp -s "$inputs" "$overlay/SHA256SUMS" ||
       ! cmp -s "$patched" "$overlay/PATCHED_SHA256SUMS"; then
      echo "TableGen overlay integrity check failed: $overlay" >&2
      exit 1
    fi
  fi
  rm -f "$inputs" "$patched"
  trap - EXIT
  TBLGEN_DIR="$overlay/utils/TableGen"
fi

# Install repo-maintained config headers (cmake replacements) + musl shims.
cp -p "$ROOT"/tools/tblgen-headers/llvm/Config/*.h "$OUT/include/llvm/Config/"
cp -p "$ROOT"/tools/tblgen-headers/sysexits.h "$OUT/include/"

FLAGS="-std=c++17 -O1 -fno-exceptions -fno-rtti -I$OUT/include -I$LLVM/include -I$TBLGEN_DIR -I$PATCH_ROOT -DPACKAGE_NAME=\"llvm-tblgen\" -DPACKAGE_VERSION=\"17.0.6\""

BLOBJS=""
CFILES="$LLVM/lib/Support/BLAKE3/blake3.c $LLVM/lib/Support/BLAKE3/blake3_dispatch.c $LLVM/lib/Support/BLAKE3/blake3_portable.c $LLVM/lib/Support/BLAKE3/blake3_neon.c $(ls "$LLVM"/lib/Support/reg*.c)"
for f in $CFILES; do
  base=$(basename "$f"); base="${base%.c}"
  $CC -O2 -c "$f" -I "$OUT/include" -I "$LLVM/include" \
    -DBLAKE3_NO_SSE2 -DBLAKE3_NO_SSE41 -DBLAKE3_NO_AVX2 -DBLAKE3_NO_AVX512 \
    -o "$OUT/obj/$base.o"
  BLOBJS="$BLOBJS $OUT/obj/$base.o"
done

COMMON="$LLVM/utils/TableGen/Attributes.cpp $LLVM/utils/TableGen/CodeGenIntrinsics.cpp $LLVM/utils/TableGen/DirectiveEmitter.cpp $LLVM/utils/TableGen/IntrinsicEmitter.cpp $LLVM/utils/TableGen/RISCVTargetDefEmitter.cpp $LLVM/utils/TableGen/SDNodeProperties.cpp $LLVM/utils/TableGen/VTEmitter.cpp $LLVM/utils/TableGen/TableGen.cpp"
SUPPORT=$(ls "$LLVM"/lib/Support/*.cpp)
TABLEGEN=$(ls "$LLVM"/lib/TableGen/*.cpp)

if [ "${1:-}" = "min" ]; then
  $CXX $FLAGS $COMMON $SUPPORT $TABLEGEN $BLOBJS -o "$OUT/llvm-min-tblgen" -lpthread -ldl -lm
  echo "built min"
  "$OUT/llvm-min-tblgen" -gen-vt -I "$LLVM/include" "$LLVM/include/llvm/CodeGen/ValueTypes.td" -o "$OUT/include/llvm/CodeGen/GenVT.inc"
  "$OUT/llvm-min-tblgen" -gen-intrinsic-enums -I "$LLVM/include" "$LLVM/include/llvm/IR/Intrinsics.td" -o "$OUT/include/llvm/IR/IntrinsicEnums.h"
  echo "generated headers"
  exit 0
fi

FULL=$(ls "$TBLGEN_DIR"/*.cpp "$TBLGEN_DIR"/GlobalISel/*.cpp)
FLAGS="$FLAGS -DXDA_WITH_LLVM_COMPRESSION_MODEL"
# Hooked sources live only in the external overlay.
mkdir -p "$OUT/cpp"
printf '%s\n' "$CXX $FLAGS" > "$OUT/flags.new"
REBUILD=0
if ! cmp -s "$OUT/flags.new" "$OUT/flags"; then REBUILD=1; fi
if [ ! -f "$OUT/headers.stamp" ]; then
  REBUILD=1
elif [ -n "$(find "$LLVM/include" "$TBLGEN_DIR" "$OUT/include" "$PATCH_ROOT" \( -name '*.h' -o -name '*.inc' \) -newer "$OUT/headers.stamp" -print -quit)" ]; then
  REBUILD=1
fi
JOBS="${XDA_BUILD_JOBS:-4}"
case "$JOBS" in 1|2|3|4|5|6|7|8) ;; *) echo "XDA_BUILD_JOBS must be 1..8" >&2; exit 1;; esac
OBJS=""
PIDS=""
N=0
for f in $FULL "$ROOT/patch/llvm-17.0.6/XdaEmitter.cpp" $SUPPORT $TABLEGEN; do
  key=$(printf '%s' "${f#"$TBLGEN_DIR"/}" | tr '/' '_')
  obj="$OUT/cpp/$key.o"
  OBJS="$OBJS $obj"
  PATCH_CHANGED=0
  if [ "$f" = "$ROOT/patch/llvm-17.0.6/XdaEmitter.cpp" ]; then
    for header in "$ROOT"/patch/llvm-17.0.6/Xda*.inc "$ROOT"/patch/llvm-17.0.6/xs/*.def; do
      if [ "$header" -nt "$obj" ]; then PATCH_CHANGED=1; fi
    done
  fi
  if [ "$REBUILD" = 1 ] || [ "$PATCH_CHANGED" = 1 ] || [ ! -f "$obj" ] || [ "$f" -nt "$obj" ]; then
    ( $CXX $FLAGS -c "$f" -o "$obj.new" && mv "$obj.new" "$obj" ) &
    PIDS="$PIDS $!"
    N=$((N + 1))
    if [ "$N" -ge "$JOBS" ]; then
      FAILED=0
      for pid in $PIDS; do wait "$pid" || FAILED=1; done
      [ "$FAILED" = 0 ] || exit 1
      PIDS=""; N=0
    fi
  fi
done
FAILED=0
for pid in $PIDS; do wait "$pid" || FAILED=1; done
[ "$FAILED" = 0 ] || exit 1
$CXX $OBJS $BLOBJS -o "$OUT/llvm-tblgen.new" -lpthread -ldl -lm
mv "$OUT/llvm-tblgen.new" "$OUT/llvm-tblgen"
mv "$OUT/flags.new" "$OUT/flags"
touch "$OUT/headers.stamp"
echo "built $OUT/llvm-tblgen"
