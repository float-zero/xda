# Object format tests

## ELF

Import `ElfFile` from `xda/obj/elf/parser` for headers, program segments and section headers, or `ElfDetails` from `xda/obj/elf/details` for structured section and segment contents. Both accept in-memory bytes through `parse(bytes)` and report validity in the result.

Run `python3 tests/obj/elf/check.py` from the repository root. The runner reproduces all six ELF fixtures and checks the XS parsers, including extended numbering, stripped files, high addresses and malformed tables. The parsers, fixtures and corresponding assertions originate from xre revision `2e83ffc34343b130d6a57162a870d118c866d9b4`.

## JVM, Dalvik and Ark bytecode

Parse an in-memory byte array with
`ClassFile.parse`, `DexFile.parse` or `AbcFile.parse`. The corresponding
`ClassDisassembler.disassemble`, `DexDisassembler.disassemble` and
`AbcDisassembler.disassemble` methods produce a textual listing. JVM and
ABC also expose detailed container views and structured method diagnostics.
See the [JVM interface and fixture notes](classfile/README.md) and
[ABC ISA version and reproduction notes](../../tools/isa/ABC.md) for their
format-specific contracts. The [DevEco ArkTS corpus](abc/deveco/README.md) checks XDA against the SDK disassembler on compiled language examples.

Under `xs/xda/`, container parsers live in `obj/class/`, `obj/dex/` and
`obj/abc/`. Instruction rules live in `isa/jvm/`, `isa/dalvik/` and `isa/ark/`.
The corresponding assembly and disassembly modules live in `xasm/` and `xdis/`.
Shared binary readers live in `obj/common/`, and instruction result types live
in `isa/common/`. The public bytecode imports are shown below.

```xs
import { ClassAssembler } from "xda/xasm/jvm";
import { DexAssembler } from "xda/xasm/dalvik";
import { AbcInstructionAssembler } from "xda/xasm/ark";
import { AbcVersion } from "xda/isa/ark/isa";
import { AssemblyStatus } from "xda/isa/common/instruction";

func examples() {
    let jvm = ClassAssembler.assemble_one("bipush -1"[..], 0u, 2u);
    let dex = DexAssembler.assemble_one("const/4 v3, #-1"[..], 0u, 1u, 40u);
    let version = AbcVersion { major = 24u, minor = 0u, patch = 0u, build = 0u };
    let abc = AbcInstructionAssembler.assemble_one(version, "nop"[..], 0u);
    assert(jvm.status == AssemblyStatus.Ok, 1i);
    assert(dex.status == AssemblyStatus.Ok, 2i);
    assert(abc.status == AssemblyStatus.Ok, 3i);
};
```

JVM and ABC program counters are byte offsets. Dalvik program counters,
method lengths and branches use 16-bit code units. The assemblers return
instruction bytes and a status. On failure the byte array is empty. The
assemblers work on individual instructions and numeric operands. Container
writing, symbols and relocations are outside the API.

DEX supports little-endian versions 035, 037, 038, 039 and 040. The parser
checks the Adler-32 checksum, validates string data as modified UTF-8 and
checks its declared UTF-16 code-unit length. It reads past the SHA-1 header
field without verifying the signature. Parsed files expose the pool tables,
class data, code items and exception data. The instruction decoder checks
code extents and branch targets. Container-aware methods additionally check
operand indexes, registers and exception boundaries where represented by
the parser.

DEX numeric text uses `vN`, `#literal`, `type@index`, `target=N` and
register groups such as `{v1, v2}` and `{v1..v3}`. Signed numbers accept
decimal or hexadecimal notation. Typed operands use `DexAssembler.arguments`
and `DexAssembler.encode`. Set the literal's two's-complement bit pattern
using `Word64`. A raw zero-extended 32-bit value is also valid for `const`
and `const/high16`. The container-aware text method
`DexAssembler.assemble_in` checks references and available registers, and
checks branch destinations against the existing decoded code. The separate
`DexAssembler.encode_payload` method takes a typed `DexPayload` for packed and
sparse switches or array data. Switch case offsets are relative to the owning
switch and payloads require an even code-unit address. Disassembly lists
payload summaries. Use the typed payload API to supply their case or array data.

Run container fixtures, assembly goldens, parser boundary cases and the
public import test together.

```sh
sh tools/tests/sh
```

The runner uses stdin and writes scratch fixtures outside the source tree.
Set `XS_BIN`, `PYTHON_BIN` or `RUBY_BIN` to choose local tools. Set
`ABC_UPSTREAM` to the pinned OpenHarmony source directory to check
regeneration with Ruby and verify the full dynamic ABC instruction corpus.
The independent corpus check requires PyYAML.
[ABC source and commands](../../tools/isa/ABC.md)

DEX ISA metadata is generated from the Dalvik opcode and instruction-format
tables transcribed in `tools/gen_dex_isa.py`. Run it to regenerate
`xs/xda/isa/dalvik/isa.xs` or pass `--check` to verify the checked-in module. The source hashes for the
migrated DEX and shared files are recorded in `dex/SOURCE.sha256`. The DEX
fixture can be rebuilt with `tools/gen_dex_fixture.py OUTPUT`. The tests use
checked-in fixtures and maintained generators, independently of the original
xre workspace. [Dalvik bytecode reference](https://source.android.com/docs/core/runtime/dalvik-bytecode), [DEX format reference](https://source.android.com/docs/core/runtime/dex-format).

### Structured debugging interfaces

| Format | Interface | Coordinates and values |
| --- | --- | --- |
| JVM Class | `ClassDebug.source_file(details)` and `ClassDebug.method(details, method_index)` from `xda/obj/class/debug` | Bytecode PCs, source lines, local slots, half-open lifetimes, JVM descriptors and generic signatures |
| Android DEX | `DexDebugInfo.open(file, code)` and `next()` from `xda/obj/dex/debug` | Addresses in 16-bit code units, parameter name indices, signed line numbers, local register events, source-file changes and prologue/epilogue markers |
| Ark ABC | `AbcDebugInfo.for_method(file, class_body, method)` from `xda/obj/abc/debug` | Byte PCs, signed lines and columns, local register lifetimes, parameter names, source-file/source-code changes and prologue/epilogue markers |

DEX callers read named parameters through `parameter_names`, advance until `ended`, and check `valid` after each event. The initial DEX source file is `DexClassDef.source_file_idx`. For Ark, zero string offsets indicate absent names or sources. Call `reference.resolve(file)` to get presence, validity and decoded text. This allows source text shared by many methods to be loaded on demand. The test projections serialize these structures for independent comparison. Consumers access the objects directly.

The Class and DEX debug comparisons use OpenJDK and dexlib2 respectively. The Ark comparison checks the SDK's method-by-method line, column and local tables. Additional source and parameter data are available from the ABC object even when the SDK listing omits them. See the [Class archive tests](classfile/ARCHIVE_ORACLE.md), [DEX app tests](dex/README.md) and [Ark application checks](abc/apps/jidecards.md).

The JVM debug reader checks local slot widths and PC ranges against the enclosing Code attribute. Bytecode instruction-boundary verification is a separate operation. Ark reports the reserved RESTART_LOCAL opcode as unsupported. Dalvik's restart-local event is supported.
