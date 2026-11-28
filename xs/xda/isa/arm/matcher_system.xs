# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# ARMAsmParser.cpp ordinary MSR masks, complete integer tokens and CPS flags.
import { U64 } from "builtins";
import asm from "../../core/asm";

enum FlagSet { Status, Interrupt };
func ascii_lower(c:UByte):UByte { if c >= 65ub and c <= 90ub then { c + 32ub } else { c } };

func parse_flags(text:StrView, group:FlagSet):asm.Number {
    let out = asm.Number { ok = false, value = 0u64 };
    let i = 0u;
    while i < text.len do {
        let bit = match group do {
            FlagSet.Status => {
                match text[i] do {
                    99ub => { 1u64 }, 120ub => { 2u64 }, 115ub => { 4u64 }, 102ub => { 8u64 },
                    _ => { 0u64 },
                }
            },
            FlagSet.Interrupt => {
                match ascii_lower(text[i]) do {
                    102ub => { 1u64 }, 105ub => { 2u64 }, 97ub => { 4u64 },
                    _ => { 0u64 },
                }
            },
        };
        if bit == 0u64 or (out.value & bit) != 0u64 then { return out; };
        out.value = out.value | bit;
        i = i + 1u;
    };
    out.ok = true;
    out
};

func unsigned_selector(text:StrView):asm.Number {
    let out = asm.Number { ok = false, value = 0u64 };
    if text.len == 0u or text[0u] < 48ub or text[0u] > 57ub then { return out; };
    # LLVM's MC lexer uses decimal, leading-zero octal, hexadecimal and binary.
    let radix = 10u64;
    let start = 0u;
    if text.len > 1u and text[0u] == 48ub then {
        let prefix = ascii_lower(text[1u]);
        if prefix == 120ub then { radix = 16u64; start = 2u; }
        else {
            if prefix == 98ub then { radix = 2u64; start = 2u; }
            else { radix = 8u64; };
        };
    };
    let i = start;
    while i < text.len do {
        let c = ascii_lower(text[i]) as U64;
        let digit = if c >= 48u64 and c <= 57u64 then { c - 48u64 } else {
            if c >= 97u64 and c <= 102u64 then { c - 87u64 } else { radix }
        };
        if digit >= radix or out.value > (255u64 - digit) / radix then { return out; };
        out.value = out.value * radix + digit;
        i = i + 1u;
    };
    out.ok = i != start;
    out
};

func status_mask(text:StrView):asm.Number {
    let end = 0u;
    while end < text.len and text[end] != 95ub do { end = end + 1u; };
    let base = text[0u..end];
    let start = if end < text.len then { end + 1u } else { end };
    let flags = text[start..text.len];
    if asm.equal(base, "apsr"[..]) then {
        if flags.len == 0u or flags == "nzcvq"[..] then { return asm.Number { ok = true, value = 8u64 }; };
        if flags == "g"[..] then { return asm.Number { ok = true, value = 4u64 }; };
        if flags == "nzcvqg"[..] then { return asm.Number { ok = true, value = 12u64 }; };
        return asm.Number { ok = false, value = 0u64 };
    };
    let saved = asm.equal(base, "spsr"[..]);
    if not saved and not asm.equal(base, "cpsr"[..]) then { return asm.Number { ok = false, value = 0u64 }; };
    let out = if flags.len == 0u or flags == "all"[..] then { asm.Number { ok = true, value = 9u64 } }
        else { parse_flags(flags, FlagSet.Status) };
    if out.ok and saved then { out.value = out.value | 16u64; };
    out
};

func interrupt_flags(text:StrView):asm.Number {
    if text == "none"[..] then { return asm.Number { ok = true, value = 0u64 }; };
    if text.len == 0u then { return asm.Number { ok = false, value = 0u64 }; };
    parse_flags(text, FlagSet.Interrupt)
};

func interrupt_operands(effect:Str, dots:Dsa[Str], operands:Dsa[Str], thumb:Bool):Dsa[Str] {
    let qualifiers = 0u;
    let i = 0u;
    while i < dots.len do {
        let name = dots[i];
        if (not thumb or name[..] != ".n"[..]) and (thumb or name[..] != ".w"[..]) then {
            qualifiers = qualifiers + 1u;
        };
        i = i + 1u;
    };
    let tokens = Dsa[Str; 1u + qualifiers + operands.len];
    tokens[0u] = effect;
    let next = 1u;
    i = 0u;
    while i < dots.len do {
        let name = dots[i];
        if (not thumb or name[..] != ".n"[..]) and (thumb or name[..] != ".w"[..]) then {
            tokens[next] = name;
            next = next + 1u;
        };
        i = i + 1u;
    };
    i = 0u;
    while i < operands.len do { tokens[next + i] = operands[i]; i = i + 1u; };
    tokens
};

export { unsigned_selector, status_mask, interrupt_flags, interrupt_operands };
