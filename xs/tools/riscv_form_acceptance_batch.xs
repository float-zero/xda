# Public RISC-V assembly results for the independent acceptance runner.
import features from "../xda/gen/riscv/features";
import writer from "../xda/gen/riscv/fixed_writer";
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

func nibble(byte:UByte):USize {
    if byte <= 57ub then { (byte - 48ub) as USize } else { (byte - 87ub) as USize }
};

func decode_hex(text:StrView):Dsa[UByte] {
    assert((text.len & 1u) == 0u, 603);
    let bytes = Dsa[UByte; text.len / 2u];
    let i = 0u;
    while i < bytes.len do {
        bytes[i] = ((nibble(text[i * 2u]) << 4u) | nibble(text[i * 2u + 1u])) as UByte;
        i = i + 1u;
    };
    bytes
};

func main():USize {
    let input = stream.read_all();
    let at = 0u;
    let previous = Str("");
    let previous_profile = Str("rv64i");
    let empty = features.initialize(Dsa[features.Feature; 0u], features.Profile.RV64I, false);
    let context = riscv.RiscV.create(64u, empty);
    while at < input.used do {
        let fields = Dsa[Str; 5u];
        let index = 0u;
        while index < fields.len do {
            let start = at;
            while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do { at = at + 1u; };
            assert(at < input.used, 602);
            fields[index] = Str(input.data[start..at]);
            at = at + 1u;
            index = index + 1u;
        };
        let mode = fields[1u][..];
        let bits = if mode == "rv32i"[..] or mode == "rv32e"[..] then { 32u } else { 64u };
        if mode != previous_profile[..] or fields[2u][..] != previous[..] then {
            let profile = features.profile_by_name(mode);
            assert(profile != features.Profile.Unknown, 604);
            let active = features.initialize(selected(fields[2u][..]), profile, false);
            context = riscv.RiscV.create(bits, active);
            previous = fields[2u];
            previous_profile = fields[1u];
        };
        let result = context.assemble_one(fields[3u][..], 0u64);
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
        let input = decode_hex(fields[4u][..]);
        let decoded = context.decode_one(input, 0u, 0u64);
        out.push_str("|");
        out.push_usize(decoded.status);
        out.push_str("|");
        out.push_usize(decoded.consumed);
        out.push_str("|");
        if decoded.status == 0u then { out.push_usize(decoded.inst.opcode.riscv() as USize); };
        out.push_str("|");
        if decoded.status == 0u then { out.push_str(context.format(decoded.inst, 0u64)[..]); };
        out.push_str("|");
        if decoded.status == 0u and fields[0u].len >= 6u and fields[0u][0u..6u] == "alias:"[..] then {
            let machine = context.decode_machine(input, 0u, 0u64);
            out.push_str(writer.format_default(context.data, machine.inst, context.active)[..]);
        };
        out.push_str("\n");
        write_str(out.to_str()[..]);
    };
    0u
};
