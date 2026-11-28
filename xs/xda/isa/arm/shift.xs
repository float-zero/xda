# LLVM ARM DecodeSORegImmOperand / DecodeSORegRegOperand and code emitter ABI.
import { U64 } from "builtins";
import tables from "../../core/exec";
import op from "../../core/operand";
import names from "../../gen/arm/features";

class Decoded { valid:Bool, value:op.ArmShiftedRegister, };
union Encoded { Encodable(USize), InvalidOperand, OutOfRange };

func decode(t:tables.Tables, source:op.Source, allowed:USize, raw:USize):Decoded {
    let bank = op.bank_offset(op.Bank.Integer);
    let base = raw & 15u;
    let reg = t.registers[bank + base];
    let valid = reg != 0u and (allowed & (1u << base)) != 0u;
    let kind = names.arm_shift_kind_from_bits((raw >> 5u) & 3u);
    if kind == op.ArmShiftKind.Unknown then { valid = false; };
    let shift = op.ArmShift.Unshifted;
    if source == op.Source.ArmShiftRegister then {
        let amount = (raw >> 8u) & 15u;
        let amount_reg = t.registers[bank + amount];
        valid = valid and amount_reg != 0u and (allowed & (1u << amount)) != 0u;
        shift = op.ArmShift.ByRegister(op.ArmRegisterShift { kind = kind, register = amount_reg });
    } else {
        let amount = raw >> 7u;
        if amount != 0u then {
            shift = op.ArmShift.Immediate(op.ArmImmediateShift { kind = kind, amount = amount as U64 });
        } else {
            match kind do {
                op.ArmShiftKind.Lsl => { },
                op.ArmShiftKind.Unknown => { },
                op.ArmShiftKind.Ror => { shift = op.ArmShift.RotateThroughCarry; },
                _ => { shift = op.ArmShift.Immediate(op.ArmImmediateShift { kind = kind, amount = 32u64 }); },
            };
        };
    };
    Decoded { valid = valid, value = op.ArmShiftedRegister { register = reg, shift = shift } }
};

func register_bits(t:tables.Tables, o:tables.Operand, id:USize):USize {
    let bank = op.bank_offset(o.bank);
    let i = 0u;
    while i < 16u do {
        if t.registers[bank + i] == id and id != 0u and (o.allowed & (1u << i)) != 0u then { return i; };
        i = i + 1u;
    };
    16u
};

func encode(t:tables.Tables, o:tables.Operand, value:op.ArmShiftedRegister):Encoded {
    let base = register_bits(t, o, value.register);
    if base >= 16u then { return Encoded.InvalidOperand; };
    let by_register = o.source == op.Source.ArmShiftRegister;
    match value.shift do {
        op.ArmShift.Unshifted => {
            if by_register then { Encoded.InvalidOperand } else { Encoded.Encodable(base) }
        },
        op.ArmShift.RotateThroughCarry => {
            if by_register then { Encoded.InvalidOperand }
            else { Encoded.Encodable(base | (op.ArmShiftKind.Ror.encoding() << 5u)) }
        },
        op.ArmShift.ByRegister(shift) => {
            if not by_register or shift.kind == op.ArmShiftKind.Unknown then { return Encoded.InvalidOperand; };
            let amount = register_bits(t, o, shift.register);
            if amount >= 16u then { return Encoded.InvalidOperand; };
            Encoded.Encodable(base | (shift.kind.encoding() << 5u) | (amount << 8u))
        },
        op.ArmShift.Immediate(shift) => {
            if by_register or shift.kind == op.ArmShiftKind.Unknown then { return Encoded.InvalidOperand; };
            let wide_amount = shift.kind == op.ArmShiftKind.Lsr or shift.kind == op.ArmShiftKind.Asr;
            let max = if wide_amount then { 32u } else { 31u };
            if shift.amount > max as U64 then { return Encoded.OutOfRange; };
            if shift.amount == 0u64 then { return Encoded.Encodable(base); };
            Encoded.Encodable(base | (shift.kind.encoding() << 5u) | (((shift.amount & 31u64) as USize) << 7u))
        },
    }
};

export { Decoded, Encoded, decode, encode };
