# Lex numeric ARM operands before applying generated match-class constraints.
import { U64 } from "builtins";
import asm from "../../core/asm";
import branch from "./branch";
import fixed from "../../core/fixed_lexer";
import imm from "./immediate";
import shifts from "../../gen/arm/features";
import op from "../../core/operand";
import tables from "../../core/exec";
import strbuf from "std/strbuf";
import thumb_stream from "./thumb_stream";

func immediate(text:StrView):asm.Number {
    let start = if text.len != 0u and text[0u] == 35ub then { 1u } else { 0u };
    while start < text.len and asm.space(text[start]) do { start = start + 1u; };
    asm.number(text[start..text.len])
};

# The generated matcher chooses these views from its LLVM match classes.

enum SuffixOrder { None, Condition, Flags, FlagsCondition, ConditionFlags, Vector };

class TextLine {
    ok:Bool,
    mnemonic:Str,
    base:Str,
    types:Dsa[Str],
    operands:Dsa[Str],
};

class Suffixes {
    base:Str,
    condition:Str,
    flags:Str,
    types:Dsa[Str],
    operands:Dsa[Str],
};

func split_text(text:StrView, limit:USize):TextLine {
    let parsed = fixed.split(text, limit, fixed.TargetSyntax.Arm);
    let line = TextLine { ok = false, mnemonic = Str(""), base = Str(""),
        types = Dsa[Str; 0u], operands = parsed.operands };
    line.ok = parsed.ok and set_mnemonic(line, parsed.mnemonic[..]);
    line
};

func set_mnemonic(line:TextLine, mnemonic:StrView):Bool {
    let base_end = 0u;
    while base_end < mnemonic.len and mnemonic[base_end] != 46ub do { base_end = base_end + 1u; };
    if base_end == 0u then { return false; };
    let count = 0u;
    let at = base_end;
    while at < mnemonic.len do {
        if mnemonic[at] == 46ub then {
            if at + 1u == mnemonic.len or mnemonic[at + 1u] == 46ub then { return false; };
            count = count + 1u;
        };
        at = at + 1u;
    };
    line.base = Str(mnemonic[0u..base_end]);
    line.types = Dsa[Str; count];
    let i = 0u;
    at = base_end;
    while at < mnemonic.len do {
        let end = at + 1u;
        while end < mnemonic.len and mnemonic[end] != 46ub do { end = end + 1u; };
        line.types[i] = Str(mnemonic[at..end]);
        i = i + 1u;
        at = end;
    };
    line.mnemonic = Str(mnemonic);
    true
};

func strip_vector_suffix(line:TextLine, condition:thumb_stream.VectorPredicate):Bool {
    if line.base.len < 2u then { return false; };
    let end = line.base.len - 1u;
    let suffix = match condition do {
        thumb_stream.VectorPredicate.Then => { 116ub },
        thumb_stream.VectorPredicate.Else => { 101ub },
    };
    if (line.base[end] | 32ub) != suffix then { return false; };
    line.base = Str(line.base[0u..end]);
    true
};

func suffixes(line:TextLine, flags:Bool, condition:Bool):Suffixes {
    let end = line.base.len;
    let pred = Str("");
    let status = Str("");
    if condition then { pred = Str(line.base[end - 2u..end]); end = end - 2u; };
    if flags then { status = Str(line.base[end - 1u..end]); end = end - 1u; };
    Suffixes {
        base = Str(line.base[0u..end]), condition = pred, flags = status,
        types = line.types, operands = line.operands,
    }
};

func decorated(view:Suffixes, order:SuffixOrder):Dsa[Str] {
    let shape = match order do {
        SuffixOrder.None => { 0u },
        SuffixOrder.Flags => { 1u },
        SuffixOrder.Vector => { 1u },
        SuffixOrder.Condition => { 1u },
        SuffixOrder.FlagsCondition => { 2u },
        SuffixOrder.ConditionFlags => { 2u },
    };
    let result = Dsa[Str; shape + view.types.len + view.operands.len];
    match order do {
        SuffixOrder.None => { },
        SuffixOrder.Vector => { result[0u] = Str(""); },
        SuffixOrder.Flags => { result[0u] = view.flags; },
        SuffixOrder.Condition => { result[0u] = view.condition; },
        SuffixOrder.FlagsCondition => { result[0u] = view.flags; result[1u] = view.condition; },
        SuffixOrder.ConditionFlags => { result[0u] = view.condition; result[1u] = view.flags; },
    };
    let i = 0u;
    while i < view.types.len do { result[shape + i] = view.types[i]; i = i + 1u; };
    i = 0u;
    while i < view.operands.len do {
        result[shape + view.types.len + i] = view.operands[i];
        i = i + 1u;
    };
    result
};


func arm_modified(text:StrView):asm.Number {
    let token = asm.trim(text);
    if token.len == 0u or token[0u] != 35ub then { return asm.Number { ok = false, value = 0u64 }; };
    let body = asm.trim(token[1u..token.len]);
    asm.arm_modified_immediate(body[..])
};

func thumb_modified(text:StrView):asm.Number {
    let value = immediate(text);
    if value.ok then { value.ok = imm.encode_thumb(value.value) < 4096u64; };
    value
};

func shift_suffix(text:StrView):Bool {
    if asm.equal(text,shifts.arm_rrx()[..]) then { return true; };
    let end = 0u;
    while end < text.len and not asm.space(text[end]) and text[end] != 35ub do { end = end + 1u; };
    if end == 0u or end == text.len then { return false; };
    let name = Dsa[UByte; end];
    let i = 0u;
    while i < end do {
        let byte = text[i];
        name[i] = if byte >= 65ub and byte <= 90ub then { byte + 32ub } else { byte };
        i = i + 1u;
    };
    shifts.arm_shift_kind_by_name(name[..]) != op.ArmShiftKind.Unknown
};

func combine_shifts(parts:Dsa[Str]):Dsa[Str] {
    let out = Dsa[Str;parts.len];
    let used = 0u;
    let i = 0u;
    while i < parts.len do {
        out[used] = parts[i];
        if i + 1u < parts.len and shift_suffix(parts[i + 1u][..]) then {
            let combined = strbuf.StrBuf.create(24u);
            combined.push_str(parts[i][..]);
            combined.push_str(", ");
            combined.push_str(parts[i + 1u][..]);
            out[used] = combined.to_str();
            i = i + 1u;
        };
        used = used + 1u;
        i = i + 1u;
    };
    fixed.exact(out,used)
};

func shifted(t:tables.Tables, text:StrView, by_register:Bool):asm.ArmShiftParsed {
    let result = asm.arm_shift(t,text,op.Bank.Integer);
    if not result.ok then { return result; };
    result.ok = match result.value.shift do {
        op.ArmShift.ByRegister(_) => { by_register },
        op.ArmShift.Unshifted => { not by_register },
        op.ArmShift.RotateThroughCarry => { not by_register },
        op.ArmShift.Immediate(shift) => {
            let limit = if shift.kind == op.ArmShiftKind.Lsr or shift.kind == op.ArmShiftKind.Asr then { 32u } else { 31u };
            not by_register and shift.amount <= limit as U64
        },
    };
    result
};

class RegisterPair { first:USize, second:USize };

func register_pair(t:tables.Tables, text:StrView):RegisterPair {
    let comma = 0u;
    while comma < text.len and text[comma] != 44ub do { comma = comma + 1u; };
    if comma == text.len then { return RegisterPair { first = 0u, second = 0u }; };
    let first = asm.trim(text[0u..comma]);
    let second = asm.trim(text[comma + 1u..text.len]);
    RegisterPair {
        first = asm.register_for(t,first[..],op.Bank.Integer),
        second = asm.register_for(t,second[..],op.Bank.Integer),
    }
};

export { register_pair };

class PostIndex {
    ok:Bool,
    register:USize,
    negative:Bool,
    magnitude:U64,
    shift:op.ArmShift,
};

func post_index(t:tables.Tables, text:StrView, shifted_register:Bool):PostIndex {
    let result = PostIndex { ok = false, register = 0u, negative = false,
        magnitude = 0u64, shift = op.ArmShift.Unshifted };
    let number = immediate(text);
    if number.ok then {
        let signed = postindex_immediate(text, number.value);
        result.negative = (signed >> 63u64) != 0u64;
        result.magnitude = if signed == 0u64 - 2147483648u64 then { 0u64 }
                           else if result.negative then { 0u64 - signed } else { signed };
        result.ok = true;
        return result;
    };
    let token = asm.trim(text);
    if token.len == 0u then { return result; };
    result.negative = token[0u] == 45ub;
    let first = if result.negative or token[0u] == 43ub then { 1u } else { 0u };
    let operand = asm.trim(token[first..token.len]);
    let split = 0u;
    while split < operand.len and operand[split] != 44ub do { split = split + 1u; };
    if shifted_register and split != operand.len then {
        let parsed = shifted(t, operand[..], false);
        if not parsed.ok then { return result; };
        result.register = parsed.value.register;
        result.shift = parsed.value.shift;
    } else {
        result.register = asm.register_for(t, operand[..], op.Bank.Integer);
    };
    result.ok = result.register != 0u;
    result
};

export { PostIndex, post_index };

# Preserve explicit -0 in the LLVM MC offset ABI.
func postindex_immediate(text:StrView, value:U64):U64 {
    if value != 0u64 then { return value; };
    let at = 0u;
    while at < text.len and asm.space(text[at]) do { at = at + 1u; };
    if at < text.len and text[at] == 35ub then {
        at = at + 1u;
        while at < text.len and asm.space(text[at]) do { at = at + 1u; };
    };
    if at < text.len and text[at] == 45ub then { return 0u64 - 2147483648u64; };
    0u64
};

func small_option(text:StrView, maximum:USize):asm.Number {
    let start = 0u;
    if text.len != 0u and (text[0u] == 35ub or text[0u] == 36ub) then { start = 1u; };
    let value = asm.number(text[start..text.len]);
    value.ok = value.ok and value.value <= maximum as U64;
    value
};

func coprocessor(text:StrView, prefix:UByte):asm.Number {
    let invalid = asm.Number { ok = false, value = 0u64 };
    if text.len < 2u or (text[0u] | 32ub) != prefix then { return invalid; };
    let start = if (text[1u] | 32ub) == 114ub then { 2u } else { 1u };
    let length = text.len - start;
    if length == 0u or length > 2u then { return invalid; };
    if length == 2u and text[start] != 49ub then { return invalid; };
    if text[text.len - 1u] < 48ub or text[text.len - 1u] > 57ub then { return invalid; };
    small_option(text[start..text.len], 15u)
};

func coprocessor_option(text:StrView):asm.Number {
    if text.len < 3u or text[0u] != 123ub or text[text.len - 1u] != 125ub then {
        return asm.Number { ok = false, value = 0u64 };
    };
    let body = asm.trim(text[1u..text.len - 1u]);
    small_option(body[..], 255u)
};

func split_lanes(source:Dsa[Str]):Dsa[Str] {
    let values = Dsa[Str; source.len * 2u];
    let used = 0u;
    let index = 0u;
    while index < source.len do {
        let token = source[index];
        let opening = 0u;
        while opening < token.len and token[opening] != 91ub do { opening = opening + 1u; };
        if opening != 0u and opening < token.len and token[token.len - 1u] == 93ub and token[0u] != 123ub then {
            values[used] = asm.trim(token[0u..opening]);
            values[used + 1u] = Str(token[opening..token.len]);
            used = used + 2u;
        } else {
            values[used] = token;
            used = used + 1u;
        };
        index = index + 1u;
    };
    fixed.exact(values, used)
};

func vector_lane(text:StrView):asm.Number {
    if text.len < 3u or text[0u] != 91ub or text[text.len - 1u] != 93ub then {
        return asm.Number { ok = false, value = 0u64 };
    };
    let token = asm.trim(text[1u..text.len - 1u]);
    asm.number(token[..])
};

func block_mask(text:StrView):asm.Number {
    let mask = 8u;
    if text.len > 3u then { return asm.Number { ok = false, value = 0u64 }; };
    let at = text.len;
    while at != 0u do {
        at = at - 1u;
        let byte = text[at] | 32ub;
        if byte != 116ub and byte != 101ub then { return asm.Number { ok = false, value = 0u64 }; };
        mask = mask >> 1u;
        if byte == 101ub then { mask = mask | 8u; };
    };
    asm.Number { ok = true, value = mask as U64 }
};

func block_operands(line:TextLine, prefix:USize, position:USize):Dsa[Str] {
    let count = line.types.len + line.operands.len;
    if position > count then { return Dsa[Str; 0u]; };
    let result = Dsa[Str; count + 1u];
    let slot = 0u;
    let source = 0u;
    while slot < result.len do {
        if slot == position then { result[slot] = Str(line.base[prefix..line.base.len]); }
        else {
            if source < line.types.len then { result[slot] = line.types[source]; }
            else { result[slot] = line.operands[source - line.types.len]; };
            source = source + 1u;
        };
        slot = slot + 1u;
    };
    result
};

export { TextLine, set_mnemonic, strip_vector_suffix, split_lanes, vector_lane, block_mask, block_operands, small_option, coprocessor, coprocessor_option, postindex_immediate, immediate, SuffixOrder, split_text, suffixes, decorated, arm_modified, thumb_modified, combine_shifts, shifted };

func match_offset(options:branch.MatchOptions, text:StrView, raw:U64,
                  source:op.Source, alignment:USize):branch.BranchOffset {
    if options.mode == branch.AddressMode.Relative then {
        return branch.BranchOffset { ok = true, value = raw };
    };
    let at = 0u;
    while at < text.len and asm.space(text[at]) do { at = at + 1u; };
    if at < text.len and text[at] == 35ub then {
        at = at + 1u;
        while at < text.len and asm.space(text[at]) do { at = at + 1u; };
    };
    if at == text.len or text[at] == 45ub then {
        return branch.BranchOffset { ok = false, value = 0u64 };
    };
    let converted = branch.offset(source, options.address, raw);
    if not converted.ok or (raw & ((1u64 << (alignment as U64)) - 1u64)) != 0u64 then {
        branch.note_range(options);
        return branch.BranchOffset { ok = false, value = 0u64 };
    };
    converted
};

# A hash-prefixed ADR number is LLVM's relative numeric spelling. Only a
# bare number in the public address context names an absolute byte address.
class AdrOffset { ok:Bool, value:op.ArmDisplacement };
func adr_offset(options:branch.MatchOptions, text:StrView, raw:U64):AdrOffset {
    let token = asm.trim(text);
    if options.mode == branch.AddressMode.Relative or (token.len > 0u and token[0u] == 35ub) then {
        let negative_zero = raw == 0u64 and postindex_immediate(token[..], raw) != 0u64;
        return AdrOffset { ok = imm.value32(raw), value = imm.adr_displacement(raw, negative_zero) };
    };
    return AdrOffset {
        ok = options.address <= branch.ADDRESS_MASK and (options.address & 3u64) == 0u64 and raw <= branch.ADDRESS_MASK,
        value = imm.adr_displacement(raw - options.address - 8u64, false),
    };
};

func accepted_offset(options:branch.MatchOptions, displacement:U64, width:USize, signed:Bool):Bool {
    if options.mode == branch.AddressMode.Relative then { return true; };
    let valid = asm.fits(displacement,width,signed);
    if not valid then { branch.note_range(options); };
    valid
};

export { match_offset, adr_offset, accepted_offset };
