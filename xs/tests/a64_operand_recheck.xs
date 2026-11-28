import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

# A2 item 4 re-check: exclusive load/store encodings (post-encoder Rt2/Rs
# fix bits), zip/tbl/sm3 vector operands, sqdmulh vector-by-element. Goldens
# from clang/llvm-objdump and LLVM 17.0.6 llvm-mc for CASP and system aliases.

func ok(text:Str, hex:Str) {
    let c = target.a64(); c.all_features = true;
    let r = api.Context.create(c).assemble_one(text[..], 0u64);
    let want = golden.hex(hex[..]);
    write_str(text[..]); write_str("\n");
    assert(r.status == target.OK, 930);
    assert(r.used == want.len, 931);
    let i = 0u; while i < want.len do { assert(r.data[i] == want[i], 932); i = i + 1u; };
};

func bad(text:Str) {
    let c = target.a64(); c.all_features = true;
    let r = api.Context.create(c).assemble_one(text[..], 0u64);
    assert(r.status != target.OK and r.used == 0u, 933);
};

func run():USize {
    # Exclusive loads/stores incl. the post-encoder fix bits.
    ok(Str("stxr w1, x2, [x3]"), Str("627c01c8"));
    ok(Str("stlxr w1, x2, [x3]"), Str("62fc01c8"));
    ok(Str("stxrb w1, w2, [x3]"), Str("627c0108"));
    ok(Str("stxrh w1, w2, [x3]"), Str("627c0148"));
    ok(Str("ldxr x1, [x2]"), Str("417c5fc8"));
    ok(Str("ldaxrb w1, [x2]"), Str("41fc5f08"));
    ok(Str("ldxp x1, x2, [x3]"), Str("61087fc8"));
    ok(Str("stxp w1, x2, x3, [x4]"), Str("820c21c8"));
    ok(Str("stlxp w1, x2, x3, [x4]"), Str("828c21c8"));
    # zip/tbl and sm3 vector index forms.
    ok(Str("zip1 v0.8b, v1.8b, v2.8b"), Str("2038020e"));
    ok(Str("uzp2 v0.4s, v1.4s, v2.4s"), Str("2058824e"));
    ok(Str("tbl v0.8b, {v1.16b}, v2.8b"), Str("2000020e"));
    ok(Str("tbx v0.8b, {v1.16b}, v2.8b"), Str("2010020e"));
    ok(Str("sm3tt1a v0.4s, v1.4s, v2.s[3]"), Str("20b042ce"));
    ok(Str("sm3tt2b v0.4s, v1.4s, v2.s[0]"), Str("208c42ce"));
    ok(Str("sm3ss1 v0.4s, v1.4s, v2.4s, v3.4s"), Str("200c42ce"));
    ok(Str("sqdmulh v0.8h, v1.8h, v2.h[7]"), Str("20c8724f"));
    # Out-of-range lane for the vector-by-element form.
    bad(Str("sqdmulh v0.8h, v1.8h, v2.h[8]"));
    # CASP takes consecutive even/odd pairs from the same register width.
    ok(Str("casp x0, x1, x2, x3, [x4]"), Str("827c2048"));
    ok(Str("caspa x30, xzr, x0, x1, [sp]"), Str("e07f7e48"));
    ok(Str("caspal w30, wzr, w2, w3, [x7]"), Str("e2fc7e08"));
    bad(Str("casp x1, x2, x2, x3, [x4]"));
    bad(Str("casp x0, x2, x2, x3, [x4]"));
    bad(Str("casp x0, x1, w2, w3, [x4]"));
    let no_lse = api.Context.create(target.a64()).assemble_one("casp x0, x1, x2, x3, [x4]"[..], 0u64);
    assert(no_lse.status == target.UNSUPPORTED and no_lse.used == 0u and no_lse.data.len == 0u, 934);
    ok(Str("sys #3, c7, c5, #0"), Str("1f750bd5"));
    ok(Str("ic iallu"), Str("1f7508d5"));
    ok(Str("dc zva, x0"), Str("20740bd5"));
    ok(Str("at s1e0r, x0"), Str("407808d5"));
    ok(Str("tlbi vmalle1"), Str("1f8708d5"));
    write_str("A64 exclusive/zip/sm3 re-check: OK\n"); 0u
};

func main():USize { run() };
