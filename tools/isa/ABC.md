# OpenHarmony dynamic ABC

The format modules read Panda ABC container structures, including checksummed
headers, index regions, class and method bodies, code and handlers, debug
information, and annotations. The structure reader can inspect older headers
when their fields use the same layout. It cannot establish instruction-set
compatibility from a valid header or checksum.

Method decoding, file disassembly, and both assembly entry points support the
dynamic instruction set **24.0.0.0**. An unsupported file version produces an
explicit diagnostic before method decoding. The raw instruction decoder uses
24.0.0.0 when no file header is available. Static ABC has a separate ISA.

`AbcInstructionAssembler.assemble_one(version, text, pc)` accepts a mnemonic
and comma-separated operands. Registers use `vN`. Immediate and reference
numbers may include the labels printed by the disassembler, such as `imm=-42`
and `string_id=1`. Decimal and hexadecimal integer literals are supported.
`fldai` takes the unsigned IEEE-754 binary64 bit pattern, preserving all NaN
payloads and both zeros. A branch takes a signed displacement from the start of
its instruction in bytes. An optional `target=N` annotation is checked against
the displacement and the supplied PC. Reference operands are numeric indexes
or entity offsets according to the method's region and reference kind. The
assembler does not resolve symbols, rewrite a code entity, or assemble a file.

Text assembly selects the shortest matching form, using opcode order to break ties. The pinned ISA has no same-length
alternatives for a mnemonic. To select an exact encoding, pass the generated
`AbcForm` and
typed `Operand` values to `AbcInstructionAssembler.encode(version, form,
operands, pc)`. The immediate's declared width and signedness must match the
selected form. A signed immediate carries only the two's complement bits
within that width. For example, an 8-bit signed `-1` carries `0xff`. A failed
assembly returns a non-success status and an empty byte array.

## ISA source and reproduction

The XS backend uses the original `isa/gen.rb` launcher, `isa/isapi.rb` model,
and `isa/isa.yaml` from OpenHarmony `arkcompiler_runtime_core` revision
`6b3a0de5e971b667a1e46e17283595df67a99f0b`. All three files are verified
before generation. The tooling and ISA data are Apache-2.0.
[OpenHarmony ISA tooling and data](https://github.com/openharmony/arkcompiler_runtime_core/tree/6b3a0de5e971b667a1e46e17283595df67a99f0b/isa)

| Pinned input | SHA-256 |
| --- | --- |
| `isa/isa.yaml` | `690d960793e07d18c94d81a644e916592bb29962c48c7e2f5f48376989f530f9` |
| `isa/gen.rb` | `43c2ab419deb1090a8a897a1b50ec48d42f0a7a5bcd6a5a6e5b210be1f7902fb` |
| `isa/isapi.rb` | `d45122d4ab8697812f21eac101ac10f04b314560ec0723bfb44f676206f729ce` |

The ERB backend takes encoded opcode identities, operand kinds, signedness,
offsets, widths and instruction sizes directly from ISAPI. It uses physical
bit order as in `bytecode_emitter_gen.h.erb`, where the emitter sorts operand
offsets, and uses the same field offsets as `bytecode_instruction-inl_gen.h.erb`.
Prefixed instructions write the prefix first. Fields preserve the low-nibble
first convention and little-endian bytes. The generated routines call
constant-offset operand reads and writes, with two 32-bit halves for 64-bit
immediates. The runtime performs bounds, reference and control-flow checks
and supplies the generic byte primitives. Field lists are used by the text
assembler for token validation. The generated encoder and decoder do not
iterate those lists.
[OpenHarmony encoder and decoder templates](https://github.com/openharmony/arkcompiler_runtime_core/tree/6b3a0de5e971b667a1e46e17283595df67a99f0b/libpandafile/templates)

| Reference template in `libpandafile/templates/` | SHA-256 |
| --- | --- |
| `bytecode_emitter_gen.h.erb` | `a879657f3016d6842c1a4c059d3961af2f5564a5183d06119ecfd5efb6fbb1ae` |
| `bytecode_instruction-inl_gen.h.erb` | `13b9d41d21d3f2471e4308632a63fe1d55acae69b278aa79ef4d6de646ea2dfb` |

Use Ruby with its standard libraries for generation. Ruby 4.0.9 installed
with Harmonybrew on OHOS is verified. XDA supplies a small adapter for the
legacy ERB constructor used by the original launcher. The independent
all-form oracle uses Python 3.10 or newer and PyYAML. At runtime XS needs
neither Ruby nor Python.

Run the following from the repository root. Set `XS` to the XS interpreter
path and `XS_LIB_ROOT` to its standard library directory if needed.

```sh
rev=6b3a0de5e971b667a1e46e17283595df67a99f0b
cache="$HOME/projs/xda/reference-backends/openharmony-isa"
mkdir -p "$cache"
curl -fL "https://codeload.github.com/openharmony/arkcompiler_runtime_core/tar.gz/$rev" -o "$cache/runtime_core-$rev.tar.gz"
tar -xzf "$cache/runtime_core-$rev.tar.gz" -C "$cache" "arkcompiler_runtime_core-$rev/isa"
ABC_UPSTREAM="$cache/arkcompiler_runtime_core-$rev"
ruby tools/isa/gen_abc_isa.rb "$ABC_UPSTREAM"
ruby tools/isa/gen_abc_isa.rb "$ABC_UPSTREAM" --check
python3 tools/isa/test_abc_isa.py "$ABC_UPSTREAM/isa/isa.yaml" --xs "$XS"
```

The Ruby generator writes `xs/xda/isa/ark/isa.xs`. The Python oracle independently packs two operand sets for each of the 332 forms
using integer math and little-endian conversion. It checks the decoded form,
text and length, typed exact encoding, shortest text encoding and all strict
byte truncations. Neither the runtime nor these tests import `usecases/xre`.

## Container fixtures

The three fixtures under `tests/obj/abc/` are copied byte for byte from
`usecases/xre` revision `2e83ffc34343b130d6a57162a870d118c866d9b4`.

| Fixture | xre source path | SHA-256 |
| --- | --- | --- |
| `sample.abc` | `xs/sample.abc` | `e626f1925fd3d733b4e4c070308deeb01d5dd7dc77c8a0bffba3963195a3d882` |
| `full.abc` | `xs/fixtures/full.abc` | `08ddd852d708aa8507d99a348831a9fc662e1aeb79a819f4a06220eaa7c83882` |
| `disassembly.abc` | `xs/fixtures/disassembly.abc` | `db5d46c1b376280edda77f16dc737614c7b6ac091a8b42682277f2c83021e26f` |

`sample.abc` has a legacy 12.0.6.0 header. The test verifies that its
container structures pass validation and its instructions return an unsupported
version diagnostic. It then retags a test-only copy and recomputes the checksum
to exercise its compatible byte sequence and exception boundaries with the
24.0.0.0 decoder.

```sh
cat tests/obj/abc/sample.abc tests/obj/abc/full.abc tests/obj/abc/disassembly.abc |
  "$XS" xs/tests/bytecode_abc.xs
```

## DevEco semantic comparison

Run `node tools/tests/arkts_deveco.mjs` for the ArkTS source corpus. It checks the sources with the SDK, generates ABC files, then compares each code-bearing method from XDA with the SDK's verbose disassembly of the same bytes. The comparison resolves branch labels to byte offsets, maps argument registers to their encoded indices, and checks the values and destinations of operands and exception handlers. The compact XDA listing remains available through `AbcDisassembler.disassemble`. See the [source coverage and SDK setup](../../tests/obj/abc/deveco/README.md).

Run `node tools/tests/arkts_semantics_test.mjs` for the comparator's mutation tests. They verify that semantic changes are detected independently of the SDK installation.

## Records, runtime classes and modules

Use `AbcCatalog.parse(file)` to enumerate binary records. Each record exposes its class info, declared fields and methods. `AbcCatalog.field_type(file, field)` resolves the declared field type. The catalog also lists foreign methods referenced by method-reference instructions. Entity offsets identify methods even when display names repeat.

ArkTS runtime classes are created by bytecode inside methods. Use `AbcRuntimeClasses.analyze(file, method)` to locate their constructors and inspect instance and static members. Computed property definitions are attributed only when the receiver and name can be resolved. Use `AbcModuleTable.for_record(file, class_offset)` for module requests and import/export bindings in merged and unmerged files.

For whole-application validation, run `node tools/tests/arkts_applications.mjs`. The [application corpus](../../tests/obj/abc/apps/README.md) documents the pinned sources and build profiles. Each comparison uses the ABC extracted from the packaged HAP.
