# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import api from "../xda/api";
import target from "../xda/core/target";

func bytes(raw:USize, size:USize):Dsa[UByte] {
    let value = Dsa[UByte; size];
    let i = 0u;
    while i < size do {
        value[i] = ((raw >> (8u * i)) & 255u) as UByte;
        i = i + 1u;
    };
    value
};

func exact(context:api.Context, source:StrView, raw:USize, opcode:USize, id:ISize) {
    let encoded = context.assemble_one(source, 0u64);
    assert(encoded.status == target.OK and encoded.used == 4u, id);
    let expected = bytes(raw, 4u);
    let i = 0u;
    while i < expected.len do {
        assert(encoded.data[i] == expected[i], id + 1i);
        i = i + 1u;
    };
    let decoded = context.decode_one(expected, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u and decoded.inst.opcode.arm() as USize == opcode, id + 2i);
    assert(context.format(decoded.inst, 0u64)[..] == source, id + 3i);
    let short = context.decode_one(bytes(raw, 3u), 0u, 0u64);
    assert(short.status == target.TRUNCATED and short.consumed == 0u, id + 4i);
};

func unavailable(context:api.Context, source:StrView, raw:USize, id:ISize) {
    let encoded = context.assemble_one(source, 0u64);
    assert(encoded.status == target.UNSUPPORTED and encoded.used == 0u, id);
    let decoded = context.decode_one(bytes(raw, 4u), 0u, 0u64);
    assert(decoded.status == target.UNSUPPORTED and decoded.consumed == 0u and decoded.inst.used == 0u, id + 1i);
};

func main():USize {
    let config = target.thumbv7();
    config.profile = target.Profile.Arm(target.ArmProfile.V81MMAINLINE);
    let base = api.Context.create(config);
    let fp = Dsa[target.Extension; 1u];
    fp[0u] = target.Extension.Arm(target.ArmFeature.FP_x2D_ARMV8);
    config.extensions = fp;
    let floating = api.Context.create(config);
    exact(base, "vldr fpcxtns, [r0, #-0]!"[..], 0xcf80ed70u, 2835u, 600);
    exact(base, "vstr fpcxts, [r5], #4"[..], 0xef81ece5u, 3824u, 605);
    unavailable(base, "vldr fpscr, [r1, #8]"[..], 0x2f82ed91u, 610);
    exact(floating, "vldr fpscr, [r1, #8]"[..], 0x2f82ed91u, 2842u, 615);
    let mve = Dsa[target.Extension; 1u];
    mve[0u] = target.Extension.Arm(target.ArmFeature.MVE);
    config.extensions = mve;
    let vector = api.Context.create(config);
    exact(vector, "vldr p0, [r1, #8]"[..], 0xaf82edd1u, 2845u, 640);
    exact(vector, "vldr vpr, [r1, #8]"[..], 0x8f82edd1u, 2848u, 645);
    unavailable(base, "vldr p0, [r1, #8]"[..], 0xaf82edd1u, 650);
    config.extensions = Dsa[target.Extension; 0u];
    config.profile = target.Profile.Arm(target.ArmProfile.V8A);
    let current = api.Context.create(config);
    exact(current, "qasx sp, r7, r6"[..], 0xfd16faa7u, 4164u, 620);
    config.profile = target.Profile.Arm(target.ArmProfile.V7A);
    let older = api.Context.create(config);
    let rejected = older.assemble_one("qasx sp, r7, r6"[..], 0u64);
    assert(rejected.status == target.UNSUPPORTED and rejected.used == 0u, 625);
    exact(current, "qasx sp, r7, r6"[..], 0xfd16faa7u, 4164u, 630);
    write_str("ARM public Config profile/feature snapshot and numeric boundaries: OK\n");
    0u
};
