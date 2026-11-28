# Feature diagnostics are emitted only after the native candidate is complete.
import api from "../xda/api";
import target from "../xda/core/target";
import feature from "../xda/gen/x86/features";
import result from "../xda/core/result";
import diagnostic from "../xda/core/diagnostic";
import bytes from "./multiarch_decode";

func failed(d:result.Decoded, expected:USize, code:USize) {
    assert(d.status == expected and d.consumed == 0u, code as ISize);
    assert(d.inst.used == 0u and d.inst.opcode.is_unknown(), (code + 1u) as ISize);
};

func check(config:target.Config, canonical:StrView) {
    let disabled = api.Context.create(config);
    config.enable(target.Extension.X86(feature.Feature.SSE2));
    let enabled = api.Context.create(config);

    # LLVM 17 decodes memory MOVNTDQ, and rejects the register-only form.
    let valid = bytes.hex("660fe700"[..]);
    let invalid = bytes.hex("660fe7c0"[..]);
    let partial = bytes.hex("660fe7"[..]);
    failed(disabled.decode_one(valid, 0u, 0u64), target.UNSUPPORTED, 1u);
    failed(disabled.decode_one(invalid, 0u, 0u64), target.INVALID, 3u);
    failed(enabled.decode_one(invalid, 0u, 0u64), target.INVALID, 5u);
    failed(disabled.decode_one(partial, 0u, 0u64), target.TRUNCATED, 7u);
    failed(enabled.decode_one(partial, 0u, 0u64), target.TRUNCATED, 9u);

    let decoded = enabled.decode_one(valid, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, 11);
    assert(enabled.format(decoded.inst, 0u64)[..] == canonical, 12);
    let recovered = disabled.decode_one(bytes.hex("660fbcc1"[..]), 0u, 0u64);
    assert(recovered.status == target.OK and recovered.consumed == 4u, 13);
    assert(disabled.format(recovered.inst, 0u64)[..] == "bsf ax, cx"[..], 14);
};

func check_vector_w(config:target.Config, canonical:StrView) {
    let disabled = api.Context.create(config);
    config.enable(target.Extension.X86(feature.Feature.AVX512F));
    config.enable(target.Extension.X86(feature.Feature.AVX512VL));
    let enabled = api.Context.create(config);

    # LLVM 17 selects the W=1 EVEX VADDPDZ128rmb form in both non-long modes.
    let valid = bytes.hex("62f1f518584008"[..]);
    let partial = bytes.hex("62f1f5185840"[..]);
    let invalid = bytes.hex("62f0f518584008"[..]);
    failed(disabled.decode_one(valid, 0u, 0u64), target.UNSUPPORTED, 20u);
    failed(disabled.decode_one(partial, 0u, 0u64), target.TRUNCATED, 22u);
    failed(enabled.decode_one(partial, 0u, 0u64), target.TRUNCATED, 24u);
    failed(disabled.decode_one(invalid, 0u, 0u64), target.INVALID, 26u);
    failed(enabled.decode_one(invalid, 0u, 0u64), target.INVALID, 28u);
    let decoded = enabled.decode_one(valid, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 7u, 30);
    assert(enabled.format(decoded.inst, 0u64)[..] == canonical, 31);
};

func check_address(config:target.Config) {
    let context = api.Context.create(config);
    let nop = bytes.hex("90"[..]);
    let boundary = 0xffffffffu64;
    let beyond = boundary + 1u64;
    let decoded = context.decode_one(nop, 0u, boundary);
    assert(decoded.status == target.OK and decoded.consumed == 1u, 32);
    let encoded = context.assemble_one("nop"[..], boundary);
    assert(encoded.status == target.OK and encoded.used == 1u and encoded.data[0u] == nop[0u], 33);
    let next_decode = context.decode_one(nop, 0u, beyond);
    let next_encode = context.assemble_one("nop"[..], beyond);
    if config.bits == 64u then {
        assert(next_decode.status == target.OK and next_decode.consumed == 1u, 34);
        assert(next_encode.status == target.OK and next_encode.used == 1u and next_encode.data[0u] == nop[0u], 35);
        return;
    };
    failed(next_decode, target.RANGE_ERROR, 36u);
    assert(next_encode.status == target.RANGE_ERROR and next_encode.used == 0u, 38);
    match next_decode.diagnostic do {
        diagnostic.Diagnostic.Failure(detail) => {
            assert(detail.site == diagnostic.Site.TargetAddress and detail.address == beyond, 39);
        },
        diagnostic.Diagnostic.None => { assert(false, 39); },
    };
    let recovered = context.decode_one(nop, 0u, boundary);
    assert(recovered.status == target.OK and recovered.consumed == 1u, 40);
};

func run():USize {
    let config = target.x64();
    config.bits = 32u;
    config.profile = target.Profile.X86(feature.Profile.Baseline32);
    check(config, "movntdq xmmword ptr [eax], xmm0"[..]);
    check(target.x64(), "movntdq xmmword ptr [rax], xmm0"[..]);
    check_vector_w(config, "vaddpd xmm0, xmm1, qword ptr [eax + 64]{1to2}"[..]);
    check_vector_w(target.x86_16(), "vaddpd xmm0, xmm1, qword ptr [bx + si + 64]{1to2}"[..]);
    check_address(target.x86_16());
    check_address(config);
    check_address(target.x64());
    write_str("X86 complete-candidate feature diagnostics and recovery: OK\n"); 0u
};

func main():USize { run() };
