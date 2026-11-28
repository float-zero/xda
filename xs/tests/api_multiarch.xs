import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";
func run():USize {
    let c = target.a64(); c.arch = target.X86; c.bits = 32u;
    let context = api.Context.create(c);
    let x32 = context.decode_one(golden.hex("89d8"[..]), 0u, 0u64);
    assert(x32.status == target.OK and x32.consumed == 2u, 1);
    assert(context.format(x32.inst, 0u64)[..] == "mov eax, ebx"[..], 2);
    c.bits = 64u; context = api.Context.create(c);
    let x64 = context.decode_one(golden.hex("4889d8"[..]), 0u, 0u64);
    assert(x64.status == target.OK and context.format(x64.inst, 0u64)[..] == "mov rax, rbx"[..], 3);
    c.arch = target.RISCV; context = api.Context.create(c);
    let rv64 = context.decode_one(golden.hex("83308100"[..]), 0u, 0u64);
    assert(rv64.status == target.OK and context.format(rv64.inst, 0u64)[..] == "ld x1, 8(x2)"[..], 4);
    c.bits = 32u; context = api.Context.create(c);
    let rv32 = context.decode_one(golden.hex("93001000"[..]), 0u, 0u64);
    assert(rv32.status == target.OK and context.format(rv32.inst, 0u64)[..] == "addi x1, x0, 1"[..], 5);
    assert(context.assemble_one("addi x1, x0, 1"[..], 0u64).status == target.OK, 6);
    c.little_endian = false; context = api.Context.create(c);
    assert(context.decode_one(golden.hex("93001000"[..]), 0u, 0u64).status == target.UNSUPPORTED, 7);
    c.little_endian = true; c.bits = 16u; context = api.Context.create(c);
    assert(context.decode_one(golden.hex("93001000"[..]), 0u, 0u64).status == target.UNSUPPORTED, 8);
    write_str("multiarch public API: OK\n"); 0u
};

func main():USize { run() };
