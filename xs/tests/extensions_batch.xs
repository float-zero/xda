import api from "../xda/api";
import target from "../xda/core/target";
import asm from "../xda/core/asm";
import stream from "../xda/stream";
import strbuf from "std/strbuf";
import arm from "../xda/gen/arm/features";
import rv from "../xda/gen/riscv/features";
import x86 from "../xda/gen/x86/features";
func hex_digit(c:UByte):USize { if c <= 57ub then { (c - 48ub) as USize } else { (c - 87ub) as USize } };
func select_extensions(config:target.Config, text:StrView) {
    let start = 0u;
    while start < text.len do {
        let end = start;
        while end < text.len and text[end] != 44ub do { end = end + 1u; };
        let name = text[start..end];
        if config.arch == target.ARM then { config.enable(target.Extension.Arm(arm.by_name(name))); }
        else { if config.arch == target.X86 then { config.enable(target.Extension.X86(x86.by_name(name))); }
        else { if config.arch == target.RISCV then { config.enable(target.Extension.RiscV(rv.by_name(name))); }; }; };
        start = end + 1u;
    };
};
func main():USize {
    let config = target.a64(); config.arch = 0u;
    let context = api.Context.create(config);
    let selected = Str("");
    let selected_profile = Str("");
    let input = stream.read_all(); let at = 0u;
    while at < input.used do {
        let fields = Dsa[Str; 6u]; let f = 0u;
        while f < fields.len do {
            let start = at; while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do { at = at + 1u; };
            assert(at < input.used, 1); fields[f] = Str(input.data[start..at]); at = at + 1u; f = f + 1u;
        };
        let bits = asm.number(fields[1u][..]).value as USize; let address = asm.number(fields[3u][..]).value;
        let bytes = Dsa[UByte; fields[4u].len / 2u]; let i = 0u;
        while i < bytes.len do { bytes[i] = (hex_digit(fields[4u][i * 2u]) * 16u + hex_digit(fields[4u][i * 2u + 1u])) as UByte; i = i + 1u; };
        let kind = fields[0u][..];
        let separator = 0u;
        while separator < kind.len and kind[separator] != 58ub do { separator = separator + 1u; };
        let name = kind[0u..separator];
        let profile = if separator == kind.len then { Str("") } else { Str(kind[separator + 1u..kind.len]) };
        let arch = if name == "x86"[..] then { target.X86 }
                   else { if name == "arm"[..] then { target.ARM }
                   else { if name == "riscv"[..] then { target.RISCV } else { 0u } } };
        if config.arch != arch or config.bits != bits or selected[..] != fields[2u][..] or selected_profile[..] != profile[..] then {
            config = target.a64();
            config.arch = arch;
            config.bits = bits;
            if arch == target.ARM and separator < kind.len then {
                config.profile = target.Profile.Arm(arm.profile_by_name(profile[..]));
            };
            if arch == target.X86 and separator < kind.len then {
                config.profile = target.Profile.X86(x86.profile_by_name(profile[..]));
            };
            config.all_features = arch == target.RISCV and profile[..] == "all"[..];
            selected_profile = profile;
            selected = fields[2u];
            select_extensions(config, selected[..]);
            context = api.Context.create(config);
        };
        let d = context.decode_one(bytes, 0u, address);
        let e = context.assemble_one(fields[5u][..], address);
        let out = strbuf.StrBuf.create(256u); out.push_usize(d.status); out.push_str("\t"); out.push_usize(d.consumed); out.push_str("\t");
        if d.status == target.OK then { out.push_str(context.format(d.inst, address)[..]); }; out.push_str("\t"); out.push_usize(e.status); out.push_str("\t");
        let digits = "0123456789abcdef"; i = 0u;
        while i < e.used do { let value = e.data[i] as USize; out.push_byte(digits[value >> 4u]); out.push_byte(digits[value & 15u]); i = i + 1u; };
        out.push_str("\t"); out.push_usize(match d.inst.opcode do {
            api.Opcode.AArch64(code) => { code as USize },
            api.Opcode.Arm(code) => { code as USize },
            api.Opcode.RiscV(code) => { code as USize },
            api.Opcode.X86(code) => { code as USize },
            api.Opcode.Unknown => { 0u },
        }); out.push_str("\n"); write_str(out.to_str()[..]);
    }; 0u
};
