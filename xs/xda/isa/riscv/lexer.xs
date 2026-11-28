# RISC-V compound operand views for the generated matcher.
import asm from "../../core/asm";
import { U64 } from "builtins";
import fixed from "../../core/fixed_lexer";
import strbuf from "std/strbuf";

func split(text:StrView, limit:USize):fixed.Lexed { fixed.split(text, limit, fixed.TargetSyntax.RiscV) };

# LLVM matches the public two-token directive using a compound matcher key.
func split_source(text:StrView, limit:USize):fixed.Lexed {
    let start = 0u;
    while start < text.len and asm.space(text[start]) do { start = start + 1u; };
    let end = start + 5u;
    if end >= text.len or text[start..end] != ".insn"[..] or not asm.space(text[end]) then {
        let parsed = split(text, limit);
        if parsed.mnemonic.len >= 6u and parsed.mnemonic[0u..6u] == ".insn_"[..] then { parsed.ok = false; };
        return parsed;
    };
    let format_start = end;
    while format_start < text.len and asm.space(text[format_start]) do { format_start = format_start + 1u; };
    let internal = strbuf.StrBuf.create(text.len);
    internal.push_str(".insn_"[..]);
    internal.push_str(text[format_start..]);
    split(internal.to_str()[..], limit)
};

func address_begin(text:Str):USize {
    if text.len < 3u or text[text.len - 1u] != 41ub then { return text.len; };
    let at = text.len - 1u;
    while at > 0u do {
        at = at - 1u;
        let byte = text[at];
        if byte == 40ub then { return at; };
        if byte == 41ub then { return text.len; };
    };
    text.len
};

func split_addresses(parts:Dsa[Str], implicit_zero:Bool):Dsa[Str] {
    let out = Dsa[Str; parts.len * 4u];
    let used = 0u;
    let i = 0u;
    while i < parts.len do {
        let text = parts[i];
        let mark = address_begin(text);
        if mark != text.len then {
            let base = asm.trim(text[mark + 1u..text.len - 1u]);
            if base.len == 0u then { return parts; };
            if mark != 0u or implicit_zero then {
                out[used] = if mark == 0u then { Str("0") } else { asm.trim(text[0u..mark]) };
                used = used + 1u;
            };
            out[used] = Str("(");
            out[used + 1u] = base;
            out[used + 2u] = Str(")");
            used = used + 3u;
        } else {
            out[used] = text;
            used = used + 1u;
        };
        i = i + 1u;
    };
    fixed.exact(out, used)
};

func join_tail(parts:Dsa[Str], start:USize):Dsa[Str] {
    if start + 1u >= parts.len then { return parts; };
    let out = fixed.exact(parts, start + 1u);
    let joined = strbuf.StrBuf.create(32u);
    let index = start;
    while index < parts.len do {
        if index != start then { joined.push_str(", "); };
        joined.push_str(parts[index][..]);
        index = index + 1u;
    };
    out[start] = joined.to_str();
    out
};

enum SymbolKind { Bare, Call, Jump, ThreadOffset };
class ObjectSymbol { name:Str, addend:U64 };
union ParsedSymbol { Invalid, Symbol(ObjectSymbol) };

func symbol_letter(byte:UByte):Bool {
    let lower = byte | 32ub;
    (lower >= 97ub and lower <= 122ub) or byte == 95ub or byte == 46ub or byte == 36ub
};

func symbol_end(value:StrView, kind:SymbolKind):USize {
    if value.len == 0u or not symbol_letter(value[0u]) then { return 0u; };
    # The bare and call parsers require an initial LLVM Identifier token.
    # Expression parsers also accept a separate leading dollar token.
    if value[0u] == 36ub and
        (value.len == 1u or kind == SymbolKind.Bare or kind == SymbolKind.Call) then { return 0u; };
    let at_in_name = kind == SymbolKind.Bare or kind == SymbolKind.Call;
    let end = 1u;
    while end < value.len do {
        let byte = value[end];
        if not symbol_letter(byte) and (byte < 48ub or byte > 57ub) and
            byte != 63ub and not (at_in_name and byte == 64ub) then { break; };
        end = end + 1u;
    };
    if kind == SymbolKind.Bare and has_plt_suffix(value[0u..end]) then { return 0u; };
    end
};

func has_plt_suffix(value:StrView):Bool {
    value.len >= 5u and value[value.len - 4u..value.len] == "@plt"[..]
};

func symbol(text:StrView, kind:SymbolKind):Bool {
    let value = text;
    if kind == SymbolKind.ThreadOffset then {
        if value.len < 13u or value[0u..11u] != "%tprel_add("[..] or value[value.len - 1u] != 41ub then {
            return false;
        };
        value = value[11u..value.len - 1u];
    };
    let end = symbol_end(value, kind);
    if end == 0u then { return false; };
    if end == value.len then { return true; };
    if kind != SymbolKind.Bare then { return false; };
    let tail = asm.trim(value[end..]);
    tail.len >= 2u and (tail[0u] == 43ub or tail[0u] == 45ub) and asm.number(tail[..]).ok
};

func relocation_number(digits:StrView):asm.Number {
    if digits.len < 2u or digits[0u] != 48ub or digits[1u] == 120ub or digits[1u] == 88ub then {
        return asm.number(digits);
    };
    let binary = digits[1u] == 98ub or digits[1u] == 66ub;
    let base = if binary then { 2u64 } else { 8u64 };
    let at = if binary then { 2u } else { 1u };
    let value = 0u64;
    if at == digits.len then { return asm.Number { ok = false, value = 0u64 }; };
    while at < digits.len do {
        let byte = digits[at];
        if byte < 48ub or byte > 57ub then { return asm.Number { ok = false, value = 0u64 }; };
        let digit = (byte - 48ub) as U64;
        if digit >= base or value > (0xffffffffffffffffu64 - digit) / base then {
            return asm.Number { ok = false, value = 0u64 };
        };
        value = value * base + digit;
        at = at + 1u;
    };
    asm.Number { ok = true, value = value }
};

func object_reference(value:StrView, kind:SymbolKind):ParsedSymbol {
    let end = symbol_end(value, kind);
    if end == 0u or (end == 1u and value[0u] == 46ub) then { return ParsedSymbol.Invalid; };
    let addend = 0u64;
    if end != value.len then {
        if kind != SymbolKind.Bare and kind != SymbolKind.ThreadOffset then { return ParsedSymbol.Invalid; };
        let expression = asm.trim(value[end..]);
        if expression.len < 2u or (expression[0u] != 43ub and expression[0u] != 45ub) then {
            return ParsedSymbol.Invalid;
        };
        let digits = asm.trim(expression[1u..]);
        if digits.len == 0u or digits[0u] < 48ub or digits[0u] > 57ub then { return ParsedSymbol.Invalid; };
        let magnitude = relocation_number(digits[..]);
        if not magnitude.ok then { return ParsedSymbol.Invalid; };
        addend = if expression[0u] == 45ub then { 0u64 - magnitude.value } else { magnitude.value };
    };
    if kind == SymbolKind.Call and has_plt_suffix(value[0u..end]) then { end = end - 4u; };
    ParsedSymbol.Symbol(ObjectSymbol { name = Str(value[0u..end]), addend = addend })
};

func object_symbol(text:StrView, kind:SymbolKind):ParsedSymbol {
    let value = asm.trim(text);
    if kind == SymbolKind.ThreadOffset then {
        if value.len < 13u or value[0u..11u] != "%tprel_add("[..] or value[value.len - 1u] != 41ub then {
            return ParsedSymbol.Invalid;
        };
        let expression = asm.trim(value[11u..value.len - 1u]);
        return object_reference(expression[..], kind);
    };
    object_reference(value[..], kind)
};

export { SymbolKind, ObjectSymbol, ParsedSymbol, object_symbol, symbol, split, split_source, split_addresses, join_tail };
