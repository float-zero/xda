import a64 from "../xda/isa/aarch64/context";
import features from "../xda/gen/aarch64/features";
import target from "../xda/core/target";

func check(baseline:a64.AArch64, active:a64.AArch64, text:StrView,
           preferred:StrView, fallback:StrView, word:USize, opcode:USize) {
    let raw = Dsa[UByte; 4u];
    let i = 0u;
    while i < 4u do {
        raw[i] = ((word >> (8u * i)) & 255u) as UByte;
        i = i + 1u;
    };
    let off = baseline.assemble_one(text, 0u64);
    let on = active.assemble_one(text, 0u64);
    assert(off.status == target.UNSUPPORTED and off.used == 0u and off.data.len == 0u, 5511);
    assert(on.status == target.OK and on.used == 4u, 5512);
    i = 0u;
    while i < 4u do {
        assert(on.data[i] == raw[i], 5513);
        i = i + 1u;
    };
    let before = baseline.decode_one(raw, 0u, 0u64);
    let after = active.decode_one(raw, 0u, 0u64);
    assert(before.status == target.OK and after.status == target.OK, 5514);
    assert(after.inst.opcode.aarch64() as USize == opcode, 5515);
    assert(baseline.format(before.inst, 0u64)[..] == fallback, 5516);
    assert(active.format(after.inst, 0u64)[..] == preferred, 5517);
};

func main():USize {
    let baseline = a64.AArch64.create(features.initialize(Dsa[features.Feature; 0u], features.Profile.Baseline, false), false);
    let extensions = Dsa[features.Feature; 1u];
    extensions[0u] = features.by_name("predres"[..]);
    assert(extensions[0u] != features.Feature.Unknown, 5518);
    let context_predres = a64.AArch64.create(features.initialize(extensions, features.Profile.Baseline, false), false);
    check(baseline, context_predres, "cfp rctx, x0"[..], "\tcfp\trctx, x0"[..], "sys\t#3, c7, c3, #4, x0"[..], 0xd50b7380u, 6756u);
    check(baseline, context_predres, "dvp rctx, x0"[..], "\tdvp\trctx, x0"[..], "sys\t#3, c7, c3, #5, x0"[..], 0xd50b73a0u, 6756u);
    check(baseline, context_predres, "cpp rctx, x0"[..], "\tcpp\trctx, x0"[..], "sys\t#3, c7, c3, #7, x0"[..], 0xd50b73e0u, 6756u);
    extensions[0u] = features.by_name("predres2"[..]);
    assert(extensions[0u] != features.Feature.Unknown, 5518);
    let context_predres2 = a64.AArch64.create(features.initialize(extensions, features.Profile.Baseline, false), false);
    check(baseline, context_predres2, "cosp rctx, x0"[..], "\tcosp\trctx, x0"[..], "sys\t#3, c7, c3, #6, x0"[..], 0xd50b73c0u, 6756u);
    check(baseline, context_predres2, "cfp rctx, x0"[..], "\tcfp\trctx, x0"[..], "sys\t#3, c7, c3, #4, x0"[..], 0xd50b7380u, 6756u);
    extensions[0u] = features.by_name("rng"[..]);
    assert(extensions[0u] != features.Feature.Unknown, 5518);
    let context_rng = a64.AArch64.create(features.initialize(extensions, features.Profile.Baseline, false), false);
    check(baseline, context_rng, "mrs x0, rndr"[..], "mrs\tx0, RNDR"[..], "mrs\tx0, S3_3_C2_C4_0"[..], 0xd53b2400u, 4589u);
    check(baseline, context_rng, "mrs x0, rndrrs"[..], "mrs\tx0, RNDRRS"[..], "mrs\tx0, S3_3_C2_C4_1"[..], 0xd53b2420u, 4589u);
    extensions[0u] = features.by_name("ssbs"[..]);
    assert(extensions[0u] != features.Feature.Unknown, 5518);
    let context_ssbs = a64.AArch64.create(features.initialize(extensions, features.Profile.Baseline, false), false);
    check(baseline, context_ssbs, "msr ssbs, #1"[..], "msr\tSSBS, #1"[..], "msr\tS0_3_C4_C1_1, xzr"[..], 0xd503413fu, 4597u);
    check(baseline, context_ssbs, "msr ssbs, #0"[..], "msr\tSSBS, #0"[..], "msr\tS0_3_C4_C0_1, xzr"[..], 0xd503403fu, 4597u);
    write_str("A64 named operand and writer feature isolation: OK\n"[..]);
    0u
};
