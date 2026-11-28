# X86 assembly lexical operands. Matcher classes and aliases come from LLVM.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import asm from "../../core/asm";
import names from "../../gen/x86/writer";
import op from "../../core/operand";
import model from "../../core/mc";
import printing from "./printing";

enum Rounding { Nearest, Down, Up, Zero, Suppress };
union Decorator { Mask(USize), Zeroing, Broadcast(USize), RoundingControl(Rounding) };
class Memory { value:op.Memory, size:printing.MemorySize };
union Atom {
    Register(USize), Immediate(op.Bits64), BareNumber(op.Bits64), Memory(Memory),
    Decorator(Decorator), Token(Str), Symbol(Str),
};
class Line {
    valid:Bool, mnemonic:Str, atoms:Dsa[Atom], used:USize, attributes:model.Attributes,
};

func register(spelling:StrView, att:Bool):USize {
    let start = 0u;
    if att then {
        if spelling.len == 0u or spelling[0u] != 37ub then { return 0u; };
        start = 1u;
    };
    names.register_by_name(spelling[start..spelling.len])
};
func size(spelling:StrView):printing.MemorySize {
    if asm.equal(spelling, "byte ptr") then { return printing.MemorySize.Byte; };
    if asm.equal(spelling, "word ptr") then { return printing.MemorySize.Word; };
    if asm.equal(spelling, "dword ptr") then { return printing.MemorySize.DWord; };
    if asm.equal(spelling, "qword ptr") then { return printing.MemorySize.QWord; };
    if asm.equal(spelling, "tbyte ptr") then { return printing.MemorySize.TByte; };
    if asm.equal(spelling, "xmmword ptr") then { return printing.MemorySize.XmmWord; };
    if asm.equal(spelling, "ymmword ptr") then { return printing.MemorySize.YmmWord; };
    if asm.equal(spelling, "zmmword ptr") then { return printing.MemorySize.ZmmWord; };
    printing.MemorySize.None
};
func empty_memory():Memory {
    Memory {
        size = printing.MemorySize.None,
        value = op.Memory { base = 0u, scale = 1u, index = 0u, displacement = 0u64, segment = 0u },
    }
};
func scale_valid(value:U64):Bool {
    value == 1u64 or value == 2u64 or value == 4u64 or value == 8u64
};
func scan_signed(token:StrView, m:Memory, negative:Bool):Bool {
    let part = 0u;
    while part < token.len and token[part] != 42ub do { part = part + 1u; };
    let first = asm.trim(token[0u..part]);
    let reg = register(first[..], false);
    if part < token.len then {
        if negative or m.value.index != 0u then { return false; };
        let second = asm.trim(token[part + 1u..token.len]);
        let factor = asm.number(second[..]);
        if reg == 0u then { factor = asm.number(first[..]); };
        let index = if reg == 0u then { register(second[..], false) } else { reg };
        if index == 0u or not factor.ok or not scale_valid(factor.value) then { return false; };
        m.value.index = index;
        m.value.scale = factor.value as USize;
        return true;
    };
    if reg == 0u then {
        let n = asm.number(first[..]);
        if not n.ok then { return false; };
        m.value.displacement = m.value.displacement + (if negative then { 0u64 - n.value } else { n.value });
        return true;
    };
    if negative then { return false; };
    if m.value.base == 0u then { m.value.base = reg; return true; };
    if m.value.index == 0u then { m.value.index = reg; return true; };
    false
};
func intel_memory(input:StrView, open:USize, m:Memory):Bool {
    let left = asm.trim(input[0u..open]);
    if left.len > 0u then {
        let end = left.len;
        if left[end - 1u] == 58ub then {
            let begin = end - 1u;
            while begin > 0u and not asm.space(left[begin - 1u]) do { begin = begin - 1u; };
            m.value.segment = register(left[begin..end - 1u], false);
            if m.value.segment == 0u then { return false; };
            end = begin;
        };
        let qualifier = asm.trim(left[0u..end]);
        if qualifier.len > 0u then {
            m.size = size(qualifier[..]);
            if m.size == printing.MemorySize.None then { return false; };
        };
    };
    if input[input.len - 1u] != 93ub then { return false; };
    let start = open + 1u; let end = input.len - 1u;
    let terms = 0u;
    while start < end do {
        while start < end and asm.space(input[start]) do { start = start + 1u; };
        if start >= end then { break; };
        let negative = input[start] == 45ub;
        if negative or input[start] == 43ub then { start = start + 1u; }
        else { if terms != 0u then { return false; }; };
        let next = start;
        while next < end and input[next] != 43ub and input[next] != 45ub do { next = next + 1u; };
        if not scan_signed(input[start..next], m, negative) then { return false; };
        terms = terms + 1u;
        start = next;
    };
    terms != 0u
};
func att_left(input:StrView, m:Memory):Bool {
    let at = 0u;
    while at < input.len and input[at] != 58ub do { at = at + 1u; };
    let start = 0u;
    if at < input.len then {
        let seg = asm.trim(input[0u..at]);
        m.value.segment = register(seg[..], true);
        if m.value.segment == 0u then { return false; };
        start = at + 1u;
    };
    let disp = asm.trim(input[start..input.len]);
    if disp.len == 0u then { return true; };
    let n = asm.number(disp[..]);
    if not n.ok then { return false; };
    m.value.displacement = n.value;
    true
};
func att_memory(input:StrView, open:USize, m:Memory):Bool {
    if not att_left(input[0u..open], m) then { return false; };
    if open == input.len then { return m.value.segment != 0u; };
    if input[input.len - 1u] != 41ub then { return false; };
    let end = input.len - 1u;
    let start = open + 1u;
    let slot = 0u;
    while start <= end do {
        let next = start;
        while next < end and input[next] != 44ub do { next = next + 1u; };
        let token = asm.trim(input[start..next]);
        if slot < 2u then {
            if token.len != 0u then {
                let id = register(token[..], true);
                if id == 0u then { return false; };
                if slot == 0u then { m.value.base = id; } else { m.value.index = id; };
            };
        } else {
            if slot > 2u or m.value.index == 0u then { return false; };
            let n = asm.number(token[..]);
            if not n.ok or not scale_valid(n.value) then { return false; };
            m.value.scale = n.value as USize;
        };
        slot = slot + 1u;
        start = next + 1u;
    };
    m.value.base != 0u or m.value.index != 0u
};
func atom(text:StrView, att:Bool):Atom {
    if text.len == 0u then { return Atom.Token(Str("")); };
    let id = register(text, att);
    if id != 0u then { return Atom.Register(id); };
    if att and text[0u] == 36ub then {
        let n = asm.number(text[1u..text.len]);
        if n.ok then { return Atom.Immediate(op.bits64(n.value)); };
        return Atom.Symbol(Str(text[1u..text.len]));
    };
    let number = asm.number(text);
    if number.ok then { return Atom.BareNumber(op.bits64(number.value)); };
    let open = 0u; let colon = false;
    while open < text.len and text[open] != 91ub and text[open] != 40ub do {
        if text[open] == 58ub then { colon = true; };
        open = open + 1u;
    };
    let mem = empty_memory();
    if att and (open < text.len or colon) and att_memory(text, open, mem) then { return Atom.Memory(mem); };
    if not att and open < text.len and text[open] == 91ub and intel_memory(text, open, mem) then {
        return Atom.Memory(mem);
    };
    Atom.Symbol(Str(text))
};
func decorator(text:StrView, att:Bool):Atom {
    let id = register(text, att);
    if id != 0u then { return Atom.Decorator(Decorator.Mask(id)); };
    if asm.equal(text, "z") then { return Atom.Decorator(Decorator.Zeroing); };
    if asm.equal(text, "sae") then { return Atom.Decorator(Decorator.RoundingControl(Rounding.Suppress)); };
    if asm.equal(text, "rn-sae") then { return Atom.Decorator(Decorator.RoundingControl(Rounding.Nearest)); };
    if asm.equal(text, "rd-sae") then { return Atom.Decorator(Decorator.RoundingControl(Rounding.Down)); };
    if asm.equal(text, "ru-sae") then { return Atom.Decorator(Decorator.RoundingControl(Rounding.Up)); };
    if asm.equal(text, "rz-sae") then { return Atom.Decorator(Decorator.RoundingControl(Rounding.Zero)); };
    if text.len >= 4u and asm.equal(text[0u..3u], "1to") then {
        let n = asm.number(text[3u..text.len]);
        if n.ok and n.value >= 2u64 and n.value <= 32u64 and (n.value & (n.value - 1u64)) == 0u64 then {
            return Atom.Decorator(Decorator.Broadcast(n.value as USize));
        };
    };
    Atom.Token(Str(text))
};
func prefix(attrs:model.X86Attributes, token:StrView):Bool {
    # These are X86AsmParser prefix keywords. A bare keyword is left as the
    # mnemonic so LLVM's generated PrefixByte row can handle it.
    if asm.equal(token, "bnd") then { attrs.repeat = model.X86Repeat.Bounds; return true; };
    if asm.equal(token, "lock") then { attrs.locked = true; return true; };
    if asm.equal(token, "xrelease") then { attrs.repeat = model.X86Repeat.Release; return true; };
    if asm.equal(token, "xacquire") then { attrs.repeat = model.X86Repeat.Acquire; return true; };
    if asm.equal(token, "rep") or asm.equal(token, "repe") or asm.equal(token, "repz") then {
        attrs.repeat = model.X86Repeat.Equal; return true;
    };
    if asm.equal(token, "repne") or asm.equal(token, "repnz") then {
        attrs.repeat = model.X86Repeat.NotEqual; return true;
    };
    if asm.equal(token, "notrack") then { attrs.no_track = true; return true; };
    if asm.equal(token, "data16") then { attrs.operand_override = model.X86OperandOverride.Word; return true; };
    if asm.equal(token, "data32") then { attrs.operand_override = model.X86OperandOverride.DWord; return true; };
    if asm.equal(token, "addr16") then { attrs.address_override = model.X86AddressOverride.Word; return true; };
    if asm.equal(token, "addr32") then { attrs.address_override = model.X86AddressOverride.DWord; return true; };
    if asm.equal(token, "{vex}") then { attrs.vector = model.X86VectorEncoding.Vex; return true; };
    if asm.equal(token, "{vex2}") then { attrs.vector = model.X86VectorEncoding.Vex2; return true; };
    if asm.equal(token, "{vex3}") then { attrs.vector = model.X86VectorEncoding.Vex3; return true; };
    if asm.equal(token, "{evex}") then { attrs.vector = model.X86VectorEncoding.Evex; return true; };
    if asm.equal(token, "{disp8}") then { attrs.displacement = model.X86DisplacementEncoding.Byte; return true; };
    if asm.equal(token, "{disp32}") then { attrs.displacement = model.X86DisplacementEncoding.DWord; return true; };
    false
};

func parse(text:StrView, att:Bool):Line {
    let trimmed = asm.trim(text);
    let attrs = model.X86Attributes { repeat = model.X86Repeat.None, locked = false,
        no_track = false, address_override = model.X86AddressOverride.None,
        operand_override = model.X86OperandOverride.Natural, vector = model.X86VectorEncoding.Natural, displacement = model.X86DisplacementEncoding.Natural };
    let line = Line { valid = false, mnemonic = Str(""), atoms = Dsa[Atom; 32u], used = 0u,
        attributes = model.Attributes.Plain };
    let start = 0u; let end = 0u;
    while start < trimmed.len do {
        end = start;
        while end < trimmed.len and not asm.space(trimmed[end]) do { end = end + 1u; };
        let next = end;
        while next < trimmed.len and asm.space(trimmed[next]) do { next = next + 1u; };
        let prior = attrs.repeat;
        if next >= trimmed.len or not prefix(attrs, trimmed[start..end]) then { break; };
        if prior == model.X86Repeat.Bounds then {
            if attrs.repeat != prior or asm.equal(trimmed[start..end], "bnd") then { return line; };
        } else { if attrs.repeat == model.X86Repeat.Bounds and prior != model.X86Repeat.None then { return line; }; };
        line.attributes = model.Attributes.X86(attrs);
        start = next;
    };
    if end == start then { return line; };
    line.mnemonic = Str(trimmed[start..end]);
    let p = end;
    let require_operand = false;
    while p < trimmed.len do {
        while p < trimmed.len and asm.space(trimmed[p]) do { p = p + 1u; };
        if p == trimmed.len then { break; };
        let begin = p;
        if line.used == line.atoms.len then { return line; };
        if trimmed[p] == 123ub then {
            p = p + 1u;
            while p < trimmed.len and trimmed[p] != 125ub do { p = p + 1u; };
            if p == trimmed.len then { return line; };
            let inside = asm.trim(trimmed[begin + 1u..p]);
            line.atoms[line.used] = decorator(inside[..], att);
            p = p + 1u;
        } else {
            if trimmed[p] == 42ub then {
                line.atoms[line.used] = Atom.Token(Str("*"));
                line.used = line.used + 1u;
                if line.used == line.atoms.len then { return line; };
                p = p + 1u;
            };
            let begin_value = p;
            let nested = 0u;
            while p < trimmed.len do {
                let byte = trimmed[p];
                if nested == 0u and (byte == 44ub or byte == 123ub) then { break; };
                if byte == 40ub or byte == 91ub then { nested = nested + 1u; };
                if byte == 41ub or byte == 93ub then {
                    if nested == 0u then { return line; };
                    nested = nested - 1u;
                };
                p = p + 1u;
            };
            if nested != 0u then { return line; };
            let part = asm.trim(trimmed[begin_value..p]);
            if part.len == 0u then { return line; };
            line.atoms[line.used] = atom(part[..], att);
        };
        line.used = line.used + 1u;
        while p < trimmed.len and asm.space(trimmed[p]) do { p = p + 1u; };
        require_operand = p < trimmed.len and trimmed[p] == 44ub;
        if require_operand then { p = p + 1u; };
    };
    line.valid = not require_operand;
    line
};
export { Rounding, Decorator, Memory, Atom, Line, parse };
