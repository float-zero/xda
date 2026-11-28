import api from "../xda/api";
import target from "../xda/core/target";
import a64 from "../xda/gen/aarch64/opcode";
import a64_catalog from "../xda/gen/aarch64/opcode_catalog";
import arm from "../xda/gen/arm/opcode";
import arm_catalog from "../xda/gen/arm/opcode_catalog";
import riscv from "../xda/gen/riscv/opcode";
import riscv_catalog from "../xda/gen/riscv/opcode_catalog";
import x86 from "../xda/gen/x86/opcode";
import x86_catalog from "../xda/gen/x86/opcode_catalog";
import a64_context from "./a64_context";
import x86_context from "../xda/isa/x86/canonical";
import prefix from "../xda/isa/x86/prefix";
import printing from "../xda/isa/x86/printing";
import x86_features from "../xda/gen/x86/features";

func from_word(ctx:api.Context, word:USize, length:USize, check:ISize):api.Mc {
    let bytes = Dsa[UByte; length];
    let i = 0u;
    while i < length do {
        bytes[i] = ((word >> (i * 8u)) & 255u) as UByte;
        i = i + 1u;
    };
    let decoded = ctx.decode_one(bytes, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == length, check);
    assert(ctx.format(decoded.inst, 0u64).len != 0u, check + 1i);
    decoded.inst
};

func foreign(ctx:api.Context, inst:api.Mc, opcode:api.Opcode, check:ISize) {
    let saved = inst.opcode;
    assert(not opcode.is_unknown() and not opcode.same(saved), check);
    inst.opcode = opcode;
    assert(ctx.format(inst, 0u64).len == 0u, check + 1i);
    inst.opcode = api.Opcode.Unknown;
    assert(ctx.format(inst, 0u64).len == 0u, check + 2i);
    inst.opcode = saved;
    assert(ctx.format(inst, 0u64).len != 0u, check + 3i);
};

func run():USize {
    let a64_ctx = api.Context.create(target.a64());
    let a64_inst = from_word(a64_ctx, 0xd503201fu, 4u, 1);
    assert(a64_inst.opcode.aarch64() == a64.Opcode.HINT, 3);
    assert(a64_inst.opcode.aarch64().to_str()[..] == "HINT"[..], 4);
    assert(a64_catalog.opcode_from_id(a64_catalog.instruction_count()) == a64.Opcode.Unknown, 5);
    let foreign_a64 = api.Opcode.X86(x86_catalog.opcode_from_id(a64.Opcode.HINT as USize));
    foreign(a64_ctx, a64_inst, foreign_a64, 10);

    let arm_ctx = api.Context.create(target.armv7());
    let arm_inst = from_word(arm_ctx, 0xe1a00001u, 4u, 20);
    assert(arm_inst.opcode.arm() == arm.Opcode.MOVr, 22);
    let foreign_arm = api.Opcode.AArch64(a64_catalog.opcode_from_id(arm_inst.opcode.arm() as USize));
    foreign(arm_ctx, arm_inst, foreign_arm, 24);
    assert(arm_catalog.opcode_from_id(arm_catalog.instruction_count()) == arm.Opcode.Unknown, 28);

    let rv_config = target.a64();
    rv_config.arch = target.RISCV;
    let rv_ctx = api.Context.create(rv_config);
    let rv_inst = from_word(rv_ctx, 0x00100093u, 4u, 30);
    assert(rv_inst.opcode.riscv() == riscv.Opcode.ADDI, 32);
    let foreign_rv = api.Opcode.X86(x86_catalog.opcode_from_id(riscv.Opcode.ADDI as USize));
    foreign(rv_ctx, rv_inst, foreign_rv, 34);
    assert(riscv_catalog.opcode_from_id(riscv_catalog.instruction_count()) == riscv.Opcode.Unknown, 38);

    let x86_ctx = api.Context.create(target.x64());
    let x86_inst = from_word(x86_ctx, 0xd88948u, 3u, 40);
    assert(x86_inst.opcode.x86() == x86.Opcode.MOV64rr, 42);
    let foreign_x86 = api.Opcode.Arm(arm_catalog.opcode_from_id(x86.Opcode.MOV64rr as USize));
    foreign(x86_ctx, x86_inst, foreign_x86, 44);
    assert(x86_catalog.opcode_from_id(x86_catalog.instruction_count()) == x86.Opcode.Unknown, 48);

    let direct = a64_context.create(false);
    let a64_opcode = a64_inst.opcode;
    a64_inst.opcode = foreign_a64;
    let rejected = direct.encode_matched(a64_inst);
    assert(rejected.status == target.UNSUPPORTED and rejected.used == 0u and rejected.data.len == 0u, 50);
    a64_inst.opcode = api.Opcode.Unknown;
    assert(direct.encode_matched(a64_inst).status == target.UNSUPPORTED, 51);
    a64_inst.opcode = a64_opcode;
    assert(direct.encode_matched(a64_inst).status == target.OK, 52);

    let x86_active = x86_features.initialize(Dsa[x86_features.Feature; 0u], x86_features.Profile.Baseline64, false);
    let direct_x86 = x86_context.X86.create(prefix.Mode.Long64, printing.Flavor.Intel, x86_active);
    let x86_opcode = x86_inst.opcode;
    x86_inst.opcode = foreign_x86;
    let rejected_x86 = direct_x86.encode_matched(x86_inst, 0u64);
    assert(rejected_x86.status == target.UNSUPPORTED and rejected_x86.used == 0u and rejected_x86.data.len == 0u, 55);
    x86_inst.opcode = x86_opcode;
    assert(direct_x86.encode_matched(x86_inst, 0u64).status == target.OK, 56);

    let missing = a64_ctx.decode_one(Dsa[UByte; 0u], 0u, 0u64);
    assert(missing.status == target.TRUNCATED and missing.consumed == 0u and missing.inst.used == 0u, 53);
    assert(missing.inst.opcode.is_unknown(), 54);
    write_str("nominal instruction identity and target boundaries: OK\n");
    0u
};

func main():USize { run() };
