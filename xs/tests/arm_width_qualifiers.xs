# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import arm from "../xda/isa/arm/context";
import features from "../xda/gen/arm/features";
import target from "../xda/core/target";

func expect(ctx:arm.Arm, source:StrView, bytes:USize, length:USize, uid:USize, code:ISize) {
    let encoded = ctx.assemble_one(source, 0u64);
    assert(encoded.status == target.OK and encoded.used == length, code);
    let i = 0u;
    while i < length do {
        assert(encoded.data[i] == ((bytes >> (i * 8u)) & 255u) as UByte, code + 1i);
        i = i + 1u;
    };
    let decoded = ctx.decode_one(encoded.data, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == length and
        decoded.inst.opcode.arm() as USize == uid, code + 2i);
};

func reject(ctx:arm.Arm, source:StrView, code:ISize) {
    let encoded = ctx.assemble_one(source, 0u64);
    assert(encoded.status != target.OK and encoded.used == 0u and encoded.data.len == 0u, code);
};

func main():USize {
    let none = Dsa[features.Feature; 0u];
    let v6 = arm.Arm.create(true, features.initialize(none, features.Profile.V6M, false));
    let v7 = arm.Arm.create(true, features.initialize(none, features.Profile.V7A, false));
    let a32 = arm.Arm.create(false, features.initialize(none, features.Profile.V7A, false));

    expect(v6, "movs.n r2, #17"[..], 0x2211u, 2u, 4414u, 7100i);
    expect(v6, "movsal.n r2, #17"[..], 0x2211u, 2u, 4414u, 7103i);
    reject(v6, "movs.w r2, #17"[..], 7106i);
    reject(v6, "movs.n r8, #17"[..], 7107i);
    reject(v6, "b.n 0x804"[..], 7108i);

    expect(v7, "movs.n r2, #17"[..], 0x2211u, 2u, 4414u, 7110i);
    expect(v7, "movsal.n r2, #17"[..], 0x2211u, 2u, 4414u, 7113i);
    expect(v7, "movs.w r2, #17"[..], 0x0211f05fu, 4u, 4119u, 7116i);
    expect(v7, "movsal.w r2, #17"[..], 0x0211f05fu, 4u, 4119u, 7119i);
    expect(v7, "movs.n r8, #17"[..], 0x0811f05fu, 4u, 4119u, 7122i);
    expect(v7, "movs.n r2, #65536"[..], 0x3280f45fu, 4u, 4119u, 7125i);
    expect(v7, "b.n 0x804"[..], 0xbc00f000u, 4u, 3982u, 7128i);
    expect(v7, "clrex.n"[..], 0x8f2ff3bfu, 4u, 3999u, 7131i);
    reject(v7, "clrex.w"[..], 7134i);
    reject(v7, "ldr.n r16, [r1, #4]"[..], 7135i);

    expect(a32, "movs.w r2, #17"[..], 0xe3b02011u, 4u, 925u, 7136i);
    reject(a32, "movs.n r2, #17"[..], 7139i);
    write_str("ARM width qualifiers agree with LLVM 17\n");
    0u
};
