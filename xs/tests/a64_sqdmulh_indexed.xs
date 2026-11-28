import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

# Scalar-by-element sqdmulh/sqrdmulh (VectorRegLo + lane). Golden bytes come
# from the independent clang/llvm-objdump oracle; lane and register bounds
# follow LLVM isNeonVectorRegLo (v0-v15) and the index range predicates.

func ok(text:StrView, hex:StrView) {
    let c = target.a64(); c.all_features = true;
    let r = api.Context.create(c).assemble_one(text, 0u64);
    let want = golden.hex(hex);
    write_str(text); write_str("\n");
    assert(r.status == target.OK, 960);
    assert(r.used == want.len, 961);
    let i = 0u; while i < want.len do { assert(r.data[i] == want[i], 962); i = i + 1u; };
};

func bad(text:StrView) {
    let c = target.a64(); c.all_features = true;
    let r = api.Context.create(c).assemble_one(text, 0u64);
    assert(r.status != target.OK and r.used == 0u, 963);
};

func run():USize {
    ok("sqdmulh h0, h1, v0.h[0]"[..], "20c0405f"[..]);
    ok("sqdmulh h7, h1, v15.h[7]"[..], "27c87f5f"[..]);
    ok("sqdmulh s0, s1, v0.s[0]"[..], "20c0805f"[..]);
    ok("sqdmulh s7, s1, v3.s[3]"[..], "27c8a35f"[..]);
    ok("sqrdmulh h0, h1, v15.h[7]"[..], "20d87f5f"[..]);
    ok("mul v0.4s, v1.4s, v16.s[0]"[..], "2080904f"[..]);
    # Register form keeps working.
    ok("sqdmulh h0, h1, h2"[..], "20b4625e"[..]);
    # Illegal lanes and out-of-lo registers reject without partial output.
    bad("sqdmulh h0, h1, v0.h[8]"[..]);
    bad("sqdmulh s0, s1, v0.s[4]"[..]);
    bad("sqdmulh h0, h1, v16.h[0]"[..]);
    bad("sqrdmulh h0, h1, v16.h[1]"[..]);
    write_str("sqdmulh scalar-by-element: OK\n"); 0u
};

func main():USize { run() };
