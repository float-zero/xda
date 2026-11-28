# Numeric-codec probe for the generated canonical X86 snapshot.
import runtime from "../xda/isa/x86/canonical";
import prefix from "../xda/isa/x86/prefix";
import print from "../xda/isa/x86/printing";
import local from "../xda/gen/x86/features";
import target from "../xda/core/target";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func digit(c:UByte):USize {
    if c <= 57ub then { (c - 48ub) as USize } else { (c - 87ub) as USize }
};
func mode(text:StrView):prefix.Mode {
    if text == "16"[..] then { return prefix.Mode.Real16; };
    if text == "32"[..] then { return prefix.Mode.Protected32; };
    assert(text == "64"[..], 420); prefix.Mode.Long64
};
func write_hex(out:strbuf.StrBuf, bytes:Dsa[UByte], size:USize) {
    let digits = "0123456789abcdef";
    let index = 0u;
    while index < size do {
        let byte = bytes[index] as USize;
        out.push_byte(digits[byte >> 4u]);
        out.push_byte(digits[byte & 15u]);
        index = index + 1u;
    };
};
func main():USize {
    let input = stream.read_all();
    let at = 0u;
    let none = Dsa[local.Feature; 0u];
    let contexts = Dsa[runtime.X86; 6u];
    let bits = 0u;
    while bits < 3u do {
        let mode = match bits do { 0u => { prefix.Mode.Real16 }, 1u => { prefix.Mode.Protected32 }, _ => { prefix.Mode.Long64 } };
        let profile = match mode do {
            prefix.Mode.Real16 => { local.Profile.Baseline16 },
            prefix.Mode.Protected32 => { local.Profile.Baseline32 },
            prefix.Mode.Long64 => { local.Profile.Baseline64 },
        };
        let active = local.initialize(none, profile, true);
        contexts[bits * 2u] = runtime.X86.create(mode, print.Flavor.Att, active);
        contexts[bits * 2u + 1u] = runtime.X86.create(mode, print.Flavor.Intel, active);
        bits = bits + 1u;
    };
    while at < input.used do {
        let values = Dsa[Str; 4u]; let i = 0u;
        while i < values.len do {
            let start = at;
            while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do { at = at + 1u; };
            assert(at < input.used, 421);
            values[i] = Str(input.data[start..at]); at = at + 1u; i = i + 1u;
        };
        let kind = match mode(values[0u][..]) do {
            prefix.Mode.Real16 => { 0u }, prefix.Mode.Protected32 => { 1u }, prefix.Mode.Long64 => { 2u },
        };
        let variant = if values[1u][..] == "1"[..] then { 1u } else { 0u };
        let context = contexts[kind * 2u + variant];
        let hex = values[2u];
        let bytes = Dsa[UByte; hex.len / 2u];
        i = 0u;
        while i < bytes.len do {
            bytes[i] = (digit(hex[i * 2u]) * 16u + digit(hex[i * 2u + 1u])) as UByte;
            i = i + 1u;
        };
        let decoded = context.decode_one(bytes, 0u, 0u64);
        let encoded = context.assemble_one(values[3u][..], 0u64);
        let out = strbuf.StrBuf.create(160u);
        out.push_usize(decoded.status); out.push_str("\t"); out.push_usize(decoded.consumed); out.push_str("\t");
        out.push_usize(if decoded.status == target.OK then { decoded.inst.opcode.x86() as USize } else { 0u }); out.push_str("\t");
        if decoded.status == target.OK then { out.push_str(context.format(decoded.inst)[..]); };
        out.push_str("\t"); out.push_usize(encoded.status); out.push_str("\t");
        write_hex(out, encoded.data, encoded.used);
        out.push_str("\t");
        if decoded.status == target.OK then {
            let output = context.encode_matched(decoded.inst, 0u64);
            out.push_usize(output.status); out.push_str("\t");
            write_hex(out, output.data, output.used);
        } else {
            out.push_usize(decoded.status); out.push_str("\t");
        };
        out.push_str("\n"); write_str(out.to_str()[..]);
    };
    0u
};
