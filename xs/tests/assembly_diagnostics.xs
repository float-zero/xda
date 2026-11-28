import api from "../xda/api";
import result from "../xda/core/result";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

func failure(context:api.Context, asm:StrView, status:USize) {
    let out = context.assemble_one(asm, 0u64);
    assert(out.status == status and out.used == 0u and out.data.len == 0u, 1060);
};

func exact(out:result.Encoded, hex:StrView) {
    let wanted = golden.hex(hex);
    assert(out.status == target.OK and out.used == wanted.len, 1061);
    let i = 0u;
    while i < wanted.len do { assert(out.data[i] == wanted[i], 1062); i = i + 1u; };
};

func limits(disabled:api.Context, enabled:api.Context,
            min:StrView, min_hex:StrView, max:StrView, max_hex:StrView, overflow:StrView) {
    let saved = enabled.assemble_one(min, 0u64);
    failure(disabled, min, target.UNSUPPORTED);
    failure(disabled, max, target.UNSUPPORTED);
    failure(disabled, overflow, target.RANGE_ERROR);
    failure(enabled, overflow, target.RANGE_ERROR);
    exact(enabled.assemble_one(max, 0u64), max_hex);
    exact(saved, min_hex);
};

func run():USize {
    # Independent llvm-mc/llvm-objdump 17.0.6, Thumb2 unsigned imm12 offset.
    let config = target.thumbv7();
    let thumb = api.Context.create(config);
    config.profile = target.Profile.Arm(target.ArmProfile.V5TE);
    limits(api.Context.create(config), thumb, "ldr.w r8, [r9, #0]"[..], "d9f80080"[..],
           "ldr.w r8, [r9, #4095]"[..], "d9f8ff8f"[..], "ldr.w r8, [r9, #4096]"[..]);

    # RISC-V compressed memory offset is unsigned and scaled by four.
    config = golden.config(target.RISCV, 64u);
    let rv64 = api.Context.create(config);
    config.enable(target.Extension.RiscV(target.RiscVFeature.C));
    let compressed = api.Context.create(config);
    limits(rv64, compressed, "c.lw x9, 0(x10)"[..], "0441"[..],
           "c.lw x9, 124(x10)"[..], "645d"[..], "c.lw x9, 128(x10)"[..]);
    failure(rv64, "c.lw x9, 3(x10)"[..], target.RANGE_ERROR);
    failure(compressed, "c.lw x9, 3(x10)"[..], target.RANGE_ERROR);
    failure(rv64, "c.lw x1, 4(x10)"[..], target.OPERAND_ERROR);
    failure(compressed, "c.lw x1, 4(x10)"[..], target.OPERAND_ERROR);

    # RV32 Zbb shift amounts obey XLEN as well as the raw field width.
    config = golden.config(target.RISCV, 32u);
    let rv32 = api.Context.create(config);
    config.enable(target.Extension.RiscV(target.RiscVFeature.ZBB));
    limits(rv32, api.Context.create(config), "rori x5, x6, 0"[..], "93520360"[..],
           "rori x5, x6, 31"[..], "9352f361"[..], "rori x5, x6, 32"[..]);

    # SSE4.1 packed blend has an unsigned-eight-bit selector.
    config = target.x64();
    let x64 = api.Context.create(config);
    config.enable(target.Extension.X86(target.X86Feature.SSE41));
    let sse41 = api.Context.create(config);
    limits(x64, sse41, "pblendw xmm1, xmm2, 0"[..], "660f3a0eca00"[..],
           "pblendw xmm1, xmm2, 255"[..], "660f3a0ecaff"[..], "pblendw xmm1, xmm2, 256"[..]);
    exact(sse41.assemble_one("pblendw xmm1, xmm2, -128"[..], 0u64), "660f3a0eca80"[..]);
    failure(sse41, "pblendw xmm1, xmm2, -129"[..], target.RANGE_ERROR);
    failure(sse41, "pblendw eax, xmm2, 256"[..], target.OPERAND_ERROR);
    exact(x64.assemble_one("add rax, 128"[..], 0u64), "480580000000"[..]);
    # RIP requires a signed disp32. LLVM rejects the overflowing symbolic fixup
    # but truncates an overflowing literal. The numeric-only public API rejects it.
    limits(x64, sse41, "pblendw xmm1, xmmword ptr [rip - 2147483648], 7"[..], "660f3a0e0d0000008007"[..],
           "pblendw xmm1, xmmword ptr [rip + 2147483647], 7"[..], "660f3a0e0dffffff7f07"[..],
           "pblendw xmm1, xmmword ptr [rip + 4294967296], 7"[..]);
    write_str("assembly feature, operand, and range diagnostics: OK\n");
    0u
};
func main():USize { run() };
