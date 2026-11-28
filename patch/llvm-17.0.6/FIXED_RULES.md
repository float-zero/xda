# ARM and RISC-V fixed-encoding rules

LLVM 17.0.6 RecordKeeper is authoritative for encoding fields, instruction
records, feature requirements, register classes, match classes, and aliases.
Only the build-time compiler reads TableGen data. Generated XS implements
concrete branches and invokes typed target helpers.

## Inputs and consumers

| LLVM rule source | Normalized rule | Consumer |
| --- | --- | --- |
| `InstructionEncoding.Inst`, `EncodingInfos`, `AdditionalEncoding` | Fixed bits, named operand fields and mode-specific encodings | Build-time binding, direct decode and assembly code |
| Decoder namespace, DecoderMethod, hasCompleteDecoder and SoftFail | Ordered decode paths, helper calls, fallback and invalid/reserved status | Target framing and generated native decoder |
| Operand EncoderMethod and instruction PostEncoderMethod | Inverse fields and target-mode word transforms | Generated encoding and relocation-class diagnostics |
| ParserMatchClass plus inherited defaults and rendering | Typed token validation and conversion | Generated matcher and target lexer/helpers |
| PrintMethod and AsmString | Concrete literal/operand/helper calls | Generated printer |
| InstAlias ResultInst, EmitPriority and predicates | Constraints and result-operand assignments; independent parse and print priority | Generated match/format paths |
| MC operand substructure, Constraints and DisableEncoding | Tied values, implicit values, EarlyClobber and non-encoded members | Binding/validation and result construction |
| RegisterClass order, aliases, subregisters and encoding | Target register identifiers and generated membership/encoding | Operand helpers, parser matching and printer |
| AssemblerCondDag, profile feature closure, ISA mode | Exact predicate and mode gate | Context configuration and generated native/matcher predicates |

The raw `-gen-xda-fixed-rules` inventory visits instruction and alias
records before any execution filter, and follows the machine operands to their
child records. It exposes resolved register-class membership and the original
predicate DAG. The executable coverage report still describes which records
were exported. Neither inventory is evidence of successful independent tests.

## Reference backends

- LLVM 17.0.6 ARM target implementation. `Disassembler/ARMDisassembler.cpp`
  specifies namespace dispatch, Thumb IT handling and reserved encodings.
  `MCTargetDesc/ARMMCCodeEmitter.cpp` specifies inverse fixups and the five
  Thumb-2 SIMD post-encoding transforms. `AsmParser/ARMAsmParser.cpp` and
  `MCTargetDesc/ARMInstPrinter.cpp` define the syntax/helper contracts.
- LLVM 17.0.6 RISC-V target implementation. Corresponding
  `RISCVDisassembler.cpp`, `RISCVMCCodeEmitter.cpp`, `RISCVAsmParser.cpp`
  and `RISCVInstPrinter.cpp` define length/XLEN dispatch, constraints, operand
  conversion and syntax. Keep target feature ordering and compressed implicit
  operands distinct from ordinary fixed bit extraction.
- Capstone commit `a71a4e51180180ae1bb3364f09da10bb02e33dc5`.
  `arch/ARM` and `arch/RISCV` supply a second implementation of namespace
  dispatch and stream framing. `suite/MC/ARM` and `suite/MC/RISCV` are
  supplemental corpora. The revision has newer tables; do not import their
  opcodes, masks or predicate data into the LLVM 17 backend.
- Keystone commit `0d9567f08c0c23e8f604b2cad3d49450c93cfb40`.
  `llvm/keystone/ks.cpp` registers ARM, Thumb, RV32 and RV64 mode selection.
  `llvm/lib/Target/{ARM,RISCV}/AsmParser` and their MC code emitters are
  independent assembler integration references. Their LLVM-derived tables
  and support envelope are revision-specific.

LLVM helper ports retain Apache-2.0 with the LLVM exception. Capstone
distributes separate BSD-3-Clause and LLVM licenses. Keystone distributions
include GPL and commercial licensing; use its source for independent behavior
comparison and prefer the corresponding LLVM 17 source for helper ports. No
reference project tables are copied into the runtime.

## Migration check

Shared fixed-field collection is implemented in `XdaFixedFields.inc` and is
used by both backends. The first differential generated identical native,
execution and coverage outputs on ARM and RISC-V. A scalar operand binding
alone does not establish support for its parser, helper, alias or mode rules.
Each of those needs its own emitted consumer plus matching evidence.

The staged decoder, matcher, writer and compressor consume models
collected by the LLVM 17 builders. The decoder lowers decision edges,
retry and SoftFail behavior to XS branches. The matcher accepts a single source instruction through a shared grouping
lexer and target-specific operand views. Generated match functions perform
class checks, conversions, ties, and target predicates. The writer lowers
canonical commands and emits aliases whose conditions and print helpers
are supported. The assembler stage emits word fields from RecordKeeper
and can apply the RISC-V numeric materialization and CompressPat rules to
individual or expanded MC instructions. Unknown decoder programs, matcher
conversions and writer rules are tracked separately from coverage of
individual records.

Public ARM and RISC-V Contexts use the direct fixed catalog, matcher,
encoder, decoder and writer. The RISC-V path also applies the generated
numeric pseudos and compression rules. Thumb VPT assembly state belongs to
`Context.start_assembly()`. Each public single-instruction call starts with
fresh state. The generator reads LLVM's `instIsBreakpoint` rule from the
`AsmParser/ARMAsmParser.cpp` source next to the input `ARM.td` and resolves
each exception to a physical TableGen record. The ordinary target mode and
feature predicates still apply. LLVM's decoder classifies those unpredicated
instructions in a VPT block as SoftFail, so its stream policy remains separate.
Symbolic fixups and pool state require additional interfaces.

The staged tests in `xs/tools/fixed_*_smoke.xs` use LLVM 17.0.6 encoding
fixtures. The `arm_reference_corpus.mjs` and `riscv_reference_corpus.mjs`
runners compare the pinned Capstone inputs with independent LLVM 17.0.6
record IDs and text, retain source exclusions, and write per-row evidence
under the external stage. The RISC-V materialization and FLI runners
verify assembly bytes independently of decode/format coverage.

## Supplemental reference tests

The maintained `tools/tests/fixed_reference_manifest.json` pins both source
revisions and licenses. The runners read upstream test data from the external
checkouts. Keystone inputs are extracted from the original regression
assertions and shell examples. XDA retains each excluded case with its source
location and reason. Keystone is an assembler. LLVM 17.0.6 independently
provides the byte encoding, disassembled MC record and text for the Keystone
inputs, and for both Capstone target corpora.

Use the public CLI regression harness with the Keystone fixture runner.
Set `XDA_REFERENCE_PUBLIC_ROOT` to an external public source and generated
snapshot when verifying an unpublished migration.

```sh
node tools/tests/keystone_fixed_reference.mjs
```

Use an external generated ARM/RISC-V graph for the full tests. The
`--capstone-spelling` option checks upstream assembly text directly against
LLVM 17.0.6, including each supported mode and feature profile. Without this
option, the same runner checks LLVM's own decoded text. The ARM
`--regressions` option requires exact bytes for every pinned former
wrong-encoding witness. Corpus JSON retains LLVM exclusions with diagnostics
and XDA failures with their candidate outcomes.

```sh
node tools/tests/arm_reference_corpus.mjs "$stage"
node tools/tests/arm_reference_assemble.mjs "$stage" --regressions
node tools/tests/arm_reference_assemble.mjs "$stage" --capstone-spelling
node tools/tests/riscv_reference_corpus.mjs "$stage"
node tools/tests/riscv_reference_assemble.mjs "$stage" --capstone-spelling
```

## ARM numeric generation gate

A public numeric ARM record belongs to the ARM target, has a 16- or 32-bit
encoding and an assembly spelling, and is neither a pseudo nor codegen-only.
The decoder gate requires a reachable decision node with an implemented
operand program in a table emitted into the public router. The matcher gate
counts rows with a satisfiable mode predicate, including the physical
destinations of normalized NEON transfers and the separate Thumb branch
converter. The encoder and canonical-printer gates require an emitted
executable case. A missing case fails TableGen with the stage and record name.

ARMAsmParser reserves source spelling for A32 user-register STM with
writeback. The inventory records this schema as
`reserved_user_store_writeback` and preserves all four decoder,
physical encoder and canonical printer cases. User-register LDM with
writeback requires PC in its list and allows the base in the list. These
records retain executable matcher cases guarded by this condition. Compiler
pseudos, symbolic-only forms and aliases need separate evidence.

The gate verifies structural connectivity to the public router. Independent
tests cover selection within a profile, matcher priority, exact text,
operands, width, truncation and alias semantics.

In A32 ADR, LLVM-style hash-prefixed numbers are byte displacements.
A bare public numeric operand is a 32-bit absolute address. Its displacement
uses the instruction address plus eight and wraps at 32 bits. The internal
matcher reads numeric displacements. Explicit negative zero is stored as
a typed subtract of zero. It is separate from the real half-wrap
displacement, which the LLVM 17 ADR parser conflates with negative zero.

Run the structural fault injections with an external TableGen build and the
numeric oracle with the corresponding external XS graph.

    node tools/tests/arm_numeric_gate.mjs "$build"
    node tools/tests/arm_numeric_oracle.mjs "$stage"

## RISC-V numeric branch and range diagnostics

RISC-V public numeric branch and jump operands are signed byte displacements
from the instruction address, matching LLVM MC's numeric source syntax. The
public RISC-V formatter prints that displacement, and changing the Context
call's address argument does not change its encoded bytes or printed text.
ARM and AArch64 PC-relative public operands use their address-aware target
contracts. Fixed-width public addresses and symbol relocation remain separate
work. The RISC-V generated matcher reports numeric width and alignment errors
as RANGE_ERROR. An immediate value reserved by an operand class can still be
an operand error.

## RISC-V physical coverage audit

Generate an external joint candidate with the pinned LLVM 17.0.6 tool.
Supply the matching reference decoder and assembler JSON reports to the
physical coverage gate. The auditor checks decoder predicate references in
the generated rules and records the report and module digests with its
per-record evidence.

    node tools/tests/riscv_uid_oracle.mjs "$stage" "$decode_report" "$assemble_report"

Use `--collect-only` to collect independently verified LLVM witnesses
without replaying them through the public XS context. The full gate
compares public status, instruction length, physical record identity,
canonical text, and assembly bytes. One witness per physical record
leaves combinations of mode, features, aliases, and operand boundaries
as separate verification obligations.
