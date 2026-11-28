#!/bin/sh
# Resolve the audited X86 TableGen input without changing the upstream tree.
set -eu
[ "$#" -eq 2 ]
td="$1/lib/Target/X86/X86InstrSystem.td"
expected=b789a44ce3d5a8e359d5422db4fc1ca2696bfd05d8bccba06dcef67c1e3ab722
actual=$(sha256sum "$td")
if [ "${actual%% *}" != "$expected" ]; then
  printf '%s\n' 'X86 TableGen source fingerprint mismatch' >&2
  exit 1
fi
control="$1/lib/Target/X86/X86InstrControl.td"
control_hash=$(sha256sum "$control" | cut -d' ' -f1)
if [ "$control_hash" != aa1811e34f035fd9ff540f6bde3176bd9427e646057c672ffe4f38c17e5f9521 ]; then
  printf '%s\n' 'X86 control-transfer TableGen source fingerprint mismatch' >&2
  exit 1
fi
printf '%s\n' "$2/patch/llvm-17.0.6/td-overlays/X86Xda.td"
