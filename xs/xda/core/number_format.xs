import { U64 } from "builtins";
import strbuf from "std/strbuf";

func write_digits(out:strbuf.StrBuf, value:U64, base:U64) {
    let digits = "0123456789abcdef";
    let divisor = 1u64;
    while value / divisor >= base do {
        divisor = divisor * base;
    };
    let remaining = value;
    while divisor != 0u64 do {
        let digit = remaining / divisor;
        out.push_byte(digits[digit as USize]);
        remaining = remaining - digit * divisor;
        divisor = divisor / base;
    };
};

func write_unsigned(out:strbuf.StrBuf, value:U64) {
    write_digits(out, value, 10u64);
};

func write_signed(out:strbuf.StrBuf, value:U64) {
    if value >= 0x8000000000000000u64 then {
        out.push_byte(45ub);
        write_unsigned(out, 0u64 - value);
    } else {
        write_unsigned(out, value);
    };
};

func write_hex(out:strbuf.StrBuf, value:U64) {
    write_digits(out, value, 16u64);
};

export { write_unsigned, write_signed, write_hex };
