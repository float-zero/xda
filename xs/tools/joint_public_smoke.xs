# Verify the jointly staged public Context rather than a target-private adapter.
import api from "../xda/api";
import target from "../xda/core/target";
import nominal from "../tests/nominal_opcode";

func bytes(word:USize, size:USize):Dsa[UByte] {
    let out = Dsa[UByte; size];
    let i = 0u;
    while i < size do {
        out[i] = ((word >> (i * 8u)) & 255u) as UByte;
        i = i + 1u;
    };
    out
};
func exact(config:target.Config, word:USize, length:USize, text:StrView, check:ISize) {
    let context = api.Context.create(config);
    let reference = bytes(word,length);
    let decoded = context.decode_one(reference,0u,0x1000u64);
    assert(decoded.status == target.OK and decoded.consumed == length,check);
    assert(context.format(decoded.inst,0x1000u64).len != 0u,check + 1i);
    let encoded = context.assemble_one(text,0x1000u64);
    assert(encoded.status == target.OK and encoded.used == length,check + 2i);
    let i = 0u;
    while i < length do {
        assert(encoded.data[i] == reference[i],check + 3i);
        i = i + 1u;
    };
    let truncated = context.decode_one(bytes(word,length - 1u),0u,0x1000u64);
    assert(truncated.status == target.TRUNCATED and truncated.consumed == 0u,check + 4i);
};
func main():USize {
    exact(target.a64(),0xd503201fu,4u,"nop"[..],500);
    exact(target.armv7(),0xe1a00001u,4u,"mov r0, r1"[..],510);
    exact(target.thumbv7(),0x4608u,2u,"mov r0, r1"[..],520);
    let rv = target.a64();
    rv.arch = target.RISCV;
    exact(rv,0x00100093u,4u,"addi x1, x0, 1"[..],530);
    rv.bits = 32u;
    exact(rv,0x00100093u,4u,"addi x1, x0, 1"[..],540);
    let x86 = target.x86_16();
    x86.x86_syntax = target.X86Syntax.Att;
    exact(x86,0xd889u,2u,"movw %bx, %ax"[..],550);
    x86.bits = 32u;
    x86.profile = target.Profile.X86(target.X86Profile.Baseline32);
    exact(x86,0xd889u,2u,"movl %ebx, %eax"[..],560);
    exact(target.x64(),0xd88948u,3u,"mov rax, rbx"[..],570);
    nominal.run();
    write_str("joint public Context: all four backends passed\n");
    0u
};
