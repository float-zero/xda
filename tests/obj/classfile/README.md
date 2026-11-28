# JVM Class files and instructions

The Class parser, attribute decoder and instruction disassembler were migrated
from the sibling xre project at revision
`2e83ffc34343b130d6a57162a870d118c866d9b4`. The relocated source paths are
`xs/xda/obj/class/{parser,details}.xs` and `xs/xda/xdis/jvm.xs`.
`tools/isa/class-opcodes.txt` retains the JVM mnemonic order from xre's
`xs/tools/gen_instruction_tables.py`. The Java Virtual Machine Specification
§4 and §6 define the Class structures and generated instruction operand layouts.

## APIs

- `ClassFile.parse(bytes)` reads a Class file, including constant-pool references,
  fields, methods and attribute ranges. `ClassDetails.parse(bytes)` provides
  structured standard attributes and preserves unknown attribute byte ranges.
- `ClassDebug.source_file(details)` returns `ClassSourceFile.Missing`,
  `Present(name)`, or `Malformed` for the class's `SourceFile` attribute.
  `ClassDebug.method(details, method_index)` returns line rows keyed by
  method-relative byte offset and local rows with a name, slot, half-open byte
  range, and `ClassLocalType.Descriptor` or `Signature`. A method without Code
  has `valid = true`, `has_code = false`, and empty arrays. These APIs are in
  `xs/xda/obj/class/debug.xs`.
- `ClassInstructionDecoder.decode(bytes, start, length)` checks a Code range
  and requires all branch and switch targets to land on instruction boundaries.
  `inspect_method(file, method)` also checks the exception table, version and
  constant-pool references, and attaches symbolic reference text.
- `ClassAssembler.assemble_one(text, pc, code_length)` returns the bytes for one
  instruction. `pc` and `code_length` count bytes from the start of the method.
  It checks instruction length and target bounds, and aligns switches from that
  origin. An isolated instruction cannot establish target instruction boundaries.
- `ClassAssembler.assemble_in(file, text, pc, code_length)` also checks the
  parsed file's Class version and the instruction's constant-pool index and
  kind. It validates the needed field, method or array descriptors. It does not
  rewrite the constant pool, Code attribute, exception tables or stack maps.

Assembly accepts ordinary numeric operands, absolute method offsets such as
`goto 18`, and the disassembler's canonical forms:

```text
wide.iinc 300, -2
goto target=18
invokeinterface #13, count=3
multianewarray #19, dimensions=2
tableswitch low=-1, high=0, default=36, -1:24, 0:28
lookupswitch pairs=2, default=36, -7:24, 10:28
```

Constant-pool operands use `#index`. Numeric literals can use decimal or
`0x` hex. The assembler emits reserved zero bytes and switch padding and rejects
out-of-range values without returning partial bytes. The Class parser does
structural validation, not JVM execution verification. It checks known tag
version requirements and the post-55 minor-version rules. Structural parsing
of a newer major does not imply support for any newly introduced tag or
attribute. The instruction assembler has no labels, relocation or container
rewrite API.

## Verification

```sh
node tools/isa/gen_class_isa.mjs --check
"${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}" xs/tests/class_assembly.xs
node tools/tests/class_fixtures.mjs
```

The assembler test uses independent byte strings transcribed from JVMS layouts
for signed values, branch encodings, wide instructions, and switches at
different alignments. It then separately checks disassembly and reassembly.
The fixture runner verifies every fixture's SHA-256 before sending raw bytes to
XS. It replays the JVM sections of xre's original parser, attribute, and symbolic
disassembly tests, including wrong-kind constant-pool diagnostics, then
reassembles instructions from their canonical text.

`fixtures/sample.class` and `fixtures/modern.class` are xre's synthetic
containers. The latter intentionally carries unrelated structural constant-pool
examples, including a dynamic constant with a method descriptor. That entry
is rejected if used as an instruction operand. The 13 files below
`fixtures/java` are xre's checked Java 16 compiler output, and their Java sources
are in `sources`. The source project used JDK 16 javac
`-g -parameters -encoding UTF-8`, with `--enable-preview --source 16` for
`Shape.java`; its module fixture was packaged with
`jar --main-class xre.modulefixture.Main` to add the module main-class attribute.
The fixture runner replays these archived bytes directly with XS.

The [archive oracle](ARCHIVE_ORACLE.md) compares Class entries from real
source-built Java JARs against OpenJDK's javap implementation.
