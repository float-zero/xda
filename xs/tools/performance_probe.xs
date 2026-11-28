import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";
import result from "../xda/core/result";

class Sample {
    bytes:Dsa[UByte],
    text:Str,
    decoded:result.Decoded,
    formatted:Str,
};

func sample(context:api.Context, word:U64, length:USize, text:Str):Sample {
    let bytes = Dsa[UByte; length];
    let i = 0u;
    while i < length do {
        bytes[i] = ((word >> ((i * 8u) as U64)) & 255u64) as UByte;
        i = i + 1u;
    };
    let decoded = context.decode_one(bytes, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == length, 101);
    let formatted = context.format(decoded.inst, 0u64);
    assert(formatted.len > 0u, 102);
    let encoded = context.assemble_one(text[..], 0u64);
    assert(encoded.status == target.OK and encoded.used == length, 103);
    i = 0u;
    while i < length do {
        assert(encoded.data[i] == bytes[i], 104);
        i = i + 1u;
    };
    Sample { bytes = bytes, text = text, decoded = decoded, formatted = formatted }
};

# The host starts its clock after receiving the marker and then sends one byte.
func phase(name:StrView) {
    let ack = Dsa[UByte; 1u];
    write_str(name);
    write_str("\n");
    assert(read(ack[..]) == 1u and ack[0u] == 1ub, 100);
};

func run(name:StrView, config:target.Config, first:U64, first_length:USize, first_text:Str,
         second:U64, second_length:USize, second_text:Str) {
    write_str(name);
    write_str("\n");
    phase("initialize"[..]);
    let context = api.Context.create(config);
    write_str("done\n");

    let a = sample(context, first, first_length, first_text);
    let b = sample(context, second, second_length, second_text);
    let prefix = Dsa[UByte; second_length - 1u];
    let pos = 0u;
    while pos < prefix.len do {
        prefix[pos] = b.bytes[pos];
        pos = pos + 1u;
    };
    let n = 1000u;
    let i = 0u;

    phase("decode"[..]);
    while i < n do {
        let da = context.decode_one(a.bytes, 0u, 0u64);
        let db = context.decode_one(b.bytes, 0u, 0u64);
        let truncated = context.decode_one(prefix, 0u, 0u64);
        assert(da.status == target.OK and da.consumed == first_length, 105);
        assert(db.status == target.OK and db.consumed == second_length, 106);
        assert(truncated.status == target.TRUNCATED and truncated.consumed == 0u, 107);
        i = i + 1u;
    };
    write_str("done\n");

    i = 0u;
    phase("format"[..]);
    while i < n do {
        assert(context.format(a.decoded.inst, 0u64)[..] == a.formatted[..], 108);
        assert(context.format(b.decoded.inst, 0u64)[..] == b.formatted[..], 109);
        i = i + 1u;
    };
    write_str("done\n");

    i = 0u;
    phase("assemble"[..]);
    while i < n do {
        let ea = context.assemble_one(a.text[..], 0u64);
        let eb = context.assemble_one(b.text[..], 0u64);
        let rejected = context.assemble_one("not_an_instruction"[..], 0u64);
        assert(ea.status == target.OK and ea.used == first_length, 110);
        assert(eb.status == target.OK and eb.used == second_length, 111);
        assert(rejected.status != target.OK and rejected.used == 0u, 112);
        i = i + 1u;
    };
    write_str("done\n");
};

func main():USize {
    phase("overhead"[..]);
    write_str("done\n");
    run("aarch64"[..], target.a64(), 0x8b020020u64, 4u, Str("add x0, x1, x2"), 0xd65f03c0u64, 4u, Str("ret"));
    run("x64"[..], target.x64(), 0xd88948u64, 3u, Str("mov rax, rbx"), 0x108b448b48u64, 5u,
        Str("mov rax, qword ptr [rbx + rcx*4 + 16]"));
    run("thumb"[..], target.thumbv7(), 0x1888u64, 2u, Str("adds r0, r1, r2"), 0x0002eb01u64, 4u, Str("add.w r0, r1, r2"));
    let rv = target.a64();
    rv.arch = target.RISCV;
    rv.enable(target.Extension.RiscV(target.RiscVFeature.C));
    run("rv64c"[..], rv, 0x0085u64, 2u, Str("c.addi x1, 1"), 0x003100b3u64, 4u, Str("add x1, x2, x3"));
    0u
};
