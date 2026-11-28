import { U64 } from "builtins";
# Test protocol: arch<TAB>bits<TAB>address hex<TAB>bytes hex<LF>.
import api from "../xda/api";
import target from "../xda/core/target";
import stream from "../xda/stream";
import itoa from "std/itoa";
func digit(c:UByte):USize { if c <= 57ub then { (c - 48ub) as USize } else { (c - 87ub) as USize } };
func main():USize {
    let config = target.a64(); config.arch = target.ARM;
    let context = api.Context.create(config);
    let input = stream.read_all(); let at = 0u;
    while at < input.used do {
        let fields = Dsa[Str; 4u]; let f = 0u;
        while f < 4u do {
            let start = at;
            while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do { at = at + 1u; };
            assert(at < input.used, 1); fields[f] = Str(input.data[start..at]); at = at + 1u; f = f + 1u;
        };
        let bits = if fields[1u][..] == "32"[..] then { 32u } else { 64u };
        let address = 0u64; let j = 0u;
        while j < fields[2u].len do { address = address * 16u64 + (digit(fields[2u][j]) as U64); j = j + 1u; };
        let bytes = Dsa[UByte; fields[3u].len / 2u]; j = 0u;
        while j < bytes.len do { bytes[j] = (digit(fields[3u][j * 2u]) * 16u + digit(fields[3u][j * 2u + 1u])) as UByte; j = j + 1u; };
        let arch = if fields[0u][..] == "x86"[..] then { target.X86 } else { target.RISCV };
        if config.arch != arch or config.bits != bits then {
            config.arch = arch; config.bits = bits; context = api.Context.create(config);
        };
        let d = context.decode_one(bytes, 0u, address);
        write_str(itoa.utoa(d.status)[..]); write_str("\t"); write_str(itoa.utoa(d.consumed)[..]); write_str("\t");
        if d.status == target.OK then { write_str(context.format(d.inst, address)[..]); }; write_str("\n");
    }; 0u
};
