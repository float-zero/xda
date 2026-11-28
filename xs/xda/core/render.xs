# Typed assembly syntax and operand rendering.
import { U64 } from "builtins";
import syntax from "./syntax";
import rounding from "./rounding";
import tables from "./exec";
import model from "./mc";
import op from "./operand";
import arm_names from "../gen/arm/features";
import arm_imm from "../isa/arm/immediate";
import arm_branch from "../isa/arm/branch";
import numbers from "./number_format";
import strbuf from "std/strbuf";
func reg(out:strbuf.StrBuf, t:tables.Tables, value:USize) {
    if value < t.names.used then { out.push_str(t.names.get(value)[..]); };
};
func memory(out:strbuf.StrBuf, t:tables.Tables, m:op.Memory, width:USize) {
    if width == 8u then { out.push_str("byte ptr "); };
    if width == 16u then { out.push_str("word ptr "); };
    if width == 32u then { out.push_str("dword ptr "); };
    if width == 64u then { out.push_str("qword ptr "); };
    if width == 128u then { out.push_str("xmmword ptr "); };
    out.push_str("["); let term = false;
    if m.base != 0u then { reg(out, t, m.base); term = true; };
    if m.index != 0u then {
        if term then { out.push_str(" + "); }; reg(out, t, m.index);
        if m.scale != 1u then { out.push_str("*"); out.push_usize(m.scale); }; term = true;
    };
    if m.displacement != 0u64 or not term then {
        if term then {
            if (m.displacement >> 63u64) != 0u64 then { out.push_str(" - "); numbers.write_unsigned(out, 0u64 - m.displacement); }
            else { out.push_str(" + "); numbers.write_unsigned(out, m.displacement); };
        } else { numbers.write_signed(out, m.displacement); };
    }; out.push_str("]");
};
func arm_memory(out:strbuf.StrBuf, t:tables.Tables, m:op.ArmMemory) {
    out.push_str("[");
    reg(out, t, m.base);
    match m.displacement do {
        op.ArmDisplacement.Add(magnitude) => {
            if magnitude.bits != 0u64 then { out.push_str(", #"); numbers.write_unsigned(out, magnitude.bits); };
        },
        op.ArmDisplacement.Subtract(magnitude) => { out.push_str(", #-"); numbers.write_unsigned(out, magnitude.bits); },
    };
    out.push_str("]");
};
func arm_shift(out:strbuf.StrBuf, t:tables.Tables, value:op.ArmShiftedRegister) {
    reg(out, t, value.register);
    match value.shift do {
        op.ArmShift.Unshifted => { },
        op.ArmShift.RotateThroughCarry => { out.push_str(", "); out.push_str(arm_names.arm_rrx()[..]); },
        op.ArmShift.Immediate(shift) => {
            out.push_str(", "); out.push_str(shift.kind.name()[..]);
            out.push_str(" #"); numbers.write_unsigned(out, shift.amount);
        },
        op.ArmShift.ByRegister(shift) => {
            out.push_str(", "); out.push_str(shift.kind.name()[..]);
            out.push_str(" "); reg(out, t, shift.register);
        },
    };
};
func operand(out:strbuf.StrBuf, t:tables.Tables, value:op.Value, width:USize) {
    match value do {
        op.Value.Register(id) => { reg(out, t, id); },
        op.Value.Immediate(imm) => { numbers.write_signed(out, imm.bits); },
        op.Value.Memory(mem) => { memory(out, t, mem, width); },
        op.Value.ArmMemory(mem) => { arm_memory(out, t, mem); },
        op.Value.ArmDisplacement(offset) => {
            match offset do {
                op.ArmDisplacement.Add(magnitude) => { numbers.write_unsigned(out, magnitude.bits); },
                op.ArmDisplacement.Subtract(magnitude) => {
                    out.push_str("-"); numbers.write_unsigned(out, magnitude.bits);
                },
            };
        },
        op.Value.ArmShiftedRegister(shift) => { arm_shift(out, t, shift); },
    };
};
func fence(out:strbuf.StrBuf, value:U64) {
    if value == 0u64 then { out.push_str("0"); };
    if (value & 8u64) != 0u64 then { out.push_str("i"); };
    if (value & 4u64) != 0u64 then { out.push_str("o"); };
    if (value & 2u64) != 0u64 then { out.push_str("r"); };
    if (value & 1u64) != 0u64 then { out.push_str("w"); };
};
func arm_modified_immediate(out:strbuf.StrBuf, encoded:U64) {
    let canonical = arm_imm.decode_arm(encoded);
    if arm_imm.encode_arm(canonical) == encoded then {
        numbers.write_signed(out, canonical);
    } else {
        numbers.write_unsigned(out, encoded & 255u64);
        out.push_str(", #");
        numbers.write_unsigned(out, (encoded >> 8u64) * 2u64);
    };
};
func format_at(t:tables.Tables, mi:model.Mc, address:U64, mode:USize):Str {
    let row = 0u;
    while row < t.rows.len do {
        if (t.rows[row].modes & mode) != 0u and t.rows[row].opcode == mi.opcode and mi.used == t.rows[row].ops.len then {
            let matched = true; let j = 0u;
            while j < t.rows[row].ops.len do {
                let o = t.rows[row].ops[j];
                if o.source == op.Source.Condition then {
                    if not mi.is_imm(j) or mi.val(j) != o.width as U64 then { matched = false; };
                }; j = j + 1u;
            }; if matched then { break; };
        }; row = row + 1u;
    }; if row == t.rows.len then { return Str(""); };
    let d = t.rows[row]; let out = strbuf.StrBuf.create(128u); let i = 0u;
    while i < d.syntax.len do {
        match d.syntax[i] do {
            syntax.Command.Literal(text) => { out.push_str(text[..]); },
            syntax.Command.Operand(index) => {
                let source = d.ops[index].source;
                if arm_branch.is_relative(source) then {
                    out.push_str("0x");
                    numbers.write_hex(out, arm_branch.destination(source, address, mi.val(index)));
                    i = i + 1u;
                    continue;
                };
                match source do {
                    op.Source.Fence => { fence(out, mi.val(index)); },
                    op.Source.Rounding => { out.push_str(rounding.text(mi.val(index) as USize)[..]); },
                    op.Source.IndirectRegister => { out.push_str("("); reg(out, t, mi.reg(index)); out.push_str(")"); },
                    op.Source.ArmModifiedImmediate => { arm_modified_immediate(out, mi.val(index)); },
                    _ => { operand(out, t, mi.operands[index], d.ops[index].width); },
                };
            },
        }; i = i + 1u;
    }; out.to_str()
};
func format(t:tables.Tables, mi:model.Mc):Str { format_at(t, mi, 0u64, 3u) };
