import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
func check(arch:USize, bits:USize, text:StrView, hex:StrView, address:U64) {
    let c = target.a64(); c.arch = arch; c.bits = bits;
    let r = api.Context.create(c).assemble_one(text, address); let want = golden.hex(hex);
    write_str(text); write_str("\n"); assert(r.status == target.OK, r.status as ISize); assert(r.used == want.len, 90);
    let i = 0u; while i < want.len do { assert(r.data[i] == want[i], i as ISize + 100); i = i + 1u; };
};
func run():USize {
    check(target.X86, 64u, "mov rax, rbx"[..], "4889d8"[..], 0u64);
    check(target.X86, 64u, "mov rax, qword ptr [rbx + rcx*4 + 16]"[..], "488b448b10"[..], 0u64);
    check(target.X86, 32u, "add ecx, -128"[..], "83c180"[..], 0u64);
    check(target.X86, 64u, "je 4102"[..], "7404"[..], 4096u64);
    check(target.RISCV, 32u, "addi x1, x0, 1"[..], "93001000"[..], 0u64);
    check(target.RISCV, 64u, "ld x1, 8(x2)"[..], "83308100"[..], 0u64);
    check(target.RISCV, 64u, "beq x1, x2, 8"[..], "63842000"[..], 0u64);
    write_str("assembly smoke: OK\n"); 0u
};

func main():USize { run() };
