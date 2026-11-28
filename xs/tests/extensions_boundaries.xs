import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
func run():USize {
    let rv = golden.config(target.RISCV, 64u);
    let r = api.Context.create(rv);
    rv.enable(target.Extension.RiscV(target.RiscVFeature.M));
    rv.enable(target.Extension.RiscV(target.RiscVFeature.A));
    rv.enable(target.Extension.RiscV(target.RiscVFeature.F));
    rv.enable(target.Extension.RiscV(target.RiscVFeature.D));
    rv.enable(target.Extension.RiscV(target.RiscVFeature.C));
    let r_all = api.Context.create(rv);
    let intel = target.x64();
    let x = api.Context.create(intel);
    intel.enable(target.Extension.X86(target.X86Feature.CMOV));
    intel.enable(target.Extension.X86(target.X86Feature.SSE));
    intel.enable(target.Extension.X86(target.X86Feature.SSE2));
    let x_all = api.Context.create(intel);
    let mul = golden.hex("b3027302"[..]);
    assert(r.decode_one(mul, 0u, 0u64).status == target.UNSUPPORTED, 1);
    assert(r_all.decode_one(mul, 0u, 0u64).status == target.OK, 2);
    assert(r.assemble_one("mul x5, x6, x7"[..], 0u64).status == target.UNSUPPORTED, 3);
    assert(r_all.assemble_one("c.addi4spn x9, sp, 0"[..], 0u64).status != target.OK, 4);
    assert(r_all.assemble_one("c.lw x1, 4(x10)"[..], 0u64).status != target.OK, 5);
    assert(r_all.assemble_one("c.lw x9, 3(x10)"[..], 0u64).status != target.OK, 6);
    assert(r_all.decode_one(golden.hex("d3503100"[..]), 0u, 0u64).status == target.INVALID, 7);
    assert(r_all.decode_one(golden.hex("9300"[..]), 0u, 0u64).status == target.TRUNCATED, 8);
    assert(r_all.decode_one(golden.hex("1f00"[..]), 0u, 0u64).status == target.UNSUPPORTED, 9);
    assert(x.decode_one(golden.hex("0f58ca"[..]), 0u, 0u64).status == target.UNSUPPORTED, 10);
    assert(x.assemble_one("addps xmm1, xmm2"[..], 0u64).status == target.UNSUPPORTED, 11);
    assert(x_all.assemble_one("addr8, r9"[..], 0u64).status != target.OK, 12);
    assert(r_all.assemble_one("fadd.s f1, f2, f3, invalid"[..], 0u64).status != target.OK, 13);
    write_str("extension boundaries: OK\n"); 0u
};

func main():USize { run() };
