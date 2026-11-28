import { USIZE_MAX } from "builtins";
import generated from "../xda/gen/aarch64/regs";
import fixture from "./a64_context";
import target from "../xda/core/target";
func run():USize {
    let r = generated.build();
    let pair = generated.Register.D0_D1 as USize;
    assert(r.sub_count(pair) == 2u, 1);
    assert(r.sub_reg(pair, 0u) == generated.Register.D0 as USize, 2);
    assert(r.sub_reg(pair, 1u) == generated.Register.D1 as USize, 3);
    let wide = generated.Register.X0_X1 as USize;
    assert(r.sub_count(wide) == 2u, 4);
    assert(r.sub_reg(wide, 0u) == generated.Register.X0 as USize, 5);
    assert(r.sub_reg(wide, 1u) == generated.Register.X1 as USize, 6);
    assert(generated.Register.X0.name()[..] == "X0"[..], 7);
    assert(generated.register_from_id(USIZE_MAX) == generated.Register.Unknown, 8);
    assert(r.sub_count(USIZE_MAX) == 0u, 9);
    assert(r.sub_reg(USIZE_MAX, 0u) == USIZE_MAX, 10);
    assert(generated.Register.FP.asm_name()[..] == "x29"[..], 11);
    assert(generated.Register.LR.asm_name()[..] == "x30"[..], 12);
    assert(generated.Register.XZR.asm_name()[..] == "xzr"[..], 13);
    assert(generated.Register.D0.vector_name()[..] == "v0"[..], 14);
    assert(generated.Register.Q31.vector_name()[..] == "v31"[..], 15);
    assert(generated.Register.X0.vector_name()[..] == ""[..], 16);
    assert(generated.Register.Unknown.asm_name()[..] == "?"[..], 17);
    assert(generated.asm_catalog().get(USIZE_MAX)[..] == "?"[..], 18);
    # Offset zero in the old LLVM name blob held these valid spellings.
    assert(generated.Register.D7_D8_D9_D10.asm_name()[..] == "D7_D8_D9_D10"[..], 19);
    assert(generated.Register.D10.vector_name()[..] == "v10"[..], 20);
    assert(generated.Register.Q10.vector_name()[..] == "v10"[..], 21);
    let last = generated.RegisterClass.MPR8 as USize;
    let class_count = r.class_names.used;
    assert(last + 1u == class_count and r.class_starts.used == class_count + 1u, 22);
    assert(r.class_starts.get(class_count) == r.class_regs.used, 23);
    assert(r.class_size(last) == 1u and r.class_reg(last, 0u) == generated.Register.ZAB0 as USize, 24);
    assert(r.class_reg(last, 1u) == USIZE_MAX, 25);
    assert(r.class_size(class_count) == 0u and r.class_reg(class_count, 0u) == USIZE_MAX, 26);
    assert(r.class_size(generated.RegisterClass.Unknown as USize) == 0u, 27);
    assert(r.class_reg(USIZE_MAX, 0u) == USIZE_MAX, 28);
    let all = fixture.create(true);
    let good = all.assemble_one("mova z29.b, p6/m, za0h.b[w15, 12]"[..], 0u64);
    assert(good.status == target.OK and good.used == 4u and good.data.len == 4u, 29);
    assert(good.data[0u] == 157ub and good.data[1u] == 121ub and
           good.data[2u] == 2ub and good.data[3u] == 192ub, 30);
    let bad = all.assemble_one("mova z29.b, p6/m, za1h.b[w15, 12]"[..], 0u64);
    assert(bad.status == target.OPERAND_ERROR and bad.used == 0u and bad.data.len == 0u, 31);
    write_str("register methods and SubRegs composition: OK\n");
    0u
};

func main():USize { run() };
