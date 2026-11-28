import stream from "../xda/stream";
import asm from "../xda/xasm/ark";
import isa from "../xda/isa/ark/isa";
import abc from "../xda/xdis/ark";
import diag from "../xda/isa/common/diagnostic";
import common from "../xda/isa/common/instruction";
import reader from "../xda/obj/common/reader";

func same(left:Dsa[UByte], right:Dsa[UByte]):Bool {
    if left.len != right.len then { return false; };
    let i = 0u;
    while i < left.len do {
        if left[i] != right[i] then { return false; };
        i = i + 1u;
    };
    true
};

func read_bytes(r:reader.ByteReader, length:USize):Dsa[UByte] {
    let output = Dsa[UByte; length];
    let i = 0u;
    while i < length do { output[i] = r.u1() as UByte; i = i + 1u; };
    output
};

func row(r:reader.ByteReader, index:USize):USize {
    let pc = r.u1(); let exact = r.u1(); let shortest = r.u1();
    let opcode_size = r.u1(); let mnemonic_len = r.u1(); let operand_len = r.u1();
    let expected = read_bytes(r, exact);
    let canonical = read_bytes(r, shortest);
    let mnemonic = r.utf8(mnemonic_len);
    let operands = r.utf8(operand_len);
    assert(r.valid(), 1i);
    let opcode = if opcode_size == 2u then { (expected[0u] as USize) * 256u + (expected[1u] as USize) }
        else { expected[0u] as USize };
    let data = Dsa[UByte; pc + exact];
    let i = 0u;
    while i < exact do { data[pc + i] = expected[i]; i = i + 1u; };
    let item = abc.AbcInstructionDecoder.decode_one(data, 0u, data.len, pc);
    let code = (index * 10u) as ISize;
    assert(item.valid and item.opcode == opcode and item.length == exact, code + 1i);
    assert(item.mnemonic == mnemonic and item.operands == operands, code + 2i);
    let info = isa.abc_opcode_info(opcode >> 8u, opcode & 255u);
    assert(info.valid and (info.form as USize) == opcode, code + 3i);
    let version = isa.abc_isa_version();
    match abc.AbcInstructionDecoder.operand_values(data, 0u, data.len, pc) do {
        diag.OperandDecodeResult.Decoded(values) => {
            let result = asm.AbcInstructionAssembler.encode(version, info.form, values, pc);
            assert(result.status == common.AssemblyStatus.Ok and same(result.bytes, expected), code + 4i);
        },
        _ => { assert(false, code + 5i); },
    };
    let source = if operands.len != 0u then { mnemonic + Str(" ") + operands } else { mnemonic };
    let result = asm.AbcInstructionAssembler.assemble_one(version, source[..], pc);
    assert(result.status == common.AssemblyStatus.Ok and same(result.bytes, canonical), code + 6i);
    i = 0u;
    while i < exact do {
        let bad = abc.AbcInstructionDecoder.decode_one(data, 0u, pc + i, pc);
        assert(not bad.valid and bad.length == 0u, code + 7i);
        i = i + 1u;
    };
    exact
};

func main() {
    let input = stream.read_all();
    let r = reader.ByteReader.region(input.data, 0u, input.used, true);
    let index = 0u; let truncated = 0u;
    while r.remaining() != 0u do {
        truncated = truncated + row(r, index);
        index = index + 1u;
    };
    assert(index == 664u, 2i);
    write_str("ABC official ISA goldens passed for 664 cases across all 332 forms\n");
    write_str((Str("ABC truncated cases rejected: ") + common.dis_u2s(truncated) + Str("\n"))[..]);
};
