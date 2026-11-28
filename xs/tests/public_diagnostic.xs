import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";

func failure(value:api.Diagnostic, reason:api.Cause, site:api.Site, at:USize, length:USize, needed:USize, id:ISize) {
    match value do {
        api.Diagnostic.None => { assert(false, id); },
        api.Diagnostic.Failure(detail) => {
            assert(detail.cause == reason and detail.site == site and detail.offset == at and
                   detail.length == length and detail.needed == needed, id);
        },
    };
};

func success(value:api.Diagnostic, id:ISize) {
    match value do {
        api.Diagnostic.None => { },
        api.Diagnostic.Failure(_) => { assert(false, id); },
    };
};

func assemble_failure(context:api.Context, text:StrView, status:USize, reason:api.Cause, at:USize, length:USize, id:ISize) {
    let encoded = context.assemble_one(text, 0u64);
    assert(encoded.status == status and encoded.used == 0u and encoded.data.len == 0u, id);
    failure(encoded.diagnostic, reason, api.Site.InputText, at, length, 0u, id);
};

func recovered(context:api.Context, size:USize, id:ISize) {
    let encoded = context.assemble_one("nop"[..], 0u64);
    assert(encoded.status == target.OK and encoded.used == size and encoded.data.len >= size, id);
    success(encoded.diagnostic, id);
    let decoded = context.decode_one(encoded.data, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == size, id);
    success(decoded.diagnostic, id);
};

func main():USize {
    let wrong = target.a64();
    wrong.enable(target.Extension.AArch64(target.AArch64Feature.SVE));
    wrong.enable(target.Extension.RiscV(target.RiscVFeature.Unknown));
    let rejected = api.Context.create(wrong);
    wrong.extensions = Dsa[target.Extension; 0u];
    let zero = Dsa[UByte; 0u];
    let invalid = rejected.decode_one(zero, 0u, 0u64);
    assert(invalid.status == target.UNSUPPORTED and invalid.consumed == 0u, 501);
    failure(invalid.diagnostic, api.Cause.InvalidExtension, api.Site.Configuration, 1u, 1u, 0u, 502);

    let a64 = api.Context.create(target.a64());
    assemble_failure(a64, "  b #3 "[..], target.RANGE_ERROR, api.Cause.Range, 4u, 2u, 503);
    assemble_failure(a64, "  ptrue p0.b "[..], target.UNSUPPORTED, api.Cause.FeatureDisabled, 2u, 10u, 504);
    assemble_failure(a64, "ldr x4, =0x11223344"[..], target.UNSUPPORTED, api.Cause.UnimplementedHelper, 0u, 19u, 505);
    assemble_failure(a64, "  .tlsdesccall tls_name // related BIT"[..], target.RELOCATION_REQUIRED, api.Cause.Relocation, 15u, 8u, 523);
    let short = a64.decode_one(Dsa[UByte; 3u], 1u, 0u64);
    assert(short.status == target.TRUNCATED and short.consumed == 0u and short.inst.used == 0u, 506);
    failure(short.diagnostic, api.Cause.Truncated, api.Site.InputBytes, 1u, 2u, 4u, 507);
    let restored_encoding = a64.assemble_one("nop"[..], 0u64);
    assert(restored_encoding.status == target.OK and restored_encoding.used == 4u, 508);
    success(restored_encoding.diagnostic, 509);
    failure(short.diagnostic, api.Cause.Truncated, api.Site.InputBytes, 1u, 2u, 4u, 510);

    let thumb = api.Context.create(target.thumbv7());
    let too_high = thumb.assemble_one("nop"[..], 0x100000000u64);
    assert(too_high.status == target.RANGE_ERROR and too_high.used == 0u, 511);
    failure(too_high.diagnostic, api.Cause.Range, api.Site.TargetAddress, 0u, 0u, 0u, 512);
    match too_high.diagnostic do {
        api.Diagnostic.Failure(detail) => { assert(detail.address == 0x100000000u64, 520); },
        api.Diagnostic.None => { assert(false, 520); },
    };
    recovered(thumb, 2u, 513);

    let rv_config = target.a64();
    rv_config.arch = target.RISCV;
    let rv = api.Context.create(rv_config);
    assemble_failure(rv, "  la a0, symbol "[..], target.RELOCATION_REQUIRED, api.Cause.Relocation, 2u, 13u, 514);
    recovered(rv, 4u, 515);

    let x86 = api.Context.create(target.x64());
    assemble_failure(x86, "  mov rax, xmm0 "[..], target.OPERAND_ERROR, api.Cause.Operand, 2u, 13u, 516);
    recovered(x86, 1u, 517);
    let branch = Dsa[UByte; 4u];
    branch[0u] = 0x90ub;
    branch[1u] = 0xe9ub;
    let truncated = x86.decode_one(branch, 1u, 0u64);
    assert(truncated.consumed == 0u and truncated.status == target.TRUNCATED, 518);
    failure(truncated.diagnostic, api.Cause.Truncated, api.Site.InputBytes, 1u, 3u, 5u, 519);
    recovered(x86, 1u, 521);
    failure(truncated.diagnostic, api.Cause.Truncated, api.Site.InputBytes, 1u, 3u, 5u, 522);
    write_str("Four-target locations and stable diagnostics: OK\n");
    0u
};
