# Verify that an empty assembly variant cannot fabricate physical operands.
import a64 from "../xda/isa/aarch64/context";
import features from "../xda/gen/aarch64/features";
import diag from "../xda/core/diagnostic";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func main():USize {
    let active = features.initialize(Dsa[features.Feature; 0u], features.Profile.Baseline, true);
    let context = a64.AArch64.create(active, true);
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
        let relocation = match row.diagnostic do {
            diag.Diagnostic.None => { false },
            diag.Diagnostic.Failure(detail) => {
                out.push_usize(detail.offset);
                out.push_str("|");
                out.push_usize(detail.length);
                detail.cause == diag.Cause.Relocation and detail.site == diag.Site.InputText
            },
        };
        out.push_str(if relocation then { "|yes|" } else { "|no|" });
        let byte = 0u;
        while byte < recovered.used do {
            let value = recovered.data[byte] as USize;
            out.push_byte(hex[value >> 4u]);
            out.push_byte(hex[value & 15u]);
            byte = byte + 1u;
        };
        out.push_str("|");
        byte = 0u;
        while byte < row.used do {
            let value = row.data[byte] as USize;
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
