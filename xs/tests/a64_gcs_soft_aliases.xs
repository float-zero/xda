import api from "../xda/api";
import target from "../xda/core/target";

func check(baseline_context:api.Context, gcs:api.Context, syntax:StrView,
           preferred:StrView, fallback:StrView, bytes:Dsa[UByte], opcode:USize) {
    let baseline = baseline_context.assemble_one(syntax, 0u64);
    let active = gcs.assemble_one(syntax, 0u64);
    assert(baseline.status == target.OK and active.status == target.OK, 5101);
    assert(baseline.used == 4u and active.used == 4u, 5102);
    let i = 0u;
    while i < 4u do {
        assert(baseline.data[i] == bytes[i] and active.data[i] == bytes[i], 5103);
        i = i + 1u;
    };
    let before = baseline_context.decode_one(bytes, 0u, 0u64);
    let after = gcs.decode_one(bytes, 0u, 0u64);
    assert(before.status == target.OK and after.status == target.OK, 5104);
    assert(before.consumed == 4u and after.consumed == 4u, 5105);
    assert(before.inst.opcode.aarch64() as USize == opcode and after.inst.opcode.aarch64() as USize == opcode, 5106);
    assert(baseline_context.format(before.inst, 0u64)[..] == fallback, 5107);
    assert(gcs.format(after.inst, 0u64)[..] == preferred, 5108);
};

func main():USize {
    let baseline = api.Context.create(target.a64());
    let config = target.a64();
    config.extensions = Dsa[target.Extension; 1u];
    config.extensions[0u] = target.Extension.AArch64(target.AArch64Feature.GCS);
    let gcs = api.Context.create(config);
    let chk = Dsa[UByte; 4u];
    chk[0u] = 31ub; chk[1u] = 37ub; chk[2u] = 3ub; chk[3u] = 213ub;
    let sync = Dsa[UByte; 4u];
    sync[0u] = 127ub; sync[1u] = 34ub; sync[2u] = 3ub; sync[3u] = 213ub;
    # LLVM 17.0.6 selects the same opcode and encoding under both configurations.
    check(baseline, gcs, "chkfeat x16"[..], "chkfeat\tx16"[..], "hint\t#40"[..], chk, 1794u);
    check(baseline, gcs, "gcsb dsync"[..], "gcsb\tdsync"[..], "hint\t#19"[..], sync, 3559u);
    write_str("A64 GCS soft-alias ABI agrees with LLVM 17\n"[..]);
    0u
};
