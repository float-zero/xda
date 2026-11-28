# Public AArch64 assembly statuses and Context recovery after relocation diagnostics.
import a64 from "../xda/isa/aarch64/context";
import features from "../xda/gen/aarch64/features";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func main():USize {
    let active = features.initialize(Dsa[features.Feature; 0u], features.Profile.Baseline, false);
    let context = a64.AArch64.create(active, false);
    let input = stream.read_all();
    let at = 0u;
    let index = 0u;
    let hex = "0123456789abcdef";
    while at < input.used do {
        let start = at;
        while at < input.used and input.data[at] != 10ub do { at = at + 1u; };
        let data = input.data[start..at];
        let row = context.assemble_one(Str(data)[..], 0u64);
        let recovered = context.assemble_one("nop"[..], 0u64);
        let out = strbuf.StrBuf.create(64u);
        out.push_usize(index);
        out.push_str("|");
        out.push_usize(row.status);
        out.push_str("|");
        out.push_usize(row.used);
        out.push_str("|");
        out.push_usize(row.data.len);
        out.push_str("|");
        out.push_usize(recovered.status);
        out.push_str("|");
        let byte = 0u;
        while byte < recovered.used do {
            let value = recovered.data[byte] as USize;
            out.push_byte(hex[value >> 4u]);
            out.push_byte(hex[value & 15u]);
            byte = byte + 1u;
        };
        out.push_str("\n");
        write_str(out.to_str()[..]);
        at = at + 1u;
        index = index + 1u;
    };
    0u
};
