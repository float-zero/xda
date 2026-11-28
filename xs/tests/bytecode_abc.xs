# ABC regression assertions migrated from xre at 2e83ffc34343b130d6a57162a870d118c866d9b4.
import stream_input from "../xda/stream";
import abc_format from "../xda/obj/abc/parser";
import details_ns from "../xda/obj/abc/details";
import dis from "../xda/xdis/ark";
import diagnostic_ns from "../xda/isa/common/diagnostic";
import operand_ns from "../xda/isa/common/operand";
import asm from "../xda/xasm/ark";
import common from "../xda/isa/common/instruction";
import isa from "../xda/isa/ark/isa";
import { AbcFile, abc_adler32 } from "../xda/obj/abc/parser";
import { AbcDetails } from "../xda/obj/abc/details";
import { AbcInstructionDecoder, AbcDisassembler } from "../xda/xdis/ark";
import { DecodeDiagnostic, DecodeProblem, MethodDecodeResult, OperandDecodeResult } from "../xda/isa/common/diagnostic";
import { Operand, ReferenceKind, ReferenceResult } from "../xda/isa/common/operand";

func check(condition: Bool, code: USize) { assert(condition, code as ISize); }

func test_abc(output:Dsa[UByte]) {
    let bytes = Str(output[..]);
    let abc = AbcFile.parse(bytes);
    check(abc.valid and abc.checksum_valid and abc.file_size == bytes.len, 102u);
    check(abc.version0 == 12u and abc.version1 == 0u
        and abc.version2 == 6u and abc.version3 == 0u, 103u);
    check(abc.file_type() == 0u and abc.classes.len == 2u
        and abc.line_programs.len == 1u and abc.literal_arrays.len == 1u, 104u);
    check(abc.indexes.len == 1u and abc.indexes[0].class_index_size == 2u
        and abc.indexes[0].method_index_size == 1u
        and abc.indexes[0].field_index_size == 1u
        and abc.indexes[0].proto_index_size == 1u, 105u);
    let cls = abc.class_info(abc.classes[0]);
    let foreign = abc.class_info(abc.classes[1]);
    check(cls.valid and not cls.foreign and cls.name == Str("Lsample/Main;"), 106u);
    check(cls.ascii and cls.utf16_length == 13u and cls.access_flags == 1u
        and cls.field_count == 0u and cls.method_count == 1u, 107u);
    check(cls.super_class_offset == abc.classes[1], 108u);
    check(foreign.valid and foreign.foreign
        and foreign.name == Str("Lstd/core/Object;"), 109u);
    check(abc.region_index_for(abc.classes[0]) == 0u
        and abc.resolve_class(0u, 0u) == abc.classes[0]
        and abc.resolve_class(0u, 1u) == abc.classes[1], 110u);
    check(abc.resolve_method(0u, 0u) > 60u
        and abc.resolve_field(0u, 0u) > 60u
        and abc.resolve_proto(0u, 0u) > 60u, 111u);
    let body = abc.class_body(cls.offset);
    check(body.valid and body.methods.len == 1u and body.methods[0].valid
        and body.methods[0].name == Str("main"), 115u);
    let code = abc.parse_code(body.methods[0].code_offset);
    check(code.valid and code.num_vregs == 3u and code.num_args == 0u
        and code.code_size == 14u and code.tries_size == 1u
        and code.tries.len == 1u, 116u);
    check(code.tries[0].start_pc == 0u and code.tries[0].length == 5u
        and code.tries[0].catches.len == 1u
        and code.tries[0].catches[0].type_index == 0u
        and code.tries[0].catches[0].handler_pc == 13u
        and code.tries[0].catches[0].code_size == 1u, 125u);
    match AbcInstructionDecoder.inspect_method(abc, body.methods[0]) do {
        MethodDecodeResult.Failed(error) => {
            match error.problem do { DecodeProblem.UnsupportedVersion => { }, _ => { assert(false, 128i); }, };
        }, _ => { assert(false, 129i); },
    };
    check(not AbcInstructionDecoder.decode_code(abc, code).valid, 130u);
    # The legacy fixture retains its original header. A test-only copy exercises
    # the version-24 instruction stream and exception boundaries.
    output[12u] = 24ub; output[14u] = 0ub;
    put_u4_le(output, 8u, abc_adler32(Str(output[..]), 12u, output.len));
    let current = AbcFile.parse(Str(output[..]));
    check(current.valid and current.checksum_valid, 131u);
    let stream = AbcInstructionDecoder.decode_code(current, code);
    check(stream.valid and stream.instructions.len == 5u, 117u);
    check(stream.instructions[0].mnemonic == Str("ldai")
        and stream.instructions[0].operands == Str("imm=42")
        and stream.instructions[3].mnemonic == Str("wide.newlexenv")
        and stream.instructions[3].operands == Str("imm=300")
        and stream.instructions[4].mnemonic == Str("return"), 118u);
    let listing = AbcDisassembler.disassemble(current);
    check(listing == Str("record Lsample/Main;\n  function main\n")
        + Str("    0: ldai imm=42\n    5: sta v2\n    7: lda v2\n")
        + Str("    9: wide.newlexenv imm=300\n    13: return\n"), 119u);
    write_str(listing[..]);

    # 范围合法但落在 wide.newlexenv operand 上的 handler 必须由指令层拒绝。
    let handler_offset = code.instructions_offset + code.code_size + 4u;
    output[handler_offset] = 12ub;
    put_u4_le(output, 8u, abc_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    let bad_control = AbcFile.parse(Str(output[..bytes.len]));
    let bad_control_class = bad_control.class_info(bad_control.classes[0]);
    let bad_control_body = bad_control.class_body(bad_control_class.offset);
    let bad_control_code = bad_control.parse_code(bad_control_body.methods[0].code_offset);
    check(bad_control_code.valid
        and not AbcInstructionDecoder.decode_code(
            bad_control, bad_control_code).valid, 126u);
    # handler_pc == code_size 是格式层越界。
    output[handler_offset] = 14ub;
    put_u4_le(output, 8u, abc_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    let bad_handler = AbcFile.parse(Str(output[..bytes.len]));
    let bad_handler_class = bad_handler.class_info(bad_handler.classes[0]);
    let bad_handler_body = bad_handler.class_body(bad_handler_class.offset);
    check(not bad_handler.parse_code(
        bad_handler_body.methods[0].code_offset).valid, 127u);
    output[handler_offset] = 13ub;
    put_u4_le(output, 8u, abc_adler32(Str(output[..bytes.len]), 12u, bytes.len));

    # A try range ending inside the five-byte ldai is structurally readable,
    # but cannot delimit a sequence of complete instructions.
    let try_size_offset = code.instructions_offset + code.code_size + 1u;
    output[try_size_offset] = 1ub;
    put_u4_le(output, 8u, abc_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    let partial_try = AbcFile.parse(Str(output[..bytes.len]));
    let partial_code = partial_try.parse_code(body.methods[0].code_offset);
    check(partial_code.valid and not AbcInstructionDecoder.decode_code(partial_try, partial_code).valid, 310u);
    output[try_size_offset] = 5ub;
    # The SDK emits paired absent-table sentinels. A half-pair remains invalid.
    let field_count_at = current.index_section_offset + 24u;
    put_u4_le(output, field_count_at, 0xffffffffu);
    put_u4_le(output, 8u, abc_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    check(not AbcFile.parse(Str(output[..bytes.len])).valid, 311u);
    put_u4_le(output, field_count_at + 4u, 0xffffffffu);
    put_u4_le(output, 8u, abc_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    let omitted = AbcFile.parse(Str(output[..bytes.len]));
    check(omitted.valid and omitted.indexes[0].field_index_size == 0u, 312u);

    # 截断、校验和损坏，以及“校验和正确但索引越界”的结构错误。
    check(not AbcFile.parse(Str(output[..59u])).valid, 112u);
    output[bytes.len - 1u] = output[bytes.len - 1u] + 1ub;
    check(not AbcFile.parse(Str(output[..bytes.len])).checksum_valid, 113u);
    output[bytes.len - 1u] = output[bytes.len - 1u] - 1ub;
    put_u4_le(output, 32u, 0xFFFFFFF0u);
    let changed_abc = Str(output[..bytes.len]);
    let checksum = abc_adler32(changed_abc, 12u, changed_abc.len);
    put_u4_le(output, 8u, checksum);
    let bad_index = AbcFile.parse(Str(output[..bytes.len]));
    check(bad_index.checksum_valid and not bad_index.valid, 114u);
}

func test_abc_instruction_edges() {
    let wide = Dsa[UByte; 9]; wide[0] = 0x63ub;
    put_u4_le(wide, 1u, 0x89ABCDEFu); put_u4_le(wide, 5u, 0xFEDCBA98u);
    let wide_stream = AbcInstructionDecoder.decode(wide, 0u, wide.len);
    check(wide_stream.valid and wide_stream.instructions[0].operands
        == Str("imm=18364758544817573359"), 182u);
    let six = Dsa[UByte; 8]; six[0] = 0xE0ub;
    six[1] = 1ub; six[2] = 2ub; six[4] = 3ub;
    six[5] = 4ub; six[6] = 5ub; six[7] = 6ub;
    let six_stream = AbcInstructionDecoder.decode(six, 0u, six.len);
    check(six_stream.valid and six_stream.instructions[0].operands
        == Str("imm=1, string_id=2, v3, v4, v5, v6"), 183u);
    # 8-bit branch offset和 4-bit packed register encoding。
    let branch = Dsa[UByte; 3];
    branch[0] = 0x4Dub; branch[1] = 2ub; branch[2] = 0x65ub;
    let branch_stream = AbcInstructionDecoder.decode(branch, 0u, branch.len);
    check(branch_stream.valid and branch_stream.instructions.len == 2u
        and branch_stream.instructions[0].mnemonic == Str("jmp")
        and branch_stream.instructions[0].operands == Str("imm=2, target=2"), 120u);
    let packed = Dsa[UByte; 2]; packed[0] = 0x44ub; packed[1] = 0x32ub;
    let packed_stream = AbcInstructionDecoder.decode(packed, 0u, packed.len);
    check(packed_stream.valid and packed_stream.instructions.len == 1u
        and packed_stream.instructions[0].mnemonic == Str("mov")
        and packed_stream.instructions[0].operands == Str("v2, v3"), 121u);
    let invalid = Dsa[UByte; 1]; invalid[0] = 0xFFub;
    check(not AbcInstructionDecoder.decode(invalid, 0u, invalid.len).valid, 122u);
    invalid[0] = 0xFDub;
    check(not AbcInstructionDecoder.decode(invalid, 0u, invalid.len).valid, 123u);

    # target=1 落在 jmp 自身的 immediate 上，不能视为有效指令边界。
    branch[1] = 1ub;
    check(not AbcInstructionDecoder.decode(branch, 0u, branch.len).valid, 124u);
}

func check_abc_extended(bytes: Dsa[UByte]) {
    let full = AbcDetails.parse(bytes); assert(full.valid, 240i);
    let cls = full.classes.children[0]; let field = cls.child("fields").children[0];
    assert(field.text == Str("answer") and field.children[4].children[0].children[0].text == Str("-42"), 241i);
    let method = cls.child("methods").children[0]; assert(method.text == Str("work"), 242i);
    let code = AbcDetails.code(full.file, method.children[4].children[0].children[0].value);
    assert(code.valid and code.child("instructions").length == 1u, 243i);
    let debug = AbcDetails.debug_info(full.file, method.children[4].children[1].children[0].value);
    assert(debug.valid and debug.child("line_start").value == 10u, 244i);
    let line = AbcDetails.line_program(full.file, debug);
    assert(line.valid and line.children.len == 6u and line.children[2].children[0].text == Str("-1"), 245i);
    let annotation = AbcDetails.annotation(full.file, cls.children[3].children[2].children[0].value);
    assert(annotation.valid and annotation.children[1].children[0].text == Str("value"), 246i);
    let parameters = AbcDetails.parameter_annotations(full.file, annotation.offset + annotation.length);
    assert(parameters.valid and parameters.children.len == 1u
        and parameters.children[0].children[0].children[0].valid, 252i);
    let handle = AbcDetails.method_handle(full.file, parameters.offset + parameters.length);
    assert(handle.valid and handle.children[0].value == 4u
        and handle.children[1].value == method.offset, 253i);
    let proto = AbcDetails.proto(full.file, full.file.resolve_proto(0u, 0u));
    assert(proto.valid and proto.child("types").children.len == 2u and proto.child("reference_types").children[0].value == 2u, 247i);
    assert(full.literals.children[0].children[1].children[0].wide.equals(0x400921FBu, 0x54442D18u), 248i);
    assert(full.literals.children[1].children[0].children[0].children[1].wide.equals(0xFFFFFFFFu, 0xFFFFFFFFu), 249i);
    assert(not AbcDetails.proto(full.file, full.file.bytes.len - 1u).valid, 250i);
    assert(not AbcDetails.value(full.file, full.file.bytes.len - 1u, 8u).valid, 251i);
}
func contains(text: Str, part: Str): Bool {
    let i = 0u;
    while i <= text.len and part.len <= text.len - i do {
        if Str(text[i..i + part.len]) == part then { return true; } else { }; i = i + 1u;
    }; false
}
func test_abc_symbols(bytes:Dsa[UByte]) {
    let abc = AbcFile.parse(bytes); assert(abc.valid, 312i);
    let am = abc.class_body(abc.classes[0]).methods[0];
    let stream = AbcInstructionDecoder.decode_method(abc, am);
    assert(stream.valid and stream.instructions.len == 4u, 313i);
    assert(contains(stream.instructions[0].operands, Str("hello ")), 314i);
    assert(contains(stream.instructions[0].operands, Str("\\x0a")), 315i);
    assert(contains(stream.instructions[1].operands, Str(".work")), 316i);
    assert(contains(stream.instructions[2].operands, Str("entries=3")), 317i);
    let ac = abc.parse_code(am.code_offset);
    match AbcInstructionDecoder.operand_values(abc.bytes, ac.instructions_offset, ac.code_size, 0u) do {
        OperandDecodeResult.Decoded(values) => {
            assert(values.len == 1u, 330i);
            match values[0] do {
                Operand.Reference(kind, index) => { assert(kind == ReferenceKind.String and index == 1u, 331i); },
                _ => { assert(false, 332i); },
            };
        }, _ => { assert(false, 333i); },
    };
    match AbcInstructionDecoder.operand_values(abc.bytes, ac.instructions_offset, 1u, 0u) do {
        OperandDecodeResult.Invalid => { }, _ => { assert(false, 334i); },
    };
    match AbcDisassembler.reference(abc, abc.region_index_for(am.offset), 1u, ReferenceKind.String) do {
        ReferenceResult.Resolved(symbol) => { assert(symbol.kind == ReferenceKind.String and symbol.index == 1u, 318i); },
        _ => { assert(false, 319i); },
    };
    abc.bytes[ac.instructions_offset + 1u] = 0xFFub;
    assert(not AbcInstructionDecoder.decode_method(abc, am).valid, 320i);
    match AbcInstructionDecoder.inspect_method(abc, am) do {
        MethodDecodeResult.Failed(error) => {
            assert(DecodeDiagnostic.text(error) == Str("invalid code at pc=0: string_id #255 invalid index"), 335i);
        }, _ => { assert(false, 336i); },
    };
    assert(contains(AbcDisassembler.disassemble(abc), Str("string_id #255 invalid index")), 337i);
    abc.bytes[ac.instructions_offset] = 0xFFub;
    match AbcInstructionDecoder.inspect_method(abc, am) do {
        MethodDecodeResult.Failed(error) => {
            match error.problem do { DecodeProblem.MalformedCode => { }, _ => { assert(false, 338i); }, };
        }, _ => { assert(false, 339i); },
    };
    am.code_offset = 0u;
    match AbcInstructionDecoder.inspect_method(abc, am) do {
        MethodDecodeResult.NoCode => { }, _ => { assert(false, 340i); },
    };
}

func put_u4_le(output:Dsa[UByte], offset:USize, value:USize) {
    let i = 0u;
    while i < 4u do { output[offset + i] = ((value >> (i * 8u)) & 255u) as UByte; i = i + 1u; };
};

func fixture(input:Dsa[UByte], offset:USize, length:USize):Dsa[UByte] {
    let output = Dsa[UByte; length];
    let i = 0u;
    while i < length do { output[i] = input[offset + i]; i = i + 1u; };
    output
};

func test_assembler() {
    let version = isa.abc_isa_version();
    let mov = asm.AbcInstructionAssembler.assemble_one(version, "mov v5, v14", 0u);
    assert(mov.status == common.AssemblyStatus.Ok and mov.bytes.len == 2u
        and mov.bytes[0u] == 0x44ub and mov.bytes[1u] == 0xE5ub, 400i);
    let wide = asm.AbcInstructionAssembler.assemble_one(version, "mov v16, v255", 0u);
    assert(wide.status == common.AssemblyStatus.Ok and wide.bytes.len == 3u
        and wide.bytes[0u] == 0x45ub and wide.bytes[1u] == 16ub and wide.bytes[2u] == 255ub, 401i);
    let too_wide = asm.AbcInstructionAssembler.assemble_one(version, "mov v65536, v0", 0u);
    assert(too_wide.status == common.AssemblyStatus.Range and too_wide.bytes.len == 0u, 402i);
    let flo = asm.AbcInstructionAssembler.assemble_one(version, "fldai imm=18364758544817573359", 0u);
    assert(flo.status == common.AssemblyStatus.Ok and flo.bytes.len == 9u
        and flo.bytes[0u] == 0x63ub and flo.bytes[1u] == 0xEFub and flo.bytes[8u] == 0xFEub, 403i);
    let huge = asm.AbcInstructionAssembler.assemble_one(version, "fldai imm=18446744073709551616", 0u);
    assert(huge.status == common.AssemblyStatus.Range and huge.bytes.len == 0u, 404i);
    let back = asm.AbcInstructionAssembler.assemble_one(version, "jmp imm=-128, target=0", 128u);
    assert(back.status == common.AssemblyStatus.Ok and back.bytes.len == 2u
        and back.bytes[0u] == 0x4Dub and back.bytes[1u] == 0x80ub, 405i);
    let under = asm.AbcInstructionAssembler.assemble_one(version, "jmp -1", 0u);
    assert(under.status == common.AssemblyStatus.Range and under.bytes.len == 0u, 406i);
    let wrong_target = asm.AbcInstructionAssembler.assemble_one(version, "jmp -1, target=1", 1u);
    assert(wrong_target.status == common.AssemblyStatus.Operand and wrong_target.bytes.len == 0u, 407i);
    let wrong_id = asm.AbcInstructionAssembler.assemble_one(version, "lda.str method_id=1", 0u);
    assert(wrong_id.status == common.AssemblyStatus.Reference and wrong_id.bytes.len == 0u, 408i);
    let legacy = isa.AbcVersion { major = 12u, minor = 0u, patch = 6u, build = 0u };
    let version_error = asm.AbcInstructionAssembler.assemble_one(legacy, "mov v5, v14", 0u);
    assert(version_error.status == common.AssemblyStatus.Version and version_error.bytes.len == 0u, 409i);
    let invalid = asm.AbcInstructionAssembler.assemble_one(version, "mov v5,", 0u);
    assert(invalid.status == common.AssemblyStatus.Syntax and invalid.bytes.len == 0u and mov.bytes[1u] == 0xE5ub, 410i);
    let values = Dsa[Operand; 2u];
    values[0u] = Operand.Register(5u); values[1u] = Operand.Register(14u);
    let explicit = asm.AbcInstructionAssembler.encode(version, isa.AbcForm.mov_008F, values, 0u);
    assert(explicit.status == common.AssemblyStatus.Ok and explicit.bytes.len == 5u
        and explicit.bytes[0u] == 0x8Fub and explicit.bytes[1u] == 5ub and explicit.bytes[3u] == 14ub, 411i);
    values[0u] = Operand.Register(16u);
    let packed_error = asm.AbcInstructionAssembler.encode(version, isa.AbcForm.mov_0044, values, 0u);
    assert(packed_error.status == common.AssemblyStatus.Range and packed_error.bytes.len == 0u, 412i);
    # The generated row validates both operands before writing either nibble.
    values[0u] = Operand.Register(5u); values[1u] = Operand.Register(16u);
    let second_nibble_error = asm.AbcInstructionAssembler.encode(version, isa.AbcForm.mov_0044, values, 0u);
    assert(second_nibble_error.status == common.AssemblyStatus.Range and second_nibble_error.bytes.len == 0u
        and mov.bytes[1u] == 0xE5ub, 413i);
};

func main() {
    let input = stream_input.read_all();
    assert(input.used == 1018u, 1i);
    test_abc(fixture(input.data, 0u, 244u));
    check_abc_extended(fixture(input.data, 244u, 365u));
    test_abc_symbols(fixture(input.data, 609u, 409u));
    test_abc_instruction_edges();
    test_assembler();
    write_str("ABC container, details, symbolic disassembly and assembly regressions OK\n");
};
