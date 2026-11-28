import { U64 } from "builtins";
# Numeric and named operand lexing from LLVM 17.0.6 RISCVAsmParser.cpp.
import asm from "../../core/asm";
import rounding from "../../core/rounding";

func rounding_mode(text:StrView):asm.Number {
    let value = 0u;
    while value < 8u do {
        if rounding.valid(value) and rounding.text(value)[..] == text then {
            return asm.Number { ok = true, value = value as U64 };
        };
        value = value + 1u;
    };
    asm.Number { ok = false, value = 0u64 }
};

func fence(text:StrView):asm.Number {
    let value = asm.number(text);
    if value.ok then { return asm.Number { ok = value.value == 0u64, value = 0u64 }; };
    let mask = 0u;
    let previous = 0ub;
    let at = 0u;
    while at < text.len do {
        let letter = text[at];
        let bit = match letter do {
            105ub => { 8u }, 111ub => { 4u }, 114ub => { 2u }, 119ub => { 1u },
            _ => { 0u },
        };
        if bit == 0u or letter <= previous then { return asm.Number { ok = false, value = 0u64 }; };
        mask = mask | bit;
        previous = letter;
        at = at + 1u;
    };
    asm.Number { ok = text.len != 0u, value = mask as U64 }
};

func base_register(text:StrView):StrView {
    if text.len < 3u or text[text.len - 1u] != 41ub then { return text[0u..0u]; };
    let delimiter = 0u;
    while delimiter < text.len and text[delimiter] != 40ub do { delimiter = delimiter + 1u; };
    if delimiter + 1u >= text.len - 1u then { return text[0u..0u]; };
    if delimiter != 0u then {
        let offset = asm.number(text[0u..delimiter]);
        if not offset.ok or offset.value != 0u64 then { return text[0u..0u]; };
    };
    text[delimiter + 1u..text.len - 1u]
};

func power(value:U64, minimum:U64, maximum:U64):Bool {
    value >= minimum and value <= maximum and (value & (value - 1u64)) == 0u64
};
func log2(value:U64):U64 {
    let bits = 0u64;
    while value > 1u64 do { value = value >> 1u64; bits = bits + 1u64; };
    bits
};
func decimal(text:StrView):asm.Number {
    let at = 0u;
    while at < text.len do {
        if text[at] < 48ub or text[at] > 57ub then { return asm.Number { ok = false, value = 0u64 }; };
        at = at + 1u;
    };
    asm.number(text)
};
func vector_type(text:StrView, width:USize):asm.Number {
    let numeric = asm.number(text);
    if numeric.ok then {
        numeric.ok = asm.fits(numeric.value, width, false);
        return numeric;
    };
    let tokens = Dsa[Str; 4u];
    let start = 0u;
    let end = 0u;
    let slot = 0u;
    while end <= text.len do {
        if end == text.len or text[end] == 44ub then {
            if slot == tokens.len then { return numeric; };
            tokens[slot] = asm.trim(text[start..end]);
            slot = slot + 1u;
            start = end + 1u;
        };
        end = end + 1u;
    };
    if slot != tokens.len then { return numeric; };
    let sew = tokens[0u][..];
    let lmul = tokens[1u][..];
    if sew.len < 2u or sew[0u] != 101ub or lmul.len < 2u or lmul[0u] != 109ub then { return numeric; };
    let fractional = lmul[1u] == 102ub;
    let prefix_length = if fractional then { 2u } else { 1u };
    let size = decimal(sew[1u..sew.len]);
    let multiple = decimal(lmul[prefix_length..lmul.len]);
    if not size.ok or not power(size.value, 8u64, 1024u64) or not multiple.ok or
       not power(multiple.value, if fractional then { 2u64 } else { 1u64 }, 8u64) then { return numeric; };
    let tail = tokens[2u][..];
    let mask = tokens[3u][..];
    if (tail != "ta"[..] and tail != "tu"[..]) or (mask != "ma"[..] and mask != "mu"[..]) then { return numeric; };
    let group = log2(multiple.value);
    numeric.value = ((log2(size.value) - 3u64) << 3u64) | (if fractional then { 8u64 - group } else { group });
    if tail == "ta"[..] then { numeric.value = numeric.value | 64u64; };
    if mask == "ma"[..] then { numeric.value = numeric.value | 128u64; };
    numeric.ok = true;
    numeric
};

class RegisterList {
    ok:Bool, initial:Str, low:Str, low_end:Str, high:Str, high_end:Str,
};
class ListCursor { text:Str, offset:USize, limit:USize, };
impl ListCursor {
    func skip(self) {
        while self.offset < self.limit and asm.space(self.text[self.offset]) do {
            self.offset = self.offset + 1u;
        };
    };
    func consume(self, separator:UByte):Bool {
        self.skip();
        if self.offset == self.limit or self.text[self.offset] != separator then { return false; };
        self.offset = self.offset + 1u;
        true
    };
    func register(self):Str {
        self.skip();
        let start = self.offset;
        while self.offset < self.limit and self.text[self.offset] != 44ub and
              self.text[self.offset] != 45ub and not asm.space(self.text[self.offset]) do {
            self.offset = self.offset + 1u;
        };
        Str(self.text[start..self.offset])
    };
};
func register_list(text:StrView):RegisterList {
    let r = RegisterList { ok = false, initial = Str(""), low = Str(""), low_end = Str(""),
                           high = Str(""), high_end = Str("") };
    if text.len < 3u or text[0u] != 123ub or text[text.len - 1u] != 125ub then { return r; };
    let cursor = ListCursor { text = Str(text), offset = 1u, limit = text.len - 1u };
    r.initial = cursor.register();
    if r.initial.len == 0u then { return r; };
    if cursor.consume(44ub) then {
        r.low = cursor.register();
        if r.low.len == 0u then { return r; };
    };
    if cursor.consume(45ub) then {
        r.low_end = cursor.register();
        if r.low_end.len == 0u then { return r; };
    };
    if cursor.consume(44ub) then {
        r.high = cursor.register();
        if r.high.len == 0u then { return r; };
        if cursor.consume(45ub) then {
            r.high_end = cursor.register();
            if r.high_end.len == 0u then { return r; };
        };
    };
    cursor.skip();
    r.ok = cursor.offset == cursor.limit;
    r
};
func stack_base(list:USize, rv64:Bool, embedded:Bool):USize {
    if embedded then { return 16u; };
    let registers = if list == 15u then { 13u } else { list - 3u };
    let width = if rv64 then { 8u } else { 4u };
    (registers * width + 15u) & ~15u
};
func stack_adjust(text:StrView, list:USize, rv64:Bool, embedded:Bool):asm.Number {
    let start = if text.len > 0u and text[0u] == 45ub then { 1u } else { 0u };
    let n = asm.number(text[start..text.len]);
    if not n.ok or list < 4u or list > 15u or n.value > 0x7fffffffffffffffu64 then {
        return asm.Number { ok = false, value = 0u64 };
    };
    let base = stack_base(list, rv64, embedded) as U64;
    if n.value < base then {
        return asm.Number { ok = base - n.value < 16u64, value = 0u64 };
    };
    let difference = n.value - base;
    asm.Number { ok = difference < 64u64, value = difference & ~15u64 }
};

export { rounding_mode, fence, base_register, vector_type, register_list, stack_base, stack_adjust };
