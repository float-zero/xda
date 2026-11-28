# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import api from "../xda/api";
import target from "../xda/core/target";

func exact(bytes:Dsa[UByte], expected:Dsa[UByte], failure:ISize) {
    assert(bytes.len == expected.len, failure);
    let i = 0u;
    while i < expected.len do {
        assert(bytes[i] == expected[i], failure);
        i = i + 1u;
    };
};

func check(thumb:Bool, bytes:Dsa[UByte], uid:USize, failure:ISize) {
    let config = if thumb then { target.thumbv7() } else { target.armv7() };
    let disabled = api.Context.create(config);
    config.extensions = Dsa[target.Extension; 1u];
    config.extensions[0u] = target.Extension.Arm(target.ArmFeature.DFB);
    let enabled = api.Context.create(config);

    let assembled = enabled.assemble_one("dfb"[..], 0u64);
    assert(assembled.status == target.OK and assembled.used == 4u, failure);
    exact(assembled.data, bytes, failure + 1i);
    let yes = enabled.decode_one(bytes, 0u, 0u64);
    assert(yes.status == target.OK and yes.consumed == 4u and
        yes.inst.opcode.arm() as USize == uid, failure + 2i);
    assert(yes.inst.val(0u) == 12u64, failure + 3i);
    assert(enabled.format(yes.inst, 0u64)[..] == "dfb"[..], failure + 4i);

    let denied = disabled.assemble_one("dfb"[..], 0u64);
    assert(denied.status == target.UNSUPPORTED and denied.used == 0u and denied.data.len == 0u,
        failure + 5i);
    let no = disabled.decode_one(bytes, 0u, 0u64);
    assert(no.status == target.OK and no.consumed == 4u and
        no.inst.opcode.arm() as USize == uid, failure + 6i);
    assert(no.inst.val(0u) == 12u64, failure + 7i);
    let canonical = disabled.format(no.inst, 0u64);
    assert(canonical[..] == "dsb #12"[..] or canonical[..] == "dsb #0xc"[..], failure + 8i);
    let recovered = disabled.assemble_one(canonical[..], 0u64);
    assert(recovered.status == target.OK and recovered.used == 4u, failure + 9i);
    exact(recovered.data, bytes, failure + 10i);
};

func bytes(raw:USize):Dsa[UByte] {
    let data = Dsa[UByte; 4u];
    let i = 0u;
    while i < data.len do {
        data[i] = ((raw >> (i * 8u)) & 255u) as UByte;
        i = i + 1u;
    };
    data
};

func main():USize {
    # LLVM 17.0.6 armv7a/thumbv7a, -mattr=+dfb and -mattr=-dfb.
    check(false, bytes(0xf57ff04cu), 827u, 5000);
    check(true, bytes(0x8f4cf3bfu), 4027u, 5100);
    write_str("ARM DFB feature and DSB fallback agree with LLVM 17\n");
    0u
};
