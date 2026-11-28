# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import arm from "../xda/isa/arm/context";
import features from "../xda/gen/arm/features";
import target from "../xda/core/target";

func encoded(ctx:arm.Arm, text:StrView, expected:USize, id:ISize) {
    let result = ctx.assemble_one(text, 0u64);
    assert(result.status == target.OK and result.used == 4u and result.data.len == 4u, id);
    let word = 0u;
    let index = 0u;
    while index < 4u do {
        word = word | ((result.data[index] as USize) << (index * 8u));
        index = index + 1u;
    };
    assert(word == expected, id);
};

func rejected(ctx:arm.Arm, text:StrView, status:USize, id:ISize) {
    let result = ctx.assemble_one(text, 0u64);
    assert(result.status == status and result.used == 0u and result.data.len == 0u, id);
};

func run():USize {
    # LLVM 17.0.6 ARM EABI and Thumb EABI single-instruction folds.
    let base = features.initialize(Dsa[features.Feature; 0u], features.Profile.V7A, false);
    let a32 = arm.Arm.create(false, base);
    let thumb = arm.Arm.create(true, base);
    encoded(a32, "ldr r1, =7"[..], 0xe3a01007u, 6950i);
    encoded(a32, "ldr r1, =-1"[..], 0xe3e01000u, 6951i);
    encoded(a32, "ldr r1, =0x1234"[..], 0xe3011234u, 6952i);
    rejected(a32, "ldr r1, =0x12345678"[..], target.UNSUPPORTED, 6953i);
    rejected(a32, "ldr r1, =0x100000000"[..], target.OPERAND_ERROR, 6954i);
    encoded(thumb, "ldr.w r1, =7"[..], 0x0107f04fu, 6955i);
    encoded(thumb, "ldr r1, =-1"[..], 0x31fff04fu, 6956i);
    rejected(thumb, "ldr.w r1, =0x12345678"[..], target.UNSUPPORTED, 6957i);
    encoded(thumb, "ldr r1, =0x1234"[..], 0x2134f241u, 6958i);

    # Generic ARM Thumb spellings select the modified or narrow encoding.
    let compact = thumb.assemble_one("adds r2, #-4"[..], 0u64);
    assert(compact.status == target.OK and compact.used == 2u and
        compact.data[0u] == 0x04ub and compact.data[1u] == 0x3aub, 6959i);
    encoded(thumb, "add r2, r4, #1"[..], 0x0201f104u, 6969i);
    encoded(thumb, "addw r2, r4, #1"[..], 0x0201f204u, 6979i);

    let neon = Dsa[features.Feature; 1u];
    neon[0u] = features.Feature.NEON;
    let selected = features.initialize(neon, features.Profile.V7A, false);
    let a32_neon = arm.Arm.create(false, selected);
    let thumb_neon = arm.Arm.create(true, selected);
    encoded(a32_neon, "vmov.f32 q2, #0.0"[..], 0xf2804050u, 6960i);
    encoded(a32_neon, "vmov.f32 q2, #-0.0"[..], 0xf3804650u, 6961i);
    encoded(a32_neon, "vmov.f32 q2, #0x1p-150"[..], 0xf2804050u, 6962i);
    encoded(a32_neon, "vmov.f32 q2, #0x1.8p-149"[..], 0xf2804052u, 6963i);
    rejected(a32_neon, "vmov.f32 q2, #1"[..], target.OPERAND_ERROR, 6964i);
    rejected(a32_neon, "vmov.f32 q2, #12.125"[..], target.OPERAND_ERROR, 6965i);
    encoded(thumb_neon, "vmov.f32 q2, #-0.0"[..], 0x4650ff80u, 6966i);
    encoded(thumb_neon, "vmov.f32 q2, #0x1.8p-149"[..], 0x4052ef80u, 6967i);
    # V7A implies NEON in LLVM 17. Use V6 for an unselected NEON profile.
    let no_neon = features.initialize(Dsa[features.Feature; 0u], features.Profile.V6, false);
    rejected(arm.Arm.create(false, no_neon), "vmov.f32 q2, #0.0"[..], target.UNSUPPORTED, 6968i);
    write_str("ARM numeric aliases agree with LLVM 17\n");
    0u
};

func main():USize { run() };

export { run };
