import { USIZE_MAX } from "builtins";
import a64_fixture from "./a64_context";
# Boundary and failure contracts. Assert is required: XS ignores main's return code.
import target from "../xda/core/target";
import api from "../xda/api";
func run():USize {
    let d = a64_fixture.create(false); let a = a64_fixture.create(true);
    let bytes = Dsa[UByte; 5u]; bytes[0u] = 255ub;
    bytes[1u] = 31ub; bytes[2u] = 32ub; bytes[3u] = 3ub; bytes[4u] = 213ub;
    let n = 0u;
    while n < 4u do {
        let short = Dsa[UByte; n]; let r = d.decode_one(short, 0u, 0u64);
        assert(r.status == target.TRUNCATED and r.consumed == 0u and r.inst.used == 0u, 800);
        n = n + 1u;
    };
    let good = d.decode_one(bytes, 1u, 4096u64);
    assert(good.status == target.OK and good.consumed == 4u, 801);
    let end = d.decode_one(bytes, 5u, 4096u64);
    assert(end.status == target.TRUNCATED and end.consumed == 0u, 802);
    let past = d.decode_one(bytes, 6u, 4096u64);
    assert(past.status == target.TRUNCATED and past.consumed == 0u, 803);
    let huge = d.decode_one(bytes, USIZE_MAX, 4096u64);
    assert(huge.status == target.TRUNCATED and huge.consumed == 0u, 804);
    let tail = d.decode_one(bytes, 2u, 4096u64);
    assert(tail.status == target.TRUNCATED and tail.consumed == 0u, 805);
    let invalid = Dsa[UByte; 4u]; n = 0u;
    while n < 4u do { invalid[n] = 255ub; n = n + 1u; };
    let bad = d.decode_one(invalid, 0u, 0u64);
    assert(bad.status == target.INVALID and bad.consumed == 0u and bad.inst.used == 0u, 806);
    let again = d.decode_one(bytes, 1u, 0u64);
    assert(again.status == target.OK and again.inst.opcode.same(good.inst.opcode), 807);
    let c = target.a64(); c.arch = target.X86;
    while c.arch <= target.RISCV do {
        let context = api.Context.create(c);
        let r = context.decode_one(bytes, 0u, 0u64);
        if c.arch == target.ARM then { assert(r.status == target.UNSUPPORTED and r.consumed == 0u, 808); };
        let assembly = if c.arch == target.RISCV then { "addi x0, x0, 0" } else { "nop" };
        let e = context.assemble_one(assembly[..], 0u64);
        if c.arch == target.ARM then { assert(e.status == target.UNSUPPORTED and e.used == 0u, 809); } else { assert(e.status == target.OK and e.used == (if c.arch == target.X86 then { 1u } else { 4u }), 809); };
        c.arch = c.arch + 1u;
    };
    c.arch = target.AARCH64; c.bits = 32u;
    assert(api.Context.create(c).decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 810);
    c.bits = 64u; c.little_endian = false;
    assert(api.Context.create(c).decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 811);
    assert(a.assemble_one(""[..], 0u64).status != target.OK, 812);
    assert(a.assemble_one("not_an_instruction"[..], 0u64).status != target.OK, 813);
    assert(a.assemble_one("add x0, x1"[..], 0u64).status != target.OK, 814);
    assert(a.assemble_one("add x0, x1, x33"[..], 0u64).status != target.OK, 815);
    assert(a.assemble_one("add x0, x1, #4097"[..], 0u64).status != target.OK, 816);
    write_str("a64 boundary/negative contracts: OK\n"); 0u
};

func main():USize { run() };
