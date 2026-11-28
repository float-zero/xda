# Public RISC-V assembly results for the independent acceptance runner.
import features from "../xda/gen/riscv/features";
import riscv from "../xda/isa/riscv/context";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func selected(text:StrView):Dsa[features.Feature] {
    if text.len == 0u then { return Dsa[features.Feature; 0u]; };
    let count = 1u;
    let at = 0u;
    while at < text.len do {
        if text[at] == 44ub then { count = count + 1u; };
        at = at + 1u;
    };
    let values = Dsa[features.Feature; count];
    let start = 0u;
    let index = 0u;
    while index < count do {
        let end = start;
        while end < text.len and text[end] != 44ub do { end = end + 1u; };
        let value = features.by_name(text[start..end]);
        assert(value != features.Feature.Unknown, 601);
        values[index] = value;
        start = end + 1u;
        index = index + 1u;
    };
    values
};

func main():USize {
    let input = stream.read_all();
    let at = 0u;
    let previous = Str("");
    let empty = features.initialize(Dsa[features.Feature; 0u], features.Profile.RV64I, false);
    let context = riscv.RiscV.create(64u, empty);
    while at < input.used do {
        let fields = Dsa[Str; 3u];
        let index = 0u;
        while index < fields.len do {
            let start = at;
            while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do { at = at + 1u; };
            assert(at < input.used, 602);
            fields[index] = Str(input.data[start..at]);
            at = at + 1u;
            index = index + 1u;
        };
        if fields[1u][..] != previous[..] then {
            let active = features.initialize(selected(fields[1u][..]), features.Profile.RV64I, false);
            context = riscv.RiscV.create(64u, active);
            previous = fields[1u];
        };
        let result = context.assemble_one(fields[2u][..], 0u64);
        let out = strbuf.StrBuf.create(64u);
        out.push_str(fields[0u][..]);
        out.push_str("|");
        out.push_usize(result.status);
        out.push_str("|");
        let hex = "0123456789abcdef";
        let byte = 0u;
        while byte < result.used do {
            let value = result.data[byte] as USize;
            out.push_byte(hex[value >> 4u]);
            out.push_byte(hex[value & 15u]);
            byte = byte + 1u;
        };
        out.push_str("\n");
        write_str(out.to_str()[..]);
    };
    0u
};
