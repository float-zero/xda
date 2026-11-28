import a64_fixture from "./a64_context";
import registers from "../xda/gen/aarch64/regs";
import names from "../xda/gen/aarch64/opcode";
import generated from "../xda/gen/aarch64/writer";
import printer from "../xda/isa/aarch64/writer";
import model from "../xda/core/mc";
import strbuf from "std/strbuf";
func run():USize {
    let a = a64_fixture.create(true);
    let w = a.printer;
    let pair = strbuf.StrBuf.create(32u);
    printer.gpr_seq_pairs(w, pair, registers.Register.X0_X1 as USize, 64u);
    assert(pair.to_str()[..] == "x0, x1"[..], 1);
    let vector = strbuf.StrBuf.create(32u);
    printer.record_print_vector_list(w, vector, registers.Register.D0_D1 as USize, 8u, 98u);
    assert(vector.to_str()[..] == "{ v0.8b, v1.8b }"[..], 2);
    let mi = model.mc();
    mi.opcode = names.Opcode.ORRXrs as USize;
    mi.push_reg(registers.Register.X0 as USize);
    mi.push_reg(registers.Register.XZR as USize);
    mi.push_reg(registers.Register.X1 as USize);
    mi.push_imm(0u64);
    let alias = strbuf.StrBuf.create(32u);
    assert(generated.print(w, mi, 0u64, alias), 3);
    assert(alias.to_str()[..] == "mov x0, x1"[..], 4);
    write_str("A64 generated aliases and composite registers: OK\n");
    0u
};
func main():USize { run() };
