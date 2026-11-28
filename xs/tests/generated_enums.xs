import { USIZE_MAX } from "builtins";
import opcodes from "../xda/gen/aarch64/opcode";
import catalog from "../xda/gen/aarch64/opcode_catalog";
import x86 from "../xda/gen/x86/features";
import arm_opcode from "../xda/gen/arm/opcode";
import arm_catalog from "../xda/gen/arm/opcode_catalog";
import rv_opcode from "../xda/gen/riscv/opcode";
import rv_catalog from "../xda/gen/riscv/opcode_catalog";
import x86_opcode from "../xda/gen/x86/opcode";
import x86_catalog from "../xda/gen/x86/opcode_catalog";
import registers from "../xda/gen/aarch64/regs";
func main():USize {
    assert(opcodes.Opcode.ADDXrr.to_str()[..] == "ADDXrr"[..], 1);
    assert(catalog.opcode_from_id(opcodes.Opcode.ADDXrr as USize) == opcodes.Opcode.ADDXrr, 2);
    assert(x86.Feature.AVX.to_str()[..] == "avx"[..], 3);
    assert(x86.by_name("avx"[..]) == x86.Feature.AVX and x86.atom_from_id(x86.FeatureAtom.FeatureAVX as USize) == x86.FeatureAtom.FeatureAVX, 4);
    assert(registers.Register.X0.to_str()[..] == "X0"[..], 5);
    assert(registers.register_from_id(registers.Register.X0 as USize) == registers.Register.X0, 6);
    assert(catalog.opcode_from_id(USIZE_MAX) == opcodes.Opcode.Unknown, 7);
    assert(opcodes.Opcode.Unknown.to_str()[..] == "?"[..], 8);
    assert(arm_catalog.opcode_from_id(arm_opcode.Opcode.HINT as USize).to_str()[..] == "HINT"[..], 9);
    assert(rv_catalog.opcode_from_id(rv_opcode.Opcode.ADDI as USize).to_str()[..] == "ADDI"[..], 10);
    assert(x86_catalog.opcode_from_id(x86_opcode.Opcode.XACQUIRE_PREFIX as USize).to_str()[..] == "XACQUIRE_PREFIX"[..], 11);
    write_str("generated enum identity/display: OK\n"); 0u
};
