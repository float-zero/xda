# JVM-only assertions ported from xre main, details_test and disasm_main.
import input from "../xda/stream";
import { ClassFile } from "../xda/obj/class/parser";
import { ClassDetails } from "../xda/obj/class/details";
import { ClassDebug, ClassSourceFile, ClassLocalType } from "../xda/obj/class/debug";
import { ByteReader } from "../xda/obj/common/reader";
import { ClassDisassembler, ClassInstructionDecoder } from "../xda/xdis/jvm";
import { ReferenceKind, ReferenceResult, ReferenceFailure, Operand, operand_text } from "../xda/isa/common/operand";
import { CodeLocation, DecodeProblem, MethodDecodeResult, DecodeDiagnostic } from "../xda/isa/common/diagnostic";
import { Word64 } from "../xda/isa/common/word64";
import { dis_quote } from "../xda/isa/common/instruction";
import asm from "../xda/xasm/jvm";
import common from "../xda/isa/common/instruction";

func check(condition:Bool, value:USize) { assert(condition, value as ISize); };

func put_u4_be(bytes: Dsa[UByte], offset: USize, value: USize) {
    bytes[offset] = ((value >> 24u) & 0xFFu) as UByte;
    bytes[offset + 1u] = ((value >> 16u) & 0xFFu) as UByte;
    bytes[offset + 2u] = ((value >> 8u) & 0xFFu) as UByte;
    bytes[offset + 3u] = (value & 0xFFu) as UByte;
}

func test_class_basic(bytes:Dsa[UByte]) {
    check(bytes.len == 241u, 12u);
    let cf = ClassFile.parse(bytes);
    check(cf.valid, 13u);
    check(cf.magic == 0xCAFEBABEu and cf.minor == 0u and cf.major == 61u, 14u);
    check(cf.pool.len == 22u and cf.consumed_size == bytes.len, 15u);
    check(cf.access_flags == 0x0021u and cf.this_class == 2u
        and cf.super_class == 4u, 16u);
    check(cf.interfaces.len == 0u and cf.fields.len == 2u
        and cf.methods.len == 1u and cf.attributes.len == 1u, 17u);
    check(cf.class_name(cf.this_class) == Str("Sample"), 18u);
    check(cf.class_name(cf.super_class) == Str("java/lang/Object"), 19u);
    check(cf.utf8_at(cf.fields[0].name_index) == Str("count")
        and cf.utf8_at(cf.fields[0].descriptor_index) == Str("I"), 20u);
    check(cf.utf8_at(cf.fields[1].name_index) == Str("name")
        and cf.utf8_at(cf.fields[1].descriptor_index) == Str("Ljava/lang/String;"), 21u);
    let method = cf.methods[0];
    check(cf.utf8_at(method.name_index) == Str("add")
        and cf.utf8_at(method.descriptor_index) == Str("(II)I"), 22u);
    let code_index = cf.member_attribute_index(method, "Code");
    check(code_index == 0u, 23u);
    let code = cf.parse_code(method.attributes[code_index]);
    check(code.valid and code.max_stack == 2u and code.max_locals == 2u
        and code.code_length == 4u and code.exceptions.len == 0u
        and code.attributes.len == 0u, 24u);
    let stream = ClassInstructionDecoder.decode_method(cf, method);
    check(stream.valid and stream.instructions.len == 4u, 32u);
    check(stream.instructions[0].mnemonic == Str("iload_0")
        and stream.instructions[1].mnemonic == Str("iload_1")
        and stream.instructions[2].mnemonic == Str("iadd")
        and stream.instructions[3].mnemonic == Str("ireturn"), 33u);
    check(cf.utf8_at(cf.attributes[0].name_index) == Str("SourceFile")
        and cf.attribute_u2(cf.attributes[0]) == 21u, 25u);
    check(cf.utf8_at(cf.attribute_u2(cf.attributes[0])) == Str("Sample.java"), 26u);
    check(cf.pool[13].tag == 8u and cf.utf8_at(cf.pool[13].string_index) == Str("Hello"), 27u);
    check(cf.pool[14].tag == 9u and cf.class_name(cf.pool[14].class_index) == Str("Sample"), 28u);
    let field_nat_name = cf.nat_name(cf.pool[14].name_and_type_index);
    let field_nat_desc = cf.nat_descriptor(cf.pool[14].name_and_type_index);
    check(field_nat_name == Str("count"), 29u);
    check(field_nat_desc == Str("I"), 31u);
    check(cf.pool[18].tag == 10u
        and cf.nat_name(cf.pool[18].name_and_type_index) == Str("add"), 30u);
    let listing = ClassDisassembler.disassemble(cf);
    check(listing == Str("class Sample\n  method add(II)I\n    0: iload_0\n")
        + Str("    1: iload_1\n    2: iadd\n    3: ireturn\n"), 34u);
    write_str(listing[..]);
}

func test_class_modern_and_errors(bytes:Dsa[UByte]) {
    let output = copy_bytes(bytes);
    check(bytes.len == 426u, 42u);
    let cf = ClassFile.parse(bytes);
    check(cf.valid and cf.major == 65u and cf.pool.len == 38u, 43u);
    check(cf.class_name(cf.this_class) == Str("Modern")
        and cf.interfaces.len == 1u, 44u);
    check(cf.pool[11].tag == 5u and cf.pool[12].tag == 0u
        and cf.pool[11].bits.equals(0x11223344u, 0x55667788u), 45u);
    check(cf.pool[13].tag == 6u and cf.pool[14].tag == 0u
        and cf.pool[13].bits.equals(0x400921FBu, 0x54442D18u), 46u);
    check(cf.pool[15].tag == 3u and cf.pool[15].bits.equals(0u, 0xFFFFFFD6u), 47u);
    check(cf.pool[16].tag == 4u and cf.pool[16].bits.equals(0u, 0x3FC00000u), 48u);
    check(cf.pool[20].tag == 15u and cf.pool[20].reference_kind == 6u
        and cf.pool[20].reference_index == 10u, 49u);
    check(cf.pool[21].tag == 16u and cf.pool[21].descriptor_index == 18u, 50u);
    check(cf.pool[23].tag == 18u and cf.pool[24].tag == 17u
        and cf.pool[23].name_and_type_index == 19u, 51u);
    check(cf.pool[26].tag == 19u and cf.utf8_at(cf.pool[26].name_index) == Str("module.name"), 52u);
    check(cf.pool[28].tag == 20u and cf.utf8_at(cf.pool[28].name_index) == Str("pkg/name"), 53u);
    check(cf.pool[29].tag == 11u, 54u);
    check(cf.fields.len == 1u and cf.fields[0].attributes.len == 1u
        and cf.attribute_u2(cf.fields[0].attributes[0]) == 11u, 55u);
    let method = cf.methods[0];
    let code_index = cf.member_attribute_index(method, "Code");
    check(code_index < method.attributes.len, 56u);
    let code = cf.parse_code(method.attributes[code_index]);
    check(code.valid and code.max_stack == 1u and code.max_locals == 1u
        and code.code_length == 1u and code.attributes.len == 1u, 57u);
    check(cf.utf8_at(code.attributes[0].name_index) == Str("LineNumberTable")
        and code.attributes[0].length == 6u, 58u);
    let stream = ClassInstructionDecoder.decode_method(cf, method);
    check(stream.valid and stream.instructions.len == 1u
        and stream.instructions[0].mnemonic == Str("return"), 63u);
    check(cf.class_attribute_index("SourceFile") < cf.attributes.len
        and cf.class_attribute_index("BootstrapMethods") < cf.attributes.len
        and cf.class_attribute_index("Signature") < cf.attributes.len
        and cf.class_attribute_index("NestHost") < cf.attributes.len, 59u);

    # 截断、错误 magic、未知常量池 tag 都应安全失败而非越界。
    check(not ClassFile.parse(Str(output[..40u])).valid, 60u);
    output[0] = 0ub;
    check(not ClassFile.parse(Str(output[..bytes.len])).valid, 61u);
    output[0] = 0xCAub; output[10] = 99ub;
    check(not ClassFile.parse(Str(output[..bytes.len])).valid, 62u);
}

func test_class_instruction_edges() {
    # tableswitch/lookupswitch 的 padding 相对方法 code[0] 对齐。
    let table = Dsa[UByte; 21]; table[0] = 0xAAub;
    put_u4_be(table, 4u, 20u); put_u4_be(table, 8u, 0u);
    put_u4_be(table, 12u, 0u); put_u4_be(table, 16u, 20u); table[20] = 0xB1ub;
    let table_stream = ClassInstructionDecoder.decode(table, 0u, table.len);
    check(table_stream.valid and table_stream.instructions.len == 2u
        and table_stream.instructions[0].mnemonic == Str("tableswitch")
        and table_stream.instructions[0].length == 20u, 64u);

    let lookup = Dsa[UByte; 21]; lookup[0] = 0xABub;
    put_u4_be(lookup, 4u, 20u); put_u4_be(lookup, 8u, 1u);
    put_u4_be(lookup, 12u, 7u); put_u4_be(lookup, 16u, 20u); lookup[20] = 0xB1ub;
    let lookup_stream = ClassInstructionDecoder.decode(lookup, 0u, lookup.len);
    check(lookup_stream.valid and lookup_stream.instructions.len == 2u
        and lookup_stream.instructions[0].mnemonic == Str("lookupswitch")
        and lookup_stream.instructions[0].length == 20u, 65u);

    let wide = Dsa[UByte; 7];
    wide[0] = 0xC4ub; wide[1] = 0x84ub; wide[2] = 0ub; wide[3] = 2ub;
    wide[4] = 0xFFub; wide[5] = 0xFEub; wide[6] = 0xB1ub;
    let wide_stream = ClassInstructionDecoder.decode(wide, 0u, wide.len);
    check(wide_stream.valid and wide_stream.instructions.len == 2u
        and wide_stream.instructions[0].mnemonic == Str("wide.iinc")
        and wide_stream.instructions[0].operands == Str("2, -2"), 66u);
    let reserved = Dsa[UByte; 1]; reserved[0] = 0xCAub;
    check(not ClassInstructionDecoder.decode(reserved, 0u, 1u).valid, 67u);
    check(not ClassInstructionDecoder.decode(wide, 0u, 5u).valid, 68u);

    # 范围内但落在 goto operand 上的 target 仍是非法控制流。
    let into_operand = Dsa[UByte; 4];
    into_operand[0] = 0xA7ub; into_operand[1] = 0ub;
    into_operand[2] = 1ub; into_operand[3] = 0xB1ub;
    check(not ClassInstructionDecoder.decode(
        into_operand, 0u, into_operand.len).valid, 69u);
    into_operand[2] = 3ub;
    check(ClassInstructionDecoder.decode(
        into_operand, 0u, into_operand.len).valid, 70u);
}

func check_class_details(bytes: Dsa[UByte]) {
    let details = ClassDetails.parse(bytes);
    assert(details.valid, 200i);
    assert(details.root.child("methods").valid, 201i);
}
func copy_bytes(bytes: Dsa[UByte]): Dsa[UByte] {
    let out = Dsa[UByte; bytes.len]; let i = 0u;
    while i < out.len do { out[i] = bytes[i]; i = i + 1u; }; out
}
func check_class_attribute_edges(bytes: Dsa[UByte]) {
    let file = ClassFile.parse(bytes);
    let empty = Dsa[UByte; 0];
    let known = ClassDetails.payload(file, ByteReader.big(empty), Str("Synthetic"), 0u);
    assert(known.valid and known.known, 260i);
    let raw = Dsa[UByte; 3]; raw[0] = 1ub; raw[1] = 2ub; raw[2] = 3ub;
    let extension = ClassDetails.payload(file, ByteReader.big(raw), Str("PrivateExtension"), 0u);
    assert(extension.valid and not extension.known and extension.length == 3u, 261i);
    let source = ClassDetails.payload(file, ByteReader.big(raw), Str("SourceDebugExtension"), 0u);
    assert(source.valid and source.known and source.length == 3u, 262i);
    let reserved = Dsa[UByte; 3]; reserved[1] = 1ub; reserved[2] = 128ub;
    assert(not ClassDetails.stack_map(file, ByteReader.big(reserved)).valid, 263i);
    let bad_target = Dsa[UByte; 1]; bad_target[0] = 0xFFub;
    assert(not ClassDetails.target(ByteReader.big(bad_target)).valid, 264i);
    let bad_tag = Dsa[UByte; 1]; bad_tag[0] = c"!";
    assert(not ClassDetails.element(file, ByteReader.big(bad_tag), 0u).valid, 265i);
    assert(not ClassDetails.element(file, ByteReader.big(empty), 64u).valid, 266i);
    let result = ClassDetails.parse(bytes);
    let attr = result.file.attributes[0];
    attr.length = attr.length + 1u;
    assert(not ClassDetails.attribute(result.file, attr, 0u).valid, 267i);
}
func contains(text: Str, part: Str): Bool {
    let i = 0u;
    while i <= text.len and part.len <= text.len - i do {
        if Str(text[i..i + part.len]) == part then { return true; } else { }; i = i + 1u;
    }; false
}
func test_symbols(full:Dsa[UByte], annotations_bytes:Dsa[UByte], sample_bytes:Dsa[UByte]) {
    assert(dis_quote(Str("a\n\"\\")) == Str("\"a\\x0a\\\"\\\\\""), 302i);
    let wide: Operand = Operand.Immediate(Word64.make(0x80000000u, 0u), true, 64u);
    assert(operand_text(wide) == Str("-9223372036854775808"), 303i);
    let table = Dsa[UByte; 21]; table[0] = 0xAAub; table[7] = 20ub;
    table[19] = 20ub; table[20] = 0xB1ub;
    let ts = ClassInstructionDecoder.decode(table, 0u, table.len);
    assert(ts.valid and ts.instructions[0].operands == Str("low=0, high=0, default=20, 0:20"), 321i);
    # Full signed-int key span must fail without wrapping its case count on i686.
    table[8] = 0x80ub; table[12] = 0x7Fub;
    table[13] = 0xFFub; table[14] = 0xFFub; table[15] = 0xFFub;
    assert(not ClassInstructionDecoder.decode(table, 0u, table.len).valid, 322i);
    let cf = ClassFile.parse(full);
    let listing = ClassDisassembler.disassemble(cf);
    assert(not contains(listing, Str("<invalid")), 306i);
    assert(contains(listing, Str("java/lang/Object.<init>:()V")), 307i);
    assert(contains(listing, Str("bootstrap#")), 308i);
    let sample = ClassFile.parse(copy_bytes(sample_bytes));
    match ClassDisassembler.reference(sample, 0u) do {
        ReferenceResult.Failed(reason) => { assert(reason == ReferenceFailure.InvalidIndex, 309i); },
        _ => { assert(false, 310i); },
    };
    # Replace the first instruction with a well-sized ldc referring to a Fieldref.
    let method = sample.methods[0]; let code = sample.parse_code(method.attributes[0]);
    sample.bytes[code.code_offset] = 0x12ub; sample.bytes[code.code_offset + 1u] = 14ub;
    assert(not ClassInstructionDecoder.decode_method(sample, method).valid, 311i);
    match ClassInstructionDecoder.inspect_method(sample, method) do {
        MethodDecodeResult.Failed(error) => {
            match error.location do { CodeLocation.Instruction(pc) => { assert(pc == 0u, 323i); }, _ => { assert(false, 324i); }, };
            match error.problem do {
                DecodeProblem.Reference(kind, index, reason) => {
                    assert(kind == ReferenceKind.ConstantPool and index == 14u and reason == ReferenceFailure.WrongConstantKind, 325i);
                }, _ => { assert(false, 326i); },
            };
            assert(contains(DecodeDiagnostic.text(error), Str("constant_pool #14 wrong constant kind")), 327i);
        }, _ => { assert(false, 328i); },
    };
    let annotations = ClassFile.parse(annotations_bytes);
    match ClassInstructionDecoder.inspect_method(annotations, annotations.methods[0]) do {
        MethodDecodeResult.NoCode => { }, _ => { assert(false, 329i); },
    };
}

func frame(reader:ByteReader):Dsa[UByte] {
    let length = reader.u4();
    assert(reader.valid() and length > 0u and length <= reader.remaining(), 400i);
    let out = Dsa[UByte; length];
    let i = 0u;
    while i < length do { out[i] = reader.u1() as UByte; i = i + 1u; };
    out
};

func check_roundtrip(file:ClassFile) {
    let i = 0u;
    while i < file.methods.len do {
        let method = file.methods[i];
        let index = file.member_attribute_index(method, "Code"[..]);
        if index < method.attributes.len then {
            let code = file.parse_code(method.attributes[index]);
            assert(code.valid, 410i);
            let contents = ClassInstructionDecoder.decode_method(file, method);
            assert(contents.valid, 411i);
            let j = 0u;
            while j < contents.instructions.len do {
                let item = contents.instructions[j];
                let text = item.mnemonic + Str(" ") + item.operands;
                let assembled = asm.ClassAssembler.assemble_in(file, text[..], item.offset, code.code_length);
                assert(assembled.status == common.AssemblyStatus.Ok and assembled.bytes.len == item.length, 412i);
                let b = 0u;
                while b < item.length do {
                    assert(assembled.bytes[b] == file.bytes[code.code_offset + item.offset + b], 413i);
                    b = b + 1u;
                };
                j = j + 1u;
            };
        };
        i = i + 1u;
    };
};

func contextual(file:ClassFile, text:StrView, status:common.AssemblyStatus, code:ISize) {
    let result = asm.ClassAssembler.assemble_in(file, text, 0u, 64u);
    assert(result.status == status, code);
    assert((status == common.AssemblyStatus.Ok) == (result.bytes.len > 0u), code);
};

func check_contextual_rules(sample:Dsa[UByte], modern:Dsa[UByte]) {
    let file = ClassFile.parse(sample);
    contextual(file, "ldc #13"[..], common.AssemblyStatus.Ok, 420i);
    contextual(file, "ldc #14"[..], common.AssemblyStatus.Reference, 421i);
    contextual(file, "getfield #14"[..], common.AssemblyStatus.Ok, 422i);
    contextual(file, "getfield #32768"[..], common.AssemblyStatus.Reference, 423i);
    contextual(file, "jsr target=0"[..], common.AssemblyStatus.Version, 424i);
    contextual(file, "wide.ret 256"[..], common.AssemblyStatus.Version, 425i);
    contextual(file, "invokestatic #18"[..], common.AssemblyStatus.Ok, 426i);

    let reference = file.pool[18u];
    reference.tag = 11u;
    let descriptor = file.pool[file.pool[reference.name_and_type_index].descriptor_index];
    descriptor.utf8 = Str("(J[DLjava/lang/Object;)I");
    contextual(file, "invokeinterface #18, count=5"[..], common.AssemblyStatus.Ok, 427i);
    contextual(file, "invokeinterface #18, count=4"[..], common.AssemblyStatus.Reference, 428i);
    descriptor.utf8 = Str("()?");
    contextual(file, "invokeinterface #18, count=1"[..], common.AssemblyStatus.Reference, 429i);
    descriptor.utf8 = Str("(Lbad//name;)V");
    contextual(file, "invokeinterface #18, count=2"[..], common.AssemblyStatus.Reference, 430i);
    descriptor.utf8 = Str("(J[)I");
    contextual(file, "invokeinterface #18, count=4"[..], common.AssemblyStatus.Reference, 431i);
    descriptor.utf8 = Str("()Vx");
    contextual(file, "invokeinterface #18, count=1"[..], common.AssemblyStatus.Reference, 432i);

    let class_name = file.pool[file.pool[2u].name_index];
    class_name.utf8 = Str("[[I");
    contextual(file, "multianewarray #2, dimensions=2"[..], common.AssemblyStatus.Ok, 433i);
    contextual(file, "multianewarray #2, dimensions=3"[..], common.AssemblyStatus.Reference, 434i);
    contextual(file, "new #2"[..], common.AssemblyStatus.Reference, 435i);
    contextual(file, "anewarray #2"[..], common.AssemblyStatus.Ok, 436i);
    class_name.utf8 = Str("");
    contextual(file, "new #2"[..], common.AssemblyStatus.Reference, 437i);
    class_name.utf8 = Str("[Lmy//Class;");
    contextual(file, "multianewarray #2, dimensions=1"[..], common.AssemblyStatus.Reference, 438i);

    let other = ClassFile.parse(modern);
    contextual(other, "ldc #24"[..], common.AssemblyStatus.Reference, 439i);
    contextual(other, "ldc2_w #24"[..], common.AssemblyStatus.Reference, 440i);
    contextual(other, "ldc #20"[..], common.AssemblyStatus.Reference, 441i);
    contextual(other, "invokedynamic #23"[..], common.AssemblyStatus.Ok, 442i);

    let corrupted = copy_bytes(modern);
    corrupted[7u] = 50ub;
    assert(not ClassFile.parse(corrupted).valid, 443i);
    let legacy = copy_bytes(sample);
    legacy[7u] = 50ub;
    contextual(ClassFile.parse(legacy), "jsr target=0"[..], common.AssemblyStatus.Ok, 444i);
    legacy[7u] = 44ub;
    assert(not ClassFile.parse(legacy).valid, 445i);
    legacy[7u] = 61ub;
    legacy[5u] = 1ub;
    assert(not ClassFile.parse(legacy).valid, 446i);
};

func test_debug_metadata(full: Dsa[UByte], annotations: Dsa[UByte]) {
    let bytes = copy_bytes(full);
    let details = ClassDetails.parse(bytes);
    match ClassDebug.source_file(details) do {
        ClassSourceFile.Present(name) => { assert(name == Str("Full.java"), 450i); },
        _ => { assert(false, 451i); },
    };
    let file = details.file;
    let i = 0u;
    while i < file.methods.len and file.utf8_at(file.methods[i].name_index) != Str("work") do {
        i = i + 1u;
    };
    assert(i < file.methods.len, 452i);
    let debug = ClassDebug.method(details, i);
    assert(debug.valid and debug.has_code and debug.lines.len > 1u, 453i);
    let found_descriptor = false;
    let found_signature = false;
    let j = 0u;
    while j < debug.locals.len do {
        let local = debug.locals[j];
        if local.name == Str("local") then {
            assert(local.start_pc < local.end_pc and local.slot == 2u, 454i);
            match local.type do {
                ClassLocalType.Descriptor(value) => { found_descriptor = value == Str("Ljava/util/List;"); },
                ClassLocalType.Signature(value) => { found_signature = value == Str("Ljava/util/List<Ljava/lang/String;>;"); },
            };
        };
        j = j + 1u;
    };
    assert(found_descriptor and found_signature, 455i);

    let code_node = details.root.children[2].children[i].child("Code");
    let wide_local = code_node.children[4].child("LocalVariableTable").children[0].children;
    let original_type = wide_local[3].text; let original_slot = wide_local[4].value;
    wide_local[3].text = Str("J"); wide_local[4].value = code_node.children[1].value - 1u;
    assert(not ClassDebug.code_debug(code_node).valid, 458i);
    wide_local[3].text = original_type; wide_local[4].value = original_slot;
    let work = file.methods[i];
    let code = file.parse_code(work.attributes[file.member_attribute_index(work, "Code"[..])]);
    j = 0u;
    while j < code.attributes.len and file.utf8_at(code.attributes[j].name_index) != Str("LineNumberTable") do {
        j = j + 1u;
    };
    assert(j < code.attributes.len, 456i);
    let start_pc = code.attributes[j].data_offset + 2u;
    bytes[start_pc] = 0xFFub;
    bytes[start_pc + 1u] = 0xFFub;
    let malformed = ClassDebug.method(ClassDetails.parse(bytes), i);
    assert(not malformed.valid and malformed.has_code and malformed.lines.len == 0u, 457i);

    let no_code = ClassDebug.method(ClassDetails.parse(annotations), 0u);
    assert(no_code.valid and not no_code.has_code and no_code.lines.len == 0u
        and no_code.locals.len == 0u, 458i);
};

func main():USize {
    let raw = input.read_all();
    let reader = ByteReader.region(raw.data, 0u, raw.used, false);
    let sample = frame(reader);
    let modern = frame(reader);
    let full = frame(reader);
    let annotations = frame(reader);
    test_class_basic(sample);
    test_class_modern_and_errors(modern);
    test_class_instruction_edges();
    test_symbols(full, annotations, sample);
    check_class_attribute_edges(sample);
    check_class_details(sample);
    check_class_details(modern);
    check_class_details(full);
    check_class_details(annotations);
    test_debug_metadata(full, annotations);
    check_roundtrip(ClassFile.parse(sample));
    check_roundtrip(ClassFile.parse(modern));
    check_roundtrip(ClassFile.parse(full));
    check_roundtrip(ClassFile.parse(annotations));
    check_contextual_rules(sample, modern);
    while reader.remaining() > 0u and reader.valid() do {
        let bytes = frame(reader);
        check_class_details(bytes);
        check_roundtrip(ClassFile.parse(bytes));
    };
    assert(reader.valid() and reader.remaining() == 0u, 414i);
    write_str("Class structures, attributes, symbolic disassembly and javac fixture instruction round trips: OK
"[..]);
    0u
};
