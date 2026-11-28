import stream from "../xda/stream";
import dex_ns from "../xda/obj/dex/parser";
import reader from "../xda/obj/common/reader";
import word from "../xda/isa/common/word64";
import decoder from "../xda/xdis/dalvik";
import assembly from "../xda/xasm/dalvik";
import dalvik from "../xda/isa/dalvik/isa";
import common from "../xda/isa/common/instruction";
import { Mutf8 } from "../xda/obj/common/mutf8";
import { NUM_BYTE_OF_SIZE } from "builtins";
import { DexFile, dex_adler32 } from "../xda/obj/dex/parser";
import { ByteReader } from "../xda/obj/common/reader";
import { Word64 } from "../xda/isa/common/word64";
import { DexDisassembler, DexInstructionDecoder } from "../xda/xdis/dalvik";
func check(condition: Bool, code: USize) { assert(condition, code as ISize); }
func put_u4_le(bytes: Dsa[UByte], offset: USize, value: USize) {
    bytes[offset] = (value & 0xFFu) as UByte;
    bytes[offset + 1u] = ((value >> 8u) & 0xFFu) as UByte;
    bytes[offset + 2u] = ((value >> 16u) & 0xFFu) as UByte;
    bytes[offset + 3u] = ((value >> 24u) & 0xFFu) as UByte;
}

func put_u2_le(bytes: Dsa[UByte], offset: USize, value: USize) {
    bytes[offset] = (value & 0xFFu) as UByte;
    bytes[offset + 1u] = ((value >> 8u) & 0xFFu) as UByte;
}

func test_reader_edges() {
    let uleb = Dsa[UByte; 10]; let i = 0u;
    while i < 9u do { uleb[i] = 0xFFub; i = i + 1u; };
    uleb[9] = 1ub;
    let valid_u = ByteReader.little(uleb);
    check(valid_u.uleb64().equals(0xFFFFFFFFu, 0xFFFFFFFFu) and valid_u.valid(), 5u);
    uleb[9] = 2ub;
    let overflow_u = ByteReader.little(uleb); overflow_u.uleb64();
    check(not overflow_u.valid(), 6u);
    let sleb = Dsa[UByte; 10]; i = 0u;
    while i < 9u do { sleb[i] = 0x80ub; i = i + 1u; };
    sleb[9] = 0x7Fub;
    let valid_s = ByteReader.little(sleb);
    check(valid_s.sleb64().signed_text(64u) == Str("-9223372036854775808")
        and valid_s.valid(), 7u);
    sleb[9] = 1ub;
    let overflow_s = ByteReader.little(sleb); overflow_s.sleb64();
    check(not overflow_s.valid(), 8u);
    check(Word64.make(0xFFFFFFFFu, 0xFFFFFFFFu).unsigned_text()
        == Str("18446744073709551615"), 9u);
    check(Word64.make(0x80000000u, 1u).signed_text(64u)
        == Str("-9223372036854775807"), 10u);
    let narrow = Dsa[UByte; 5]; i = 0u;
    while i < 4u do { narrow[i] = 0x80ub; i = i + 1u; };
    narrow[4] = 0x78ub;
    let valid32 = ByteReader.little(narrow);
    check(valid32.sleb128() == -2147483647i - 1i and valid32.valid(), 11u);
    narrow[4] = 0x08ub;
    let invalid32 = ByteReader.little(narrow); invalid32.sleb128();
    check(not invalid32.valid(), 12u);
    narrow[4] = 0x10ub;
    let invalid_u32 = ByteReader.little(narrow); invalid_u32.uleb128();
    check(not invalid_u32.valid(), 13u);
    check(Word64.zero().unsigned_text() == Str("0")
        and Word64.make(0xFFFFFFFFu, 0xFFFFFFFFu).signed_text(64u) == Str("-1"), 187u);
    let short_leb = Dsa[UByte; 1]; short_leb[0] = 0x80ub;
    let truncated_leb = ByteReader.little(short_leb); truncated_leb.uleb64();
    check(not truncated_leb.valid(), 188u);
    uleb[9] = 0x81ub;
    let continued_leb = ByteReader.little(uleb); continued_leb.uleb64();
    check(not continued_leb.valid(), 189u);
    let raw = Dsa[UByte; 8];
    put_u4_le(raw, 0u, 0x89ABCDEFu); put_u4_le(raw, 4u, 0xFEDCBA98u);
    check(ByteReader.little(raw).u8().equals(0xFEDCBA98u, 0x89ABCDEFu), 14u);
    check(ByteReader.big(raw).u8().equals(0xEFCDAB89u, 0x98BADCFEu), 15u);
    let truncated = ByteReader.region(raw, 0u, 7u, true); truncated.u8();
    check(not truncated.valid(), 16u);
    let index_reader = ByteReader.little(raw);
    let index = index_reader.index(Word64.make(1u, 0u));
    check(if NUM_BYTE_OF_SIZE < 8u then { not index_reader.valid() }
        else { index_reader.valid() and index > 0xFFFFFFFFu }, 17u);
}

func test_dex(bytes:Dsa[UByte]) {
    let output = Dsa[UByte; 4096];
    let copy = 0u; while copy < bytes.len and copy < output.len do { output[copy] = bytes[copy]; copy = copy + 1u; };
    check(bytes.len == 424u, 132u);
    let dex = DexFile.parse(bytes);
    check(dex.valid and dex.checksum_valid and dex.version == Str("035")
        and dex.file_size == bytes.len and dex.header_size == 112u
        and dex.endian_tag == 0x12345678u, 133u);
    check(dex.strings.len == 5u and dex.types.len == 3u
        and dex.protos.len == 1u and dex.fields.len == 0u
        and dex.methods.len == 1u and dex.classes.len == 1u
        and dex.maps.len == 10u, 134u);
    check(dex.string_at(2u) == Str("main") and dex.type_name(0u) == Str("Lsample/Main;")
        and dex.type_name(2u) == Str("I") and dex.proto_text(0u) == Str("()I"), 135u);
    let definition = dex.classes[0];
    check(definition.class_idx == 0u and definition.superclass_idx == 1u
        and dex.type_name(definition.superclass_idx) == Str("Ljava/lang/Object;"), 136u);
    let data = dex.class_data(definition);
    check(data.valid and data.static_fields.len == 0u and data.instance_fields.len == 0u
        and data.direct_methods.len == 1u and data.virtual_methods.len == 0u
        and data.direct_methods[0].method_idx == 0u, 137u);
    let code = dex.parse_code(data.direct_methods[0].code_offset);
    check(code.valid and code.registers_size == 2u and code.ins_size == 0u
        and code.outs_size == 0u and code.tries_size == 1u
        and code.insns_size == 6u and code.tries.len == 1u
        and code.handlers.len == 1u and code.tries[0].start_addr == 0u
        and code.tries[0].insn_count == 5u and code.handlers[0].has_catch_all
        and code.handlers[0].catch_all_addr == 5u, 138u);
    let stream = DexInstructionDecoder.decode_code(dex, code);
    check(stream.valid and stream.instructions.len == 4u
        and stream.instructions[0].offset == 0u
        and stream.instructions[0].mnemonic == Str("const/16")
        and stream.instructions[0].operands == Str("v0, #42")
        and stream.instructions[1].offset == 2u
        and stream.instructions[1].operands == Str("v1, #1")
        and stream.instructions[2].mnemonic == Str("add-int")
        and stream.instructions[2].operands == Str("v0, v0, v1")
        and stream.instructions[3].mnemonic == Str("return"), 139u);
    let contextual = assembly.assemble_text_in(dex,code,"goto target=5"[..],0u);
    check(contextual.status == common.AssemblyStatus.Ok and contextual.bytes[1u] == 5ub,265u);
    check(assembly.assemble_text_in(dex,code,"goto target=4"[..],0u).bytes.len == 0u,266u);
    check(assembly.assemble_text_in(dex,code,"const-string v0, string@5"[..],0u).bytes.len == 0u,267u);
    check(assembly.assemble_text_in(dex,code,"return v2"[..],0u).bytes.len == 0u,268u);
    let string_offset = dex.strings[0u].data_offset;
    output[string_offset] = output[string_offset] + 1ub;
    put_u4_le(output,8u,dex_adler32(Str(output[..bytes.len]),12u,bytes.len));
    check(not DexFile.parse(Str(output[..bytes.len])).valid,269u);
    output[string_offset] = output[string_offset] - 1ub;
    put_u4_le(output,8u,dex_adler32(Str(output[..bytes.len]),12u,bytes.len));
    let listing = DexDisassembler.disassemble(dex);
    check(listing == Str("class Lsample/Main;\n  method main()I\n")
        + Str("    0: const/16 v0, #42\n    2: const/4 v1, #1\n")
        + Str("    3: add-int v0, v0, v1\n    5: return v0\n"), 140u);
    write_str(listing[..]);

    # The same structurally valid method is gated by the container version.
    let at = code.instructions_offset;
    let j = 0u;
    while j < 10u do { output[at + j] = 0ub; j = j + 1u; };
    output[at] = 0xfaub;
    put_u4_le(output,8u,dex_adler32(Str(output[..bytes.len]),12u,bytes.len));
    let old = DexFile.parse(Str(output[..bytes.len]));
    check(old.valid and not DexInstructionDecoder.decode_code(old,old.parse_code(code.offset)).valid,270u);
    output[6u] = 56ub;
    put_u4_le(output,8u,dex_adler32(Str(output[..bytes.len]),12u,bytes.len));
    let modern = DexFile.parse(Str(output[..bytes.len]));
    check(modern.valid and DexInstructionDecoder.decode_code(modern,modern.parse_code(code.offset)).valid,271u);
    j = 0u;
    while j < bytes.len do { output[j] = bytes[j]; j = j + 1u; };

    # 异常 handler 落入 add-int 的第二个 code unit 时格式仍完整，但指令层必须拒绝。
    let try_offset = code.instructions_offset + code.insns_size * 2u;
    let handlers_offset = try_offset + code.tries_size * 8u;
    output[handlers_offset + 2u] = 4ub;
    put_u4_le(output, 8u, dex_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    let bad_boundary = DexFile.parse(Str(output[..bytes.len]));
    let bad_boundary_data = bad_boundary.class_data(bad_boundary.classes[0]);
    let bad_boundary_code = bad_boundary.parse_code(
        bad_boundary_data.direct_methods[0].code_offset);
    check(bad_boundary.valid and bad_boundary_code.valid
        and not DexInstructionDecoder.decode_code(
            bad_boundary, bad_boundary_code).valid, 150u);
    output[handlers_offset + 2u] = 5ub;
    # handler_off 必须精确指向 handler 表中某个 encoded_catch_handler。
    output[try_offset + 6u] = 2ub;
    put_u4_le(output, 8u, dex_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    let bad_handler = DexFile.parse(Str(output[..bytes.len]));
    let bad_handler_data = bad_handler.class_data(bad_handler.classes[0]);
    check(not bad_handler.parse_code(
        bad_handler_data.direct_methods[0].code_offset).valid, 151u);
    output[try_offset + 6u] = 1ub;
    put_u4_le(output, 8u, dex_adler32(Str(output[..bytes.len]), 12u, bytes.len));

    # 截断、magic、checksum 和池表越界均须安全失败。
    check(not DexFile.parse(Str(output[..111u])).valid, 141u);
    output[0] = 0ub;
    check(not DexFile.parse(Str(output[..bytes.len])).valid, 142u);
    output[0] = c"d"; output[bytes.len - 1u] = output[bytes.len - 1u] + 1ub;
    check(not DexFile.parse(Str(output[..bytes.len])).checksum_valid, 143u);
    output[bytes.len - 1u] = output[bytes.len - 1u] - 1ub;
    put_u4_le(output, 60u, 0xFFFFFFF0u);
    put_u4_le(output, 8u, dex_adler32(Str(output[..bytes.len]), 12u, bytes.len));
    let bad_table = DexFile.parse(Str(output[..bytes.len]));
    check(not bad_table.valid, 144u);
}

func test_dex_instruction_edges() {
    # goto/16 目标以 16-bit code unit 为单位；落入自身 operand 必须失败。
    let branch = Dsa[UByte; 6];
    branch[0] = 0x29ub; put_u2_le(branch, 2u, 1u); branch[4] = 0x0Eub;
    check(not DexInstructionDecoder.decode(branch, 0u, 3u).valid, 145u);
    put_u2_le(branch, 2u, 2u);
    check(DexInstructionDecoder.decode(branch, 0u, 3u).valid, 146u);

    # packed-switch payload 必须 4-byte 对齐，case target 也必须是指令首 unit。
    let packed = Dsa[UByte; 20];
    packed[0] = 0x2Bub; put_u2_le(packed, 2u, 4u); put_u2_le(packed, 4u, 0u);
    packed[6] = 0x0Eub;
    put_u2_le(packed, 8u, 0x0100u); put_u2_le(packed, 10u, 1u);
    put_u4_le(packed, 12u, 0u); put_u4_le(packed, 16u, 3u);
    let packed_stream = DexInstructionDecoder.decode(packed, 0u, 10u);
    check(packed_stream.valid and packed_stream.instructions.len == 3u
        and packed_stream.instructions[2].mnemonic == Str("packed-switch-payload"), 147u);
    put_u4_le(packed, 16u, 1u);
    check(not DexInstructionDecoder.decode(packed, 0u, 10u).valid, 148u);

    let sparse = Dsa[UByte; 20];
    put_u2_le(sparse, 0u, 0x0200u); put_u2_le(sparse, 2u, 2u);
    put_u4_le(sparse, 4u, 1u); put_u4_le(sparse, 8u, 2u);
    check(DexInstructionDecoder.decode(sparse, 0u, 10u).valid, 152u);
    put_u4_le(sparse, 8u, 1u);
    check(not DexInstructionDecoder.decode(sparse, 0u, 10u).valid, 153u);

    let array_data = Dsa[UByte; 12];
    put_u2_le(array_data, 0u, 0x0300u); put_u2_le(array_data, 2u, 1u);
    put_u4_le(array_data, 4u, 3u);
    array_data[8] = 1ub; array_data[9] = 2ub; array_data[10] = 3ub;
    check(DexInstructionDecoder.decode(array_data, 0u, 6u).valid, 154u);
    put_u2_le(array_data, 2u, 3u);
    check(not DexInstructionDecoder.decode(array_data, 0u, 6u).valid, 155u);

    let wide = Dsa[UByte; 10]; wide[0] = 0x18ub;
    put_u2_le(wide, 8u, 0x8000u);
    let wide_stream = DexInstructionDecoder.decode(wide, 0u, 5u);
    let wide_expected = Str("v0, #-9223372036854775808");
    check(wide_stream.valid and wide_stream.instructions[0].operands
        == wide_expected, 156u);

    let high16 = Dsa[UByte; 4]; high16[0] = 0x19ub;
    put_u2_le(high16, 2u, 0x8000u);
    let high_stream = DexInstructionDecoder.decode(high16, 0u, 2u);
    check(high_stream.valid and high_stream.instructions[0].operands == wide_expected, 184u);
    high16[0] = 0x15ub;
    let high32 = DexInstructionDecoder.decode(high16, 0u, 2u);
    check(high32.valid and high32.instructions[0].operands == Str("v0, #-2147483648"), 185u);
    let modern = Dsa[UByte; 8]; modern[0] = 0xFAub;
    check(DexInstructionDecoder.decode(modern, 0u, 4u).valid, 157u);

    let reserved = Dsa[UByte; 2]; reserved[0] = 0xE3ub;
    check(not DexInstructionDecoder.decode(reserved, 0u, 1u).valid, 149u);
}

func test_assembly() {
    let args = assembly.operands();
    args.registers = Dsa[USize; 1u];
    args.registers[0u] = 3u;
    args.literal = Word64.make(0xffffffffu, 0xffffffffu);
    let small = assembly.encode_one(0x12u,args,0u,1u,35u);
    check(small.status == common.AssemblyStatus.Ok and small.bytes.len == 2u and
        small.bytes[0u] == 0x12ub and small.bytes[1u] == 0xf3ub, 201u);
    check(DexInstructionDecoder.decode_one(small.bytes,0u,1u,0u).operands == Str("v3, #-1"),202u);
    let invalid = DexInstructionDecoder.decode_one(small.bytes,2u,1u,0u);
    check(not invalid.valid and invalid.length == 0u,203u);
    args.registers[0u] = 16u;
    let overflow = assembly.encode_one(0x12u,args,0u,1u,35u);
    check(overflow.status == common.AssemblyStatus.Range and overflow.bytes.len == 0u,204u);
    args = assembly.operands();
    let gated = assembly.encode_one(0xfau,args,0u,4u,37u);
    check(gated.status == common.AssemblyStatus.Version and gated.bytes.len == 0u,205u);
    check(assembly.encode_one(0xfau,args,0u,4u,38u).status == common.AssemblyStatus.Ok,206u);
    args.registers = Dsa[USize; 1u];
    check(assembly.encode_one(0xfeu,args,0u,2u,38u).status == common.AssemblyStatus.Version,207u);
    check(assembly.encode_one(0xfeu,args,0u,2u,39u).status == common.AssemblyStatus.Ok,208u);
    args = assembly.operands();
    args.displacement = -2i;
    let branch = assembly.encode_one(0x29u,args,2u,4u,40u);
    check(branch.status == common.AssemblyStatus.Ok and branch.bytes[2u] == 254ub and branch.bytes[3u] == 255ub,209u);
    check(assembly.encode_one(0x29u,args,1u,3u,40u).status == common.AssemblyStatus.Range,210u);
}
func main():USize {
    let input = stream.read_all();
    let bytes = Dsa[UByte; input.used];
    let i = 0u;
    while i < input.used do { bytes[i] = input.data[i]; i = i + 1u; };
    test_reader_edges();
    check_mutf8();
    test_dex(bytes);
    test_dex_instruction_edges();
    test_assembly();
    let opcode = 0u;
    while opcode < 256u do {
        let info = dalvik.dex_opcode_info(opcode);
        if info.valid then { check(dalvik.dex_opcode_by_name(info.mnemonic[..]) == opcode, 269u); };
        opcode = opcode + 1u;
    };
    check(dalvik.dex_opcode_by_name("not-a-dex-opcode"[..]) == 256u, 270u);
    test_text_formats();
    test_payload_assembly();
    write_str("DEX parser, reader, decoder and assembler: OK\n");
    0u
};

func hex_digit(byte:UByte):USize {
    if byte <= 57ub then { (byte - 48ub) as USize } else { (byte - 87ub) as USize }
};
func golden(text:StrView, hex:StrView, code:USize) {
    let result = assembly.assemble_text(text,4u,100u,40u);
    check(result.status == common.AssemblyStatus.Ok and result.bytes.len * 2u == hex.len, code);
    let i = 0u;
    while i < result.bytes.len do {
        check((result.bytes[i] as USize) == hex_digit(hex[i * 2u]) * 16u + hex_digit(hex[i * 2u + 1u]),code);
        i = i + 1u;
    };
};
func test_text_formats() {
    golden("return-void"[..],"0e00"[..],220u);
    golden("move v1, v2"[..],"0121"[..],221u);
    golden("const/4 v3, #-1"[..],"12f3"[..],222u);
    golden("return v255"[..],"0fff"[..],223u);
    golden("goto target=6"[..],"2802"[..],224u);
    golden("goto/16 target=2"[..],"2900feff"[..],225u);
    golden("move/from16 v17, v4660"[..],"02113412"[..],226u);
    golden("if-eqz v5, target=12"[..],"38050800"[..],227u);
    golden("const/16 v6, #-32768"[..],"13060080"[..],228u);
    golden("const/high16 v7, #-2147483648"[..],"15070080"[..],229u);
    golden("const-wide/high16 v7, #-9223372036854775808"[..],"19070080"[..],230u);
    golden("const-string v2, string@4660"[..],"1a023412"[..],231u);
    golden("add-int v1, v2, v3"[..],"90010203"[..],232u);
    golden("add-int/lit8 v1, v2, #-128"[..],"d8010280"[..],233u);
    golden("if-eq v1, v2, target=2"[..],"3221feff"[..],234u);
    golden("add-int/lit16 v1, v2, #32767"[..],"d021ff7f"[..],235u);
    golden("iget v1, v2, field@255"[..],"5221ff00"[..],236u);
    golden("goto/32 target=4"[..],"2a0000000000"[..],237u);
    golden("move/16 v4660, v22136"[..],"030034127856"[..],238u);
    golden("const v2, #-2147483648"[..],"140200000080"[..],239u);
    golden("const v2, #0xffffffff"[..],"1402ffffffff"[..],260u);
    golden("const v2, #-1"[..],"1402ffffffff"[..],261u);
    golden("const-wide/32 v2, #-1"[..],"1702ffffffff"[..],262u);
    check(assembly.assemble_text("const v2, #0x100000000"[..],0u,3u,40u).bytes.len == 0u,263u);
    check(assembly.assemble_text("const-wide/32 v2, #0xffffffff"[..],0u,3u,40u).bytes.len == 0u,264u);
    golden("packed-switch v2, target=12"[..],"2b0208000000"[..],240u);
    golden("const-string/jumbo v1, string@4294967295"[..],"1b01ffffffff"[..],241u);
    golden("invoke-virtual {v1,v2,v3,v4,v5}, method@7"[..],"6e5507002143"[..],242u);
    golden("invoke-virtual/range {v256..v260}, method@7"[..],"740507000001"[..],243u);
    golden("invoke-polymorphic {v1,v2,v3,v4,v5}, method@7, proto@9"[..],"fa55070021430900"[..],244u);
    golden("invoke-polymorphic/range {v256..v260}, method@7, proto@9"[..],"fb05070000010900"[..],245u);
    golden("const-wide v1, #-9223372036854775808"[..],"18010000000000000080"[..],246u);
    check(assembly.assemble_text("const/4 v3, #18446744073709551616"[..],0u,1u,35u).bytes.len == 0u,247u);
    check(assembly.assemble_text("const-string v1, type@0"[..],0u,2u,35u).bytes.len == 0u,248u);
    check(assembly.assemble_text("goto/16 target=4"[..],4u,10u,35u).bytes.len == 0u,249u);
    check(assembly.assemble_text("packed-switch v1, target=5"[..],0u,10u,35u).bytes.len == 0u,250u);
    check(assembly.assemble_text("invoke-virtual {v1,}, method@0"[..],0u,3u,35u).bytes.len == 0u,251u);
};
func test_payload_assembly() {
    let targets = Dsa[ISize; 1u]; targets[0u] = 3i;
    let packed = assembly.assemble_payload(assembly.Payload.PackedSwitch(-1i,targets),0u,0u,6u);
    check(packed.status == common.AssemblyStatus.Ok and packed.bytes.len == 12u
        and packed.bytes[1u] == 1ub and packed.bytes[4u] == 255ub and packed.bytes[8u] == 3ub,252u);
    let packed_item = DexInstructionDecoder.decode_one(packed.bytes,0u,6u,0u);
    check(packed_item.valid and packed_item.operands == Str("size=1, -1:3"),253u);
    let keys = Dsa[ISize; 1u]; keys[0u] = 99i;
    let sparse = assembly.assemble_payload(assembly.Payload.SparseSwitch(keys,targets),0u,0u,6u);
    check(sparse.status == common.AssemblyStatus.Ok and sparse.bytes[1u] == 2ub
        and sparse.bytes[4u] == 99ub and sparse.bytes[8u] == 3ub,254u);
    let sparse_item = DexInstructionDecoder.decode_one(sparse.bytes,0u,6u,0u);
    check(sparse_item.valid and sparse_item.operands == Str("size=1, 99:3"),255u);
    let source = Dsa[UByte; 3u]; source[0u] = 255ub; source[1u] = 2ub; source[2u] = 3ub;
    let payload = assembly.Payload.ArrayData(1u,source);
    let array = assembly.assemble_payload(payload,0u,0u,6u);
    check(array.status == common.AssemblyStatus.Ok and array.bytes.len == 12u
        and array.bytes[1u] == 3ub and array.bytes[10u] == 3ub and array.bytes[11u] == 0ub,256u);
    let array_item = DexInstructionDecoder.decode_one(array.bytes,0u,6u,0u);
    check(array_item.valid and array_item.operands == Str("width=1, size=3, -1, 2, 3"),257u);
    check(assembly.assemble_payload(payload,1u,0u,7u).bytes.len == 0u,258u);
    check(assembly.assemble_payload(assembly.Payload.ArrayData(2u,source),0u,0u,6u).bytes.len == 0u,259u);
};
func check_mutf8() {
    let encoded = Dsa[UByte; 8];
    encoded[0] = 0xC0ub; encoded[1] = 0x80ub;
    encoded[2] = 0xEDub; encoded[3] = 0xA0ub; encoded[4] = 0xBDub;
    encoded[5] = 0xEDub; encoded[6] = 0xB8ub; encoded[7] = 0x80ub;
    let value = Mutf8.decode(encoded);
    assert(value.valid and value.units == 3u and value.text.len == 5u, 203i);
    encoded[0] = 0xC1ub;
    assert(not Mutf8.decode(encoded).valid, 204i);
}

