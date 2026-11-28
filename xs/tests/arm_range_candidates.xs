import arm from "../xda/isa/arm/context";
import features from "../xda/gen/arm/features";
import target from "../xda/core/target";

func rejects(ctx:arm.Arm, source:StrView, expected:USize, id:ISize) {
    let result = ctx.assemble_one(source, 0u64);
    assert(result.status == expected and result.used == 0u and result.data.len == 0u, id);
};

func encodes(ctx:arm.Arm, source:StrView, expected:USize, length:USize, id:ISize) {
    let result = ctx.assemble_one(source, 0u64);
    assert(result.status == target.OK and result.used == length, id);
    let i = 0u;
    while i < length do {
        assert(result.data[i] == ((expected >> (8u * i)) & 255u) as UByte, id);
        i = i + 1u;
    };
};

func main():USize {
    let none = Dsa[features.Feature; 0u];
    let active = features.initialize(none, features.Profile.V7A, false);
    let a32 = arm.Arm.create(false, active);
    let thumb = arm.Arm.create(true, active);
    let v4t = arm.Arm.create(true, features.initialize(none, features.Profile.V4T, false));

    rejects(a32, "ldr.w r0, [r2, #4096]"[..], target.OPERAND_ERROR, 1);
    rejects(thumb, "ldr.w r0, [r2, #4096]"[..], target.RANGE_ERROR, 2);
    rejects(a32, "ldrt r0, [r2, #256]"[..], target.OPERAND_ERROR, 3);
    rejects(thumb, "ldrt r0, [r2, #256]"[..], target.RANGE_ERROR, 4);
    rejects(a32, "ldrex r0, [r2, #1024]"[..], target.OPERAND_ERROR, 5);
    rejects(thumb, "ldrex r0, [r2, #1024]"[..], target.RANGE_ERROR, 6);
    rejects(a32, "ldr r0, [r2, #4096]"[..], target.RANGE_ERROR, 7);
    rejects(a32, "cbz r0, #4"[..], target.UNSUPPORTED, 8);
    rejects(v4t, "ldr.w r0, [r2, #4095]"[..], target.UNSUPPORTED, 9);

    # LLVM 17.0.6 Thumb encoding. The public branch operand is an absolute address.
    encodes(thumb, "ldr.w r0, [r2, #4095]"[..], 0x0ffff8d2u, 4u, 10);
    encodes(thumb, "ldrt r0, [r2, #255]"[..], 0x0efff852u, 4u, 11);
    encodes(thumb, "ldrex r0, [r2, #1020]"[..], 0x0fffe852u, 4u, 12);
    encodes(thumb, "cbz r0, #4"[..], 0xb100u, 2u, 13);
    write_str("ARM range diagnostics respect candidate mode: OK\n");
    0u
};
