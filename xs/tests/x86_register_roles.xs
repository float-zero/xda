import x86 from "../xda/isa/x86/canonical";
import mode from "../xda/isa/x86/prefix";
import printing from "../xda/isa/x86/printing";
import registers from "../xda/gen/x86/writer";
import features from "../xda/gen/x86/features";
import op from "../xda/core/operand";
import target from "../xda/core/target";

func hex(s:StrView):Dsa[UByte] {
    let out = Dsa[UByte; s.len / 2u]; let i = 0u;
    while i < s.len do {
        let c = s[i]; let n = if c >= 97ub then { c - 87ub } else { c - 48ub };
        if i % 2u == 0u then { out[i / 2u] = (n as USize << 4u) as UByte; } else { out[i / 2u] = out[i / 2u] | (n as UByte); }; i = i + 1u;
    }; out
};

func check(context:x86.X86, encoded:StrView, spelling:StrView, base:USize, expected:StrView, check:ISize) {
    let bytes = hex(encoded);
    let d = context.decode_one(bytes, 0u, 0u64);
    assert(d.status == target.OK and d.consumed == bytes.len, check);
    match d.inst.operands[1u] do {
        op.Value.Memory(m) => { assert(m.base == base and m.displacement == 1u64, check + 1i); },
        _ => { assert(false, check + 2i); },
    };
    assert(context.format(d.inst)[..] == expected, check + 3i);
    let e = context.assemble_one(spelling, 0u64);
    assert(e.status == target.OK and e.used == bytes.len and e.data[0u..e.used] == bytes[..], check + 4i);
};
func run():USize {
    let active = features.initialize(Dsa[features.Feature; 0u], features.Profile.Baseline64, false);
    let context = x86.X86.create(mode.Mode.Long64, printing.Flavor.Intel, active);
    let rip:USize = registers.register_by_name("rip"[..]);
    let eip:USize = registers.register_by_name("eip"[..]);
    assert(rip != 0u and eip != 0u and rip != eip, 1);
    let old:Callable[USize,Str] = context.registers.lookup;
    let renamed:Callable[USize,Str] = $(id) {
        if id == rip then { Str("pc64") } else {
            if id == eip then { Str("pc32") } else { old(id) }
        }
    };
    context.registers.lookup = renamed;
    check(context, "488b0501000000"[..], "mov rax, qword ptr [rip + 1]"[..], rip,
          "mov rax, qword ptr [pc64 + 1]"[..], 10);
    check(context, "67488b0501000000"[..], "mov rax, qword ptr [eip + 1]"[..], eip,
          "mov rax, qword ptr [pc32 + 1]"[..], 20);
    write_str("X86 register roles independent of display spelling: OK\n");
    0u
};

func main():USize { run() };
