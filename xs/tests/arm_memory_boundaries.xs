import api from "../xda/api";
import target from "../xda/core/target";
import op from "../xda/core/operand";

func check_zero(inst:api.Mc, subtract:Bool) {
    assert(not inst.is_imm(1u) and not inst.is_reg(1u), 1044);
    match inst.operands[1u] do {
        op.Value.ArmMemory(m) => {
            match m.displacement do {
                op.ArmDisplacement.Add(value) => { assert(not subtract and value.bits == 0u64, 1045); },
                op.ArmDisplacement.Subtract(value) => { assert(subtract and value.bits == 0u64, 1046); },
            };
        },
        _ => { assert(false, 1047); },
    };
};

func run():USize {
    let a32 = api.Context.create(target.armv7());
    let thumb = api.Context.create(target.thumbv7());
    # SDK LLVM 15.0.4, armv7-none-eabi: ldr r0, [r1, #-0] = e5110000.
    let bytes = Dsa[UByte; 4u];
    bytes[0u] = 0ub;
    bytes[1u] = 0ub;
    bytes[2u] = 17ub;
    bytes[3u] = 229ub;
    let decoded = a32.decode_one(bytes, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, 1020);
    check_zero(decoded.inst, true);
    let text = a32.format(decoded.inst, 0u64);
    assert(text[..] == "ldr r0, [r1, #-0]"[..], 1021);
    let encoded = a32.assemble_one(text[..], 0u64);
    assert(encoded.status == target.OK and encoded.used == 4u, 1022);
    let i = 0u;
    while i < bytes.len do { assert(encoded.data[i] == bytes[i], 1023); i = i + 1u; };
    # SDK LLVM e5910000 uses Add(0) and omits the displacement in canonical text.
    bytes[2u] = 145ub;
    let positive_zero = a32.decode_one(bytes, 0u, 0u64);
    assert(positive_zero.status == target.OK and positive_zero.consumed == 4u, 1048);
    check_zero(positive_zero.inst, false);
    assert(a32.format(positive_zero.inst, 0u64)[..] == "ldr r0, [r1]"[..], 1049);
    let positive_encoded = a32.assemble_one("ldr r0, [r1, #0]"[..], 0u64);
    assert(positive_encoded.status == target.OK and positive_encoded.used == 4u, 1050);
    i = 0u;
    while i < bytes.len do { assert(positive_encoded.data[i] == bytes[i], 1051); i = i + 1u; };
    check_zero(decoded.inst, true);
    let past_a32_range = a32.assemble_one("ldr r0, [r1, #-4096]"[..], 0u64);
    assert(past_a32_range.status == target.RANGE_ERROR and past_a32_range.used == 0u, 1024);
    let past_thumb_range = thumb.assemble_one("ldr.w r0, [r1, #4096]"[..], 0u64);
    assert(past_thumb_range.status == target.RANGE_ERROR and past_thumb_range.used == 0u, 1025);
    let bad_base = thumb.assemble_one("str.w r0, [pc, #4]"[..], 0u64);
    assert(bad_base.status == target.OPERAND_ERROR and bad_base.used == 0u and bad_base.data.len == 0u, 1026);
    # LLVM 17 assembles these bytes but rejects the Thumb PC-based store on decode.
    let invalid_store = Dsa[UByte; 4u];
    invalid_store[0u] = 207ub;
    invalid_store[1u] = 248ub;
    invalid_store[2u] = 4ub;
    invalid_store[3u] = 0ub;
    let rejected_store = thumb.decode_one(invalid_store, 0u, 0u64);
    assert(rejected_store.status == target.INVALID and rejected_store.consumed == 0u and
        rejected_store.inst.opcode.is_unknown() and rejected_store.inst.used == 0u, 1036);
    let bad_byte_base = thumb.assemble_one("strb.w r0, [pc, #4]"[..], 0u64);
    assert(bad_byte_base.status == target.OPERAND_ERROR and bad_byte_base.used == 0u and bad_byte_base.data.len == 0u, 1030);
    let bad_halfword_base = thumb.assemble_one("strh.w r0, [pc, #4096]"[..], 0u64);
    assert(bad_halfword_base.status == target.OPERAND_ERROR and bad_halfword_base.used == 0u and bad_halfword_base.data.len == 0u, 1031);
    # The ordinary store and PC-relative load retain their LLVM 17 encodings.
    let thumb_store = thumb.assemble_one("str.w r0, [r1, #4]"[..], 0u64);
    assert(thumb_store.status == target.OK and thumb_store.used == 4u, 1032);
    assert(thumb_store.data[0u] == 193ub and thumb_store.data[1u] == 248ub and
        thumb_store.data[2u] == 4ub and thumb_store.data[3u] == 0ub, 1033);
    let thumb_literal = thumb.assemble_one("ldr.w r0, [pc, #4]"[..], 0u64);
    assert(thumb_literal.status == target.OK and thumb_literal.used == 4u, 1034);
    assert(thumb_literal.data[0u] == 223ub and thumb_literal.data[1u] == 248ub and
        thumb_literal.data[2u] == 4ub and thumb_literal.data[3u] == 0ub, 1035);
    let unknown_register = a32.assemble_one("ldr r0, [r16]"[..], 0u64);
    assert(unknown_register.status == target.OPERAND_ERROR and unknown_register.used == 0u, 1027);
    let malformed = a32.assemble_one("ldr r0, [r1, #]"[..], 0u64);
    assert(malformed.status == target.OPERAND_ERROR and malformed.used == 0u, 1028);
    assert(a32.format(decoded.inst, 0u64)[..] == text[..], 1029);
    let numeric_min = a32.assemble_one("ldr r0, [r1, #-2147483648]"[..], 0u64);
    assert(numeric_min.status == target.RANGE_ERROR and numeric_min.used == 0u, 1042);
    let overflowing_unsigned = a32.assemble_one("ldr r0, [r1, #18446744073709551615]"[..], 0u64);
    assert(overflowing_unsigned.status == target.RANGE_ERROR and overflowing_unsigned.used == 0u, 1043);
    write_str("ARM memory operand boundary contracts: OK\n");
    0u
};

func main():USize { run() };
