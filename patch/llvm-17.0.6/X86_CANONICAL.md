# X86 canonical execution candidate

The candidate reads LLVM 17.0.6's X86 decisions, matcher rows and writer aliases
from the custom TableGen hooks. All modules are generated in an external
snapshot with `sh tools/gen_x86_candidate.sh`. Set `TBLGEN` to a pinned custom
binary built with the hook series. The stage carries the LLVM-derived pack,
generated XS, the source and validator snapshot, and a SHA-256 manifest.
The publication transaction and full corpus validation are separate from this
candidate command.

## Generated modules

| Module | Producer | Consumer |
| --- | --- | --- |
| `features.xs` | `-gen-xda-x86-features` | Target feature/profile initialization and pack model validation |
| `predicates.xs` | `-gen-xda-x86-predicates` | Boolean predicate cache and per-record availability |
| `selector.xs` | `-gen-xda-x86-selector` | Direct X86 context/opcode/ModRM selection |
| `operands.xs` | `-gen-xda-x86-operands` | Physical extraction into typed logical operands |
| `match_rules.xs` | `-gen-xda-x86-match` | Direct matching, ordering and LLVM operand conversion |
| `writer.xs` | `-gen-xda-x86-writer` | Intel and AT&T output, alias conditions and print commands |
| `encoder.xs` | `-gen-xda-x86-encoder` | Direct register/address/immediate binding and byte emission |

The decoder model visits LLVM's canonical ten opcode maps, compact ModRM
decision shapes and attribute-to-context mapping. The extra parser-only
operand hook supplies encoder/matcher operands without making its instruction
an extra decoder choice. A shared projection maps LLVM's flat MC indices to
whole operands or named parts of a typed memory value. In particular, ties and
VSIB share this projection across conversion, extraction and printing.

The runtime prefix layer distinguishes legacy, VEX2, VEX3, XOP and EVEX. The
address layer handles the 16-bit address matrix, SIB, VSIB, relative bases and
compressed disp8. Generated extraction captures the physical ModRM address
before projecting source slots, including when a logical register shadows the
high nibble of a later immediate. The inverse combines both users of that
byte after emitting the address. The LLVM `ExplicitVEXPrefix` flag controls
which forms the matcher may select without a directive and which decoded
forms print `{vex}`. Canonical vector compare names follow LLVM's SSE, AVX,
XOP and AVX-512 condition grammars and use the generated operand order.
For Intel syntax, generated constraints supply the native pointer size for
unsized indirect calls and jumps and immediate stack stores. For eligible
VEX register forms, the source matcher can interchange two proven
commutative operands to use a two-byte prefix. An explicit `{vex3}`
directive preserves the source order. The private record encoder preserves
the typed operands it receives.
Derived x87 spellings use generated zero-operand stack aliases and
no-wait control instructions. A waiting spelling emits the generated WAIT
form followed by the selected no-wait form. Byte decoding still reports the
length of the first operation in the stream.

The independent architecture reference is LLVM 17's
`X86Disassembler.cpp`, `X86Operand.h`, `X86MCCodeEmitter.cpp` and the X86
printer sources. The adapted mechanisms use Apache-2.0 WITH LLVM-exception
and obtain instruction-specific decisions from RecordKeeper and CodeGen.
Design review also used Capstone's X86 decoder at
`a71a4e51180180ae1bb3364f09da10bb02e33dc5` and Keystone's X86
assembler at `0d9567f08c0c23e8f604b2cad3d49450c93cfb40`. The executable
metadata comes from the pinned LLVM 17.0.6 input.

`-gen-xda-x86-match-audit` captures normalized LLVM assembler classes,
candidate order, aliases and conversions. `-gen-xda-x86-canonical-rules`
reports lowering and consumer attribution by rule and record. These reports
record generated paths. Independent checks track decoding, printing and
assembly outcomes separately.

Run the independent corpus with `XDA_X86_ORACLE_RAW=1 node
tools/tests/x86_canonical_oracle.mjs STAGE MATCH_AUDIT_JSON`. Generate the
matcher audit with `-gen-xda-x86-match-audit` for the same TableGen input.
The report records literal assembly bytes, decode length, LLVM record ID,
and canonical spelling independently. Passing a generated-code compilation
or reaching a record through a different role leaves the separate oracle
denominator intact.

## X86 canonical pack 2.3 / ABI 9

`-gen-xda-x86-exec-pack` writes a build-only packet. Its 48-byte header uses
`XDAEXEC2`, major 2, minor 3, target 2, LLVM `0x110006`, helper ABI 9 and
capability 7. It carries the executable record count, payload byte length,
FNV-1a payload checksum and the RecordKeeper content checksum.

The payload begins with two little-endian u32 values, section count and LLVM
instruction enum count. Its twelve 20-byte directory entries contain u32 values
for ID, item count, start offset from the payload start, byte length and
FNV-1a checksum. Sections are contiguous and in ascending ID order. Unless
specified otherwise, data use bounded canonical unsigned LEB128 values and
length-prefixed text.

| ID | Items |
| --- | --- |
| 1 | Seven 32-byte SHA-256 values in the generated-module order shown above |
| 2 | One target feature model with its SHA-256, atom names and ordered predicate DAG |
| 3 | Register ID, LLVM assembly name and hardware encoding |
| 4 | 8,192 instruction context IDs indexed by LLVM prefix-attribute mask |
| 5 | Opcode map, context, opcode, compact decision shape, count and result IDs |
| 6 | LLVM record ID/name, execution role, predicate ID, encoding flags, typed physical operand sources and logical projection |
| 7 | Matcher class kind, render helper ID, identity, parent class IDs and register members |
| 8 | Matcher result ID, writer variant, source identity, mnemonic, mode gates, pointer-width default, VEX commutation eligibility, lexical class sequence and conversion operations |
| 9 | Mnemonic aliases, dialect and mode gates, and typed x87 alias targets |
| 10 | Canonical and alias print programs with dialect, record ID, alias conditions and flat operand references |
| 11 | Canonical decoder records with a parser-only mode sibling or contextual prefix alias |
| 12 | Byte-immediate sources with an equivalent fixed-literal form derived from an LLVM intrinsic DAG or a matching legacy group-2 opcode |

A record role of 2 is assembly-only and 3 is accessible through the canonical
decoder. A feature predicate uses its DAG index plus one, reserving zero for an
unresolved predicate. The compact decision shapes use LLVM's order: constant,
register/memory split, mixed extension/exact split, grouped extension and full
byte. A choice of zero is the empty decoder sentinel. The six logical
projection fields are whole, base, scale, index, displacement and segment.
The validator checks directory bounds and checksums, exact target feature
identity, ordered IDs, type/tag ranges, record role and cross-section
references. The Node verifier compares each package member against the
corresponding TableGen digest. No packaged data is consumed by runtime code.
The decoder sibling check requires identical serialized physical fields and
projected operands with compatible roles. A VEX mode sibling supplies a
distinct predicate. A contextual legacy prefix alias shares the predicate
and selects a different record only in the corresponding prefix state.
The producer checks matching TableGen encodings, syntax, implicit register
encodings and mode predicate relationships before emitting such a pair.
The literal intrinsic link checks a bounded immediate, a single typed
byte-immediate source, an operandless destination, and equal feature
predicates. The implicit shift-count link instead proves matching ModRM form,
prefix and width fields, the exact retained operand projection and equal feature
predicates across the explicit and implicit fields. The source has one
additional trailing unsigned byte immediate and the fixed value is one.
Generated source assembly applies both forms after operand matching. Direct
encoding of an already decoded opcode preserves its original form.

## X86-64 ISA level profiles

Set `config.profile = target.Profile.X86(target.X86Profile.X86_64V3)` on
a configuration created by `target.x64()`. The generated levels
`X86_64V2`, `X86_64V3`, and `X86_64V4` use the LLVM 17.0.6 Processor
feature lists with their transitive implications. Each profile requires
64-bit mode. Calling `target.x64()` selects `Baseline64`.

Run `node tools/tests/x86_profiles_oracle.mjs` to check the profiles
against LLVM 17 assembly and disassembly.

## Bounds prefix policy

An X86 Context can explicitly select `target.X86Feature.BND_PREFIX` with
`config.enable(target.Extension.X86(...))`. The generated feature is a
decoder policy. `all_features` selects ISA roots and leaves this policy
disabled unless it is explicitly selected. Context creation snapshots
the policy.

The policy covers the F2 control-flow prefix in Table E-4 of Intel SDM
Volume 1, document 253665, Appendix E.5.3. The source reference is the
PDF whose SHA-256 is
`42f44711cb88e2b1ee4dc3298f44b39df6e5d2b1c8055f87e4b65b1d366b370f`.
[Intel SDM Volume 1](https://cdrdv2-public.intel.com/789574/253665-sdm-vol-1.pdf)

TableGen derives the qualifying near call, jump, return, and Jcc forms
from existing LLVM instruction flags, operand width, legacy map and
ModRM geometry. The vendor table constrains that derived geometry
where the upstream model has no dedicated near-transfer flag.
The producer retains LLVM's opcode, selector, operand bindings and
mode conditions. The overlay adds only the explicit policy fact.
The pinned source resolver separately verifies `X86InstrControl.td`.

The public assembler uses `bnd` and emits the F2 byte only on qualified
forms. `data16` and `data32` select an explicit legacy operand width when
a qualified branch needs it. The typed MC attribute preserves the
policy and operand width for formatting. A disabled policy reports
UNSUPPORTED only after an otherwise valid operand/encoding is known.
The standalone MPX instructions and bounds-register classes are
absent from the pinned LLVM 17 records and remain outside this policy.

Run the public policy and existing repeat-prefix regression on the same
staged graph, with `XS_BIN` set to the XS executable.

    "$XS_BIN" "$stage/xs/tests/x86_bounds_prefix.xs"
    node tools/tests/x86_repeat_policy.mjs "$stage"

The default-policy replay expects a structurally valid F2 near return
to report UNSUPPORTED. Mandatory F2 instructions and eligible HLE
instructions still follow their own prefix paths.
