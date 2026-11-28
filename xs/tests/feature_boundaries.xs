import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
func run():USize {
    let intel = target.x64();
    intel.enable(target.Extension.X86(target.X86Feature.SSE41));
    let x = api.Context.create(intel);
    # Independent LLVM 15.0.4 encoding; REX.W distinguishes pextrq from pextrd.
    let bytes = golden.hex("66480f3a16d001"[..]); let n = 0u;
    while n < bytes.len do {
        let short = Dsa[UByte; n]; let i = 0u;
        while i < n do { short[i] = bytes[i]; i = i + 1u; };
        let d = x.decode_one(short, 0u, 0u64);
        assert(d.status == target.TRUNCATED and d.consumed == 0u, 1);
        n = n + 1u;
    };
    let q = x.decode_one(bytes, 0u, 0u64);
    assert(q.status == target.OK and q.consumed == 7u, 2);
    assert(x.format(q.inst, 0u64)[..] == "pextrq rax, xmm2, 1"[..], 3);
    assert(x.assemble_one("haddps xmm1, xmm2"[..], 0u64).status == target.OK, 4);
    assert(x.assemble_one("pblendw xmm1, xmm2, 256"[..], 0u64).status != target.OK, 5);
    assert(x.assemble_one("pblendw xmm1, xmm2, 7"[..], 0u64).status == target.OK, 6);
    intel.extensions[0u] = target.Extension.X86(target.X86Feature.SSE3);
    let sse = api.Context.create(intel);
    assert(sse.decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 7);
    assert(sse.assemble_one("pextrq rax, xmm2, 1"[..], 0u64).status == target.UNSUPPORTED, 8);
    # Fixed-width SIMD without a W=1 companion continues to ignore REX.W.
    assert(x.decode_one(golden.hex("480f58ca"[..]), 0u, 0u64).status == target.OK, 9);
    let riscv = golden.config(target.RISCV, 32u);
    let baseline32 = api.Context.create(riscv);
    riscv.enable(target.Extension.RiscV(target.RiscVFeature.ZBB));
    riscv.enable(target.Extension.RiscV(target.RiscVFeature.ZBS));
    let rv32 = api.Context.create(riscv);
    riscv.bits = 64u;
    let rv64 = api.Context.create(riscv);
    assert(rv32.assemble_one("rori x5, x6, 32"[..], 0u64).status != target.OK, 10);
    assert(rv64.assemble_one("rori x5, x6, 64"[..], 0u64).status != target.OK, 11);
    assert(rv32.assemble_one("rori x5, x6, 31"[..], 0u64).status == target.OK, 12);
    assert(rv64.assemble_one("rori x5, x6, 63"[..], 0u64).status == target.OK, 13);
    let rori63 = golden.hex("9352f363"[..]);
    # LLVM 17 TableGen limits the operand to log2(XLEN), but its raw disassembler accepts shamt[5] on RV32.
    let reserved = rv32.decode_one(rori63, 0u, 0u64);
    assert(reserved.status == target.INVALID and reserved.consumed == 0u and
        reserved.inst.opcode.is_unknown() and reserved.inst.used == 0u, 14);
    assert(baseline32.decode_one(rori63, 0u, 0u64).status == target.INVALID, 23);
    let rori31 = golden.hex("9352f361"[..]);
    assert(rv32.decode_one(rori31, 0u, 0u64).status == target.OK, 24);
    assert(baseline32.decode_one(rori31, 0u, 0u64).status == target.UNSUPPORTED, 25);
    let bseti63 = golden.hex("9312f32b"[..]);
    assert(rv32.decode_one(bseti63, 0u, 0u64).status == target.INVALID, 26);
    assert(rv64.decode_one(bseti63, 0u, 0u64).status == target.OK, 27);
    assert(rv64.decode_one(rori63, 0u, 0u64).status == target.OK, 15);
    assert(rv32.assemble_one("bseti x5, x6, 32"[..], 0u64).status != target.OK, 16);
    assert(rv64.assemble_one("bseti x5, x6, 63"[..], 0u64).status == target.OK, 17);
    assert(rv32.decode_one(golden.hex("931203"[..]), 0u, 0u64).status == target.TRUNCATED, 18);
    intel.extensions[0u] = target.Extension.RiscV(target.RiscVFeature.ZBB);
    let wrong = api.Context.create(intel);
    assert(wrong.decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 19);
    intel.extensions[0u] = target.Extension.X86(target.X86Feature.Unknown);
    assert(api.Context.create(intel).decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 20);
    let wrong_mode = target.x64();
    wrong_mode.profile = target.Profile.X86(target.X86Profile.Baseline32);
    assert(api.Context.create(wrong_mode).decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 21);
    let wrong_profile = target.x64();
    wrong_profile.profile = target.Profile.RiscV(target.RiscVProfile.RV64I);
    assert(api.Context.create(wrong_profile).decode_one(bytes, 0u, 0u64).status == target.UNSUPPORTED, 22);
    write_str("generated feature and extended opcode boundaries: OK\n"); 0u
};
func main():USize { run() };
