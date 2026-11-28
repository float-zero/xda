#!/bin/sh
# Each input must be a compiled module-info.class.
set -eu
[ "$#" -gt 0 ] || { echo 'usage: class_module_oracle.sh module-info.class ...' >&2; exit 2; }
repo=$(cd "$(dirname "$0")/../.." && pwd)
root=${XDA_BUILD:-"$HOME/projs/xda"}/tests
mkdir -p "$root"
scratch=$(mktemp -d "$root/class-modules.XXXXXX")
exports=jdk.jdeps/com.sun.tools.classfile=ALL-UNNAMED
javac --add-modules jdk.jdeps --add-exports "$exports" -d "$scratch" "$repo/tools/tests/classfile/ModuleOracle.java"
i=0
for input do
    i=$((i+1))
    java --add-modules jdk.jdeps --add-exports "$exports" -cp "$scratch" ModuleOracle "$input" > "$scratch/$i.jdk"
    "${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}" "$repo/xs/tests/class_module_rows.xs" < "$input" > "$scratch/$i.xda"
    LC_ALL=C sort "$scratch/$i.jdk" > "$scratch/$i.ref"
    LC_ALL=C sort "$scratch/$i.xda" > "$scratch/$i.actual"
    cmp "$scratch/$i.ref" "$scratch/$i.actual"
    echo "$input $(wc -l < "$scratch/$i.actual") module rows"
done
echo "$scratch"
