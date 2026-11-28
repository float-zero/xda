# Typed syntax matcher and operand lexer. No instruction spellings or encodings.
import { U64 } from "builtins";
import syntax from "./syntax";
import rounding from "./rounding";
import tables from "./exec";
import model from "./mc";
import op from "./operand";
import arm_names from "../gen/arm/features";
import target from "./target";
import arm_imm from "../isa/arm/immediate";
import arm_branch from "../isa/arm/branch";
class Number { ok:Bool, value:U64, };
class Parsed { ok:Bool, inst:model.Mc, inferred_memory:USize, };
func space(c:UByte):Bool { c == 32ub or c == 9ub };
func lower(c:UByte):UByte { if c >= 65ub and c <= 90ub then { (c as USize + 32u) as UByte } else { c } };
func trim(s:StrView):Str { let a = 0u; let b = s.len; while a < b and space(s[a]) do { a = a + 1u; }; while b > a and space(s[b - 1u]) do { b = b - 1u; }; Str(s[a..b]) };
func equal(a:StrView, b:StrView):Bool {
    if a.len != b.len then { return false; }; let i = 0u;
    while i < a.len do { if lower(a[i]) != lower(b[i]) then { return false; }; i = i + 1u; }; true
};
func number(s:StrView):Number {
    let r = Number { ok = false, value = 0u64 }; let p = 0u; let negative = false; let base = 10u64;
    if p < s.len and (s[p] == 45ub or s[p] == 43ub) then { negative = s[p] == 45ub; p = p + 1u; };
    if p + 2u <= s.len and s[p] == 48ub and lower(s[p + 1u]) == 120ub then { base = 16u64; p = p + 2u; };
    let start = p;
    while p < s.len do {
        let c = lower(s[p]); let digit = if c >= 48ub and c <= 57ub then { (c - 48ub) as U64 } else { if c >= 97ub and c <= 102ub then { (c - 87ub) as U64 } else { 16u64 } };
        if digit >= base or r.value > (0xffffffffffffffffu64 - digit) / base then { return r; };
        r.value = r.value * base + digit; p = p + 1u;
    };
    if p == start or (negative and r.value > 0x8000000000000000u64) then { return r; };
    if negative then { r.value = 0u64 - r.value; }; r.ok = true; r
};
func arm_modified_immediate(s:StrView):Number {
    let separator = 0u;
    while separator < s.len and s[separator] != 44ub do { separator = separator + 1u; };
    let immediate = trim(s[0u..separator]);
    let n = number(immediate[..]);
    if not n.ok then { return n; };
    if separator == s.len then {
        n.value = arm_imm.encode_arm(n.value);
    } else {
        let rotation = trim(s[separator + 1u..s.len]);
        if rotation.len < 2u or rotation[0u] != 35ub then { n.ok = false; return n; };
        let digits = trim(rotation[1u..rotation.len]);
        let r = number(digits[..]);
        if not r.ok then { n.ok = false; return n; };
        n.value = arm_imm.encode_arm_explicit(n.value, r.value);
    };
    n.ok = n.value < 4096u64;
    n
};
func register(t:tables.Tables, text:StrView):USize {
    let i = 1u; while i < t.names.used do { if equal(t.names.get(i)[..], text) then { return i; }; i = i + 1u; }; 0u
};
func register_for(t:tables.Tables, text:StrView, bank:op.Bank):USize {
    let base = op.bank_offset(bank); let k = 0u;
    while k < 32u do {
        let id = t.registers[base + k];
        if id != 0u then {
            if equal(t.names.get(id)[..], text) then { return id; };
            let j = 0u; while j < t.aliases.used do { if t.alias_regs[j] == id and equal(t.aliases.get(j)[..], text) then { return id; }; j = j + 1u; };
        }; k = k + 1u;
    }; 0u
};
class ArmShiftParsed { ok:Bool, value:op.ArmShiftedRegister, };
func arm_shift(t:tables.Tables, text:StrView, bank:op.Bank):ArmShiftParsed {
    let value = op.ArmShiftedRegister { register = 0u, shift = op.ArmShift.Unshifted };
    let result = ArmShiftParsed { ok = false, value = value };
    let separator = 0u;
    while separator < text.len and text[separator] != 44ub do { separator = separator + 1u; };
    if separator == text.len then { return result; };
    let base = trim(text[0u..separator]);
    value.register = register_for(t, base[..], bank);
    if value.register == 0u then { return result; };
    let suffix = trim(text[separator + 1u..text.len]);
    if equal(suffix[..], arm_names.arm_rrx()[..]) then {
        value.shift = op.ArmShift.RotateThroughCarry;
        result.ok = true;
        return result;
    };
    let end = 0u;
    while end < suffix.len and not space(suffix[end]) and suffix[end] != 35ub and suffix[end] != 36ub do { end = end + 1u; };
    let name = Dsa[UByte; end];
    let i = 0u;
    while i < end do { name[i] = lower(suffix[i]); i = i + 1u; };
    let kind = arm_names.arm_shift_kind_by_name(name[..]);
    if kind == op.ArmShiftKind.Unknown then { return result; };
    let amount = trim(suffix[end..suffix.len]);
    if amount.len == 0u then { return result; };
    if amount[0u] == 35ub or amount[0u] == 36ub then {
        let digits = trim(amount[1u..amount.len]);
        let n = number(digits[..]);
        if not n.ok then { return result; };
        if n.value != 0u64 then {
            value.shift = op.ArmShift.Immediate(op.ArmImmediateShift { kind = kind, amount = n.value });
        };
    } else {
        let reg = register_for(t, amount[..], bank);
        if reg == 0u then { return result; };
        value.shift = op.ArmShift.ByRegister(op.ArmRegisterShift { kind = kind, register = reg });
    };
    result.ok = true;
    result
};
func rounding_mode(s:StrView):Number {
    let i = 0u; while i < 8u do { if rounding.valid(i) and equal(rounding.text(i)[..], s) then { return Number { ok = true, value = i as U64 }; }; i = i + 1u; };
    Number { ok = false, value = 0u64 }
};

class MemParsed { ok:Bool, value:op.Memory, width:USize, };
class ArmMemParsed { ok:Bool, value:op.ArmMemory, };
func arm_memory(t:tables.Tables, text:StrView, bank:op.Bank):ArmMemParsed {
    let r = ArmMemParsed { ok = false, value = op.ArmMemory { base = 0u, displacement = op.arm_add(0u64) } };
    if text.len < 3u or text[0u] != 91ub or text[text.len - 1u] != 93ub then { return r; };
    let end = text.len - 1u;
    let comma = 1u;
    while comma < end and text[comma] != 44ub do { comma = comma + 1u; };
    let base = trim(text[1u..comma]);
    r.value.base = register_for(t, base[..], bank);
    if r.value.base == 0u then { return r; };
    if comma < end then {
        let immediate = trim(text[comma + 1u..end]);
        if immediate.len < 2u or immediate[0u] != 35ub then { return r; };
        let digits = trim(immediate[1u..immediate.len]);
        let n = number(digits[..]);
        if not n.ok then { return r; };
        r.value.displacement = if digits[0u] == 45ub then { op.arm_subtract(0u64 - n.value) }
                               else { op.arm_add(n.value) };
    };
    r.ok = true;
    r
};

func memory(t:tables.Tables, text:StrView):MemParsed {
    let r = MemParsed { ok = false, value = op.Memory { base = 0u, scale = 1u, index = 0u, displacement = 0u64, segment = 0u }, width = 0u };
    let p = 0u;
    while p < text.len and text[p] != 91ub do { p = p + 1u; };
    if p >= text.len or text[text.len - 1u] != 93ub then { return r; };
    let qualifier = trim(text[0u..p]);
    if qualifier.len != 0u then {
        if equal(qualifier[..], "byte ptr"[..]) then { r.width = 8u; }
        else { if equal(qualifier[..], "word ptr"[..]) then { r.width = 16u; }
        else { if equal(qualifier[..], "dword ptr"[..]) then { r.width = 32u; }
        else { if equal(qualifier[..], "qword ptr"[..]) then { r.width = 64u; }
        else { if equal(qualifier[..], "xmmword ptr"[..]) then { r.width = 128u; }
        else { return r; }; }; }; }; };
    };
    p = p + 1u; let terms = 0u; let negative = false;
    while p < text.len - 1u do {
        while p < text.len - 1u and space(text[p]) do { p = p + 1u; };
        if p >= text.len - 1u then { break; };
        if text[p] == 43ub or text[p] == 45ub then { negative = text[p] == 45ub; p = p + 1u; }
        else { if terms != 0u then { return r; }; };
        while p < text.len - 1u and space(text[p]) do { p = p + 1u; };
        let start = p;
        while p < text.len - 1u and not space(text[p]) and text[p] != 43ub and text[p] != 45ub and text[p] != 42ub do { p = p + 1u; };
        if start == p then { return r; };
        let token = text[start..p]; let reg = register(t, token);
        while p < text.len - 1u and space(text[p]) do { p = p + 1u; };
        if reg != 0u then {
            if negative then { return r; };
            if p < text.len - 1u and text[p] == 42ub then {
                p = p + 1u; while p < text.len - 1u and space(text[p]) do { p = p + 1u; };
                if p >= text.len - 1u or r.value.index != 0u then { return r; };
                let scale = (text[p] - 48ub) as USize;
                if scale != 1u and scale != 2u and scale != 4u and scale != 8u then { return r; };
                r.value.index = reg; r.value.scale = scale; p = p + 1u;
            } else {
                if r.value.base == 0u then { r.value.base = reg; }
                else { if r.value.index == 0u then { r.value.index = reg; } else { return r; }; };
            };
        } else {
            let n = number(token); if not n.ok then { return r; };
            r.value.displacement = r.value.displacement + (if negative then { 0u64 - n.value } else { n.value });
        }; terms = terms + 1u; negative = false;
    }; r.ok = terms != 0u; r
};
func fence(s:StrView):Number {
    let out = Number { ok = true, value = 0u64 }; if s == "0"[..] then { return out; };
    let i = 0u; while i < s.len do {
        let c = lower(s[i]); let bit = if c == 105ub then { 8u64 } else { if c == 111ub then { 4u64 } else { if c == 114ub then { 2u64 } else { if c == 119ub then { 1u64 } else { 0u64 } } } };
        if bit == 0u64 or (out.value & bit) != 0u64 then { out.ok = false; return out; }; out.value = out.value | bit; i = i + 1u;
    }; out.ok = s.len > 0u; out
};
func parse(t:tables.Tables, d:tables.Instruction, text:StrView):Parsed {
    let r = Parsed { ok = false, inst = model.mc(), inferred_memory = 0u }; r.inst.opcode = d.opcode;
    let seen = Dsa[UByte; d.ops.len]; let j = 0u;
    while j < d.ops.len do { r.inst.push_imm(0u64); j = j + 1u; };
    let p = 0u; let q = 0u;
    while p < d.syntax.len do {
        let index = 0u;
        match d.syntax[p] do {
            syntax.Command.Literal(literal) => {
                let k = 0u;
                while k < literal.len do {
                    if space(literal[k]) then {
                        if p == 0u and (q >= text.len or not space(text[q])) then { return r; };
                        while q < text.len and space(text[q]) do { q = q + 1u; };
                    } else {
                        if q >= text.len or lower(literal[k]) != lower(text[q]) then { return r; }; q = q + 1u;
                    }; k = k + 1u;
                }; p = p + 1u; continue;
            },
            syntax.Command.Operand(value) => { index = value; },
        };
        p = p + 1u; let delimiter = 0ub;
        if p < d.syntax.len then {
            match d.syntax[p] do {
                syntax.Command.Literal(literal) => { let k = 0u; while k < literal.len and space(literal[k]) do { k = k + 1u; }; if k < literal.len then { delimiter = literal[k]; }; },
                syntax.Command.Operand(_) => { return r; },
            };
        };
        let end = q;
        while end < text.len do { if delimiter != 0ub and lower(text[end]) == lower(delimiter) then { break; }; end = end + 1u; };
        let token = trim(text[q..end]); if token.len == 0u or seen[index] != 0ub then { return r; };
        let original = d.ops[index];
        let o = if original.source == op.Source.Tied then { d.ops[original.width] } else { original };
        if o.kind == op.Kind.ShiftedRegister then {
            let shifted = arm_shift(t, token[..], o.bank);
            if not shifted.ok then { return r; };
            r.inst.operands[index] = op.Value.ArmShiftedRegister(shifted.value);
        } else { if o.kind == op.Kind.Register then {
            let spelling = if o.source == op.Source.IndirectRegister and token.len >= 2u and token[0u] == 40ub and token[token.len - 1u] == 41ub then { trim(token[1u..token.len - 1u]) } else { token };
            let reg = if t.arch == target.ARM or t.arch == target.RISCV or o.bank == op.Bank.Vector128 then { register_for(t, spelling[..], o.bank) } else { register(t, spelling[..]) }; if reg == 0u then { return r; }; r.inst.operands[index] = op.Value.Register(reg);
        } else { if o.kind == op.Kind.Memory then {
            if t.arch == target.ARM then {
                let m = arm_memory(t, token[..], o.bank);
                if not m.ok then { return r; };
                r.inst.operands[index] = op.Value.ArmMemory(m.value);
            } else {
                let m = memory(t, token[..]);
                if not m.ok or (m.width != 0u and m.width != o.width) then { return r; };
                if m.width == 0u then { r.inferred_memory = o.width; };
                r.inst.operands[index] = op.Value.Memory(m.value);
            };
        } else {
            let start = 0u;
            if arm_branch.is_relative(o.source) then {
                if token[start] == 35ub then {
                    start = start + 1u;
                    while start < token.len and space(token[start]) do { start = start + 1u; };
                };
                if start == token.len or token[start] == 45ub then { return r; };
            };
            let n = match o.source do {
                op.Source.Fence => { fence(token[..]) },
                op.Source.Rounding => { rounding_mode(token[..]) },
                op.Source.ArmModifiedImmediate => { arm_modified_immediate(token[..]) },
                _ => { number(token[start..token.len]) },
            };
            if not n.ok then { return r; }; r.inst.operands[index] = op.immediate(n.value);
        }; }; }; seen[index] = 1ub; q = end;
    };
    while q < text.len and space(text[q]) do { q = q + 1u; }; if q != text.len then { return r; };
    j = 0u;
    while j < d.ops.len do {
        let o = d.ops[j];
        if o.source == op.Source.Tied and seen[j] != 0ub then {
            if seen[o.width] == 0ub then {
                r.inst.operands[o.width] = r.inst.operands[j];
                seen[o.width] = 1ub;
            } else {
                if not r.inst.is_reg(j) or not r.inst.is_reg(o.width) or r.inst.val(j) != r.inst.val(o.width) then { return r; };
            };
        };
        j = j + 1u;
    };
    j = 0u;
    while j < d.ops.len do {
        let o = d.ops[j];
        if seen[j] == 0ub then {
            if o.source == op.Source.Tied then { r.inst.operands[j] = r.inst.operands[o.width]; }
            else { if o.source == op.Source.Condition then { r.inst.operands[j] = op.immediate(o.width as U64); } else { if o.source == op.Source.Constant then { r.inst.operands[j] = if o.kind == op.Kind.Register then { op.Value.Register(t.registers[op.bank_offset(o.bank) + o.width]) } else { op.immediate(o.width as U64) }; } else { return r; }; }; };
        }; j = j + 1u;
    }; r.ok = true; r
};
func fits(value:U64, width:USize, signed:Bool):Bool {
    if width == 0u or width >= 64u then { return true; };
    let mask = (1u64 << (width as U64)) - 1u64;
    if signed then { return tables.sign(value & mask, width) == value; }; (value & mask) == value
};
export { ArmShiftParsed, arm_modified_immediate, arm_shift, register_for, Number, Parsed, space, trim, equal, number, register, parse, fits };
