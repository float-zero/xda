import { USIZE_MAX } from "builtins";
import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

func encoded(context:api.Context, text:StrView, hex:StrView, address:U64) {
    let actual = context.assemble_one(text, address);
    let expected = golden.hex(hex);
    assert(actual.status == target.OK and actual.used == expected.len, 900);
    let i = 0u;
    while i < expected.len do { assert(actual.data[i] == expected[i], 901); i = i + 1u; };
};

func reuse(arch:USize, bits:USize, hex:StrView, text:StrView) {
    let config = target.a64(); config.arch = arch; config.bits = bits;
    let context = api.Context.create(config);
    # Changing the original configuration must not change the live context.
    config.arch = target.ARM; config.bits = 16u; config.little_endian = false;
    let bytes = golden.hex(hex);
    let first = context.decode_one(bytes, 0u, 4096u64);
    assert(first.status == target.OK and first.consumed == bytes.len, 902);
    let saved = context.format(first.inst, 4096u64);
    assert(saved[..] == text, 903);
    let i = 0u;
    while i < 16u do {
        let bad = context.decode_one(bytes, bytes.len, i as U64);
        assert(bad.status == target.TRUNCATED and bad.consumed == 0u and bad.inst.used == 0u, 904);
        let good = context.decode_one(bytes, 0u, (i as U64) * 4u64);
        assert(good.status == target.OK and good.inst.opcode.same(first.inst.opcode), 905);
        assert(context.format(good.inst, (i as U64) * 4u64)[..] == text, 906);
        good.inst.clear();
        assert(context.format(first.inst, 4096u64)[..] == saved[..], 907);
        assert(context.assemble_one("not_an_instruction"[..], 0u64).status != target.OK, 908);
        encoded(context, text, hex, 0u64);
        i = i + 1u;
    };
    let huge = context.decode_one(bytes, USIZE_MAX, 0u64);
    assert(huge.status == target.TRUNCATED and huge.consumed == 0u, 909);
};

func feature_isolation() {
    let config = target.a64(); config.arch = target.RISCV;
    let base = api.Context.create(config);
    config.enable(target.Extension.RiscV(target.RiscVFeature.M));
    let multiply = api.Context.create(config);
    config.extensions[0u] = target.Extension.X86(target.X86Feature.SSE);
    let invalid = api.Context.create(config);
    let bytes = golden.hex("b3027302"[..]);
    let i = 0u;
    while i < 4u do {
        assert(base.decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 910);
        let good = multiply.decode_one(bytes, 0u, 0u64);
        assert(good.status == target.OK, 911);
        assert(multiply.format(good.inst, 0u64)[..] == "mul x5, x6, x7"[..], 912);
        assert(base.assemble_one("mul x5, x6, x7"[..], 0u64).status == target.UNSUPPORTED, 913);
        encoded(multiply, "mul x5, x6, x7"[..], "b3027302"[..], 0u64);
        assert(invalid.decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 914);
        assert(invalid.format(good.inst, 0u64).len == 0u, 915);
        assert(invalid.assemble_one("mul x5, x6, x7"[..], 0u64).used == 0u, 916);
        i = i + 1u;
    };
};

func a64_reuse() {
    let config = target.a64();
    let base = api.Context.create(config);
    config.all_features = true;
    let full = api.Context.create(config);
    config.all_features = false; config.arch = target.ARM;
    let bytes = golden.hex("2000028b"[..]);
    let first = full.decode_one(bytes, 0u, 4096u64);
    assert(first.status == target.OK and first.consumed == 4u, 920);
    let text = full.format(first.inst, 4096u64);
    assert(text.len != 0u, 921);
    let i = 0u;
    while i < 8u do {
        let bad = full.decode_one(golden.hex("ffffffff"[..]), 0u, i as U64);
        assert(bad.status == target.INVALID and bad.consumed == 0u and bad.inst.used == 0u, 922);
        assert(base.decode_one(bytes, 0u, 0u64).status == target.OK, 923);
        encoded(base, "add x0, x1, x2"[..], "2000028b"[..], 0u64);
        assert(base.assemble_one("crc32b w0, w1, w2"[..], 0u64).status == target.UNSUPPORTED, 924);
        assert(full.assemble_one("add x0, x1"[..], 0u64).status != target.OK, 925);
        encoded(full, "add x0, x1, x2"[..], "2000028b"[..], 0u64);
        let next = full.decode_one(golden.hex("c0035fd6"[..]), 0u, 8192u64);
        assert(next.status == target.OK and not next.inst.opcode.same(first.inst.opcode), 926);
        assert(full.format(first.inst, 4096u64)[..] == text[..], 927);
        let other = full.format(next.inst, 8192u64);
        assert(other[..] != text[..], 928);
        assert(full.format(first.inst, 4096u64)[..] == text[..], 930);
        i = i + 1u;
    };
    config = target.a64(); config.enable(target.Extension.RiscV(target.RiscVFeature.M));
    assert(api.Context.create(config).decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 929);
};

func relative_addresses(bits:USize) {
    let config = target.a64(); config.arch = target.X86; config.bits = bits;
    let context = api.Context.create(config); let bytes = golden.hex("eb04"[..]);
    let zero = context.decode_one(bytes, 0u, 0u64);
    let high = context.decode_one(bytes, 0u, 4096u64);
    assert(zero.status == target.OK and high.status == target.OK, 940);
    assert(context.format(zero.inst, 0u64)[..] == "jmp 0x6"[..], 941);
    assert(context.format(high.inst, 4096u64)[..] == "jmp 0x1006"[..], 942);
    encoded(context, "jmp 0x1006"[..], "eb04"[..], 4096u64);
    encoded(context, "jmp 0x6"[..], "eb04"[..], 0u64);
    let failed = context.decode_one(bytes, 1u, 8192u64);
    assert(failed.status != target.OK and failed.consumed == 0u, 943);
    let again = context.decode_one(bytes, 0u, 0u64);
    assert(again.status == target.OK and context.format(again.inst, 0u64)[..] == "jmp 0x6"[..], 944);
    assert(context.format(high.inst, 4096u64)[..] == "jmp 0x1006"[..], 945);
};

func run():USize {
    reuse(target.X86, 32u, "89d8"[..], "mov eax, ebx"[..]);
    reuse(target.X86, 64u, "4889d8"[..], "mov rax, rbx"[..]);
    reuse(target.RISCV, 32u, "93001000"[..], "addi x1, x0, 1"[..]);
    reuse(target.RISCV, 64u, "83308100"[..], "ld x1, 8(x2)"[..]);
    relative_addresses(32u); relative_addresses(64u);
    feature_isolation();
    a64_reuse();
    write_str("reusable contexts: configuration/features/results/failure isolation OK\n");
    0u
};
func main():USize { run() };
