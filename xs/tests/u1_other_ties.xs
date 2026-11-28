# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import api from "../xda/api";
import target from "../xda/core/target";

func check(ctx:api.Context, source:StrView, bytes:USize, length:USize, id:ISize):api.Opcode {
    let result = ctx.assemble_one(source, 0u64);
    assert(result.status == target.OK and result.used == length and result.data.len == length, id);
    let i = 0u;
    while i < length do {
        assert(result.data[i] == ((bytes >> (i * 8u)) & 255u) as UByte, id);
        i = i + 1u;
    };
    let decoded = ctx.decode_one(result.data, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == length, id);
    decoded.inst.opcode
};

func run():USize {
    # LLVM 17.0.6 Thumb1 tied copies and commutative equality.
    let thumb = target.thumbv7();
    thumb.profile = target.Profile.Arm(target.ArmProfile.V6M);
    let arm = api.Context.create(thumb);
    assert(check(arm, "adcs r2,r4"[..], 0x4162u, 2u, 6970i).arm() as USize == 4362u, 6970i);
    assert(check(arm, "add sp,#-4"[..], 0xb081u, 2u, 6971i).arm() as USize == 4440u, 6971i);
    assert(check(arm, "muls r2,r2,r4"[..], 0x4362u, 2u, 6972i).arm() as USize == 4416u, 6972i);
    assert(check(arm, "muls r2,r4,r2"[..], 0x4362u, 2u, 6973i).arm() as USize == 4416u, 6973i);
    let invalid = arm.assemble_one("muls r2,r3,r4"[..], 0u64);
    assert(invalid.status == target.OPERAND_ERROR and invalid.used == 0u and invalid.data.len == 0u, 6974i);

    # The operandless compressed alias copies its fixed destination register.
    let rv_config = target.a64();
    rv_config.arch = target.RISCV;
    rv_config.enable(target.Extension.RiscV(target.RiscVFeature.C));
    rv_config.enable(target.Extension.RiscV(target.RiscVFeature.EXPERIMENTAL_x2D_ZIHINTNTL));
    let rv = api.Context.create(rv_config);
    assert(check(rv, "c.add x0,x4"[..], 0x9012u, 2u, 6975i).riscv() as USize == 11014u, 6975i);
    assert(check(rv, "c.ntl.all"[..], 0x9016u, 2u, 6976i).riscv() as USize == 11014u, 6976i);

    # Both register and compact-immediate forms copy the first destination.
    let x64 = api.Context.create(target.x64());
    let reg = x64.assemble_one("adc ax,bx"[..], 0u64);
    assert(reg.status == target.OK and reg.used == 3u, 6977i);
    assert(reg.data[0u] == 0x66ub and reg.data[1u] == 0x11ub and reg.data[2u] == 0xd8ub, 6980i);
    let reg_decoded = x64.decode_one(reg.data, 0u, 0u64);
    assert(reg_decoded.status == target.OK and reg_decoded.consumed == 3u, 6981i);
    assert(reg_decoded.inst.opcode.x86() as USize == 371u, 6982i);
    let imm = x64.assemble_one("adc ax,7"[..], 0u64);
    assert(imm.status == target.OK and imm.used == 4u, 6978i);
    assert(imm.data[0u] == 0x66ub and imm.data[1u] == 0x83ub and
           imm.data[2u] == 0xd0ub and imm.data[3u] == 0x07ub, 6983i);
    let imm_decoded = x64.decode_one(imm.data, 0u, 0u64);
    assert(imm_decoded.status == target.OK and imm_decoded.consumed == 4u, 6984i);
    assert(imm_decoded.inst.opcode.x86() as USize == 369u, 6985i);
    write_str("ARM, RISC-V and X86 matcher ties agree with LLVM 17\n");
    0u
};

func main():USize { run() };

export { run };
