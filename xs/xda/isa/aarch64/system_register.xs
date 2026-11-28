import helpers from "../../gen/aarch64/helpers";
import sem from "./semantics";

union Register {
    Unknown,
    Named(helpers.SystemRegister),
    Generic(USize),
};

# LLVM generic spelling is s<op0>_<op1>_c<crn>_c<crm>_<op2>.
func number(text:StrView, limit:USize):sem.SystemEncoding {
    if text.len == 0u or text.len > 2u then { return sem.SystemEncoding.Invalid; };
    if text.len == 2u and text[0u] == 48ub then { return sem.SystemEncoding.Invalid; };
    let i = 0u;
    let value = 0u;
    while i < text.len do {
        let digit = text[i];
        if digit < 48ub or digit > 57ub then { return sem.SystemEncoding.Invalid; };
        value = value * 10u + digit as USize - 48u;
        i = i + 1u;
    };
    if value > limit then { return sem.SystemEncoding.Invalid; };
    sem.SystemEncoding.Value(value)
};

func parse_generic(text:StrView):Register {
    if text.len < 12u or text.len > 14u or text[0u] != 115ub then {
        return Register.Unknown;
    };
    let encoding = 0u;
    let field = 0u;
    let start = 1u;
    let end = start;
    while end <= text.len do {
        if end == text.len or text[end] == 95ub then {
            if field > 4u then { return Register.Unknown; };
            if field == 2u or field == 3u then {
                if start >= end or text[start] != 99ub then { return Register.Unknown; };
                start = start + 1u;
            };
            let width = if field == 0u then { 2u } else {
                if field == 2u or field == 3u then { 4u } else { 3u }
            };
            match number(text[start..end], (1u << width) - 1u) do {
                sem.SystemEncoding.Invalid => { return Register.Unknown; },
                sem.SystemEncoding.Value(value) => { encoding = (encoding << width) | value; },
            };
            field = field + 1u;
            start = end + 1u;
        };
        end = end + 1u;
    };
    if field != 5u then { return Register.Unknown; };
    Register.Generic(encoding)
};

func parse(text:StrView):Register {
    let named = helpers.parse_system_register(text);
    if named != helpers.SystemRegister.Unknown then { return Register.Named(named); };
    parse_generic(text)
};

func encoding(reg:Register, direction:sem.SystemDirection, feats:Dsa[UByte]):sem.SystemEncoding {
    match reg do {
        Register.Unknown => { sem.SystemEncoding.Invalid },
        Register.Named(named) => { helpers.system_register_encoding(named, direction, feats) },
        Register.Generic(value) => { sem.SystemEncoding.Value(value) },
    }
};

export { Register, parse, encoding };
