# Compare positive floating literals with exact boundaries supplied by TableGen.
# The target matcher supplies boundaries for its rounding format.
import { USIZE_MAX } from "builtins";
import asm from "./asm";
import strbuf from "std/strbuf";

class RealLiteral {
    valid:Bool,
    zero:Bool,
    negative:Bool,
    binary:Bool,
    position:USize,
    digits:Str,
};

func digit(byte:UByte):USize {
    if byte >= 48ub and byte <= 57ub then { return (byte - 48ub) as USize; };
    if byte >= 65ub and byte <= 70ub then { return (byte - 55ub) as USize; };
    if byte >= 97ub and byte <= 102ub then { return (byte - 87ub) as USize; };
    16u
};

func parse_signed(input:StrView):RealLiteral {
    let text = asm.trim(input);
    let result = RealLiteral { valid = false, zero = false, negative = false, binary = false, position = 0u, digits = Str("") };
    if text.len == 0u then { return result; };
    let at = 0u;
    if text[0u] == 45ub then {
        result.negative = true;
        at = 1u;
        while at < text.len and asm.space(text[at]) do { at = at + 1u; };
    };
    if at + 2u <= text.len and text[at] == 48ub and (text[at + 1u] == 120ub or text[at + 1u] == 88ub) then {
        result.binary = true;
        at = at + 2u;
    };
    let base = if result.binary then { 16u } else { 10u };
    let buffer = strbuf.StrBuf.create(text.len);
    let count = 0u;
    let first = 0u;
    let before_point = 0u;
    let point = false;
    let seen = false;
    while at < text.len do {
        let value = digit(text[at]);
        if value >= base then {
            if not point and text[at] == 46ub then {
                point = true;
                at = at + 1u;
                continue;
            };
            break;
        };
        let width = if result.binary then { 4u } else { 1u };
        let bit = width;
        while bit != 0u do {
            bit = bit - 1u;
            let unit = if result.binary then { (value >> bit) & 1u } else { value };
            if unit != 0u and not seen then { first = count; seen = true; };
            if seen then { buffer.push_usize(unit); };
            if not point then { before_point = before_point + 1u; };
            count = count + 1u;
        };
        at = at + 1u;
    };
    if count == 0u then { return result; };
    let exponent = 0u;
    if at < text.len then {
        let mark = text[at];
        if result.binary then {
            if mark != 112ub and mark != 80ub then { return result; };
        } else if mark != 101ub and mark != 69ub then { return result; };
        at = at + 1u;
        let minus = at < text.len and text[at] == 45ub;
        if at < text.len and (minus or text[at] == 43ub) then { at = at + 1u; };
        # LLVM permits an empty decimal exponent but requires hexadecimal p digits.
        if at == text.len and result.binary then { return result; };
        let limit = 4u * text.len + 128u;
        while at < text.len do {
            let value = digit(text[at]);
            if value >= 10u then { return result; };
            if exponent < limit then { exponent = exponent * 10u + value; };
            at = at + 1u;
        };
        if minus then { exponent = 0u - exponent; };
    } else if not point or result.binary then {
        return result;
    };
    result.position = before_point - first + exponent;
    result.digits = buffer.to_str();
    result.valid = true;
    result.zero = not seen;
    result
};

func parse(input:StrView):RealLiteral {
    let result = parse_signed(input);
    if result.zero then { result.valid = false; };
    result
};

enum Order { Before, Equal, After };

func compare(value:RealLiteral, bound:StrView, position:USize):Order {
    let signed_order = USIZE_MAX ^ (USIZE_MAX >> 1u);
    if value.position != position then { return if (value.position ^ signed_order) < (position ^ signed_order) then { Order.Before } else { Order.After }; };
    let at = 0u;
    let length = if value.digits.len > bound.len then { value.digits.len } else { bound.len };
    while at < length do {
        let actual = if at < value.digits.len then { value.digits[at] } else { 48ub };
        let expected = if at < bound.len then { bound[at] } else { 48ub };
        if actual != expected then { return if actual < expected then { Order.Before } else { Order.After }; };
        at = at + 1u;
    };
    Order.Equal
};

func less(value:RealLiteral, bound:StrView, position:USize):Bool { compare(value,bound,position) == Order.Before };
func greater(value:RealLiteral, bound:StrView, position:USize):Bool { compare(value,bound,position) == Order.After };

export { RealLiteral, parse, parse_signed, less, greater };
