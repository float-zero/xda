import { U64, USIZE_MAX } from "builtins";
import match_rules from "../xda/isa/aarch64/rules";
import direct_emit from "../xda/gen/aarch64/emit";
import direct_writer from "../xda/gen/aarch64/writer";
import a64_fixture from "./a64_context";
# Independent upstream vectors on stdin: id<TAB>address-hex<TAB>word-hex<TAB>assembly.
# One initialized context per batch. No upstream expected values are changed here.
import stream from "../xda/stream";
import model from "../xda/core/mc";
import aarch64 from "../xda/isa/aarch64/context";
import generated from "../xda/gen/aarch64/dis";
import opnd from "../xda/isa/aarch64/opnd";
import matcher from "../xda/isa/aarch64/matcher";
import emit from "../xda/isa/aarch64/emit";
import writer from "../xda/isa/aarch64/writer";
import decode from "../xda/isa/aarch64/decode";
import strbuf from "std/strbuf";
import itoa from "std/itoa";
class Assembly { phase:USize, diagnostic:USize, word:USize, };
func assemble_state(a:aarch64.AssemblyState, text:StrView, address:U64):Assembly {
    let result = Assembly { phase = 1u, diagnostic = 0u, word = USIZE_MAX };
    let p = opnd.p_new(a.ri, text); p.addr = address; opnd.parse_line(p);
    if p.err then { return result; };
    let mi = model.mc(); let code = match_rules.match_instruction(a.rules, a.m, p, mi);
    result.phase = 2u; result.diagnostic = code;
    if code != matcher.MATCH_SUCCESS then { return result; };
    result.word = direct_emit.encode(a.m.r, mi);
    result.phase = if result.word == USIZE_MAX then { 3u } else { 0u };
    result
};
func assemble(context:aarch64.AArch64, text:StrView, address:U64):Assembly {
    assemble_state(context.assembly_state(), text, address)
};
func hex(s:StrView):U64 {
    assert(s.len > 0u and s.len <= 16u, 700);
    let v = 0u64; let i = 0u;
    while i < s.len do {
        let c = s[i] as USize;
        assert((c >= 48u and c <= 57u) or (c >= 97u and c <= 102u), 701);
        let d = if c <= 57u then { c - 48u } else { c - 87u };
        v = (v << 4u64) | (d as U64); i = i + 1u;
    }; v
};
func number(n:USize) { write_str(itoa.utoa(n)[..]); write_str("\t"); };
func escaped(s:StrView) {
    let i = 0u;
    while i < s.len do {
        let c = s[i];
        if c == 9ub then { write_str("\\t"); } else {
            if c == 10ub then { write_str("\\n"); } else {
                if c == 13ub then { write_str("\\r"); } else {
                    if c == 92ub then { write_str("\\\\"); } else { write_str(s[i..i + 1u]); };
                };
            };
        }; i = i + 1u;
    };
};
func main():USize {
    let d = a64_fixture.create(true);
    let input = stream.read_all(); let bytes = input.data; let at = 0u;
    while at < input.used do {
        let starts = Dsa[USize; 4u]; let ends = Dsa[USize; 4u]; let field = 0u;
        while field < 4u do {
            starts[field] = at;
            while at < input.used and bytes[at] != 9ub and bytes[at] != 10ub do { at = at + 1u; };
            ends[field] = at;
            assert(at < input.used, 702);
            assert((field == 3u and bytes[at] == 10ub) or (field < 3u and bytes[at] == 9ub), 703);
            at = at + 1u; field = field + 1u;
        };
        let id = Str(bytes[starts[0u]..ends[0u]]);
        let address = hex(Str(bytes[starts[1u]..ends[1u]])[..]);
        let word = hex(Str(bytes[starts[2u]..ends[2u]])[..]);
        let expected = Str(bytes[starts[3u]..ends[3u]]);
        write_str("#case\t"); write_str(id[..]); write_str("\n");
        let assembled = assemble(d, expected[..], address);
        let mi = model.mc(); d.ctx.insn = word as USize; d.ctx.address = address;
        let status = generated.decode(d.ctx, mi);
        let out = strbuf.StrBuf.create(128u);
        if status != decode.ST_FAIL then { direct_writer.print(d.printer, mi, (address) as U64, out); };
        let text = out.to_str(); let roundtrip = assemble(d, text[..], address);
        write_str(id[..]); write_str("\t");
        number(assembled.phase); number(assembled.diagnostic); number(assembled.word);
        number(status); number(roundtrip.phase); number(roundtrip.word);
        escaped(text[..]); write_str("\t"); write_str(itoa.utoa(mi.opcode)[..]); write_str("\n");
    }; 0u
};
