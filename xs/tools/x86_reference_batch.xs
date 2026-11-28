import { U64 } from "builtins";
# Execute normalized reference fixtures in an external staged XS graph.
import runtime from "../xda/isa/x86/canonical";
import prefix from "../xda/isa/x86/prefix";
import printing from "../xda/isa/x86/printing";
import local from "../xda/gen/x86/features";
import target from "../xda/core/target";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func digit(byte:UByte):USize {
    if byte <= 57ub then { (byte - 48ub) as USize } else { (byte - 87ub) as USize }
};
func number(text:StrView):U64 {
    let value = 0u64;
    let i = 0u;
    while i < text.len do {
        value = value * 16u64 + (digit(text[i]) as U64); i = i + 1u;
    };
    value
};
func append_bytes(out:strbuf.StrBuf, bytes:Dsa[UByte], len:USize) {
    let digits = "0123456789abcdef";
    let i = 0u;
    while i < len do {
        let byte = bytes[i] as USize;
        out.push_byte(digits[byte >> 4u]);
        out.push_byte(digits[byte & 15u]);
        i = i + 1u;
    };
};
func main():USize {
    let input = stream.read_all();
    let contexts = Dsa[runtime.X86; 6u];
    let bits = 0u;
    while bits < 3u do {
        let mode = match bits do {
            0u => { prefix.Mode.Real16 }, 1u => { prefix.Mode.Protected32 }, _ => { prefix.Mode.Long64 },
        };
        let profile = match mode do {
            prefix.Mode.Real16 => { local.Profile.Baseline16 },
            prefix.Mode.Protected32 => { local.Profile.Baseline32 },
            prefix.Mode.Long64 => { local.Profile.Baseline64 },
        };
        let active = local.initialize(Dsa[local.Feature; 0u], profile, true);
        contexts[bits * 2u] = runtime.X86.create(mode, printing.Flavor.Att, active);
        contexts[bits * 2u + 1u] = runtime.X86.create(mode, printing.Flavor.Intel, active);
        bits = bits + 1u;
    };
    let at = 0u;
    while at < input.used do {
        let parts = Dsa[Str; 5u];
        let i = 0u;
        while i < parts.len do {
            let start = at;
            while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do { at = at + 1u; };
            assert(at < input.used, 631);
            parts[i] = Str(input.data[start..at]); at = at + 1u; i = i + 1u;
        };
        let context = contexts[number(parts[0u][..]) as USize];
        let address = number(parts[1u][..]);
        let out = strbuf.StrBuf.create(160u);
        if parts[2u][..] == "a"[..] or parts[2u][..] == "r"[..] then {
            let encoded = context.assemble_one(parts[4u][..], address);
            out.push_usize(encoded.status); out.push_str("|");
            append_bytes(out, encoded.data, encoded.used);
            if parts[2u][..] == "r"[..] and encoded.status == target.OK then {
                let bytes = Dsa[UByte; encoded.used];
                let byte_index = 0u;
                while byte_index < encoded.used do {
                    bytes[byte_index] = encoded.data[byte_index]; byte_index = byte_index + 1u;
                };
                let decoded = context.decode_one(bytes, 0u, address);
                out.push_str("|"); out.push_usize(decoded.status);
                out.push_str("|"); out.push_usize(decoded.consumed);
                if decoded.status == target.OK then {
                    let printed = context.format(decoded.inst);
                    let replay = context.assemble_one(printed[..], address);
                    out.push_str("|"); out.push_usize(replay.status); out.push_str("|");
                    append_bytes(out, replay.data, replay.used);
                    out.push_str("|"); out.push_str(printed[..]);
                };
            };
        } else {
            let hex = parts[3u];
            let bytes = Dsa[UByte; hex.len / 2u];
            i = 0u;
            while i < bytes.len do {
                bytes[i] = (digit(hex[i * 2u]) * 16u + digit(hex[i * 2u + 1u])) as UByte;
                i = i + 1u;
            };
            let offset = 0u;
            while offset < bytes.len do {
                let decoded = context.decode_one(bytes, offset, address);
                if offset > 0u then { out.push_str("|"); };
                out.push_usize(decoded.status); out.push_str("|"); out.push_usize(decoded.consumed); out.push_str("|");
                if decoded.status == target.OK then {
                    out.push_str(context.format(decoded.inst)[..]);
                    assert(decoded.consumed > 0u, 632);
                    offset = offset + decoded.consumed;
                    address = address + (decoded.consumed as U64);
                } else { offset = bytes.len; };
            };
        };
        out.push_str("\n"); write_str(out.to_str()[..]);
    };
    0u
};
