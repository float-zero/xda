import { USIZE_MAX } from "builtins";
import a64_fixture from "./a64_context";
import sem from "../xda/isa/aarch64/semantics";
import matcher from "../xda/isa/aarch64/matcher";
import opnd from "../xda/isa/aarch64/opnd";
import model from "../xda/core/mc";
import generated from "../xda/gen/aarch64/emit";
import names from "../xda/gen/aarch64/opcode";
import regs from "../xda/gen/aarch64/regs";
func run():USize {
    let context = a64_fixture.create(true);
    let state = context.assembly_state();
    let parsed = opnd.p_new(state.ri, "nop"[..]);
    let inst = model.mc();
    inst.push_imm(123u64);
    assert(not matcher.render_operand(state.m, parsed, sem.Conversion.Unsupported, opnd.imm_opnd(7u64), inst), 971);
    assert(not matcher.render_operand(state.m, parsed, sem.Conversion.RegOperands, opnd.imm_opnd(7u64), inst), 972);
    assert(inst.used == 1u and inst.val(0u) == 123u64, 973);
    inst.clear();
    inst.opcode = names.Opcode.LDRXui as USize;
    inst.push_reg(regs.Register.X0 as USize);
    inst.push_reg(regs.Register.X1 as USize);
    assert(generated.encode(context.regs, inst) == USIZE_MAX, 974);
    write_str("invalid A64 conversions and incomplete encodings reject: OK\n");
    0u
};
func main():USize { run() };
