import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

# RISC-V mixed C / non-C stream boundaries: consumption lengths come from
# llvm-objdump of a clang-assembled stream; half inputs are truncated, longer
# encodings are explicitly unsupported, decoding continues after a failure,
# and XLEN-specific forms do not cross modes.

func context(bits:USize):api.Context {
    let config = golden.config(target.RISCV, bits);
    config.enable(target.Extension.RiscV(target.RiscVFeature.M));
    config.enable(target.Extension.RiscV(target.RiscVFeature.A));
    config.enable(target.Extension.RiscV(target.RiscVFeature.F));
    config.enable(target.Extension.RiscV(target.RiscVFeature.D));
    config.enable(target.Extension.RiscV(target.RiscVFeature.C));
    api.Context.create(config)
};

func run():USize {
    # Stream (clang/objdump): 4B addi, 2B c.addi, 4B add, 2B c.nop, 2B c.jr.
    let stream = golden.hex("9300100085003301310001008280"[..]);
    let want_len = Dsa[USize; 5u];
    want_len[0u] = 4u; want_len[1u] = 2u; want_len[2u] = 4u; want_len[3u] = 2u; want_len[4u] = 2u;
    let ctx = context(64u);
    let off = 0u; let step = 0u;
    while step < 5u do {
        let d = ctx.decode_one(stream, off, off as U64);
        assert(d.status == target.OK, 950);
        assert(d.consumed == want_len[step], 951);
        off = off + d.consumed;
        step = step + 1u;
    };
    assert(off == stream.len, 952);
    # Starting mid-buffer at a compressed instruction works like offset 0.
    let mid = ctx.decode_one(stream, 4u, 4u64);
    assert(mid.status == target.OK and mid.consumed == 2u, 953);
    # Every strict prefix of a 4-byte instruction is truncated, no consumption.
    let insn = golden.hex("93001000"[..]);
    let n = 0u;
    while n < insn.len do {
        let short = Dsa[UByte; n]; let i = 0u;
        while i < n do { short[i] = insn[i]; i = i + 1u; };
        let d = ctx.decode_one(short, 0u, 0u64);
        assert(d.status == target.TRUNCATED and d.consumed == 0u and d.inst.used == 0u, 954);
        n = n + 1u;
    };
    # A lone low half of a 32-bit instruction is truncated as well.
    let half = golden.hex("9300"[..]);
    assert(ctx.decode_one(half, 0u, 0u64).status == target.TRUNCATED, 955);
    # Longer (48/64-bit) encodings are explicitly unsupported, consume nothing.
    let longs = Dsa[Str; 3u];
    longs[0u] = Str("3f3f3f3f3f3f3f3f");
    longs[1u] = Str("ffff7f3f3f3f3f3f");
    longs[2u] = Str("3f00");
    let i = 0u;
    while i < 3u do {
        let b = golden.hex(longs[i][..]);
        let d = ctx.decode_one(b, 0u, 0u64);
        assert(d.status == target.UNSUPPORTED and d.consumed == 0u, 956);
        i = i + 1u;
    };
    # An illegal 32-bit word fails with INVALID; decoding continues at the
    # next stream element without residual state.
    let bad = golden.hex("d35031008500"[..]);
    let d1 = ctx.decode_one(bad, 0u, 0u64);
    assert(d1.status == target.INVALID and d1.consumed == 0u, 957);
    let d2 = ctx.decode_one(bad, 4u, 4u64);
    assert(d2.status == target.OK and d2.consumed == 2u, 958);
    # XLEN isolation: addiw is RV64-only and must not decode as RV32.
    let addiw = golden.hex("9b001000"[..]);
    assert(ctx.decode_one(addiw, 0u, 0u64).status == target.OK, 959);
    assert(context(32u).decode_one(addiw, 0u, 0u64).status != target.OK, 960);
    write_str("RISC-V mixed stream boundaries: OK\n"); 0u
};

func main():USize { run() };
