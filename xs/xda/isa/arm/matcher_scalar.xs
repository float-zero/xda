# Numeric operands from the ARMAsmParser scalar match classes.
import { U64 } from "builtins";
import asm from "../../core/asm";
import imm from "./immediate";
import shifts from "../../gen/arm/features";
import op from "../../core/operand";
import strbuf from "std/strbuf";

func invalid():asm.Number { asm.Number { ok = false, value = 0u64 } };

func prefixed_number(token:StrView, required:Bool):asm.Number {
    let text = asm.trim(token);
    if text.len > 0u and (text[0u] == 35ub or text[0u] == 36ub) then {
        let body = asm.trim(text[1u..text.len]);
        return asm.number(body[..]);
    };
    if required then { invalid() } else { asm.number(text[..]) }
};

func comma(text:StrView):USize {
    let i = 0u;
    while i < text.len and text[i] != 44ub do { i = i + 1u; };
    i
};

func merge_pair(tokens:Dsa[Str], slot:USize, count:USize):Dsa[Str] {
    if tokens.len != count + 1u or slot + 1u >= tokens.len then { return tokens; };
    let merged = Dsa[Str; count];
    let i = 0u;
    while i < slot do { merged[i] = tokens[i]; i = i + 1u; };
    let text = strbuf.StrBuf.create(32u);
    text.push_str(tokens[slot][..]); text.push_str(","); text.push_str(tokens[slot + 1u][..]);
    merged[slot] = text.to_str();
    i = slot + 1u;
    while i < count do { merged[i] = tokens[i + 1u]; i = i + 1u; };
    merged
};

func separate_shift(tokens:Dsa[Str], slot:USize, count:USize):Dsa[Str] {
    if tokens.len + 1u != count or slot == 0u or slot > tokens.len then { return tokens; };
    let pair = tokens[slot - 1u];
    let split = comma(pair[..]);
    if split == pair.len then { return tokens; };
    let result = Dsa[Str; count];
    let i = 0u;
    while i + 1u < slot do { result[i] = tokens[i]; i = i + 1u; };
    result[slot - 1u] = asm.trim(pair[0u..split]);
    result[slot] = asm.trim(pair[split + 1u..pair.len]);
    i = slot + 1u;
    while i < count do { result[i] = tokens[i - 1u]; i = i + 1u; };
    result
};

class ShiftArgument { kind:op.ArmShiftKind, amount:asm.Number };

func shift_argument(text:StrView):ShiftArgument {
    let end = 0u;
    while end < text.len and not asm.space(text[end]) and text[end] != 35ub and text[end] != 36ub do {
        end = end + 1u;
    };
    let name = Dsa[UByte; end];
    let i = 0u;
    while i < end do {
        let byte = text[i];
        name[i] = if byte >= 65ub and byte <= 90ub then { byte + 32ub } else { byte };
        i = i + 1u;
    };
    ShiftArgument {
        kind = shifts.arm_shift_kind_by_name(name[..]),
        amount = prefixed_number(text[end..text.len], true),
    }
};

func rotate(text:StrView):asm.Number {
    let arg = shift_argument(text);
    let n = arg.amount;
    n.ok = n.ok and arg.kind == op.ArmShiftKind.Ror and n.value <= 24u64 and (n.value & 7u64) == 0u64;
    n.value = n.value >> 3u64;
    n
};

func saturation_shift(text:StrView, thumb:Bool):asm.Number {
    let arg = shift_argument(text);
    let n = arg.amount;
    if not n.ok then { return n; };
    if arg.kind == op.ArmShiftKind.Asr then {
        n.ok = n.value != 0u64 and n.value <= (if thumb then { 31u64 } else { 32u64 });
        n.value = 32u64 | (n.value & 31u64);
    } else {
        n.ok = arg.kind == op.ArmShiftKind.Lsl and n.value <= 31u64;
    };
    n
};

func pack_shift(text:StrView, asr:Bool):asm.Number {
    let arg = shift_argument(text);
    let n = arg.amount;
    if asr then {
        n.ok = n.ok and arg.kind == op.ArmShiftKind.Asr and n.value >= 1u64 and n.value <= 32u64;
        n.value = n.value & 31u64;
    } else {
        n.ok = n.ok and arg.kind == op.ArmShiftKind.Lsl and n.value <= 31u64;
    };
    n
};

func modified(text:StrView):asm.Number {
    let split = comma(text);
    let first = prefixed_number(text[0u..split], false);
    if not first.ok then { return first; };
    if split == text.len then { first.value = imm.encode_arm(first.value); }
    else {
        let rotation = prefixed_number(text[split + 1u..text.len], false);
        if not rotation.ok then { return invalid(); };
        first.value = imm.encode_arm_explicit(first.value, rotation.value);
    };
    first.ok = first.value < 4096u64;
    first
};

union Bitfield { Malformed, OutOfRange, Encoded(USize) };

func bitfield(text:StrView):Bitfield {
    let split = comma(text);
    if split == text.len then { return Bitfield.Malformed; };
    let lsb = prefixed_number(text[0u..split], true);
    let width = prefixed_number(text[split + 1u..text.len], true);
    if not lsb.ok or not width.ok then { return Bitfield.Malformed; };
    if lsb.value > 31u64 or width.value == 0u64 or width.value > 32u64 - lsb.value then {
        return Bitfield.OutOfRange;
    };
    let mask = if width.value == 32u64 then { 0u64 }
        else { ~(((1u64 << width.value) - 1u64) << lsb.value) & 0xffffffffu64 };
    Bitfield.Encoded(mask as USize)
};

func minus_one(text:StrView, maximum:USize):asm.Number {
    let n = prefixed_number(text, false);
    n.ok = n.ok and n.value != 0u64 and n.value <= maximum as U64;
    if n.ok then { n.value = n.value - 1u64; };
    n
};

export { merge_pair, separate_shift, rotate, saturation_shift, pack_shift, modified, Bitfield, bitfield, minus_one };
