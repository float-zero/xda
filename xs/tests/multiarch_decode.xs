import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";
func hex(s:StrView):Dsa[UByte] {
    let out = Dsa[UByte; s.len / 2u]; let i = 0u;
    while i < s.len do {
        let c = s[i]; let n = if c >= 97ub then { c - 87ub } else { c - 48ub };
        if i % 2u == 0u then { out[i / 2u] = (n as USize << 4u) as UByte; } else { out[i / 2u] = out[i / 2u] | (n as UByte); }; i = i + 1u;
    }; out
};
func check(context:api.Context, bytes:StrView, expected:StrView, address:U64) {
    let data = hex(bytes);
    let d = context.decode_one(data, 0u, address);
    write_str(bytes); write_str(" -> "); write_str(context.format(d.inst, address)[..]); write_str("\n");
    assert(d.status == target.OK, d.status as ISize); assert(d.consumed == data.len, 101);
    assert(context.format(d.inst, address)[..] == expected, 102);
};
func config(arch:USize, bits:USize):target.Config {
    let c = target.a64();
    c.arch = arch;
    c.bits = bits;
    c
};
func context(arch:USize, bits:USize):api.Context { api.Context.create(config(arch, bits)) };
func main():USize {
    let x32 = context(target.X86, 32u); let x64 = context(target.X86, 64u);
    let r32 = context(target.RISCV, 32u); let r64 = context(target.RISCV, 64u);
    check(x32, "90"[..], "nop"[..], 0u64);
    check(x64, "4889d8"[..], "mov rax, rbx"[..], 0u64);
    check(x32, "89d8"[..], "mov eax, ebx"[..], 0u64);
    check(x64, "4d89c8"[..], "mov r8, r9"[..], 0u64);
    check(x64, "488b448b10"[..], "mov rax, qword ptr [rbx + rcx*4 + 16]"[..], 0u64);
    check(x64, "e904000000"[..], "jmp 4105"[..], 4096u64);
    check(r32, "93001000"[..], "addi x1, x0, 1"[..], 0u64);
    check(r64, "b3003100"[..], "add x1, x2, x3"[..], 0u64);
    check(r64, "83308100"[..], "ld x1, 8(x2)"[..], 0u64);
    write_str("multiarch decode: OK\n"); 0u
};

export { hex, check, config, context };
