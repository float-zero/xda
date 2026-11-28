import { U64 } from "builtins";
# Numeric integer materialization from LLVM 17.0.6 RISCVMatInt.cpp.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import asm from "../../core/asm";
import tables from "../../core/exec";

enum StepKind { Upper, Add, AddWord, ShiftLeft, ShiftLeftWord, ShiftRight,
                ZeroExtendWord, Pack, BitSet, BitClear, Shift1Add, Shift2Add,
                Shift3Add, RotateRight, VendorRotateRight };
class Step { kind:StepKind, value:U64, };
class Sequence { steps:Dsa[Step], length:USize, };
class Features { rv64:Bool, zba:Bool, zbkb:Bool, zbs:Bool, zbb:Bool,
                 theadbb:Bool, fuse_upper_add:Bool, };

func sequence():Sequence { Sequence { steps = Dsa[Step; 8u], length = 0u } };
func append(result:Sequence, kind:StepKind, value:U64) {
    assert(result.length < result.steps.len, 52);
    result.steps[result.length] = Step { kind = kind, value = value };
    result.length = result.length + 1u;
};
func negative(value:U64):Bool { (value >> 63u64) != 0u64 };
func extend(value:U64, width:USize):U64 {
    tables.sign(value & ((1u64 << (width as U64)) - 1u64), width)
};
func signed_shift(value:U64, amount:USize):U64 {
    tables.sign(value >> (amount as U64), 64u - amount)
};
func trailing_zeros(value:U64):USize {
    if value == 0u64 then { return 64u; };
    let count = 0u;
    while ((value >> (count as U64)) & 1u64) == 0u64 do { count = count + 1u; };
    count
};
func leading_zeros(value:U64):USize {
    if value == 0u64 then { return 64u; };
    let count = 0u;
    while ((value >> ((63u - count) as U64)) & 1u64) == 0u64 do { count = count + 1u; };
    count
};
func population(value:U64):USize {
    let count = 0u;
    while value != 0u64 do {
        count = count + 1u;
        value = value & (value - 1u64);
    };
    count
};
func base(value:U64, features:Features, result:Sequence) {
    if features.zbs and value != 0u64 and (value & (value - 1u64)) == 0u64 and
       (not asm.fits(value, 32u, true) or value == 2048u64) then {
        append(result, StepKind.BitSet, trailing_zeros(value) as U64);
        return;
    };
    if asm.fits(value, 32u, true) then {
        let high = ((value + 2048u64) >> 12u64) & 1048575u64;
        let low = extend(value, 12u);
        if high != 0u64 then { append(result, StepKind.Upper, high); };
        if low != 0u64 or high == 0u64 then {
            append(result, if features.rv64 and high != 0u64 then { StepKind.AddWord }
                         else { StepKind.Add }, low);
        };
        return;
    };
    assert(features.rv64, 52);
    let low = extend(value, 12u);
    let high = value - low;
    let shift = 0u;
    let unsigned_word = false;
    if not asm.fits(high, 32u, true) then {
        shift = trailing_zeros(high);
        high = signed_shift(high, shift);
        if shift > 12u and not asm.fits(high, 12u, true) then {
            let shifted = high << 12u64;
            if asm.fits(shifted, 32u, true) then {
                shift = shift - 12u;
                high = shifted;
            } else if features.zba and shifted <= 0xffffffffu64 then {
                shift = shift - 12u;
                high = shifted | 0xffffffff00000000u64;
                unsigned_word = true;
            };
        };
        if features.zba and high <= 0xffffffffu64 and not asm.fits(high, 32u, true) then {
            high = high | 0xffffffff00000000u64;
            unsigned_word = true;
        };
    };
    base(high, features, result);
    if shift != 0u then {
        append(result, if unsigned_word then { StepKind.ShiftLeftWord } else { StepKind.ShiftLeft }, shift as U64);
    };
    if low != 0u64 then { append(result, StepKind.Add, low); };
};

func alternative(result:Sequence, value:U64, features:Features, last:StepKind,
                 immediate:U64, force:Bool):Sequence {
    let candidate = sequence();
    base(value, features, candidate);
    if force or candidate.length + 1u < result.length then {
        append(candidate, last, immediate);
        return candidate;
    };
    result
};
class Factor { value:U64, kind:StepKind, eligible:Bool, };
func factor(value:U64, divisor:U64, kind:StepKind):Factor {
    let neg = negative(value);
    let magnitude = if neg then { 0u64 - value } else { value };
    let quotient = magnitude / divisor;
    let signed = if neg then { 0u64 - quotient } else { quotient };
    Factor { value = signed, kind = kind, eligible = tables.remainder(magnitude, divisor) == 0u64 and asm.fits(signed, 32u, true) }
};
func select_factor(value:U64):Factor {
    let triple = factor(value, 3u64, StepKind.Shift1Add);
    if triple.eligible then { return triple; };
    let quintuple = factor(value, 5u64, StepKind.Shift2Add);
    if quintuple.eligible then { return quintuple; };
    factor(value, 9u64, StepKind.Shift3Add)
};
func rotation(value:U64):USize {
    let leading = leading_zeros(~value);
    let trailing = trailing_zeros(~value);
    if trailing > 0u and trailing < 64u and leading + trailing > 52u then { return 64u - trailing; };
    let upper = trailing_zeros(((~value) >> 32u64) | 0xffffffff00000000u64);
    let count = leading_zeros((~value) << 32u64);
    let lower = if count > 32u then { 32u } else { count };
    if upper < 32u and upper + lower > 52u then { return 32u - upper; };
    0u
};
func generate(input:U64, features:Features):Sequence {
    let value = if features.rv64 then { input } else { extend(input, 32u) };
    let result = sequence();
    base(value, features, result);
    if (value & 4095u64) != 0u64 and (value & 1u64) == 0u64 and result.length >= 2u then {
        let zeros = trailing_zeros(value);
        let shifted = signed_shift(value, zeros);
        result = alternative(result, shifted, features, StepKind.ShiftLeft, zeros as U64,
                             asm.fits(shifted, 6u, true) and not features.fuse_upper_add);
    };
    if result.length <= 2u then { return result; };
    if not negative(value) then {
        let zeros = leading_zeros(value);
        let shifted = value << (zeros as U64);
        result = alternative(result, shifted | ((1u64 << (zeros as U64)) - 1u64), features, StepKind.ShiftRight, zeros as U64, false);
        result = alternative(result, shifted, features, StepKind.ShiftRight, zeros as U64, false);
        if zeros == 32u and features.zba then {
            result = alternative(result, value | 0xffffffff00000000u64, features, StepKind.ZeroExtendWord, 0u64, false);
        };
    };
    let low = extend(value, 32u);
    if result.length > 2u and features.zbkb and low == tables.sign(value >> 32u64, 32u) then {
        result = alternative(result, low, features, StepKind.Pack, 0u64, false);
    };
    if result.length > 2u and features.zbs then {
        let neg = negative(value);
        let updated = if neg then { value | 0x80000000u64 } else { value & ~0x80000000u64 };
        let step = if neg then { StepKind.BitClear } else { StepKind.BitSet };
        if asm.fits(updated, 32u, true) then { result = alternative(result, updated, features, step, 31u64, false); };
        let candidate = sequence();
        base(low, features, candidate);
        let bits = (if negative(low) then { ~value } else { value }) >> 32u64;
        if low != 0u64 and candidate.length + population(bits) < result.length then {
            let bit_step = if negative(low) then { StepKind.BitClear } else { StepKind.BitSet };
            while bits != 0u64 do {
                append(candidate, bit_step, (trailing_zeros(bits) + 32u) as U64);
                bits = bits & (bits - 1u64);
            };
            result = candidate;
        };
    };
    if result.length > 2u and features.zba then {
        let quotient = select_factor(value);
        if quotient.eligible then {
            result = alternative(result, quotient.value, features, quotient.kind, 0u64, false);
        } else {
            let rounded = select_factor((value + 2048u64) & ~4095u64);
            if rounded.eligible then {
                let candidate = sequence();
                base(rounded.value, features, candidate);
                if candidate.length + 2u < result.length then {
                    append(candidate, rounded.kind, 0u64);
                    append(candidate, StepKind.Add, extend(value, 12u));
                    result = candidate;
                };
            };
        };
    };
    if result.length > 2u and (features.zbb or features.theadbb) then {
        let rotate = rotation(value);
        if rotate != 0u then {
            result = sequence();
            append(result, StepKind.Add, (value << (rotate as U64)) | (value >> ((64u - rotate) as U64)));
            append(result, if features.zbb then { StepKind.RotateRight } else { StepKind.VendorRotateRight }, rotate as U64);
        };
    };
    result
};

export { StepKind, Features, generate };
