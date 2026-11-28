import api from "../xda/api";
import op from "../xda/core/operand";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
import names from "../xda/gen/arm/features";

func shifted(inst:api.Mc):op.ArmShiftedRegister {
    let i = 0u;
    while i < inst.used do {
        match inst.operands[i] do {
            op.Value.ArmShiftedRegister(value) => { return value; },
            _ => { },
        };
        i = i + 1u;
    };
    assert(false, 1070);
    op.ArmShiftedRegister { register = 0u, shift = op.ArmShift.Unshifted }
};

func run():USize {
    assert(names.arm_shift_kind_by_name("asl"[..]) == op.ArmShiftKind.Lsl, 1082);
    assert(names.arm_shift_kind_by_name("unknown"[..]) == op.ArmShiftKind.Unknown, 1083);
    assert(names.arm_shift_kind_from_bits(4u) == op.ArmShiftKind.Unknown, 1084);
    assert(names.arm_rrx()[..] == "rrx"[..], 1085);
    let a32 = api.Context.create(target.armv7());
    let thumb = api.Context.create(target.thumbv7());
    # LLVM 17.0.6: A32 ADD with LSR #32 uses the raw zero amount.
    let imm = a32.decode_one(golden.hex("220081e0"[..]), 0u, 0u64);
    assert(imm.status == target.OK and imm.consumed == 4u, 1071);
    let immediate = shifted(imm.inst);
    match immediate.shift do {
        op.ArmShift.Immediate(value) => { assert(value.kind == op.ArmShiftKind.Lsr and value.amount == 32u64, 1072); },
        _ => { assert(false, 1073); },
    };

    # The register-controlled form keeps the amount register in the operand.
    let reg = a32.decode_one(golden.hex("72039110"[..]), 0u, 0u64);
    assert(reg.status == target.OK and reg.consumed == 4u, 1074);
    let by_register = shifted(reg.inst);
    match by_register.shift do {
        op.ArmShift.ByRegister(value) => { assert(value.kind == op.ArmShiftKind.Ror and value.register != 0u, 1075); },
        _ => { assert(false, 1076); },
    };
    assert(a32.format(imm.inst, 0u64)[..] == "add r0, r1, r2, lsr #32"[..], 1077);
    let bad_shift = a32.assemble_one("add r0, r1, r2, unknown #7"[..], 0u64);
    assert(bad_shift.status == target.OPERAND_ERROR and bad_shift.used == 0u, 1086);

    # Thumb-2 ROR with raw zero encodes RRX, with no shift count.
    let raw = golden.hex("01eb3200"[..]);
    let decoded = thumb.decode_one(raw, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, 1078);
    match shifted(decoded.inst).shift do {
        op.ArmShift.RotateThroughCarry => { },
        _ => { assert(false, 1079); },
    };
    let n = 0u;
    while n < raw.len do {
        let prefix = Dsa[UByte; n];
        let i = 0u;
        while i < n do { prefix[i] = raw[i]; i = i + 1u; };
        let cut = thumb.decode_one(prefix, 0u, 0u64);
        assert(cut.status == target.TRUNCATED and cut.consumed == 0u and cut.inst.used == 0u, 1080);
        n = n + 1u;
    };
    assert(thumb.format(decoded.inst, 0u64)[..] == "add.w r0, r1, r2, rrx"[..], 1081);
    write_str("ARM shifted-register operand boundaries: OK\n");
    0u
};
func main():USize { run() };
