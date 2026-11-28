import { USIZE_MAX } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";
import golden from "./multiarch_decode";

func check_prefixes(context:api.Context, bytes:Dsa[UByte], size:USize) {
    let count = 0u;
    while count < size do {
        let prefix = Dsa[UByte; count];
        let i = 0u;
        while i < count do { prefix[i] = bytes[i]; i = i + 1u; };
        let decoded = context.decode_one(prefix, 0u, 0u64);
        assert(decoded.status == target.TRUNCATED and decoded.consumed == 0u and decoded.inst.used == 0u, 961);
        count = count + 1u;
    };
};

func check_mnemonic_aliases() {
    let neon_config = target.armv7();
    let extensions = Dsa[target.Extension; 1u];
    extensions[0u] = target.Extension.Arm(target.ArmFeature.NEON);
    neon_config.extensions = extensions;
    let neon = api.Context.create(neon_config);
    # LLVM 17 resolves vzipq to vzip, then matches .i8 as a subtype of .8.
    let zipped = neon.assemble_one("vzipq.i8 d0, d1"[..], 0u64);
    assert(zipped.status == target.OK and zipped.used == 4u, 994);
    assert(zipped.data[0u] == 129ub and zipped.data[1u] == 1ub and
           zipped.data[2u] == 178ub and zipped.data[3u] == 243ub, 995);
    let without_neon = target.armv7();
    without_neon.profile = target.Profile.Arm(target.ArmProfile.V6);
    let disabled = api.Context.create(without_neon).assemble_one("vzipq.i8 d0, d1"[..], 0u64);
    assert(disabled.status != target.OK and disabled.used == 0u and disabled.data.len == 0u, 996);
    # LLVM 17 reads the final letters of vcleq as a condition. An explicit
    # AL suffix leaves vcleq for the generated mnemonic alias lookup.
    let ambiguous = neon.assemble_one("vcleq.s8 q0, q1, #0"[..], 0u64);
    assert(ambiguous.status != target.OK and ambiguous.used == 0u and ambiguous.data.len == 0u, 997);
    let explicit = neon.assemble_one("vcleqal.s8 q0, q1, #0"[..], 0u64);
    assert(explicit.status == target.OK and explicit.used == 4u, 998);
    assert(explicit.data[0u] == 194ub and explicit.data[1u] == 1ub and
           explicit.data[2u] == 177ub and explicit.data[3u] == 243ub, 999);
};

func run():USize {
    let config = target.armv7();
    let a32 = api.Context.create(config);
    config.bits = 64u;
    let invalid_mode = api.Context.create(config);
    # SDK LLVM 15.0.4, armv7-none-eabi: addeq r0,r1,r2 = 00810002.
    let a32_bytes = Dsa[UByte; 4u];
    a32_bytes[0u] = 2ub;
    a32_bytes[1u] = 0ub;
    a32_bytes[2u] = 129ub;
    a32_bytes[3u] = 0ub;
    check_prefixes(a32, a32_bytes, 4u);
    let arm = a32.decode_one(a32_bytes, 0u, 0u64);
    assert(arm.status == target.OK and arm.consumed == 4u, 962);
    assert(a32.format(arm.inst, 0u64)[..] == "addeq r0, r1, r2"[..], 963);
    let unsupported = invalid_mode.decode_one(a32_bytes, 0u, 0u64);
    assert(unsupported.status == target.UNSUPPORTED and unsupported.consumed == 0u, 964);
    config = target.armv7();
    config.enable(target.Extension.RiscV(target.RiscVFeature.M));
    let wrong_feature = api.Context.create(config).assemble_one("addeq r0, r1, r2"[..], 0u64);
    assert(wrong_feature.status == target.UNSUPPORTED and wrong_feature.used == 0u, 965);

    let thumb = api.Context.create(target.thumbv7());
    # SDK LLVM 15.0.4 Thumb: adds r0,r1,r2 = 1888; add.w r0,r1,r2 = eb01 0002.
    let mixed = Dsa[UByte; 6u];
    mixed[0u] = 136ub;
    mixed[1u] = 24ub;
    mixed[2u] = 1ub;
    mixed[3u] = 235ub;
    mixed[4u] = 2ub;
    mixed[5u] = 0ub;
    check_prefixes(thumb, mixed, 2u);
    let wide = Dsa[UByte; 4u];
    let i = 0u;
    while i < 4u do { wide[i] = mixed[i + 2u]; i = i + 1u; };
    check_prefixes(thumb, wide, 4u);
    let narrow = thumb.decode_one(mixed, 0u, 0u64);
    assert(narrow.status == target.OK and narrow.consumed == 2u, 966);
    let decoded = thumb.decode_one(mixed, narrow.consumed, 2u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, 967);
    assert(thumb.format(decoded.inst, 2u64)[..] == "add.w r0, r1, r2"[..], 968);
    let end = thumb.decode_one(mixed, 6u, 6u64);
    assert(end.status == target.TRUNCATED and end.consumed == 0u, 969);
    let past = thumb.decode_one(mixed, USIZE_MAX, 6u64);
    assert(past.status == target.TRUNCATED and past.consumed == 0u, 970);
    assert(thumb.format(narrow.inst, 0u64)[..] == "adds r0, r1, r2"[..], 971);

    # LLVM 17.0.6 encodes ARMv6-M DSB SY as bff34f8f.
    let m_profile = target.thumbv7();
    m_profile.profile = target.Profile.Arm(target.ArmProfile.V6M);
    let m_thumb = api.Context.create(m_profile);
    let barrier = golden.hex("bff34f8f"[..]);
    let decoded_barrier = m_thumb.decode_one(barrier, 0u, 0u64);
    assert(decoded_barrier.status == target.OK and decoded_barrier.consumed == 4u, 1086);
    assert(m_thumb.format(decoded_barrier.inst, 0u64)[..] == "dsb sy"[..], 1087);

    let no_thumb2 = target.thumbv7();
    no_thumb2.profile = target.Profile.Arm(target.ArmProfile.V6);
    let older = api.Context.create(no_thumb2);
    let blocked = older.decode_one(mixed, 2u, 2u64);
    assert(blocked.status == target.UNSUPPORTED and blocked.consumed == 0u and blocked.inst.used == 0u, 972);
    let blocked_asm = older.assemble_one("add.w r0, r1, r2"[..], 2u64);
    assert(blocked_asm.status == target.UNSUPPORTED and blocked_asm.used == 0u, 973);
    # LLVM objdump marks the unallocated A32 word ffffffff as <unknown>.
    let unallocated = Dsa[UByte; 4u];
    i = 0u;
    while i < 4u do { unallocated[i] = 255ub; i = i + 1u; };
    let invalid = a32.decode_one(unallocated, 0u, 0u64);
    assert(invalid.status == target.INVALID and invalid.consumed == 0u and invalid.inst.used == 0u, 982);
    assert(a32.format(arm.inst, 0u64)[..] == "addeq r0, r1, r2"[..], 983);
    # LLVM ignores .w in A32 and rejects the narrow qualifier.
    let wrong_mode = a32.assemble_one("add.n r0, r1, r2"[..], 0u64);
    assert(wrong_mode.status == target.OPERAND_ERROR and wrong_mode.used == 0u, 974);
    let wrong_register = thumb.assemble_one("adds pc, r1, #7"[..], 0u64);
    assert(wrong_register.status == target.OPERAND_ERROR and wrong_register.used == 0u, 975);
    # SDK LLVM selects the wide encoding f111 0807 when r8 excludes narrow ADDS.
    let high_register = thumb.assemble_one("adds r8, r1, #7"[..], 0u64);
    assert(high_register.status == target.OK and high_register.used == 4u, 984);
    assert(high_register.data[0u] == 17ub and high_register.data[1u] == 241ub and
           high_register.data[2u] == 7ub and high_register.data[3u] == 8ub, 985);
    let no_wide_register = older.assemble_one("adds r8, r1, #7"[..], 0u64);
    assert(no_wide_register.status == target.UNSUPPORTED and no_wide_register.used == 0u, 986);
    let out_of_range = thumb.assemble_one("movs r0, #305419896"[..], 0u64);
    assert(out_of_range.status == target.RANGE_ERROR and out_of_range.used == 0u and
           out_of_range.data.len == 0u, 976);
    # LLVM 17 chooses MOVS.W when 256 no longer fits the compact immediate.
    let widened = thumb.assemble_one("movs r0, #256"[..], 0u64);
    assert(widened.status == target.OK and widened.used == 4u, 988);
    assert(widened.data[0u] == 95ub and widened.data[1u] == 244ub and
           widened.data[2u] == 128ub and widened.data[3u] == 112ub, 989);
    let unavailable_wide = older.assemble_one("movs r0, #256"[..], 0u64);
    assert(unavailable_wide.status == target.UNSUPPORTED and unavailable_wide.used == 0u and
           unavailable_wide.data.len == 0u, 990);
    let bad_register = thumb.assemble_one("movs r16, #305419896"[..], 0u64);
    assert(bad_register.status == target.OPERAND_ERROR and bad_register.used == 0u and
           bad_register.data.len == 0u, 991);
    let unrepresentable = thumb.assemble_one("movs.w r0, #305419896"[..], 0u64);
    assert(unrepresentable.status == target.OPERAND_ERROR and unrepresentable.used == 0u, 987);
    # LLVM 17 accepts the two-operand alias with the destination repeated.
    let alias = a32.assemble_one("addeq r0, r1"[..], 0u64);
    assert(alias.status == target.OK and alias.used == 4u, 992);
    assert(alias.data[0u] == 1ub and alias.data[1u] == 0ub and
           alias.data[2u] == 128ub and alias.data[3u] == 0ub, 993);
    let missing = a32.assemble_one("addeq r0"[..], 0u64);
    assert(missing.status == target.OPERAND_ERROR and missing.used == 0u and missing.data.len == 0u, 977);
    let encoded = thumb.assemble_one("adds r0, r1, r2"[..], 0u64);
    assert(encoded.status == target.OK and encoded.used == 2u, 978);
    let encoded_wide = thumb.assemble_one("add.w r0, r1, r2"[..], 0u64);
    assert(encoded_wide.status == target.OK and encoded_wide.used == 4u, 979);
    assert(encoded.data[0u] == mixed[0u] and encoded.data[1u] == mixed[1u], 980);
    i = 0u;
    while i < 4u do { assert(encoded_wide.data[i] == wide[i], 981); i = i + 1u; };
    check_mnemonic_aliases();
    write_str("ARM mixed-width and boundary contracts: OK\n");
    0u
};

func main():USize { run() };
