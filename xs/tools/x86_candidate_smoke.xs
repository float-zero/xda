import { U64 } from "builtins";
# External staging probe for the canonical X86 model.
import runtime from "../xda/isa/x86/canonical";
import prefix from "../xda/isa/x86/prefix";
import print from "../xda/isa/x86/printing";
import opcodes from "../xda/gen/x86/opcode";
import config from "../xda/gen/x86/features";
import target from "../xda/core/target";

func encoded(x86:runtime.X86, text:StrView, expected:U64, size:USize) {
    let value = x86.assemble_one(text, 0u64);
    if value.status != target.OK or value.used != size then { write_str(text); write_str("\n"); };
    assert(value.status == target.OK and value.used == size, 450);
    let i = 0u;
    while i < size do {
        assert(value.data[i] as U64 == ((expected >> ((i * 8u) as U64)) & 255u64), 451);
        i = i + 1u;
    };
};

func decoded(x86:runtime.X86, bytes:U64, size:USize, text:StrView) {
    let data = Dsa[UByte; size];
    let i = 0u;
    while i < size do {
        data[i] = ((bytes >> ((i * 8u) as U64)) & 255u64) as UByte;
        i = i + 1u;
    };
    let value = x86.decode_one(data, 0u, 0u64);
    if value.status != target.OK or value.consumed != size then { write_str(text); write_str("\n"); };
    assert(value.status == target.OK and value.consumed == size, 454);
    let actual = x86.format(value.inst);
    if actual[..] != text then { write_str(actual[..]); write_str("\n"); };
    assert(actual[..] == text, 455);
};

func hex_nibble(value:UByte):USize {
    if value <= 57ub then { return (value - 48ub) as USize; };
    (value - 87ub) as USize
};

func invalid_prefix(context:runtime.X86, input:StrView) {
    let bytes = Dsa[UByte; input.len / 2u];
    let i = 0u;
    while i < bytes.len do {
        bytes[i] = ((hex_nibble(input[2u * i]) << 4u) | hex_nibble(input[2u * i + 1u])) as UByte;
        i = i + 1u;
    };
    let value = context.decode_one(bytes, 0u, 0u64);
    assert(value.status == target.INVALID and value.consumed == 0u and value.inst.used == 0u, 490);
};

func address32_moffs(context:runtime.X86, opcode:UByte, expected:StrView) {
    # LLVM 17.0.6 llvm-mc decodes these address-size override words as moffs32.
    let bytes = Dsa[UByte; 7u];
    bytes[0u] = 0x67ub;
    bytes[1u] = 0x48ub;
    bytes[2u] = opcode;
    bytes[3u] = 0x78ub;
    bytes[4u] = 0x56ub;
    bytes[5u] = 0x34ub;
    bytes[6u] = 0x12ub;
    let decoded = context.decode_one(bytes, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == bytes.len, 494);
    assert(context.format(decoded.inst)[..] == expected, 495);
    let encoded = context.encode_matched(decoded.inst, 0u64);
    assert(encoded.status == target.OK and encoded.used == bytes.len, 496);
    let i = 0u;
    while i < bytes.len do { assert(encoded.data[i] == bytes[i], 497); i = i + 1u; };
};

func main():USize {
    let none = Dsa[config.Feature; 0u];
    let baseline = runtime.X86.create(prefix.Mode.Long64, print.Flavor.Intel,
        config.initialize(none, config.Profile.Baseline64, false));
    let all = runtime.X86.create(prefix.Mode.Long64, print.Flavor.Intel,
        config.initialize(none, config.Profile.Baseline64, true));
    let mode32 = runtime.X86.create(prefix.Mode.Protected32, print.Flavor.Intel,
        config.initialize(none, config.Profile.Baseline32, true));
    address32_moffs(all, 0xa1ub, "mov rax, qword ptr [305419896]"[..]);
    address32_moffs(all, 0xa3ub, "mov qword ptr [305419896], rax"[..]);
    encoded(all, "rex64", 0x48u64, 1u);
    let rex = Dsa[UByte; 1u];
    rex[0u] = 0x48ub;
    let incomplete = all.decode_one(rex, 0u, 0u64);
    assert(incomplete.status == target.TRUNCATED and incomplete.consumed == 0u and incomplete.inst.used == 0u, 498);
    decoded(all, 0x9048u64, 2u, "nop");
    decoded(mode32, 0x48u64, 1u, "dec eax");
    invalid_prefix(mode32, "f33e66670fa48417000000");
    invalid_prefix(all, "f33e66670fa484170000000000");
    invalid_prefix(all, "484c0fb58016768afe");
    decoded(mode32, 0x62u64, 2u, "bound eax, dword ptr [eax]");
    decoded(all, 0xc0a60ff3u64, 4u, "montmul");
    decoded(all, 0xd0a70ff3u64, 4u, "xcryptcbc");
    decoded(mode32, 0x40502ae3e1c4u64, 6u, "vcvtsi2sd xmm2, xmm3, dword ptr [eax + 64]");
    decoded(mode32, 0x04501a28fdf262u64, 7u, "vbroadcastf64x2 ymm2, xmmword ptr [eax + 64]");
    let wide_source = mode32.assemble_one("vcvtsi2sd xmm2, xmm3, qword ptr [eax + 64]"[..], 0u64);
    assert(wide_source.status == target.OPERAND_ERROR and wide_source.used == 0u, 491);
    invalid_prefix(mode32, "8ecf");
    invalid_prefix(mode32, "8e0f");
    let cs_source = mode32.assemble_one("mov cs, di"[..], 0u64);
    assert(cs_source.status == target.OPERAND_ERROR and cs_source.used == 0u, 492);
    encoded(mode32, "mov eax, cs", 0xc88cu64, 2u);
    encoded(all, "lcall [rax + 64]", 0x4058ffu64, 3u);
    encoded(all, "ljmp [rax + 64]", 0x4068ff48u64, 4u);
    let count = Dsa[UByte; 4u];
    count[0u] = 0xc5ub; count[1u] = 0xf8ub; count[2u] = 0x58ub; count[3u] = 0xc1ub;
    let blocked = baseline.decode_one(count, 0u, 0u64);
    assert(blocked.status == target.UNSUPPORTED and blocked.consumed == 0u, 440);
    let available = all.decode_one(count, 0u, 0u64);
    assert(available.status == target.OK and available.consumed == 4u, 441);
    assert(all.format(available.inst)[..] == "vaddps xmm0, xmm0, xmm1"[..], 442);
    let avx = all.assemble_one("vaddps xmm0, xmm0, xmm1"[..], 0u64);
    assert(avx.status == target.OK and avx.used == 4u, 443);
    let i = 0u;
    while i < 4u do { assert(avx.data[i] == count[i], 444); i = i + 1u; };

    let word = runtime.X86.create(prefix.Mode.Real16, print.Flavor.Intel,
        config.initialize(none, config.Profile.Baseline16, false));
    let memory = Dsa[UByte; 2u];
    memory[0u] = 0x8bub; memory[1u] = 0x02ub;
    let result = word.decode_one(memory, 0u, 0u64);
    assert(result.status == target.OK and result.consumed == 2u, 445);
    assert(word.format(result.inst)[..] == "mov ax, word ptr [bp + si]"[..], 446);

    encoded(all, "{vex3} vaddps xmm0, xmm0, xmm1", 0xc15878e1c4u64, 5u);
    encoded(all, "{evex} vaddps xmm0, xmm0, xmm1", 0xc158087cf162u64, 6u);
    encoded(all, "vaddpd ymm6, ymm7, ymm8", 0xf758bdc5u64, 4u);
    encoded(all, "{vex3} vaddpd ymm6, ymm7, ymm8", 0xf05845c1c4u64, 5u);
    encoded(all, "vunpckhpd xmm6, xmm7, xmm8", 0xf01541c1c4u64, 5u);
    encoded(all, "vgatherdps ymm6, ymmword ptr [rax + 4*ymm1 + 32], ymm4",
        0x208874925de2c4u64, 7u);
    encoded(all, "vaddps zmm16 {k3} {z}, zmm20, zmmword ptr [r13 + 64]",
        0x014558c35cc162u64, 7u);
    encoded(all, "rep movsb", 0xa4f3u64, 2u);
    encoded(all, "lock add dword ptr [rax], ecx", 0x0801f0u64, 3u);
    encoded(all, "cmpunordpd xmm2, xmm3", 0x03d3c20f66u64, 5u);
    encoded(all, "int 3", 0xccu64, 1u);
    encoded(all, "int 4", 0x04cdu64, 2u);
    encoded(all, "push 3", 0x036au64, 2u);
    encoded(all, "fsub", 0xe9deu64, 2u);
    encoded(all, "finit", 0xe3db9bu64, 3u);
    encoded(all, "fclex", 0xe2db9bu64, 3u);
    encoded(all, "fstcw word ptr [rax]", 0x38d99bu64, 3u);
    encoded(all, "fstsww ax", 0xe0df9bu64, 3u);
    encoded(all, "call qword ptr [64]", 0x000000402514ffu64, 7u);
    let att = runtime.X86.create(prefix.Mode.Long64, print.Flavor.Att,
        config.initialize(none, config.Profile.Baseline64, true));
    encoded(att, "outb %al, (%dx)", 0xeeu64, 1u);
    decoded(att, 0xe1048b48u64, 4u, "movq (%rcx,%riz,8), %rax");
    encoded(att, "movq (%rcx,%riz,8), %rax", 0xe1048b48u64, 4u);
    encoded(att, "inb (%dx), %al", 0xecu64, 1u);
    let invalid_port = att.assemble_one("outb %al, (%dx,%cx)"[..], 0u64);
    assert(invalid_port.status == target.OPERAND_ERROR and invalid_port.used == 0u, 465);
    let movabs = all.assemble_one("movabs rax, 1234605616436508552"[..], 0u64);
    assert(movabs.status == target.OK and movabs.used == 10u and
        movabs.data[0u] == 0x48ub and movabs.data[1u] == 0xb8ub, 464);
    encoded(all, "addr32 mov rax, qword ptr [64]", 0x00000040a14867u64, 7u);
    decoded(all, 0x03d3c20f66u64, 5u, "cmpunordpd xmm2, xmm3");
    encoded(all, "vpermil2pd xmm1, xmm2, xmm3, xmmword ptr [rax + 64], 3",
        0x33404849e9e3c4u64, 7u);
    decoded(all, 0x33404849e9e3c4u64, 7u,
        "vpermil2pd xmm1, xmm2, xmm3, xmmword ptr [rax + 64], 3");
    encoded(all, "vcvtneps2bf16 xmm9, xmm8", 0xc872087e5262u64, 6u);
    encoded(all, "{vex} vcvtneps2bf16 xmm9, xmm8", 0xc8727a42c4u64, 5u);
    decoded(all, 0xc8727a42c4u64, 5u, "{vex} vcvtneps2bf16 xmm9, xmm8");
    decoded(all, 0x00000000a14867u64, 7u, "mov rax, qword ptr [0]");
    let real = runtime.X86.create(prefix.Mode.Real16, print.Flavor.Intel,
        config.initialize(none, config.Profile.Baseline16, true));
    decoded(real, 0x4040f8380ff2u64, 6u, "enqcmd ax, zmmword ptr [bx + si + 64]");
    decoded(real, 0xff5abau64, 3u, "mov dx, 65370");
    let protected = runtime.X86.create(prefix.Mode.Protected32, print.Flavor.Intel,
        config.initialize(none, config.Profile.Baseline32, true));
    encoded(protected, "push 3", 0x036au64, 2u);
    encoded(protected, "call [eax + 64]", 0x4050ffu64, 3u);
    decoded(protected, 0xd1f7f9c5u64, 4u, "vmaskmovdqu xmm2, xmm1");
    let loop = real.assemble_one("jcxz 1"[..], 0xfffeu64);
    assert(loop.status == target.OK and loop.used == 2u, 461);
    assert(loop.data[0u] == 0xe3ub and loop.data[1u] == 0x01ub, 462);
    let wrapped = real.decode_one(loop.data, 0u, 0xfffeu64);
    assert(wrapped.status == target.OK and real.format(wrapped.inst)[..] == "jcxz 0x1"[..], 463);

    memory[0u] = 0xf3ub; memory[1u] = 0xa4ub;
    let rep = all.decode_one(memory, 0u, 0u64);
    assert(rep.status == target.OK and rep.consumed == 2u, 452);
    assert(all.format(rep.inst)[..] == "rep movsb byte ptr es:[rdi], byte ptr [rsi]"[..], 453);
    let invalid = Dsa[UByte; 5u];
    invalid[0u] = 0x48ub;
    i = 0u;
    while i < count.len do { invalid[i + 1u] = count[i]; i = i + 1u; };
    let conflict = all.decode_one(invalid, 0u, 0u64);
    assert(conflict.status == target.INVALID and conflict.consumed == 0u, 456);
    invalid[0u] = 0x66ub;
    let legacy = all.decode_one(invalid, 0u, 0u64);
    assert(legacy.status == target.OK and legacy.consumed == 5u, 457);
    decoded(all, 0x90f3u64, 2u, "pause");
    decoded(all, 0x013bc24866u64, 5u, "ret 315");
    decoded(all, 0xc34866u64, 3u, "ret");
    invalid_prefix(all, "f2480fbcda");
    invalid_prefix(all, "f2480fbdda");
    invalid_prefix(all, "f24d0fbcda");
    decoded(all, 0xdabc0f48u64, 4u, "bsf rbx, rdx");
    decoded(all, 0xdabd0f48u64, 4u, "bsr rbx, rdx");
    decoded(all, 0xdabc0f4du64, 4u, "bsf r11, r10");
    decoded(all, 0xdabc0f48f3u64, 5u, "tzcnt rbx, rdx");
    decoded(all, 0xaf66f2u64, 3u, "repne scasw ax, word ptr es:[rdi]");
    let high_address = all.assemble_one("lea rax, [0x100000100]"[..], 0x100000000u64);
    assert(high_address.status == target.OK and high_address.used == 7u and
           high_address.data[0u] == 0x48ub and high_address.data[1u] == 0x8dub and
           high_address.data[2u] == 0x05ub and high_address.data[3u] == 0xf9ub, 470);
    let high_store = all.assemble_one("mov dword ptr [0x100000100], 42"[..], 0x100000000u64);
    assert(high_store.status == target.OK and high_store.used == 10u and
           high_store.data[0u] == 0xc7ub and high_store.data[1u] == 0x05ub and
           high_store.data[2u] == 0xf6ub and high_store.data[6u] == 42ub, 471);
    let out_of_reach = all.assemble_one("lea rax, [0x300000000]"[..], 0x100000000u64);
    assert(out_of_reach.status == target.RANGE_ERROR and out_of_reach.used == 0u, 472);
    let absolute_load = all.assemble_one("mov rax, qword ptr [0x1234567890]"[..], 0u64);
    let absolute_store = all.assemble_one("mov qword ptr [0x1234567890], rax"[..], 0u64);
    assert(absolute_load.status == target.OK and absolute_load.used == 10u and
           absolute_store.status == target.OK and absolute_store.used == 10u, 473);
    assert(absolute_load.data[0u] == 0x48ub and absolute_load.data[1u] == 0xa1ub and
           absolute_store.data[0u] == 0x48ub and absolute_store.data[1u] == 0xa3ub, 474);
    let absolute = 0x1234567890u64;
    i = 0u;
    while i < 8u do {
        let byte = ((absolute >> ((i * 8u) as U64)) & 255u64) as UByte;
        assert(absolute_load.data[i + 2u] == byte and absolute_store.data[i + 2u] == byte, 475);
        i = i + 1u;
    };
    encoded(all, "addr32 movabs rax, qword ptr [0x12345678]", 0x12345678a14867u64, 7u);
    encoded(all, "addr32 movabs qword ptr [0x12345678], rax", 0x12345678a34867u64, 7u);
    encoded(all, "addr32 movabs rax, qword ptr [0xffffffff]", 0xffffffffa14867u64, 7u);
    let indexed_abs = all.assemble_one("addr32 movabs rax, qword ptr [rax]"[..], 0u64);
    assert(indexed_abs.status == target.OPERAND_ERROR and indexed_abs.used == 0u, 493);
    let wide_abs = all.assemble_one("addr32 movabs rax, qword ptr [0x100000000]"[..], 0u64);
    assert(wide_abs.status == target.RANGE_ERROR and wide_abs.used == 0u, 494);
    let not_accumulator = all.assemble_one("mov r9, qword ptr [0x1234567890]"[..], 0u64);
    assert(not_accumulator.status == target.RANGE_ERROR and not_accumulator.used == 0u, 476);
    let order = Dsa[UByte; 4u];
    order[0u] = 0xf2ub; order[1u] = 0xf0ub; order[2u] = 0x01ub; order[3u] = 0x08ub;
    let acquire = all.decode_one(order, 0u, 0u64);
    assert(acquire.status == target.OK and acquire.consumed == 1u, 466);
    assert(acquire.inst.opcode.x86() == opcodes.Opcode.XACQUIRE_PREFIX and all.format(acquire.inst)[..] == "xacquire"[..], 467);
    let reencoded = all.encode_matched(acquire.inst, 0u64);
    assert(reencoded.status == target.OK and reencoded.used == 1u and reencoded.data[0u] == 0xf2ub, 468);
    order[0u] = 0xf0ub; order[1u] = 0xf2ub;
    let lock = all.decode_one(order, 0u, 0u64);
    assert(lock.status == target.OK and lock.consumed == 1u and all.format(lock.inst)[..] == "lock"[..], 469);
    let bounded = Dsa[UByte; 16u];
    i = 0u;
    while i < bounded.len do { bounded[i] = 0x66ub; i = i + 1u; };
    bounded[15u] = 0x90ub;
    let too_long = all.decode_one(bounded, 0u, 0u64);
    assert(too_long.status == target.INVALID and too_long.consumed == 0u, 458);
    bounded[14u] = 0x90ub;
    let longest = all.decode_one(bounded, 0u, 0u64);
    assert(longest.status == target.OK and longest.consumed == 15u, 459);
    assert(all.format(rep.inst)[..] == "rep movsb byte ptr es:[rdi], byte ptr [rsi]"[..], 460);
    0u
};
