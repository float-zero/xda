#!/bin/sh
set -eu
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
XS_BIN=${XS_BIN:-"$HOME/projs/xs/target-xda/release/xs"}
export XS_BIN
PYTHON_BIN=${PYTHON_BIN:-python3}
if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
    PYTHON_BIN="$HOME/.harmonybrew/bin/python3.13"
fi
BUILD=${XS_OHOS_BUILD:-"$HOME/projs/xda"}
mkdir -p "$BUILD/tests"
scratch=$(mktemp -d "$BUILD/tests/bytecode.XXXXXX")
node tools/isa/gen_class_isa.mjs --check
"$PYTHON_BIN" tools/gen_dex_isa.py --check
"$PYTHON_BIN" tools/gen_dex_fixture.py "$scratch/sample.dex"
cmp "$scratch/sample.dex" tools/tests/fixtures/dex/sample.dex
"$XS_BIN" xs/tests/bytecode_reader_review.xs
"$XS_BIN" xs/tests/bytecode_dex_review.xs
"$XS_BIN" xs/tests/bytecode_dex.xs < "$scratch/sample.dex"
"$XS_BIN" xs/tests/class_assembly.xs
node tools/tests/class_fixtures.mjs
cat tests/obj/abc/sample.abc tests/obj/abc/full.abc tests/obj/abc/disassembly.abc > "$scratch/abc-fixtures.bin"
"$XS_BIN" xs/tests/bytecode_abc.xs < "$scratch/abc-fixtures.bin"
"$XS_BIN" xs/tests/arkts_debug.xs
"$XS_BIN" xs/tests/bytecode_public_review.xs
if [ -n "${ABC_UPSTREAM:-}" ]; then
    RUBY_BIN=${RUBY_BIN:-ruby}
    if ! command -v "$RUBY_BIN" >/dev/null 2>&1; then
        RUBY_BIN="$HOME/.harmonybrew/bin/ruby"
    fi
    "$RUBY_BIN" tools/isa/gen_abc_isa.rb "$ABC_UPSTREAM" --check
    "$PYTHON_BIN" tools/isa/test_abc_isa.py "$ABC_UPSTREAM/isa/isa.yaml" --xs "$XS_BIN"
else
    printf '%s\n' 'Skipped ABC regeneration and the all-form oracle because ABC_UPSTREAM is unset.'
fi
printf '%s\n' "bytecode checks passed ($scratch)"
