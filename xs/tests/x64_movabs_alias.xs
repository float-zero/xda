import runtime from "../xda/isa/x86/canonical";
import prefix from "../xda/isa/x86/prefix";
import printing from "../xda/isa/x86/printing";
import config from "../xda/gen/x86/features";
import target from "../xda/core/target";

func nibble(byte:UByte):USize {
    if byte <= 57ub then { (byte - 48ub) as USize }
    else { (byte - 87ub) as USize }
};

func check(ctx:runtime.X86, source:StrView, hex:StrView, canonical:StrView, id:ISize) {
    let expected = Dsa[UByte; hex.len / 2u];
    let value = ctx.assemble_one(source, 0u64);
    assert(value.status == target.OK and value.used == expected.len and value.data.len >= value.used, id);
    let i = 0u;
    while i < expected.len do {
        expected[i] = ((nibble(hex[2u * i]) << 4u) | nibble(hex[2u * i + 1u])) as UByte;
        assert(value.data[i] == expected[i], id);
        i = i + 1u;
    };
    let decoded = ctx.decode_one(expected, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == expected.len, id);
    assert(ctx.format(decoded.inst)[..] == canonical, id);
};

func main():USize {
    let none = Dsa[config.Feature; 0u];
    let active = config.initialize(none, config.Profile.Baseline64, false);
    let intel = runtime.X86.create(prefix.Mode.Long64, printing.Flavor.Intel, active);
    let att = runtime.X86.create(prefix.Mode.Long64, printing.Flavor.Att, active);
    let mode32 = runtime.X86.create(prefix.Mode.Protected32, printing.Flavor.Intel,
        config.initialize(none, config.Profile.Baseline32, false));

    # LLVM 17.0.6 llvm-mc -triple=x86_64 -show-encoding.
    check(intel, "mov rax, 0x1122334455667788"[..], "48b88877665544332211"[..], "movabs rax, 1234605616436508552"[..], 1);
    check(intel, "mov r8, 0x1122334455667788"[..], "49b88877665544332211"[..], "movabs r8, 1234605616436508552"[..], 2);
    check(intel, "mov r15, 9223372036854775808"[..], "49bf0000000000000080"[..], "movabs r15, -9223372036854775808"[..], 3);
    check(intel, "mov rax, -2147483648"[..], "48c7c000000080"[..], "mov rax, -2147483648"[..], 4);
    check(intel, "mov rax, 2147483647"[..], "48c7c0ffffff7f"[..], "mov rax, 2147483647"[..], 5);
    check(intel, "mov rax, 2147483648"[..], "48b80000008000000000"[..], "movabs rax, 2147483648"[..], 6);
    check(intel, "mov rax, -2147483649"[..], "48b8ffffff7fffffffff"[..], "movabs rax, -2147483649"[..], 7);
    check(intel, "movabs rax, 2147483647"[..], "48b8ffffff7f00000000"[..], "movabs rax, 2147483647"[..], 8);
    check(att, "movq $0x1122334455667788, %r8"[..], "49b88877665544332211"[..], "movabsq $1234605616436508552, %r8"[..], 9);
    let wrong_mode = mode32.assemble_one("mov rax, 0x1122334455667788"[..], 0u64);
    assert(wrong_mode.status != target.OK and wrong_mode.used == 0u and wrong_mode.data.len == 0u, 10);
    write_str("X64 full-width mov alias and canonical printing: OK\n");
    0u
};
