# Direct XS generation

Runtime code does not decode base64, varints, serialized string lists or execution
packs. `native.slist`, `native.strings` and the generated structural `model` modules
are removed. Pack validation belongs in `xs/tools/tbl/`, not `xda/core/exec.xs`.

## Backends

- `-gen-xda-xs-names` / `-gen-xda-xs-registers`: LLVM records become `Opcode`,
  `Feature`, `Register`, `RegisterClass` enums, `to_str()` methods and numeric
  register membership data. `@repr(USize)` preserves LLVM IDs. Checked lookup
  functions return `Unknown` for out-of-range IDs; there is no integer-to-enum cast.
  Leading-digit LLVM names receive a `V_` identifier prefix; display text is unchanged.
  Instruction/feature names have no string-array constructor or Names.build adapter.
  Displays use enum.name/to_str; read-only Catalog callbacks delegate to these methods.
  There are no mutable string-array adapters. Register composition uses SubRegs.
- `-gen-xda-exec-xs`: X86/RISC-V encoding descriptors contain enum/union values,
  operand constructors and explicit syntax commands. No embedded wire format.
- `-gen-xda-native`: X86/RISC-V direct decoding functions, emitted from records.
- `-gen-xda-a64-record-{decoder,matcher,encoder,writer}`: LLVM records and
  CodeGen structures supply decoding, assembly syntax, corresponding MC operand
  layout, machine encoding, canonical printing and alias programs.
- `-gen-xda-a64-record-metadata`: generated register helpers and named operand
  identities used by the A64 decoder, matcher and printer.

## A64 rule sources

The tracked LLVM 17 TableGen hooks capture DecoderEmitter filters, matcher
classes and conversions, and writer alias actions before LLVM emits C++.
Decoder filters and operand extraction become compiled XS branches and helper
calls. The execution path does not read a packed filter program. The direct
encoder projects record fields through named MC operand bindings and uses
closed, bounds-checked helper dispatch.

Matcher rows preserve variant order, literal and register classes, features,
ties, and conversion arguments. Public numeric pre/post rules bind to their
LLVM record families and named operands. Canonical printing uses AsmWriterInst
actions. Aliases preserve exact operand counts, conditions, address usage
and custom callbacks. Unsupported rules appear in the generated audit.

See [A64_RULES.md](A64_RULES.md) for the LLVM and upstream reference mapping,
including the numeric-only limits for symbols, literal pools and stream rules.

## X86 / RISC-V printer adapters

XdaExecPrinterModel consumes the shared ordered literal/operand commands instead
of scanning dollar placeholders itself. The collector decodes AsmWriterInst's
escaped literals and validates helper bindings. Exec resolves MC operand numbers
through CodeGen's operand layout before indexing grouped execution operands, so
X86 multi-component memory operands do not shift subsequent operand references.
Unknown helpers or modifiers exclude the whole execution row; there is no generic
operand fallback for an unimplemented printer.

X86 adapters validate ordinary, memory, PC-relative, condition and unsigned-byte
printers. Sized memory helpers supply the scalar memory width when an LLVM
operand wrapper omits it, retaining dword/qword spelling for scalar SSE memory
forms. RISC-V adapters cover ordinary, branch, fence, rounding, zero-offset
indirect register and numeric CSR operands. Named CSR aliases remain outside the
current capability; this migration preserves numeric CSR spelling. Existing
condition alias selection remains LLVM InstAlias-derived. Pack, direct XS and
native decode continue to consume the same normalized RunInst records.

exec_printer_model.mjs mutates LLVM helper declarations to verify unsupported
helpers remove affected rows while unrelated bindings survive. Independent
extension oracle coverage includes scalar SSE memory widths, RV rounding and
atomic indirect operands. No generated XS is edited manually.

## A64 register display from records

`XdaRegisterDisplay.inc` uses LLVM AsmName (falling back to the record name)
and associates vreg with RegAltNameIndices/AltNames as AsmWriterEmitter does.
The existing Register enum owns asm_name() and vector_name(), with named-variant
matches split into bounded methods. Missing vector spellings are empty so the
printer can use the ordinary spelling; a declared vreg index without an AltNames
entry is a generation error. Catalogs delegate to these methods without caches.

The writer reuses these catalogs. The generated A64 transaction emits no
duplicate register enum. The direct backend mutation test covers missing
alternate names and unresolved decoder, encoder and printer helpers.

Generation scripts compare repeat output, compile and run staged modules before
publication, and roll back publication failures. Generated source comments contain
relative provenance only. Build/cache paths are supplied by environment variables.

Enum display methods match `self` against named variants. They do not cast to
`USize` or match numeric tags. Large enums use bounded match methods, with the
unmatched case continuing into the next method. Numeric dispatch exists only in
`*_from_id(value:USize)`, where the input is an external LLVM ID.

Decoder state functions contain at most 16 states and use grouped dispatch to
keep control-flow graphs bounded. The XS compiler supplies enum coverage and lexer indexing optimizations
directly; xda maintains no external XS patches. See
[XS_TOOLCHAIN.md](../../tools/XS_TOOLCHAIN.md). Compiler regressions retain guard,
alias, exhaustiveness and nominal method ownership checks.
