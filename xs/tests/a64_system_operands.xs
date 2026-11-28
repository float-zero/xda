import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

# LLVM 17.0.6 SYS/SYSL encodings and preferred disassembly. Only whitespace is normalized.
func same_text(a:StrView, b:StrView):Bool {
    let i = 0u; let j = 0u;
    while true do {
        while i < a.len and (a[i] == 32ub or a[i] == 9ub) do { i = i + 1u; };
        while j < b.len and (b[j] == 32ub or b[j] == 9ub) do { j = j + 1u; };
        if i == a.len or j == b.len then { return i == a.len and j == b.len; };
        if a[i] != b[j] then { return false; };
        i = i + 1u; j = j + 1u;
    }; false
};

func check(c:api.Context, text:StrView, hex:StrView, canonical:StrView) {
    let want = golden.hex(hex);
    let e = c.assemble_one(text, 4096u64);
    write_str(text); write_str("\n");
    assert(e.status == target.OK and e.used == 4u, 950);
    let i = 0u;
    while i < 4u do { assert(e.data[i] == want[i], 951); i = i + 1u; };
    let d = c.decode_one(want, 0u, 4096u64);
    assert(d.status == target.OK and d.consumed == 4u, 952);
    let printed = c.format(d.inst, 4096u64);
    write_str(printed[..]); write_str("\n");
    assert(same_text(printed[..], canonical), 953);
    let again = c.assemble_one(printed[..], 4096u64);
    assert(again.status == target.OK and again.used == 4u, 954);
    i = 0u;
    while i < 4u do { assert(again.data[i] == want[i] and e.data[i] == want[i], 955); i = i + 1u; };
};

func reject(c:api.Context, text:StrView) {
    let r = c.assemble_one(text, 4096u64);
    assert(r.status != target.OK and r.used == 0u, 956);
};

func run():USize {
    let config = target.a64(); config.all_features = true;
    let c = api.Context.create(config);
    check(c, "sys #3, c7, c5, #0"[..], "1f750bd5"[..], "sys #3, c7, c5, #0"[..]);
    check(c, "sys #0, c0, c0, #0, x0"[..], "000008d5"[..], "sys #0, c0, c0, #0, x0"[..]);
    check(c, "sys #7, c15, c15, #7, x30"[..], "feff0fd5"[..], "sys #7, c15, c15, #7, x30"[..]);
    check(c, "sys #7, c15, c15, #7, xzr"[..], "ffff0fd5"[..], "sys #7, c15, c15, #7"[..]);
    check(c, "sys #3, c7, c5, #1, xzr"[..], "3f750bd5"[..], "ic ivau, xzr"[..]);
    check(c, "sys #0, c7, c5, #0, xzr"[..], "1f7508d5"[..], "ic iallu"[..]);
    check(c, "sysl x0, #0, c0, c0, #0"[..], "000028d5"[..], "sysl x0, #0, c0, c0, #0"[..]);
    check(c, "sysl x30, #7, c15, c15, #7"[..], "feff2fd5"[..], "sysl x30, #7, c15, c15, #7"[..]);
    check(c, "sysl xzr, #3, c7, c5, #0"[..], "1f752bd5"[..], "sysl xzr, #3, c7, c5, #0"[..]);
    reject(c, "sys #8, c7, c5, #0"[..]);
    reject(c, "sys #-1, c7, c5, #0"[..]);
    reject(c, "sys #3, c16, c5, #0"[..]);
    reject(c, "sys #3, c18446744073709551616, c5, #0"[..]);
    reject(c, "sys #3, c7, c16, #0"[..]);
    reject(c, "sys #3, c7, c5, #8"[..]);
    reject(c, "sys #3, c7, c5, #-1"[..]);
    reject(c, "sys #3, #7, c5, #0"[..]);
    reject(c, "sys #3, c7, c5, #0, w0"[..]);
    reject(c, "sys #3, c7, c5, #0, sp"[..]);
    reject(c, "sys #3, c7, c5"[..]);
    reject(c, "sys #3, c7, c5, #0, x0, x1"[..]);
    reject(c, "sysl w0, #3, c7, c5, #0"[..]);
    reject(c, "sysl x0, #3, c7, c5, #8"[..]);
    reject(c, "sysl #3, c7, c5, #0"[..]);
    # A failed call must not poison the reusable context.
    check(c, "sys #0, c0, c0, #0, x0"[..], "000008d5"[..], "sys #0, c0, c0, #0, x0"[..]);
    write_str("A64 numeric SYS/SYSL operands: OK\n"); 0u
};

func main():USize { run() };
