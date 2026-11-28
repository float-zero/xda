import rv from "../xda/isa/riscv/context";
import features from "../xda/gen/riscv/features";
import target from "../xda/core/target";

func bytes(word:USize):Dsa[UByte] {
    let data = Dsa[UByte; 4u];
    let i = 0u;
    while i < data.len do {
        data[i] = ((word >> (8u * i)) & 255u) as UByte;
        i = i + 1u;
    };
    data
};

func exact(ctx:rv.RiscV, source:StrView, word:USize, id:ISize) {
    let expected = bytes(word);
    let encoded = ctx.assemble_one(source, 0u64);
    assert(encoded.status == target.OK and encoded.used == expected.len, id);
    let i = 0u;
    while i < expected.len do {
        assert(encoded.data[i] == expected[i], id);
        i = i + 1u;
    };
    let decoded = ctx.decode_one(expected, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == expected.len, id);
};

func rejects(ctx:rv.RiscV, source:StrView, status:USize, id:ISize) {
    let encoded = ctx.assemble_one(source, 0u64);
    assert(encoded.status == status and encoded.used == 0u and encoded.data.len == 0u, id);
};

func check(ctx:rv.RiscV) {
    # LLVM 17.0.6 llvm-mc -mattr=+e -show-encoding.
    exact(ctx, "addi x15, x1, -2048"[..], 0x80008793u, 1);
    rejects(ctx, "addi x16, x1, 1"[..], target.OPERAND_ERROR, 2);
    rejects(ctx, "addi x15, x1, 2048"[..], target.RANGE_ERROR, 3);
    rejects(ctx, "addi x15, x1, -2049"[..], target.RANGE_ERROR, 4);
    let high = ctx.decode_one(bytes(0x00108813u), 0u, 0u64);
    assert(high.status == target.INVALID and high.consumed == 0u and high.inst.used == 0u, 5);
    exact(ctx, "addi x15, x1, 2047"[..], 0x7ff08793u, 6);
};

func check_rounding(bits:USize, profile:features.Profile) {
    let selected = Dsa[features.Feature; 1u];
    selected[0u] = features.Feature.D;
    let ctx = rv.RiscV.create(bits, features.initialize(selected, profile, false));
    # LLVM 17.0.6 llvm-mc -mattr=+f,+d -show-encoding.
    exact(ctx, "fadd.s f1, f2, f3, rne"[..], 0x003100d3u, 1);
    exact(ctx, "fadd.s f1, f2, f3, rtz"[..], 0x003110d3u, 2);
    exact(ctx, "fadd.s f1, f2, f3, rdn"[..], 0x003120d3u, 3);
    exact(ctx, "fadd.s f1, f2, f3, rup"[..], 0x003130d3u, 4);
    exact(ctx, "fadd.s f1, f2, f3, rmm"[..], 0x003140d3u, 5);
    exact(ctx, "fadd.s f1, f2, f3, dyn"[..], 0x003170d3u, 6);
    let invalid = ctx.assemble_one("fadd.s f1, f2, f3, 5"[..], 0u64);
    assert(invalid.status == target.OPERAND_ERROR and invalid.used == 0u and invalid.data.len == 0u, 7);
    let rm5 = ctx.decode_one(bytes(0x003150d3u), 0u, 0u64);
    let rm6 = ctx.decode_one(bytes(0x003160d3u), 0u, 0u64);
    assert(rm5.status == target.INVALID and rm5.consumed == 0u and rm5.inst.used == 0u, 8);
    assert(rm6.status == target.INVALID and rm6.consumed == 0u and rm6.inst.used == 0u, 9);
    exact(ctx, "fadd.s f1, f2, f3"[..], 0x003170d3u, 10);
    exact(ctx, "fadd.d f1, f2, f3, rne"[..], 0x023100d3u, 11);

    selected[0u] = features.Feature.F;
    let single = rv.RiscV.create(bits, features.initialize(selected, profile, false));
    let disabled = single.assemble_one("fadd.d f1, f2, f3, rne"[..], 0u64);
    assert(disabled.status == target.UNSUPPORTED and disabled.used == 0u and disabled.data.len == 0u, 12);
    let unavailable = single.decode_one(bytes(0x023100d3u), 0u, 0u64);
    assert(unavailable.status == target.UNSUPPORTED and unavailable.consumed == 0u and unavailable.inst.used == 0u, 13);
};

func main():USize {
    let none = Dsa[features.Feature; 0u];
    let rv32e = rv.RiscV.create(32u, features.initialize(none, features.Profile.RV32E, false));
    let rv64e = rv.RiscV.create(64u, features.initialize(none, features.Profile.RV64E, false));
    check(rv32e);
    check(rv64e);
    rejects(rv32e, "addiw x15, x1, -2048"[..], target.UNSUPPORTED, 7);
    exact(rv64e, "addiw x15, x1, -2048"[..], 0x8000879bu, 8);
    check_rounding(32u, features.Profile.RV32I);
    check_rounding(64u, features.Profile.RV64I);
    write_str("RISC-V E, immediate and rounding boundaries: OK\n");
    0u
};
