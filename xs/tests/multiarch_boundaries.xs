import { USIZE_MAX } from "builtins";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
func run():USize {
    let x32 = golden.context(target.X86, 32u); let x64 = golden.context(target.X86, 64u);
    let r32 = golden.context(target.RISCV, 32u); let r64 = golden.context(target.RISCV, 64u);
    let empty = Dsa[UByte; 0u];
    assert(golden.context(target.X86, 16u).decode_one(empty, 0u, 0u64).status == target.TRUNCATED, 216);
    assert(golden.context(target.RISCV, 16u).decode_one(empty, 0u, 0u64).status == target.UNSUPPORTED, 217);
    let data = golden.hex("488b448b10"[..]); let n = 0u;
    while n < data.len do {
        let short = Dsa[UByte; n]; let i = 0u;
        while i < n do { short[i] = data[i]; i = i + 1u; };
        let d = x64.decode_one(short, 0u, 0u64);
        assert(d.status == target.TRUNCATED and d.consumed == 0u and d.inst.used == 0u, 201); n = n + 1u;
    };
    assert(x64.decode_one(data, USIZE_MAX, 0u64).status == target.TRUNCATED, 202);
    let fifteen = Dsa[UByte; 15u]; n = 0u;
    while n < 14u do { fifteen[n] = 102ub; n = n + 1u; }; fifteen[14u] = 144ub;
    let d = x64.decode_one(fifteen, 0u, 0u64); assert(d.status == target.OK and d.consumed == 15u, 203);
    fifteen[14u] = 102ub; let long = x64.decode_one(fifteen, 0u, 0u64);
    assert(long.status == target.INVALID and long.consumed == 0u and long.inst.used == 0u, 204);
    golden.check(x64, "88e0"[..], "mov al, ah"[..], 0u64);
    golden.check(x64, "4088e0"[..], "mov al, spl"[..], 0u64);
    golden.check(x64, "4489c0"[..], "mov eax, r8d"[..], 0u64);
    golden.check(x64, "486689d8"[..], "mov ax, bx"[..], 0u64);
    golden.check(x64, "664889d8"[..], "mov rax, rbx"[..], 0u64);
    golden.check(x64, "488b05fcffffff"[..], "mov rax, qword ptr [rip - 4]"[..], 4096u64);
    golden.check(x32, "ebfc"[..], "jmp 0xffe"[..], 4096u64);
    golden.check(x64, "e8fcffffff"[..], "call 0x1001"[..], 4096u64);
    golden.check(x32, "678b00"[..], "mov eax, dword ptr [bx + si]"[..], 0u64);
    assert(x64.decode_one(golden.hex("c5f877"[..]), 0u, 0u64).status == target.UNSUPPORTED, 206);
    let rd = golden.hex("93001000"[..]); n = 0u;
    while n < 4u do {
        let short = Dsa[UByte; n]; let i = 0u;
        while i < n do { short[i] = rd[i]; i = i + 1u; };
        let v = r32.decode_one(short, 0u, 0u64);
        assert(v.status == target.TRUNCATED and v.consumed == 0u and v.inst.used == 0u, 207); n = n + 1u;
    };
    let ld = golden.hex("83308100"[..]); assert(r32.decode_one(ld, 0u, 0u64).status == target.INVALID, 208);
    let shift = golden.hex("93900f02"[..]);
    assert(r32.decode_one(shift, 0u, 0u64).status == target.INVALID, 209);
    assert(r64.decode_one(shift, 0u, 0u64).status == target.OK, 210);
    assert(r64.decode_one(golden.hex("0100"[..]), 0u, 0u64).status == target.UNSUPPORTED, 211);
    assert(r64.decode_one(golden.hex("1f00"[..]), 0u, 0u64).status == target.UNSUPPORTED, 212);
    assert(r64.decode_one(rd, USIZE_MAX, 0u64).status == target.TRUNCATED, 213);
    golden.check(x64, "678b05fcffffff"[..], "mov eax, dword ptr [eip - 4]"[..], 4096u64);
    golden.check(x64, "7404"[..], "je 0x1006"[..], 4096u64);
    golden.check(x64, "0f8504000000"[..], "jne 0x100a"[..], 4096u64);
    golden.check(r32, "63842000"[..], "beq x1, x2, 8"[..], 4096u64);
    golden.check(r64, "ef008000"[..], "jal x1, 8"[..], 4096u64);
    write_str("multiarch boundary/mode contracts: OK\n"); 0u
};

func main():USize { run() };
