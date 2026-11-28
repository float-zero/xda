import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
func run():USize {
    let config = target.x64();
    assert(target.supported(config) and config.arch == target.X86 and config.bits == 64u, 1);
    let context = api.Context.create(config);
    let encoded = context.assemble_one("mov r15, r8"[..], 4096u64);
    let expected = golden.hex("4d89c7"[..]);
    assert(encoded.status == target.OK and encoded.used == expected.len, 2);
    let i = 0u; while i < expected.len do { assert(encoded.data[i] == expected[i], 3); i = i + 1u; };
    let decoded = context.decode_one(expected, 0u, 4096u64);
    assert(decoded.status == target.OK and decoded.consumed == expected.len, 4);
    assert(context.format(decoded.inst, 4096u64)[..] == "mov r15, r8"[..], 5);
    let maximum = context.assemble_one("movabs rax, 18446744073709551615"[..], 0u64);
    let all_ones = golden.hex("48b8ffffffffffffffff"[..]);
    assert(maximum.status == target.OK and maximum.used == all_ones.len, 9);
    i = 0u;
    while i < all_ones.len do {
        assert(maximum.data[i] == all_ones[i], 10);
        i = i + 1u;
    };
    let wide = context.decode_one(all_ones, 0u, 0u64);
    assert(wide.status == target.OK and wide.inst.val(1u) == 0xffffffffffffffffu64, 11);
    let high_pc = 0xf000000000001000u64;
    let jump = context.assemble_one("jmp 0xf000000000001010"[..], high_pc);
    assert(jump.status == target.OK and jump.used == 2u and jump.data[0u] == 235ub and jump.data[1u] == 14ub, 12);
    let high_jump = context.decode_one(golden.hex("eb0e"[..]), 0u, high_pc);
    assert(high_jump.status == target.OK and high_jump.inst.val(0u) == 0xf000000000001010u64, 13);
    assert(context.format(high_jump.inst, high_pc)[..] == "jmp 0xf000000000001010"[..], 14);
    # Factory returns independent configurations; Context keeps its mode snapshot.
    config.bits = 32u;
    assert(target.x64().bits == 64u, 6);
    assert(context.assemble_one("push r15"[..], 0u64).status == target.OK, 7);
    assert(api.Context.create(config).assemble_one("push r15"[..], 0u64).status != target.OK, 8);
    write_str("x64 public entry: OK\n"); 0u
};
func main():USize { run() };
