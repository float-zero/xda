import context from "../xda/isa/riscv/context";
import features from "../xda/gen/riscv/features";
import result from "../xda/core/result";
import target from "../xda/core/target";

func check_failure(value:result.Encoded, expected:USize, code:ISize) {
    assert(value.status == expected and value.used == 0u and value.data.len == 0u, code);
};

func same_encoding(value:result.Encoded, word:USize, code:ISize) {
    assert(value.status == target.OK and value.used == 4u and value.data.len == 4u, code);
    let i = 0u;
    while i < 4u do {
        assert(value.data[i] as USize == ((word >> (8u * i)) & 255u), code);
        i = i + 1u;
    };
};

func check(ctx:context.RiscV, aes_status:USize, code:ISize) {
    let before = ctx.assemble_one("bne x1, x2, 4"[..], 0u64);
    same_encoding(before, 0x00209263u, code);
    same_encoding(ctx.assemble_one("bne x1, x2, 4"[..], 4096u64), 0x00209263u, code + 1);
    check_failure(ctx.assemble_one("bne x1, x2, 3"[..], 4096u64), target.RANGE_ERROR, code + 2);
    check_failure(ctx.assemble_one("bne x33, x2, 4096"[..], 4096u64), target.OPERAND_ERROR, code + 3);
    check_failure(ctx.assemble_one("bne x1, x2, -4098"[..], 4096u64), target.RANGE_ERROR, code + 4);
    check_failure(ctx.assemble_one("bne x1, x2, 4096"[..], 4096u64), target.RANGE_ERROR, code + 5);
    same_encoding(ctx.assemble_one("bne x1, x2, -4096"[..], 4096u64), 0x80209063u, code + 6);
    same_encoding(ctx.assemble_one("bne x1, x2, 4094"[..], 4096u64), 0x7e209fe3u, code + 7);
    check_failure(ctx.assemble_one("aes64ks1i x1, x2, 11"[..], 0u64), target.RANGE_ERROR, code + 8);
    check_failure(ctx.assemble_one("aes64ks1i x1, x99, 11"[..], 0u64), target.OPERAND_ERROR, code + 9);
    let aes = ctx.assemble_one("aes64ks1i x1, x2, 10"[..], 0u64);
    if aes_status == target.OK then { same_encoding(aes, 0x31a11093u, code + 10); }
    else { check_failure(aes, aes_status, code + 10); };
    same_encoding(before, 0x00209263u, code + 11);
};

func run():USize {
    let empty = Dsa[features.Feature; 0u];
    let on = Dsa[features.Feature; 1u];
    on[0u] = features.Feature.ZKNE;
    check(context.RiscV.create(64u, features.initialize(empty, features.Profile.RV64I, false)), target.UNSUPPORTED, 1);
    check(context.RiscV.create(64u, features.initialize(on, features.Profile.RV64I, false)), target.OK, 21);
    let rv32 = context.RiscV.create(32u, features.initialize(empty, features.Profile.RV32I, false));
    same_encoding(rv32.assemble_one("bne x1, x2, 4"[..], 4096u64), 0x00209263u, 41);
    check_failure(rv32.assemble_one("bne x1, x2, 3"[..], 4096u64), target.RANGE_ERROR, 42);
    check_failure(rv32.assemble_one("slli x1, x2, 32"[..], 0u64), target.RANGE_ERROR, 43);
    let e = rv32.assemble_one("bne x1, x2, 4"[..], 0u64);
    let decoded = rv32.decode_one(e.data, 0u, 4096u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, 44);
    assert(rv32.format(decoded.inst, 0u64)[..] == rv32.format(decoded.inst, 4096u64)[..], 45);
    write_str("RISC-V relative numeric branches and typed rejection: OK\n");
    0u
};

func main():USize { run() };
