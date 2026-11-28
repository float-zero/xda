# AArch64 rule migration

LLVM 17.0.6 is authoritative for instruction records, aliases, register classes,
operand positions, encodings and predicates. The reference trees are Capstone
`a71a4e51180180ae1bb3364f09da10bb02e33dc5` and Keystone
`0d9567f08c0c23e8f604b2cad3d49450c93cfb40`. Reference algorithms are reconciled
with LLVM 17 before use. LLVM-derived code retains its Apache-2.0 WITH
LLVM-exception attribution.

| Rule layer | Reference implementation | LLVM 17 semantic source | Required XDA binding |
|---|---|---|---|
| Decode eligibility and ordering | Capstone `arch/AArch64/AArch64Disassembler.c`, `AArch64DisassemblerExtension.c` | `DecoderEmitter.cpp`, decoder namespaces, encoding records, `AArch64Disassembler.cpp` | Lower feature expressions, fixed bits, filter priority, complete vs incomplete callback failure, fallback namespace and SoftFail masks |
| Decode operands | Capstone AArch64 disassembler and `AArch64AddressingModes.h` | DecoderEmitter operand population, names/ties, `DecoderMethod`, concrete register classes, `AArch64Disassembler.cpp` | Generated bit projections and closed helpers, preserving tied order, hard failure and soft failure |
| Assembler syntax | Keystone `llvm/lib/Target/AArch64/AsmParser/AArch64AsmParser.cpp` | `AsmMatcherEmitter.cpp`, AArch64 parser, dialect and AsmOperandClass records | Token classes, lexical parser domains and composite operand bindings from LLVM, with checked immediate bounds |
| Match and conversion | Keystone AArch64 assembler parser and generated matcher interfaces | `CodeGenInstruction`, `CodeGenInstAlias`, `AsmMatcherEmitter.cpp`, parser method/predicate/render metadata | Match order, optional defaults, aliases, class inheritance, tied and feature checks, typed MC operand conversions |
| Encode instruction and operand projection | Keystone `MCTargetDesc/AArch64MCCodeEmitter.cpp` | `CodeEmitterGen.cpp`, encoding fields, source operand/suboperand identity, EncoderMethod | Direct XS bit projection and shared typed helper calls from one normalized row |
| Post-encode | Keystone AArch64 MC code emitter | LLVM 17 `AArch64MCCodeEmitter.cpp` | Exclusive reserved registers, multiply-high fixed field, unused FP comparison field, MOVZ immediate handling |
| Encoded addresses and fixups | Keystone `AArch64AsmBackend.cpp`, `AArch64MCExpr.cpp` | LLVM 17 A64 emitter, backend and expression kind | Signed/aligned numeric PC-relative inputs. Unresolved symbols require a future public relocation model |
| Canonical printing | Capstone `arch/AArch64/AArch64InstPrinter.c` | `AsmWriterInst`, writer operand method/modifier, LLVM 17 `AArch64InstPrinter.cpp` | Complete typed lexical and operand print operations, with actual register and immediate domains |
| Aliases | Capstone AArch64 instruction printer and alias generator interface | `CodeGenInstAlias`, `AsmWriterEmitter.cpp`, `EmitPriority`, result DAG and predicates | Candidate priority, exact operand count, repeated bindings, register-class checks, fixed registers and immediates, feature conditions, custom printers |
| Named and generic operands | Capstone AArch64 base-info and system-operand interfaces, Keystone parser | `AArch64SystemOperands.td`, LLVM 17 base-info, printer and parser helpers | Generated sparse identity tables grouped by actual domain, including system-register direction and reserved numeric spelling |
| Feature and register identity | Both backends' AArch64 target configuration and register lookup | `CodeGenTarget`, `CodeGenRegisters`, LLVM feature requirements and implications | Exact generated identities, bounds, inputs and admitted feature profile |
| Failure and lifetime | Capstone MC disassembly status, Keystone parser diagnostics | LLVM callback result and MC operand invariants, XDA public API | Zero consumption on failure, failed candidate isolation, no per-instruction rebuild of generated programs |

The isolated direct runtime uses `XdaA64DecoderRules.inc` for decision and
operand programs, `XdaA64RecordMatcher.inc` for matcher classes and result
conversion, and `XdaA64RecordWriter.inc` for canonical and alias printing.
`XdaA64RecordEmitter.inc` follows the operand and suboperand selection in
`CodeEmitterGen.cpp`, lowers each contributing bit to XS and merges equivalent
encoding functions. The tracked patches in `tblgen-hooks/` capture structured
decoder, matcher and writer data before LLVM emits C++.

The public generated bundle still uses the fixed IR. The isolated runtime has
passed the 24-case SVE and 32-case system register LLVM 17 oracles. The combined
direct candidate decoded every case in the 4,403-case pinned Capstone and
Keystone corpus. No previously successful decode, text comparison, encoding,
or byte-exact round trip regressed against the system-register bridge candidate.

Numeric bitfield rewrites and literal-load pseudos bind to TableGen instruction
families in the generator. Scalar and paired system aliases bind searchable
operand records to the appropriate SYS format. Indexed memory, exclusive
stores, MOPS and SME spill/fill checks use named MC operand roles. The existing
A64 feature snapshot controls feature-sensitive spellings such as BFC and the
TLBIP nXS qualifier.

The literal-load pseudo can emit a single zero-wide move. Literal pools need
placement and fixups, MOVW relocations need unresolved-symbol operands, and
MOVPRFX validation needs an instruction stream. The live rule inventory lists
the symbolic matcher predicates separately.
