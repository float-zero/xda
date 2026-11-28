# XDA pack 1.0

LLVM 17.0.6 `-gen-xda-pack` directly reads RecordKeeper, CodeGenTarget,
CodeGenRegBank and CGIOperandList. It neither emits nor parses C++ `.inc`.
The current capabilities are **names, registers, structural instruction model**.
Decoder automata, matcher conversions and printer/alias execution programs are
not included; the model must not be interpreted as support for these engines.

## Container

All fixed integers are unsigned little-endian u32. Maximum file size is 32 MiB.

| Offset | Value |
| --- | --- |
| 0 | 8 bytes `XDAPACK1` |
| 8, 12 | major=1, minor=0 |
| 16 | architecture: 1 AArch64, 2 X86, 3 ARM, 4 RISCV |
| 20 | structural ABI=1 (no executable helper ID ABI yet) |
| 24 | LLVM version `0x110006` |
| 28 | capabilities=7 (names=1, registers=2, model=4) |
| 32 | directory count=23 |
| 36 | exact total file size |
| 40 | FNV-1a-32 of the complete payload |
| 44 | FNV-1a-32 of LLVM's normalized record dump, provenance fingerprint |

23 directory entries follow, each six u32s: ID, type, count, absolute offset,
byte length, payload FNV-1a-32. IDs must be ascending 1..23; payloads must be
contiguous starting at byte 600, with no padding or trailing bytes.
FNV detects corruption and reproducibility differences; it is not authentication.
The fingerprint excludes filesystem paths and wall-clock timestamps.

Type 2 is an array of canonical unsigned LEB128 integers (at most 10 bytes,
maximum u64). Type 3 is an array of length-prefixed UTF-8 strings (length uses
LEB128); embedded NUL, overlong or invalid UTF-8 is rejected. Count is limited to
1,048,576 per field and 4,194,304 across the file, checked before allocation.
Unknown versions, architectures, capabilities, field IDs and types are rejected.

## Fields

| ID | Type | Contents |
| --- | --- | --- |
| 1 | 3 | instruction enum names, followed by INSTRUCTION_LIST_END sentinel |
| 2 | 3 | LLVM sorted feature enum, followed by NumSubtargetFeatures sentinel |
| 3 | 3 | register enum names, including NoRegister and NUM_TARGET_REGS sentinel |
| 4 | 3 | register class names in CodeGen register bank order |
| 5 | 2 | register class starts in field 6 (no terminal sentinel) |
| 6 | 2 | flattened class members, register enum values |
| 7 | 2 | register hardware encodings, including NoRegister, excluding sentinel |
| 8 | 3 | AsmString per instruction, excluding sentinel |
| 9, 10 | 2 | declared Size in bytes, isPseudo flag |
| 11, 12 | 2 | low 64 bits of fixed mask and fixed value |
| 13 | 2 | operand starts, including terminal sentinel |
| 14, 15 | 3 | logical operand names and operand record names |
| 16, 17 | 3 | printer methods and semicolon-separated suboperand encoder methods |
| 18, 19 | 2 | MI operand index and suboperand count |
| 20 | 2 | encoding-bit starts, including terminal sentinel |
| 21 | 2 | bit kind: 0 unset, 1 zero, 2 one, 3 variable, 4 unresolved expression |
| 22, 23 | 3, 2 | variable name and source bit index |

Bit descriptions retain full widths; mask/value alone must not be used for
instructions wider than 64 bits. X86's target-specific encoding conventions
require a separate backend lowering; a zero-width Inst is not a usable encoding.
Method names in this model are metadata, never executable helper dispatch IDs.
Missing lowering is explicit, never silently converted to an executable table.

## Consumer

`xs/tools/tbl/packv1.xs` bounds input and validates integrity, types, UTF-8,
counts, references and ranges. `validate_pack.xs` is now a validation-only
entry. Invalid input raises an XS assertion because this CLI does not propagate a
nonzero main return value as process exit status.

The custom backend emits enums, to_str methods and numeric constants directly.
No generated structural model or runtime pack reader remains. See
[DIRECT_XS.md](DIRECT_XS.md) for the current pipeline and A64 bridge boundary.
