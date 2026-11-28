import target from "../xda/core/target";
import diagnostic from "../xda/core/diagnostic";
func check(c:target.Config, expected:diagnostic.Cause, at:USize, span:USize, id:ISize) {
    match target.validate(c) do {
        diagnostic.Diagnostic.None => { assert(false, id); },
        diagnostic.Diagnostic.Failure(detail) => {
            assert(detail.cause == expected and detail.site == diagnostic.Site.Configuration and
                   detail.offset == at and detail.length == span, id);
        },
    };
};
func check_arm_mode(profile:target.ArmProfile, valid_bits:USize, id:ISize) {
    let config = target.armv7();
    config.profile = target.Profile.Arm(profile);
    config.bits = valid_bits;
    assert(target.supported(config), id);
    config.bits = if valid_bits == 32u then { 16u } else { 32u };
    check(config, diagnostic.Cause.InvalidProfile, 0u, 0u, id);
    config.all_features = true;
    check(config, diagnostic.Cause.InvalidProfile, 0u, 0u, id);
};
func main():USize {
    let c = target.a64();
    assert(target.supported(c), 1);
    c.arch = 99u;
    check(c, diagnostic.Cause.UnknownArchitecture, 0u, 0u, 2);
    c = target.a64(); c.bits = 16u;
    check(c, diagnostic.Cause.InvalidMode, 0u, 0u, 3);
    c = target.a64(); c.little_endian = false;
    check(c, diagnostic.Cause.InvalidByteOrder, 0u, 0u, 4);
    c = target.a64(); c.x86_syntax = target.X86Syntax.Att;
    check(c, diagnostic.Cause.InvalidSyntax, 0u, 0u, 5);
    c = target.a64(); c.profile = target.Profile.X86(target.X86Profile.Baseline64);
    check(c, diagnostic.Cause.InvalidProfile, 0u, 0u, 6);
    c = target.a64(); c.enable(target.Extension.AArch64(target.AArch64Feature.SVE));
    c.enable(target.Extension.X86(target.X86Feature.Unknown));
    check(c, diagnostic.Cause.InvalidExtension, 1u, 1u, 7);
    check_arm_mode(target.ArmProfile.V4, 32u, 8);
    check_arm_mode(target.ArmProfile.V6M, 16u, 9);
    check_arm_mode(target.ArmProfile.V6SM, 16u, 10);
    check_arm_mode(target.ArmProfile.V7M, 16u, 11);
    check_arm_mode(target.ArmProfile.V7EM, 16u, 12);
    check_arm_mode(target.ArmProfile.V8MBASELINE, 16u, 13);
    check_arm_mode(target.ArmProfile.V8MMAINLINE, 16u, 14);
    check_arm_mode(target.ArmProfile.V81MMAINLINE, 16u, 15);
    c = target.armv7(); c.profile = target.Profile.Arm(target.ArmProfile.V4T);
    assert(target.supported(c), 16);
    c.bits = 16u;
    assert(target.supported(c), 17);
    write_str("All six configuration failure causes: OK\n");
    0u
};
