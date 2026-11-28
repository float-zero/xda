#!/bin/sh
set -eu
repo=$(cd "$(dirname "$0")/../.." && pwd)
cache=${XDA_DEX_ORACLE_DIR:-"$HOME/projs/xda/dex-oracle"}
xs=${XS_BIN:-"$HOME/projs/xs/target-xda/release/xs"}
[ "$#" -gt 0 ] || { echo 'usage: dex_debug_oracle.sh FILE.dex ...' >&2; exit 2; }
scratch=$(mktemp -d "$cache/debug.XXXXXX")
javac -cp "$cache/*" -d "$scratch" "$repo/tools/tests/dex/DexDebugOracle.java"
i=0
for dex do
    i=$((i+1))
    java -cp "$scratch:$cache/*" DexDebugOracle "$dex" > "$scratch/$i.reference"
    "$xs" "$repo/xs/tests/dex_debug_rows.xs" < "$dex" > "$scratch/$i.actual"
    cmp "$scratch/$i.reference" "$scratch/$i.actual"
    echo "$dex $(wc -l < "$scratch/$i.actual") debug rows"
done
echo "$scratch"
