# Numeric ARM address syntax for generated LLVM memory match classes.
import { U64 } from "builtins";
import asm from "../../core/asm";
import op from "../../core/operand";
import tables from "../../core/exec";

class IndexRegister {
    negative:Bool,
    shifted:op.ArmShiftedRegister,
};

union Offset {
    Absent,
    Immediate(op.ArmDisplacement),
    Register(IndexRegister),
};

class Address {
    base:USize,
    offset:Offset,
};

enum BaseRule { Any, Low, NoPC, NoSPOrPC, PCOnly, SPOnly, MveVector };
enum OffsetRule { Missing, Signed, Unsigned, Negative, Index, Mixed };

func accepted_base(t:tables.Tables, base:USize, rule:BaseRule):Bool {
    if base == 0u then { return false; };
    let bank = op.bank_offset(op.Bank.Integer);
    let sp = t.registers[bank + 13u];
    let pc = t.registers[bank + 15u];
    match rule do {
        BaseRule.Any => { true },
        BaseRule.PCOnly => { base == pc },
        BaseRule.SPOnly => { base == sp },
        BaseRule.NoPC => { base != pc },
        BaseRule.NoSPOrPC => { base != sp and base != pc },
        BaseRule.MveVector => {
            let index = 0u;
            let vectors = op.bank_offset(op.Bank.Vector128);
            while index < 8u do {
                if t.registers[vectors + index] == base then { return true; };
                index = index + 1u;
            };
            false
        },
        BaseRule.Low => {
            let index = 0u;
            while index < 8u do {
                if t.registers[bank + index] == base then { return true; };
                index = index + 1u;
            };
            false
        },
    }
};

func comma(text:StrView):USize {
    let at = 0u;
    while at < text.len and text[at] != 44ub do { at = at + 1u; };
    at
};

func parse_base(t:tables.Tables, text:StrView, bank:op.Bank):Address {
    let result = Address { base = 0u, offset = Offset.Absent };
    if text.len < 3u or text[0u] != 91ub or text[text.len - 1u] != 93ub then { return result; };
    let body = text[1u..text.len - 1u];
    let separator = comma(body);
    let base = asm.trim(body[0u..separator]);
    let register = asm.register_for(t, base[..], bank);
    if register == 0u then { return result; };
    if separator != body.len then {
        let token = asm.trim(body[separator + 1u..body.len]);
        if token.len == 0u then { return result; };
        if token[0u] == 35ub then {
            let value = asm.trim(token[1u..token.len]);
            if value.len == 0u then { return result; };
            let negative = value[0u] == 45ub;
            let first = if negative or value[0u] == 43ub then { 1u } else { 0u };
            let digits = asm.trim(value[first..value.len]);
            if digits.len == 0u or digits[0u] == 45ub or digits[0u] == 43ub then { return result; };
            let magnitude = asm.number(digits[..]);
            if not magnitude.ok then { return result; };
            let displacement = if negative then { op.arm_subtract(magnitude.value) }
                               else { op.arm_add(magnitude.value) };
            result.offset = Offset.Immediate(displacement);
        } else {
            let negative = token[0u] == 45ub;
            let operand = if negative then { asm.trim(token[1u..token.len]) } else { token };
            let shift_at = comma(operand[..]);
            let shifted = op.ArmShiftedRegister { register = 0u, shift = op.ArmShift.Unshifted };
            if shift_at == operand.len then {
                shifted.register = asm.register_for(t, operand[..], op.Bank.Integer);
            } else {
                let parsed = asm.arm_shift(t, operand[..], op.Bank.Integer);
                if parsed.ok then { shifted = parsed.value; };
            };
            if shifted.register == 0u then { return result; };
            result.offset = Offset.Register(IndexRegister { negative = negative, shifted = shifted });
        };
    };
    result.base = register;
    result
};

func parse(t:tables.Tables, text:StrView):Address {
    parse_base(t, text, op.Bank.Integer)
};

func parse_mve_vector(t:tables.Tables, text:StrView):Address {
    parse_base(t, text, op.Bank.Vector128)
};

class MveVectorIndex { base:USize, index:USize, };

func parse_mve_index(t:tables.Tables, text:StrView, scale:USize):MveVectorIndex {
    let result = MveVectorIndex { base = 0u, index = 0u };
    if text.len < 3u or text[0u] != 91ub or text[text.len - 1u] != 93ub then { return result; };
    let body = text[1u..text.len - 1u];
    let first = comma(body);
    if first == body.len then { return result; };
    let base = asm.trim(body[0u..first]);
    let reg = asm.register_for(t, base[..], op.Bank.Integer);
    if not accepted_base(t, reg, BaseRule.NoPC) then { return result; };
    let rest = body[first + 1u..body.len];
    let second = comma(rest);
    if scale == 0u then {
        if second != rest.len then { return result; };
    } else {
        if second == rest.len then { return result; };
        let shift = asm.trim(rest[second + 1u..rest.len]);
        if shift.len < 5u or not asm.equal(shift[0u..4u], "uxtw"[..]) then { return result; };
        let immediate = asm.trim(shift[4u..shift.len]);
        if immediate.len < 2u or immediate[0u] != 35ub then { return result; };
        let amount = asm.trim(immediate[1u..immediate.len]);
        let parsed = asm.number(amount[..]);
        if not parsed.ok or parsed.value != scale as U64 then { return result; };
    };
    let index = asm.trim(rest[0u..second]);
    result.index = asm.register_for(t, index[..], op.Bank.Vector128);
    if accepted_base(t, result.index, BaseRule.MveVector) then { result.base = reg; };
    result
};

export { parse_mve_vector, parse_mve_index };

func parse_pc_literal(t:tables.Tables, text:StrView):Address {
    if text.len == 0u or text[0u] == 91ub then { return parse(t, text); };
    let value = asm.number(if text[0u] == 35ub then { text[1u..text.len] } else { text });
    let pc = t.registers[op.bank_offset(op.Bank.Integer) + 15u];
    if not value.ok then { return Address { base = 0u, offset = Offset.Absent }; };
    Address { base = pc, offset = Offset.Immediate(op.arm_add(value.value)) }
};

func fits_offset(address:Address, rule:OffsetRule, maximum:USize, scale:USize):Bool {
    let allow_signed = rule == OffsetRule.Signed or rule == OffsetRule.Mixed;
    let mask = (1u64 << (scale as U64)) - 1u64;
    match address.offset do {
        Offset.Absent => { rule != OffsetRule.Negative and rule != OffsetRule.Index },
        Offset.Immediate(displacement) => {
            if rule == OffsetRule.Index or rule == OffsetRule.Missing then { return false; };
            match displacement do {
                op.ArmDisplacement.Add(payload) => {
                    let value = payload.bits;
                    rule != OffsetRule.Negative and value <= maximum as U64 and (value & mask) == 0u64
                },
                op.ArmDisplacement.Subtract(payload) => {
                    let value = payload.bits;
                    (allow_signed or rule == OffsetRule.Negative) and value <= maximum as U64 and (value & mask) == 0u64
                },
            }
        },
        Offset.Register(_) => { rule == OffsetRule.Index or rule == OffsetRule.Mixed },
    }
};

func offset_out_of_range(address:Address, rule:OffsetRule, maximum:USize, scale:USize):Bool {
    if rule == OffsetRule.Index or rule == OffsetRule.Missing then { return false; };
    let mask = (1u64 << (scale as U64)) - 1u64;
    match address.offset do {
        Offset.Immediate(displacement) => {
            match displacement do {
                op.ArmDisplacement.Add(payload) => {
                    let value = payload.bits;
                    rule != OffsetRule.Negative and (value > maximum as U64 or (value & mask) != 0u64)
                },
                op.ArmDisplacement.Subtract(payload) => {
                    let value = payload.bits;
                    rule != OffsetRule.Unsigned and (value > maximum as U64 or (value & mask) != 0u64)
                },
            }
        },
        _ => { false },
    }
};

func signed_value(address:Address):U64 {
    match address.offset do {
        Offset.Immediate(displacement) => {
            match displacement do {
                op.ArmDisplacement.Add(value) => { value.bits },
                op.ArmDisplacement.Subtract(value) => { if value.bits == 0u64 then { 0u64 - 2147483648u64 } else { 0u64 - value.bits } },
            }
        },
        _ => { 0u64 },
    }
};

export { Offset, IndexRegister, Address, BaseRule, OffsetRule, parse, parse_pc_literal, accepted_base,
    fits_offset, offset_out_of_range, signed_value };

enum IndexRule { Any, NoShift, Low, Wide, ByteTable, HalfTable };

class IndexPlan {
    ok:Bool,
    register:USize,
    negative:Bool,
    shift:op.ArmShift,
};

func index_plan(t:tables.Tables, address:Address, rule:IndexRule):IndexPlan {
    let result = IndexPlan { ok = true, register = 0u, negative = false, shift = op.ArmShift.Unshifted };
    match address.offset do {
        Offset.Absent => { },
        Offset.Immediate(displacement) => {
            match displacement do {
                op.ArmDisplacement.Add(_) => { },
                op.ArmDisplacement.Subtract(_) => { result.negative = true; },
            };
        },
        Offset.Register(index) => {
            result.register = index.shifted.register;
            result.negative = index.negative;
            result.shift = index.shifted.shift;
            if rule == IndexRule.Low and not accepted_base(t, result.register, BaseRule.Low) then {
                result.ok = false;
                return result;
            };
            if result.negative and (rule == IndexRule.Wide or rule == IndexRule.Low or rule == IndexRule.ByteTable or rule == IndexRule.HalfTable) then {
                result.ok = false;
                return result;
            };
            result.ok = match result.shift do {
                op.ArmShift.Unshifted => { rule != IndexRule.HalfTable },
                op.ArmShift.RotateThroughCarry => { rule == IndexRule.Any },
                op.ArmShift.ByRegister(_) => { false },
                op.ArmShift.Immediate(immediate) => {
                    if rule == IndexRule.HalfTable then {
                        immediate.kind == op.ArmShiftKind.Lsl and immediate.amount == 1u64
                    } else if rule == IndexRule.Wide then {
                        immediate.kind == op.ArmShiftKind.Lsl and immediate.amount <= 3u64
                    } else if rule == IndexRule.Any then {
                        let maximum = if immediate.kind == op.ArmShiftKind.Lsr or immediate.kind == op.ArmShiftKind.Asr then { 32u } else { 31u };
                        immediate.amount <= maximum as U64
                    } else { false }
                },
            };
        },
    };
    result
};

func shift_amount(shift:op.ArmShift):U64 {
    match shift do { op.ArmShift.Immediate(value) => { value.amount & 31u64 }, _ => { 0u64 } }
};

func magnitude(address:Address):U64 {
    match address.offset do {
        Offset.Immediate(displacement) => {
            match displacement do {
                op.ArmDisplacement.Add(value) => { value.bits },
                op.ArmDisplacement.Subtract(value) => { value.bits },
            }
        },
        _ => { 0u64 },
    }
};

export { IndexRule, IndexPlan, index_plan, shift_amount, magnitude };

class AlignedAddress {
    ok:Bool,
    base:USize,
    alignment:USize,
};

func aligned(t:tables.Tables, text:StrView):AlignedAddress {
    let address = AlignedAddress { ok = false, base = 0u, alignment = 0u };
    if text.len < 3u or text[0u] != 91ub or text[text.len - 1u] != 93ub then { return address; };
    let stop = 1u;
    let end = text.len - 1u;
    while stop < end and text[stop] != 58ub do { stop = stop + 1u; };
    let name = asm.trim(text[1u..stop]);
    address.base = asm.register_for(t,name[..],op.Bank.Integer);
    if address.base == 0u then { return address; };
    if stop != end then {
        let token = asm.trim(text[stop + 1u..end]);
        let number = asm.number(token[..]);
        if not number.ok then { return address; };
        match number.value do {
            16u64 => { address.alignment = 2u; },
            32u64 => { address.alignment = 4u; },
            64u64 => { address.alignment = 8u; },
            128u64 => { address.alignment = 16u; },
            256u64 => { address.alignment = 32u; },
            _ => { return address; },
        };
    };
    address.ok = true;
    address
};

export { AlignedAddress, aligned };
