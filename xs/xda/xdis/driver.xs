import { U64 } from "builtins";
import api from "../api";
import strbuf from "std/strbuf";
import target from "../core/target";

func nybble(c:UByte):UByte {
    if c <= 57ub then { c - 48ub } else { c - 87ub }
};

func respond(context:api.Context, text:StrView, address:U64, out:strbuf.StrBuf) {
    let bytes = Dsa[UByte; text.len / 2u];
    let i = 0u;
    while i < bytes.len do {
        bytes[i] = ((nybble(text[i * 2u]) as USize << 4u) as UByte) | nybble(text[i * 2u + 1u]);
        i = i + 1u;
    };
    let decoded = context.decode_one(bytes, 0u, address);
    out.push_usize(decoded.status);
    out.push_byte(9ub);
    out.push_usize(decoded.consumed);
    out.push_byte(9ub);
    if decoded.status == target.OK then {
        out.push_str(context.format(decoded.inst, address)[..]);
    };
};

export { respond };
