import api from "../xda/api";
import target from "../xda/core/target";
import mc from "../xda/core/mc";
import bytes from "./multiarch_decode";

func reject(ctx:api.Context, hex:Str, text:Str, decoded:USize, assembled:USize) {
    let input = bytes.hex(hex[..]);
    if input.len != 0u then {
        let d = ctx.decode_one(input, 0u, 0x1000u64);
        if d.status != decoded or d.consumed != 0u then { write_str(hex[..]); write_str("\n"); };
        assert(d.status == decoded and d.consumed == 0u and d.inst.used == 0u, 711);
    };
    if text.len != 0u then {
        let e = ctx.assemble_one(text[..], 0x1000u64);
        if e.status != assembled then { write_str(text[..]); write_str("\n"); };
        assert(e.status == assembled and e.used == 0u and e.data.len == 0u, 712);
    };
};

func exact(ctx:api.Context, other:api.Context, hex:Str, text:Str) {
    let input = bytes.hex(hex[..]);
    let d = ctx.decode_one(input, 0u, 0x1000u64);
    if d.status != target.OK or d.consumed != input.len then { write_str(hex[..]); write_str("\n"); };
    assert(d.status == target.OK and d.consumed == input.len, 713);
    let output = ctx.format(d.inst, 0x1000u64);
    if output[..] != text[..] then { write_str(output[..]); write_str("\n"); };
    assert(output[..] == text[..], 714);
    assert(other.format(d.inst, 0x1000u64).len == 0u, 715);
    let e = ctx.assemble_one(text[..], 0x1000u64);
    if e.status != target.OK or e.used != input.len then { write_str(text[..]); write_str("\n"); };
    assert(e.status == target.OK and e.used == input.len, 716);
    let i = 0u;
    while i < input.len do { assert(e.data[i] == input[i], 717); i = i + 1u; };
};

func main():USize {
    let cfg = target.x64();
    cfg.all_features = true;
    let off = api.Context.create(cfg);
    cfg.enable(target.Extension.X86(target.X86Feature.BND_PREFIX));
    let on = api.Context.create(cfg);
    reject(off, Str("f2c3"), Str("bnd ret"), target.UNSUPPORTED, target.UNSUPPORTED);
    reject(off, Str("f2e908000000"), Str("bnd jmp 0x100e"), target.UNSUPPORTED, target.UNSUPPORTED);
    reject(off, Str("f2e9"), Str(""), target.TRUNCATED, target.OPERAND_ERROR);
    exact(on, off, Str("f2c3"), Str("bnd ret"));
    exact(on, off, Str("f2c21000"), Str("bnd ret 16"));
    exact(on, off, Str("f2e908000000"), Str("bnd jmp 0x100e"));
    exact(on, off, Str("f2e808000000"), Str("bnd call 0x100e"));
    exact(on, off, Str("f27508"), Str("bnd jne 0x100b"));
    exact(on, off, Str("f20f85c0000000"), Str("bnd jne 0x10c7"));
    exact(on, off, Str("f2ffd0"), Str("bnd call rax"));
    exact(on, off, Str("f2ffe0"), Str("bnd jmp rax"));
    exact(on, off, Str("f2ff10"), Str("bnd call qword ptr [rax]"));
    exact(on, off, Str("f2ff20"), Str("bnd jmp qword ptr [rax]"));
    exact(on, off, Str("f241ffe0"), Str("bnd jmp r8"));
    reject(on, Str("f2"), Str(""), target.TRUNCATED, target.OPERAND_ERROR);
    reject(off, Str("f2ff14"), Str(""), target.TRUNCATED, target.OPERAND_ERROR);
    reject(on, Str("f2fff8"), Str("bnd call [rax + rsp * 4]"), target.INVALID, target.OPERAND_ERROR);
    let misplaced_rex = on.decode_one(bytes.hex("48f2ffe0"[..]), 0u, 0x1000u64);
    assert(misplaced_rex.status == target.OK and misplaced_rex.consumed == 4u and
        on.format(misplaced_rex.inst, 0x1000u64)[..] == "bnd jmp rax"[..], 727);
    reject(on, Str("f2eb08"), Str(""), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2e208"), Str("bnd loop 0x100b"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2e308"), Str("bnd jrcxz 0x100b"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2cb"), Str("bnd lret"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2ff18"), Str("bnd lcall [rax]"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2f2c3"), Str("bnd bnd ret"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2f3c3"), Str("bnd rep ret"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f3f2c3"), Str("xrelease bnd ret"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2f0c3"), Str("bnd lock ret"), target.INVALID, target.OPERAND_ERROR);
    reject(on, Str("f2e9"), Str("bnd jmp rax, ecx"), target.TRUNCATED, target.OPERAND_ERROR);
    reject(off, Str(""), Str("bnd jmp 0x1000000000"), target.INVALID, target.RANGE_ERROR);
    let f2 = on.decode_one(bytes.hex("f20f10c1"[..]), 0u, 0x1000u64);
    assert(f2.status == target.OK and f2.consumed == 4u, 720);
    assert(on.format(f2.inst, 0x1000u64)[..] == "movsd xmm0, xmm1"[..], 721);
    assert(off.format(f2.inst, 0x1000u64)[..] == "movsd xmm0, xmm1"[..], 722);
    match f2.inst.attributes do {
        mc.Attributes.X86(attrs) => { attrs.repeat = mc.X86Repeat.Bounds; },
        _ => { assert(false, 723); },
    };
    assert(on.format(f2.inst, 0x1000u64).len == 0u, 724);
    let rep = on.decode_one(bytes.hex("f3c3"[..]), 0u, 0x1000u64);
    assert(rep.status == target.OK and on.format(rep.inst, 0x1000u64)[..] == "rep ret"[..], 725);
    let hle = on.decode_one(bytes.hex("f2f00108"[..]), 0u, 0x1000u64);
    assert(hle.status == target.OK and hle.consumed == 1u and on.format(hle.inst, 0x1000u64)[..] == "xacquire"[..], 726);
    let cfg16 = target.x86_16();
    cfg16.enable(target.Extension.X86(target.X86Feature.BND_PREFIX));
    let on16 = api.Context.create(cfg16);
    exact(on16, off, Str("f2e90800"), Str("bnd jmp 0x100c"));
    exact(on16, off, Str("f2e80800"), Str("bnd call 0x100c"));
    exact(on16, off, Str("f2c21000"), Str("bnd ret 16"));
    exact(on16, off, Str("f267ff10"), Str("bnd call word ptr [eax]"));
    reject(on16, Str("f267ff"), Str(""), target.TRUNCATED, target.OPERAND_ERROR);
    exact(on16, off, Str("f266e808000000"), Str("data32 bnd call 0x100f"));
    let cfg32 = target.x64(); cfg32.bits = 32u; cfg32.profile = target.Profile.Default;
    cfg32.enable(target.Extension.X86(target.X86Feature.BND_PREFIX));
    let on32 = api.Context.create(cfg32);
    exact(on32, off, Str("f2e908000000"), Str("bnd jmp 0x100e"));
    exact(on32, off, Str("f2ff10"), Str("bnd call dword ptr [eax]"));
    exact(on32, off, Str("f266e80800"), Str("data16 bnd call 0x100d"));
    exact(on32, off, Str("f266e90800"), Str("data16 bnd jmp 0x100d"));
    exact(on32, off, Str("f2667508"), Str("data16 bnd jne 0x100c"));
    reject(on, Str(""), Str("data16 bnd ret"), target.INVALID, target.OPERAND_ERROR);
    reject(on32, Str(""), Str("data16 mov eax, ecx"), target.INVALID, target.OPERAND_ERROR);
    write_str("X86 BND prefix controls passed (16/32/64)\n");
    0u
};
