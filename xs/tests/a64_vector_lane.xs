import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
import textcheck from "./a64_system_operands";

# Bytes and text independently checked with LLVM 15.0.4 clang/objdump.
# The backend restores printVectorIndex's default Scale=1 from LLVM 17.0.6.
func check(c:api.Context, text:StrView, hex:StrView) {
    let bytes = golden.hex(hex);
    let d = c.decode_one(bytes, 0u, 4096u64);
    assert(d.status == target.OK and d.consumed == 4u, 1010);
    let printed = c.format(d.inst, 4096u64);
    write_str(printed[..]); write_str("\n");
    assert(textcheck.same_text(printed[..], text), 1011);
    let from_input = c.assemble_one(text, 4096u64);
    let from_print = c.assemble_one(printed[..], 4096u64);
    assert(from_input.status == target.OK and from_input.used == 4u, 1012);
    assert(from_print.status == target.OK and from_print.used == 4u, 1013);
    let i = 0u;
    while i < 4u do {
        assert(from_input.data[i] == bytes[i] and from_print.data[i] == bytes[i], 1014);
        i = i + 1u;
    };
};
func run():USize {
    let config = target.a64(); config.all_features = true;
    let c = api.Context.create(config);
    check(c, "fmulx s13, s21, v10.s[3]"[..], "ad9aaa7f"[..]);
    check(c, "sqdmulh h10, h11, v10.h[4]"[..], "6ac94a5f"[..]);
    check(c, "sqdmulh h0, h1, v15.h[7]"[..], "20c87f5f"[..]);
    check(c, "sqdmulh h0, h1, v0.h[0]"[..], "20c0405f"[..]);
    check(c, "fmov x0, v1.d[1]"[..], "2000ae9e"[..]);
    check(c, "fmov v2.d[1], x3"[..], "6200af9e"[..]);
    check(c, "mul v0.4s, v1.4s, v16.s[3]"[..], "2088b04f"[..]);
    let invalid = c.assemble_one("sqdmulh h0, h1, v0.h[8]"[..], 4096u64);
    assert(invalid.status != target.OK and invalid.used == 0u, 1015);
    check(c, "sqdmulh h0, h1, v15.h[7]"[..], "20c87f5f"[..]);
    write_str("A64 record-derived vector lane printing: OK\n"); 0u
};
func main():USize { run() };
