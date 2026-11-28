# Modified immediate helpers derived from LLVM ARMAddressingModes.h and DecodeT2SOImm.
# Twelve-bit encoders return 4096 for out-of-range operands.
import { U64 } from "builtins";
import op from "../../core/operand";
func rotate_right(value:U64, amount:U64):U64 {
    if amount == 0u64 then { return value; };
    ((value >> amount) | (value << (32u64 - amount))) & 0xffffffffu64
};
func value32(value:U64):Bool {
    value <= 0xffffffffu64 or value >= (0u64 - 0x80000000u64)
};
func trailing_zeros(value:U64):U64 {
    let count = 0u64;
    while (value & 1u64) == 0u64 do {
        count = count + 1u64;
        value = value >> 1u64;
    };
    count
};
func encode_arm_explicit(byte:U64, rotation:U64):U64 {
    if byte > 255u64 or rotation > 30u64 or (rotation & 1u64) != 0u64 then { return 4096u64; };
    byte | ((rotation >> 1u64) << 8u64)
};
func encode_arm(value:U64):U64 {
    if not value32(value) then { return 4096u64; };
    let bits = value & 0xffffffffu64;
    if bits <= 255u64 then { return bits; };
    let rotation = trailing_zeros(bits) & 30u64;
    let byte = rotate_right(bits, rotation);
    if byte <= 255u64 then { return encode_arm_explicit(byte, (32u64 - rotation) & 31u64); };
    if (bits & 63u64) != 0u64 then {
        rotation = trailing_zeros(bits & 0xffffffc0u64) & 30u64;
        byte = rotate_right(bits, rotation);
        if byte <= 255u64 then { return encode_arm_explicit(byte, (32u64 - rotation) & 31u64); };
    };
    4096u64
};
# LLVM encodes ADR as ADD or SUB plus an ARM modified immediate.
func adr_displacement(raw:U64, negative_zero:Bool):op.ArmDisplacement {
    let bits = raw & 0xffffffffu64;
    if negative_zero or bits >= 0x80000000u64 then {
        return op.arm_subtract((0u64 - bits) & 0xffffffffu64);
    };
    op.arm_add(bits)
};
func encode_adr(offset:op.ArmDisplacement):U64 {
    let magnitude = 0u64;
    let subtract = false;
    match offset do {
        op.ArmDisplacement.Add(value) => { magnitude = value.bits; },
        op.ArmDisplacement.Subtract(value) => { magnitude = value.bits; subtract = true; },
    };
    if magnitude > 0x80000000u64 then { return 0x4000u64; };
    let encoded = encode_arm(magnitude);
    if encoded < 4096u64 then {
        return encoded | (if subtract then { 0x1000u64 } else { 0x2000u64 });
    };
    encoded = encode_arm((0u64 - magnitude) & 0xffffffffu64);
    if encoded >= 4096u64 then { return 0x4000u64; };
    encoded | (if subtract then { 0x2000u64 } else { 0x1000u64 })
};
func encode_adr_operand(value:op.Value):U64 {
    match value do {
        op.Value.ArmDisplacement(offset) => { encode_adr(offset) },
        _ => { 0x4000u64 },
    }
};
func decode_arm(encoded:U64):U64 {
    let value = rotate_right(encoded & 255u64, (encoded >> 8u64) * 2u64);
    if value >= 0x80000000u64 then { value - 0x100000000u64 } else { value }
};
func encode_thumb(value:U64):U64 {
    if not value32(value) then { return 4096u64; };
    let bits = value & 0xffffffffu64;
    if bits <= 255u64 then { return bits; };
    let shifted = if (bits & 255u64) == 0u64 then { bits >> 8u64 } else { bits };
    let byte = shifted & 255u64;
    let alternating = byte | (byte << 16u64);
    if shifted == alternating then {
        return (if shifted == bits then { 256u64 } else { 512u64 }) | byte;
    };
    if shifted == (alternating | (alternating << 8u64)) then { return 768u64 | byte; };
    let leading = 0u64;
    while (bits & (0x80000000u64 >> leading)) == 0u64 do { leading = leading + 1u64; };
    if leading >= 24u64 then { return 4096u64; };
    if (rotate_right(0xff000000u64, leading) & bits) != bits then { return 4096u64; };
    (rotate_right(bits, 24u64 - leading) & 127u64) | ((leading + 8u64) << 7u64)
};
func decode_thumb(encoded:U64):U64 {
    if encoded >= 1024u64 then {
        return rotate_right((encoded & 127u64) | 128u64, encoded >> 7u64);
    };
    let byte = encoded & 255u64;
    match (encoded >> 8u64) do {
        0u64 => { byte },
        1u64 => { byte | (byte << 16u64) },
        2u64 => { (byte << 8u64) | (byte << 24u64) },
        _ => { byte | (byte << 8u64) | (byte << 16u64) | (byte << 24u64) },
    }
};
export { value32, adr_displacement, encode_adr_operand, encode_adr, encode_arm, encode_arm_explicit, decode_arm, encode_thumb, decode_thumb };
