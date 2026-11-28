import { U64 } from "builtins";
import api from "../api";
import strbuf from "std/strbuf";

func respond(context:api.Context, text:StrView, address:U64, out:strbuf.StrBuf) {
    let encoded = context.assemble_one(text, address);
    out.push_usize(encoded.status);
    out.push_byte(9ub);
    out.push_usize(encoded.used);
    out.push_byte(9ub);
    let digits = "0123456789abcdef";
    let i = 0u;
    while i < encoded.used do {
        let value = encoded.data[i] as USize;
        out.push_byte(digits[value >> 4u]);
        out.push_byte(digits[value & 15u]);
        i = i + 1u;
    };
};

export { respond };
