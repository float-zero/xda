import features from "../xda/gen/riscv/features";
import target from "../xda/core/target";
import riscv from "../xda/isa/riscv/context";

func main():USize {
    let none = Dsa[features.Feature; 0u];
    let a = riscv.RiscV.create(64u, features.initialize(none, features.Profile.RV64I, false));
    let maximum = a.assemble_one("li a0, 0xffffffffffffffff"[..], 0xfffffffffffffff0u64);
    assert(maximum.status == target.OK and maximum.used == 4u, 913);
    assert(maximum.data[0u] == 0x13ub and maximum.data[1u] == 0x05ub
        and maximum.data[2u] == 0xf0ub and maximum.data[3u] == 0xffub, 914);
    let decoded = a.decode_one(maximum.data, 0u, 0xfffffffffffffff0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, 915);
    let text = a.format(decoded.inst, 0xfffffffffffffff0u64);
    assert(text[..] == "addi x10, x0, -1"[..], 916);
    let b = riscv.RiscV.create(32u, features.initialize(none, features.Profile.RV32I, false));
    let too_wide = b.assemble_one("li a0, 4294967296"[..], 0u64);
    assert(too_wide.status != target.OK and too_wide.used == 0u, 917);
    let insn = a.assemble_one(".insn i op_imm, 0, x10, x0, -1"[..], 0u64);
    assert(insn.status == target.OK and insn.used == 4u, 918);
    assert(insn.data[0u] == 0x13ub and insn.data[1u] == 0x05ub
        and insn.data[2u] == 0xf0ub and insn.data[3u] == 0xffub, 919);
    let private_key = a.assemble_one(".insn_i 0x13, 0, x10, x0, -1"[..], 0u64);
    assert(private_key.status != target.OK and private_key.used == 0u, 920);
    0u
};
