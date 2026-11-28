import bits from "./word64";

class ParsedNumber { valid:Bool, overflow:Bool, negative:Bool, bits:bits.Word64 };
func number(text:StrView):ParsedNumber {
    let result = ParsedNumber { valid = false, overflow = false, negative = false, bits = bits.Word64.zero() };
    if text.len == 0u then { return result; };
    let i = 0u;
    if text[0u] == 45ub then { result.negative = true; i = 1u; };
    let radix = 10u;
    if text.len - i > 2u and text[i] == 48ub and (text[i + 1u] == 120ub or text[i + 1u] == 88ub) then {
        radix = 16u; i = i + 2u;
    };
    if i == text.len then { return result; };
    let limbs = Dsa[USize; 4u];
    while i < text.len do {
        let ch = text[i] as USize;
        let digit = if ch >= 48u and ch <= 57u then { ch - 48u }
            else if ch >= 97u and ch <= 102u then { ch - 87u }
            else if ch >= 65u and ch <= 70u then { ch - 55u } else { 16u };
        if digit >= radix then { result.overflow = false; return result; };
        let carry = digit;
        let j = 0u;
        while j < 4u do {
            let next = limbs[j] * radix + carry;
            limbs[j] = next & 65535u; carry = next >> 16u; j = j + 1u;
        };
        if carry != 0u then { result.overflow = true; };
        i = i + 1u;
    };
    result.bits = bits.Word64.make(limbs[2u] | (limbs[3u] << 16u),limbs[0u] | (limbs[1u] << 16u));
    result.valid = not result.overflow;
    result
};
