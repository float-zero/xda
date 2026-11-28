import fixture from "./a64_context";
import target from "../xda/core/target";
import result from "../xda/core/result";
import model from "../xda/core/instruction";
import names from "../xda/gen/aarch64/opcode";
import regs from "../xda/gen/aarch64/regs";

func failure(value:result.Encoded, status:USize, code:ISize) {
    assert(value.status == status and value.used == 0u and value.data.len == 0u, code);
};

func nop(value:result.Encoded, code:ISize) {
    assert(value.status == target.OK and value.used == 4u and value.data.len == 4u, code);
    assert(value.data[0u] == 31ub and value.data[1u] == 32ub and
           value.data[2u] == 3ub and value.data[3u] == 213ub, code);
};

func run():USize {
    let ctx = fixture.create(false);
    let before = ctx.assemble_one("nop"[..], 0u64);
    nop(before, 1);
    failure(ctx.assemble_one(""[..], 0u64), target.OPERAND_ERROR, 2);
    failure(ctx.assemble_one("b x0"[..], 0u64), target.OPERAND_ERROR, 3);
    failure(ctx.assemble_one("ptrue p0.b"[..], 0u64), target.UNSUPPORTED, 4);
    failure(ctx.assemble_one("b #3"[..], 0u64), target.RANGE_ERROR, 5);
    let incomplete = model.mc();
    incomplete.opcode = model.Opcode.AArch64(names.Opcode.LDRXui);
    incomplete.push_reg(regs.Register.X0 as USize);
    incomplete.push_reg(regs.Register.X1 as USize);
    failure(ctx.encode_matched(incomplete), target.OPERAND_ERROR, 6);
    nop(ctx.assemble_one("nop"[..], 0u64), 7);
    nop(before, 8);
    write_str("A64 assembly failure outputs and same-context reuse: OK\n");
    0u
};

func main():USize { run() };
