import a64 from "../xda/isa/aarch64/context";
import target from "../xda/core/target";
import fixture from "./a64_context";
import words from "./a64_words";

func check(ctx:a64.AArch64, text:StrView, expected:USize, id:ISize) {
    let out = ctx.assemble_one(text, 0u64);
    assert(out.status == target.OK and out.used == 4u and out.data.len == 4u, id);
    assert(words.Words.word(out.data) == expected, id);
};

func rejects(ctx:a64.AArch64, text:StrView, id:ISize) {
    let out = ctx.assemble_one(text, 0u64);
    assert(out.status == target.OPERAND_ERROR and out.used == 0u and out.data.len == 0u, id);
};

func check_sve_feature() {
    let baseline = fixture.create(false);
    let source = "and z0.b, z0.b, #0x55"[..];
    let sample = words.Words.bytes(0x05800780u);
    let assembled = baseline.assemble_one(source, 0u64);
    assert(assembled.status == target.UNSUPPORTED and assembled.used == 0u and assembled.data.len == 0u, 18);
    let decoded = baseline.decode_one(sample, 0u, 0u64);
    assert(decoded.status == target.UNSUPPORTED and decoded.consumed == 0u and decoded.inst.used == 0u, 19);
    rejects(baseline, "and z0.b, z0.b, #0x12"[..], 20);

    let enabled = fixture.create(true);
    check(enabled, source, 0x05800780u, 21);
    let supported = enabled.decode_one(sample, 0u, 0u64);
    assert(supported.status == target.OK and supported.consumed == 4u, 22);
};

func main():USize {
    let ctx = fixture.create(true);
    # LLVM 17.0.6 llvm-mc -triple=aarch64 -mattr=+sme2 -show-encoding
    check(ctx, "ldr x1, [x4, #3]"[..], 0xf8403081u, 1);
    check(ctx, "str q1, [x4, #3]"[..], 0x3c803081u, 2);
    check(ctx, "ldr x1, [x4, #8]"[..], 0xf9400481u, 3);
    check(ctx, "ldr x1, [x4, #-256]"[..], 0xf8500081u, 4);
    rejects(ctx, "ldr x1, [x4, #257]"[..], 5);
    rejects(ctx, "ldr x1, [x4, #-257]"[..], 6);
    check(ctx, "ldr x1, [x4, #32760]"[..], 0xf97ffc81u, 7);

    check(ctx, "ld1q {za0h.q[w15, 0]}, p1/z, [x12]"[..], 0xe1df6580u, 8);
    check(ctx, "ld1b {za0v.b[w12, #3]}, p2/z, [x13]"[..], 0xe01f89a3u, 9);
    rejects(ctx, "ld1q {za0h.q[w11, 0]}, p1/z, [x12]"[..], 10);
    rejects(ctx, "ld1q {za0h.q[w15, 0], p1/z, [x12]"[..], 11);
    check(ctx, "st1q {za0v.q[w15, 0]}, p1, [x12]"[..], 0xe1ffe580u, 12);

    check(ctx, "smstart za"[..], 0xd503457fu, 13);
    rejects(ctx, "smstart za.s"[..], 14);
    check(ctx, "smstop za"[..], 0xd503447fu, 15);
    rejects(ctx, "psel pn6, pn9, p12.b[w15, #16]"[..], 16);
    check(ctx, "psel pn6, pn9, p12.b[w15, #1]"[..], 0x252f6586u, 17);
    check_sve_feature();
    write_str("A64 alias operand regression: OK\n");
    0u
};
