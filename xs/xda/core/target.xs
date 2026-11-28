import diagnostic from "./diagnostic";
import arm from "../gen/arm/features";
import a64_features from "../gen/aarch64/features";
import rv from "../gen/riscv/features";
import x86 from "../gen/x86/features";
import { Feature as ArmFeature, Profile as ArmProfile } from "../gen/arm/features";
import { Feature as AArch64Feature, Profile as AArch64Profile } from "../gen/aarch64/features";
import { Feature as RiscVFeature, Profile as RiscVProfile } from "../gen/riscv/features";
import { Feature as X86Feature, Profile as X86Profile } from "../gen/x86/features";

const AARCH64:USize = 1u;
const X86:USize = 2u;
const ARM:USize = 3u;
const RISCV:USize = 4u;
const OK:USize = 0u;
const UNSUPPORTED:USize = 1u;
const TRUNCATED:USize = 2u;
const INVALID:USize = 3u;
const OPERAND_ERROR:USize = 4u;
# A syntactically matched operand or instruction address is out of range or misaligned.
const RANGE_ERROR:USize = 5u;
# The instruction needs a symbol or relocation that single-instruction assembly cannot resolve.
const RELOCATION_REQUIRED:USize = 6u;

union Extension { AArch64(a64_features.Feature), Arm(arm.Feature), RiscV(rv.Feature), X86(x86.Feature) };
union Profile { Default, AArch64(a64_features.Profile), Arm(arm.Profile), RiscV(rv.Profile), X86(x86.Profile) };

enum X86Syntax { Intel, Att };

class Config {
    arch:USize,
    bits:USize,
    little_endian:Bool,
    all_features:Bool,
    profile:Profile,
    x86_syntax:X86Syntax,
    extensions:Dsa[Extension],
};
impl Config {
    func enable(self, extension:Extension) {
        let selected = Dsa[Extension; self.extensions.len + 1u];
        let i = 0u;
        while i < self.extensions.len do {
            selected[i] = self.extensions[i];
            i = i + 1u;
        };
        selected[i] = extension;
        self.extensions = selected;
    };
};

func a64():Config {
    Config { arch = AARCH64, bits = 64u, little_endian = true, all_features = false, x86_syntax = X86Syntax.Intel,
        profile = Profile.Default, extensions = Dsa[Extension; 0u] }
};
func x64():Config {
    Config { arch = X86, bits = 64u, little_endian = true, all_features = false, x86_syntax = X86Syntax.Intel,
        profile = Profile.X86(X86Profile.Baseline64), extensions = Dsa[Extension; 0u] }
};
func x86_16():Config {
    Config { arch = X86, bits = 16u, little_endian = true, all_features = false,
        profile = Profile.X86(X86Profile.Baseline16), x86_syntax = X86Syntax.Intel,
        extensions = Dsa[Extension; 0u] }
};
func armv7():Config {
    Config { arch = ARM, bits = 32u, little_endian = true, all_features = false, x86_syntax = X86Syntax.Intel,
        profile = Profile.Arm(ArmProfile.V7A), extensions = Dsa[Extension; 0u] }
};
func thumbv7():Config {
    let config = armv7();
    config.bits = 16u;
    config
};

func extension_supported(arch:USize, extension:Extension):Bool {
    match extension do {
        Extension.AArch64(feature) => { arch == AARCH64 and feature != AArch64Feature.Unknown },
        Extension.Arm(feature) => { arch == ARM and feature != ArmFeature.Unknown },
        Extension.RiscV(feature) => { arch == RISCV and feature != RiscVFeature.Unknown },
        Extension.X86(feature) => { arch == X86 and feature != X86Feature.Unknown },
    }
};
func profile_supported(c:Config):Bool {
    match c.profile do {
        Profile.Default => { true },
        Profile.AArch64(profile) => { c.arch == AARCH64 and profile != AArch64Profile.Unknown },
        Profile.Arm(profile) => { c.arch == ARM and arm.profile_supports_mode(profile, c.bits == 16u) },
        Profile.RiscV(profile) => {
            c.arch == RISCV and ((c.bits == 32u and (profile == RiscVProfile.RV32I or profile == RiscVProfile.RV32E)) or
                                    (c.bits == 64u and (profile == RiscVProfile.RV64I or profile == RiscVProfile.RV64E)))
        },
        Profile.X86(profile) => { c.arch == X86 and x86.profile_supports_mode(profile, c.bits) },
    }
};
func validate(c:Config):diagnostic.Diagnostic {
    let valid_mode = false;
    if c.arch == AARCH64 then { valid_mode = c.bits == 64u; }
    else if c.arch == ARM then { valid_mode = c.bits == 32u or c.bits == 16u; }
    else if c.arch == X86 then { valid_mode = c.bits == 16u or c.bits == 32u or c.bits == 64u; }
    else if c.arch == RISCV then { valid_mode = c.bits == 32u or c.bits == 64u; }
    else { return diagnostic.at(diagnostic.Cause.UnknownArchitecture, diagnostic.Site.Configuration, 0u, 0u); };
    if not valid_mode then { return diagnostic.at(diagnostic.Cause.InvalidMode, diagnostic.Site.Configuration, 0u, 0u); };
    if not c.little_endian then { return diagnostic.at(diagnostic.Cause.InvalidByteOrder, diagnostic.Site.Configuration, 0u, 0u); };
    if c.arch != X86 and c.x86_syntax != X86Syntax.Intel then {
        return diagnostic.at(diagnostic.Cause.InvalidSyntax, diagnostic.Site.Configuration, 0u, 0u);
    };
    if not profile_supported(c) then { return diagnostic.at(diagnostic.Cause.InvalidProfile, diagnostic.Site.Configuration, 0u, 0u); };
    let i = 0u;
    while i < c.extensions.len do {
        if not extension_supported(c.arch, c.extensions[i]) then {
            return diagnostic.at(diagnostic.Cause.InvalidExtension, diagnostic.Site.Configuration, i, 1u);
        };
        i = i + 1u;
    };
    if c.arch == RISCV and c.extensions.len != 0u then {
        let selected = Dsa[rv.Feature; c.extensions.len];
        i = 0u;
        while i < selected.len do {
            match c.extensions[i] do {
                Extension.RiscV(feature) => { selected[i] = feature; },
                _ => { assert(false, 963); },
            };
            i = i + 1u;
        };
        if not rv.explicit_configuration_valid(selected, c.bits) then {
            return diagnostic.at(diagnostic.Cause.InvalidExtension, diagnostic.Site.Configuration, 0u, selected.len);
        };
    };
    diagnostic.Diagnostic.None
};

func supported(c:Config):Bool {
    match validate(c) do {
        diagnostic.Diagnostic.None => { true },
        diagnostic.Diagnostic.Failure(_) => { false },
    }
};

export { Config, X86Syntax, Profile, Extension, AArch64Feature, AArch64Profile, ArmFeature, ArmProfile,
    RiscVFeature, RiscVProfile, X86Feature, X86Profile,
    AARCH64, X86, ARM, RISCV, OK, UNSUPPORTED, TRUNCATED, INVALID, OPERAND_ERROR, RANGE_ERROR, RELOCATION_REQUIRED,
    a64, x64, x86_16, armv7, thumbv7, validate, supported };
