# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import api from "../xda/api";
import target from "../xda/core/target";

func expect_encoding(ctx:api.Context, source:StrView, word:USize, length:USize, failure:ISize) {
    let encoded = ctx.assemble_one(source, 0u64);
    assert(encoded.status == target.OK and encoded.used == length and encoded.data.len == length, failure);
    let i = 0u;
    while i < length do {
        assert(encoded.data[i] == ((word >> (i * 8u)) & 255u) as UByte, failure + 1i);
        i = i + 1u;
    };
};

func expect_rewrite_policy(config:target.Config, source:StrView, direct:StrView, word:USize, length:USize, failure:ISize) {
    let baseline = api.Context.create(config);
    expect_encoding(baseline, source, word, length, failure);
    config.all_features = true;
    expect_encoding(api.Context.create(config), source, word, length, failure + 2i);
    config.all_features = false;
    config.enable(target.Extension.Arm(target.ArmFeature.NO_NEGATIVE_IMMEDIATES));
    let restricted = api.Context.create(config);
    let rejected = restricted.assemble_one(source, 0u64);
    assert(rejected.status == target.UNSUPPORTED and rejected.used == 0u and rejected.data.len == 0u, failure + 4i);
    match rejected.diagnostic do {
        api.Diagnostic.Failure(info) => {
            assert(info.cause == api.Cause.FeatureDisabled and info.site == api.Site.InputText and
                info.offset == 0u and info.length == source.len, failure + 5i);
        },
        api.Diagnostic.None => { assert(false, failure + 6i); },
    };
    expect_encoding(restricted, direct, word, length, failure + 7i);
    expect_encoding(baseline, source, word, length, failure + 9i);
};

func expect_arm_only(feature:target.ArmFeature, config:target.Config, failure:ISize) {
    config.enable(target.Extension.Arm(feature));
    let ctx = api.Context.create(config);
    let rejected = ctx.assemble_one("nop"[..], 0u64);
    assert(rejected.status == target.UNSUPPORTED and rejected.used == 0u and rejected.data.len == 0u, failure);
    match rejected.diagnostic do {
        api.Diagnostic.Failure(info) => {
            assert(info.cause == api.Cause.InvalidExtension and info.site == api.Site.Configuration and
                info.offset == 0u and info.length == 1u, failure + 1i);
        },
        api.Diagnostic.None => { assert(false, failure + 2i); },
    };
};

func run():USize {
    # Independent LLVM 17.0.6 ARM EABI and Thumb EABI controls.
    let config = target.armv7();
    let baseline = api.Context.create(config);
    expect_encoding(baseline, "trap"[..], 0xe7ffdefeu, 4u, 6810i);
    config.all_features = true;
    expect_encoding(api.Context.create(config), "trap"[..], 0xe7ffdefeu, 4u, 6812i);
    config.enable(target.Extension.Arm(target.ArmFeature.NACL_TRAP));
    let nacl = api.Context.create(config);
    expect_encoding(nacl, "trap"[..], 0xe7fedef0u, 4u, 6814i);
    let encoded = nacl.assemble_one("trap"[..], 0u64);
    let trap = nacl.decode_one(encoded.data, 0u, 0u64);
    assert(trap.status == target.OK and trap.consumed == 4u and
        trap.inst.opcode.arm() as USize == 1993u, 6816i);
    assert(nacl.format(trap.inst, 0u64)[..] == "trap"[..], 6817i);
    let canonical = baseline.decode_one(encoded.data, 0u, 0u64);
    assert(canonical.status == target.OK and canonical.consumed == 4u and
        canonical.inst.opcode.arm() as USize == 2003u and canonical.inst.val(0u) == 60896u64, 6818i);
    expect_encoding(baseline, baseline.format(canonical.inst, 0u64)[..], 0xe7fedef0u, 4u, 6821i);
    expect_encoding(baseline, "trap"[..], 0xe7ffdefeu, 4u, 6819i);

    expect_rewrite_policy(target.armv7(), "adds r2,r4,#-4"[..], "subs r2,r4,#4"[..], 0xe2542004u, 4u, 6830i);
    expect_rewrite_policy(target.armv7(), "movs r2,#-4"[..], "mvns r2,#3"[..], 0xe3f02003u, 4u, 6850i);
    expect_rewrite_policy(target.thumbv7(), "adds r2,r0,#-4"[..], "subs r2,r0,#4"[..], 0x1f02u, 2u, 6870i);

    let thumb = target.thumbv7();
    expect_encoding(api.Context.create(thumb), "trap"[..], 0xdefeu, 2u, 6880i);
    thumb.enable(target.Extension.Arm(target.ArmFeature.NACL_TRAP));
    expect_encoding(api.Context.create(thumb), "trap"[..], 0xdefeu, 2u, 6882i);
    thumb.enable(target.Extension.Arm(target.ArmFeature.NO_NEGATIVE_IMMEDIATES));
    expect_encoding(api.Context.create(thumb), "add sp,sp,#-1"[..], 0x3dfff10du, 4u, 6890i);
    expect_arm_only(target.ArmFeature.NACL_TRAP, target.a64(), 6900i);
    expect_arm_only(target.ArmFeature.NACL_TRAP, target.x64(), 6905i);
    expect_arm_only(target.ArmFeature.NO_NEGATIVE_IMMEDIATES, target.a64(), 6910i);
    expect_arm_only(target.ArmFeature.NO_NEGATIVE_IMMEDIATES, target.x64(), 6915i);
    let rv1 = target.a64();
    rv1.arch = target.RISCV;
    expect_arm_only(target.ArmFeature.NACL_TRAP, rv1, 6920i);
    let rv2 = target.a64();
    rv2.arch = target.RISCV;
    expect_arm_only(target.ArmFeature.NO_NEGATIVE_IMMEDIATES, rv2, 6925i);
    # LLVM's Windows compiler record decodes, but its text is unavailable to
    # the standalone assembler in both EABI and Windows triples.
    let thumb_ctx = api.Context.create(target.thumbv7());
    let reserved = thumb_ctx.assemble_one("__brkdiv0"[..], 0u64);
    assert(reserved.status == target.UNSUPPORTED and reserved.used == 0u and reserved.data.len == 0u, 6930i);
    match reserved.diagnostic do {
        api.Diagnostic.Failure(info) => {
            assert(info.cause == api.Cause.UnsupportedForm and info.site == api.Site.InputText and
                info.offset == 0u and info.length == 9u, 6931i);
        },
        api.Diagnostic.None => { assert(false, 6932i); },
    };
    let raw = Dsa[UByte; 2u];
    raw[0u] = 0xf9ub;
    raw[1u] = 0xdeub;
    let internal = thumb_ctx.decode_one(raw, 0u, 0u64);
    assert(internal.status == target.OK and internal.consumed == 2u and
        internal.inst.opcode.arm() as USize == 4449u, 6933i);
    assert(thumb_ctx.format(internal.inst, 0u64)[..] == "__brkdiv0"[..], 6934i);
    expect_encoding(thumb_ctx, "trap"[..], 0xdefeu, 2u, 6935i);
    write_str("ARM explicit subtarget policies agree with LLVM 17\n");
    0u
};

func main():USize { run() };

export { run };
