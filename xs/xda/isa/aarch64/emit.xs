import { U64 } from "builtins";
# Numeric operand helpers for the generated AArch64 encoder.
import enc from "./encoder";
import model from "../../core/mc";
import regs from "../../core/regs";

class Bits { value:U64 };
union OperandBits { Invalid, Value(Bits) };

func operand_bits(value:U64):OperandBits { OperandBits.Value(Bits { value = value }) };

func checked_helper_value(r:regs.Regs, h:enc.Operation, mi:model.Mc, o:USize):OperandBits {
    if o >= mi.used or o >= mi.operands.len then { return OperandBits.Invalid; };
    let value = mi.val(o);
    let valid_reg = mi.is_reg(o) and mi.reg(o) != 0u and mi.reg(o) < r.enc.used;
    match h do {
        enc.Operation.Machine => {
            if valid_reg then { return operand_bits((r.enc.get(mi.reg(o))) as U64); };
        },
        enc.Operation.RegisterOffset(base) => {
            if valid_reg and value >= (base as U64) then { return operand_bits((value - (base as U64)) as U64); };
            return OperandBits.Invalid;
        },
        enc.Operation.RegisterMultiple(divisor) => {
            if valid_reg and divisor != 0u then {
                let encoding = r.enc.get(mi.reg(o));
                if encoding % divisor == 0u then { return operand_bits((encoding / divisor) as U64); };
            };
            return OperandBits.Invalid;
        },
        enc.Operation.StridedRegister(stride) => {
            if not valid_reg then { return OperandBits.Invalid; };
            let encoding = r.enc.get(mi.reg(o));
            if stride == 2u then {
                return operand_bits((((encoding & 16u) >> 1u) | (encoding & 7u)) as U64);
            };
            if stride == 4u then {
                return operand_bits((((encoding & 16u) >> 2u) | (encoding & 3u)) as U64);
            };
            return OperandBits.Invalid;
        },
        _ => { },
    };
    if not mi.is_imm(o) then { return OperandBits.Invalid; };
    match h do {
        enc.Operation.Machine => { operand_bits(value) },
        enc.Operation.Identity => { operand_bits(value) },
        enc.Operation.MoveWideImmediate => { operand_bits(value) },
        enc.Operation.VectorShiftLeft(width) => { operand_bits((value - (width as U64)) as U64) },
        enc.Operation.VectorShiftRight(width) => { operand_bits(((width as U64) - value) as U64) },
        enc.Operation.FixedPointScale => { operand_bits((64u64 - value) as U64) },
        enc.Operation.Increment => { operand_bits((value - 1u64) as U64) },
        enc.Operation.AddSubImmediate => {
            if o + 1u >= mi.operands.len or not mi.is_imm(o + 1u) then { return OperandBits.Invalid; };
            let shift = mi.val(o + 1u);
            if shift == 0u64 then { return operand_bits(value); };
            if shift == 12u64 then { return operand_bits((value | (1u64 << 12u64)) as U64); };
            OperandBits.Invalid
        },
        enc.Operation.OptionalShift8 => {
            if o + 1u >= mi.operands.len or not mi.is_imm(o + 1u) then { return OperandBits.Invalid; };
            let shift = mi.val(o + 1u);
            if shift == 0u64 then { return operand_bits((value & 255u64) as U64); };
            if shift == 8u64 then { return operand_bits(((value & 255u64) | (1u64 << 8u64)) as U64); };
            OperandBits.Invalid
        },
        enc.Operation.MemoryExtend => {
            if value > 1u64 or o + 1u >= mi.operands.len or not mi.is_imm(o + 1u) then {
                return OperandBits.Invalid;
            };
            let shift = mi.val(o + 1u);
            if shift > 1u64 then { return OperandBits.Invalid; };
            operand_bits(((value << 1u64) | shift) as U64)
        },
        enc.Operation.MoveVectorShift => {
            let shift = value & 63u64;
            if shift == 8u64 then { return operand_bits(0u64); };
            if shift == 16u64 then { return operand_bits(1u64); };
            OperandBits.Invalid
        },
        enc.Operation.VectorShift => {
            if value <= 24u64 and (value & 7u64) == 0u64 then { return operand_bits((value / 8u64) as U64); };
            OperandBits.Invalid
        },
        _ => { OperandBits.Invalid },
    }
};
