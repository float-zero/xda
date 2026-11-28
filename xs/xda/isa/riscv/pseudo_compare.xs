import { U64 } from "builtins";
# Numeric and vector pseudo expansion from LLVM 17 RISCVAsmParser.cpp.
import mc from "../../core/mc";

class MaskInstructions {
    negate:USize,
    xor:USize,
    and_not:USize,
    bit_or:USize,
};

func reg_imm(opcode:USize, dest:USize, source:USize, amount:U64):mc.Mc {
    let inst = mc.mc();
    inst.opcode = opcode;
    inst.push_reg(dest);
    inst.push_reg(source);
    inst.push_imm(amount);
    inst
};

func reg_pair(opcode:USize, dest:USize, left:USize, right:USize):mc.Mc {
    let inst = mc.mc();
    inst.opcode = opcode;
    inst.push_reg(dest);
    inst.push_reg(left);
    inst.push_reg(right);
    inst
};

func extend(inst:mc.Mc, amount:USize, left:USize, right:USize):Dsa[mc.Mc] {
    if amount == 0u or inst.used != 2u or not inst.is_reg(0u) or not inst.is_reg(1u) then { return Dsa[mc.Mc; 0u]; };
    let result = Dsa[mc.Mc; 2u];
    let dest = inst.reg(0u);
    result[0u] = reg_imm(left,dest,inst.reg(1u),amount as U64);
    result[1u] = reg_imm(right,dest,dest,amount as U64);
    result
};

func immediate(inst:mc.Mc, regular:USize, unsigned_zero:USize):Dsa[mc.Mc] {
    if inst.used != 4u or not inst.is_reg(0u) or not inst.is_reg(1u) or not inst.is_imm(2u) then {
        return Dsa[mc.Mc; 0u];
    };
    let amount = inst.val(2u);
    let dest = inst.reg(0u);
    let source = inst.reg(1u);
    let piece = if amount == 0u64 and unsigned_zero != 0u then {
        reg_pair(unsigned_zero,dest,source,source)
    } else { reg_imm(regular,dest,source,amount - 1u64) };
    piece.push(inst.operands[3u]);
    let out = Dsa[mc.Mc; 1u];
    out[0u] = piece;
    out
};

func scalar(inst:mc.Mc, compare:USize, v0:USize, masks:MaskInstructions):Dsa[mc.Mc] {
    if inst.used < 3u or inst.used > 5u then { return Dsa[mc.Mc; 0u]; };
    let dest = inst.reg(0u);
    if inst.used == 3u or (inst.used == 4u and inst.reg(3u) == 0u) then {
        let head = reg_pair(compare,dest,inst.reg(1u),inst.reg(2u));
        head.push_reg(0u);
        let out = Dsa[mc.Mc; 2u];
        out[0u] = head;
        out[1u] = reg_pair(masks.negate,dest,dest,dest);
        return out;
    };
    if inst.used == 4u then {
        if dest == v0 then { return Dsa[mc.Mc; 0u]; };
        let head = reg_pair(compare,dest,inst.reg(1u),inst.reg(2u));
        head.push(inst.operands[3u]);
        let out = Dsa[mc.Mc; 2u];
        out[0u] = head;
        out[1u] = reg_pair(masks.xor,dest,dest,v0);
        return out;
    };
    let temporary = inst.reg(1u);
    if temporary == v0 or temporary == dest then { return Dsa[mc.Mc; 0u]; };
    let head = reg_pair(compare,temporary,inst.reg(2u),inst.reg(3u));
    if dest == v0 then {
        head.push(inst.operands[4u]);
        let out = Dsa[mc.Mc; 2u];
        out[0u] = head;
        out[1u] = reg_pair(masks.and_not,dest,dest,temporary);
        return out;
    };
    head.push_reg(0u);
    let out = Dsa[mc.Mc; 4u];
    out[0u] = head;
    out[1u] = reg_pair(masks.and_not,temporary,v0,temporary);
    out[2u] = reg_pair(masks.and_not,dest,dest,v0);
    out[3u] = reg_pair(masks.bit_or,dest,temporary,dest);
    out
};

export { MaskInstructions, extend, immediate, scalar };
