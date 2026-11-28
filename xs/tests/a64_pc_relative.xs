import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

# A64 PC-relative contract: B/BL/ADR/ADRP take absolute target addresses in
# the public text (Keystone/llvm-objdump form); printing adds the assembly
# address, assembly subtracts it. Goldens for b/bl/adr come from clang label
# arithmetic at .org'ed PCs; adrp bytes are validated by the decode path
# (independently checked against llvm-objdump) reproducing the exact target.

func ctx():api.Context { api.Context.create(target.a64()) };

func asm_ctx(text:Str, addr:U64, hex:Str) {
    let c = target.a64(); c.all_features = true;
    let r = api.Context.create(c).assemble_one(text[..], addr);
    let want = golden.hex(hex[..]);
    write_str(text[..]); write_str("\n");
    assert(r.status == target.OK, 940);
    assert(r.used == want.len, 941);
    let i = 0u; while i < want.len do { assert(r.data[i] == want[i], 942); i = i + 1u; };
};

func reject(text:Str, addr:U64) {
    let c = target.a64(); c.all_features = true;
    let r = api.Context.create(c).assemble_one(text[..], addr);
    assert(r.status != target.OK and r.used == 0u, 943);
};

func reject_page_target(c:api.Context, text:StrView, addr:U64, width:USize) {
    let r = c.assemble_one(text, addr);
    assert(r.status == target.RANGE_ERROR and r.used == 0u and r.data.len == 0u, 950);
    match r.diagnostic do {
        api.Diagnostic.Failure(detail) => {
            assert(detail.cause == api.Cause.Range and detail.offset == 9u and detail.length == width, 951);
        },
        api.Diagnostic.None => { assert(false, 952); },
    };
};

func roundtrip(hex:Str, addr:U64) {
    let c = api.Context.create(target.a64());
    let bytes = golden.hex(hex[..]);
    let d = c.decode_one(bytes, 0u, addr);
    assert(d.status == target.OK, 944);
    let text = c.format(d.inst, addr);
    let c2 = target.a64(); c2.all_features = true;
    let e = api.Context.create(c2).assemble_one(text[..], addr);
    assert(e.status == target.OK and e.used == 4u, 945);
    let i = 0u; while i < 4u do { assert(e.data[i] == bytes[i], 946); i = i + 1u; };
};

func run():USize {
    # Absolute targets at nonzero PCs (clang label goldens).
    asm_ctx(Str("b 0x5000"), 4096u64, Str("00100014"));
    asm_ctx(Str("b 0"), 4100u64, Str("fffbff17"));
    asm_ctx(Str("b 4108"), 4104u64, Str("01000014"));
    asm_ctx(Str("bl 0x101000"), 4108u64, Str("fdff0394"));
    asm_ctx(Str("bl 0"), 4112u64, Str("fcfbff97"));
    asm_ctx(Str("adr x0, 0x11000"), 4116u64, Str("60ff0710"));
    asm_ctx(Str("adr x0, 0"), 4120u64, Str("407fff10"));
    asm_ctx(Str("adr x0, 4120"), 4120u64, Str("00000010"));
    # adrp: page-granular absolute targets (decode-verified encodings).
    asm_ctx(Str("adrp x0, 0x101000"), 4124u64, Str("00080090"));
    asm_ctx(Str("adrp x0, #0x101000"), 4124u64, Str("00080090"));
    asm_ctx(Str("adrp x0, 0"), 4128u64, Str("e0fffff0"));
    asm_ctx(Str("adrp x0, 0xfffff000"), 4132u64, Str("e0ff7fd0"));
    asm_ctx(Str("adrp x0, 4096"), 4096u64, Str("00000090"));
    let page = ctx();
    reject_page_target(page, "adrp x0, #1"[..], 0u64, 2u);
    reject_page_target(page, "adrp x0, 4097"[..], 4096u64, 4u);
    reject_page_target(page, "adrp x0, #-4294967295"[..], 0u64, 12u);
    let retry_page = page.assemble_one("adrp x0, #4096"[..], 4124u64);
    assert(retry_page.status == target.OK and retry_page.used == 4u, 953);
    assert(retry_page.data[0u] == 0ub and retry_page.data[1u] == 0ub and
        retry_page.data[2u] == 0ub and retry_page.data[3u] == 144ub, 954);
    # Address 0 keeps displacement-style inputs working unchanged.
    asm_ctx(Str("b 4"), 0u64, Str("01000014"));
    asm_ctx(Str("adr x0, 4"), 0u64, Str("20000010"));
    # Unaligned or out-of-range targets reject without partial bytes.
    reject(Str("b 4103"), 4096u64);
    asm_ctx(Str("adr x0, 4102"), 4096u64, Str("20000050"));
    asm_ctx(Str("adr x0, 4095"), 4096u64, Str("e0ffff70"));
    roundtrip(Str("20000050"), 4096u64);
    roundtrip(Str("e0ffff70"), 4096u64);
    reject(Str("b 0x8001004"), 4096u64);
    reject(Str("adr x0, 0x102000"), 4096u64);
    reject(Str("adrp x0, 0x100001000"), 4096u64);
    # Printed text is the absolute target and reassembles to identical bytes.
    roundtrip(Str("00100014"), 4096u64);
    roundtrip(Str("fffbff17"), 4100u64);
    roundtrip(Str("fdff0394"), 4108u64);
    roundtrip(Str("60ff0710"), 4116u64);
    roundtrip(Str("00080090"), 4124u64);
    roundtrip(Str("e0fffff0"), 4128u64);
    # High-bit addresses and a target reached across the 64-bit boundary.
    asm_ctx(Str("b 0x8000000000000004"), 0x8000000000000000u64, Str("01000014"));
    asm_ctx(Str("b 0"), 0xfffffffffffffffcu64, Str("01000014"));
    roundtrip(Str("01000014"), 0x8000000000000000u64);
    roundtrip(Str("01000014"), 0xfffffffffffffffcu64);
    # A failed wide literal must leave the context usable at the same high PC.
    let high = ctx();
    let pc = 0xfffffffffffffffcu64;
    let overflow = high.assemble_one("b 0x10000000000000000"[..], pc);
    assert(overflow.status != target.OK and overflow.used == 0u and overflow.data.len == 0u, 947);
    let retry = high.assemble_one("b 0"[..], pc);
    assert(retry.status == target.OK and retry.used == 4u, 948);
    let expected = golden.hex("01000014"[..]);
    let i = 0u;
    while i < retry.used do { assert(retry.data[i] == expected[i], 949); i = i + 1u; };
    write_str("A64 pc-relative address semantics: OK\n"); 0u
};

func main():USize { run() };
