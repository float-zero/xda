# Inverse of X86 effective-address field decoding.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import addr from "./address";
import p from "./prefix";
import tables from "../../core/exec";
import target from "../../core/target";
import model from "../../core/mc";

enum DisplacementSize { None, Byte, Word, DWord };
class Encoded {
    status:USize, rm:USize, mod:USize, sib:USize, has_sib:Bool,
    base_extension:Bool, index_extension:Bool, index_high:Bool,
    address_override:Bool, displacement:U64, displacement_size:DisplacementSize,
};
func low16(base:USize, index:USize):USize {
    # Registers use architectural encodings: BX=3, BP=5, SI=6, DI=7.
    if base == 3u and index == 6u then { return 0u; };
    if base == 3u and index == 7u then { return 1u; };
    if base == 5u and index == 6u then { return 2u; };
    if base == 5u and index == 7u then { return 3u; };
    8u
};
func disp_factor(scale:addr.Disp8Scale):U64 {
    match scale do {
        addr.Disp8Scale.Bytes1 => { 1u64 }, addr.Disp8Scale.Bytes2 => { 2u64 }, addr.Disp8Scale.Bytes4 => { 4u64 },
        addr.Disp8Scale.Bytes8 => { 8u64 }, addr.Disp8Scale.Bytes16 => { 16u64 },
        addr.Disp8Scale.Bytes32 => { 32u64 }, addr.Disp8Scale.Bytes64 => { 64u64 },
    }
};
func displacement(fields:Encoded, value:U64, factor:U64, wide:DisplacementSize, require_byte:Bool) {
    if value == 0u64 and not require_byte then { return; };
    let quotient = (value / factor) & 255u64;
    if tables.sign(quotient, 8u) * factor == value then {
        fields.mod = 1u; fields.displacement = quotient; fields.displacement_size = DisplacementSize.Byte;
        return;
    };
    fields.mod = 2u; fields.displacement_size = wide; fields.displacement = value;
    let bits = if wide == DisplacementSize.Word then { 16u } else { 32u };
    if tables.sign(value & ((1u64 << (bits as U64)) - 1u64), bits) != value then { fields.status = target.RANGE_ERROR; };
};
func encode16(out:Encoded, value:addr.Address, scale:addr.Disp8Scale) {
    if value.scale != 1u then { out.status = target.INVALID; return; };
    let base = match value.base do {
        addr.Base.Absent => { 8u },
        addr.Base.General(number) => { if number < 8u then { number } else { 16u } },
        addr.Base.InstructionPointer => { 16u },
    };
    let index = match value.index do {
        addr.Index.Absent => { 8u },
        addr.Index.General(number) => { if number < 8u then { number } else { 16u } },
        addr.Index.Vector(_) => { 16u },
        addr.Index.UnindexedSib => { 16u },
    };
    if base == 8u and index == 8u then {
        out.rm = 6u; out.displacement = value.displacement; out.displacement_size = DisplacementSize.Word;
        if tables.sign(value.displacement & 65535u64, 16u) != value.displacement and value.displacement > 65535u64 then {
            out.status = target.RANGE_ERROR;
        };
        return;
    };
    let rm = 8u;
    if index == 8u or base == 8u then {
        let direct = if index == 8u then { base } else { index };
        rm = match direct do {
            6u => { 4u }, 7u => { 5u }, 5u => { 6u }, 3u => { 7u }, _ => { 8u },
        };
    } else {
        rm = low16(base, index);
        if rm == 8u then { rm = low16(index, base); };
    };
    if rm >= 8u then { out.status = target.INVALID; return; };
    out.rm = rm;
    displacement(out, value.displacement, disp_factor(scale), DisplacementSize.Word, rm == 6u);
};
func scale_field(value:USize):USize {
    match value do { 1u => { 0u }, 2u => { 1u }, 4u => { 2u }, 8u => { 3u }, _ => { 4u } }
};
func encode(mode:p.Mode, family:p.Family, value:addr.Address,
            sib_rule:addr.Sib, scale:addr.Disp8Scale):Encoded {
    let out = Encoded {
        status = value.status, rm = 0u, mod = 0u, sib = 0u, has_sib = false,
        base_extension = false, index_extension = false, index_high = false,
        address_override = false, displacement = 0u64, displacement_size = DisplacementSize.None,
    };
    if out.status != target.OK then { return out; };
    match mode do {
        p.Mode.Real16 => {
            out.address_override = value.width == p.Width.W32;
            if value.width == p.Width.W64 then { out.status = target.INVALID; return out; };
        },
        p.Mode.Protected32 => {
            out.address_override = value.width == p.Width.W16;
            if value.width == p.Width.W64 then { out.status = target.INVALID; return out; };
        },
        p.Mode.Long64 => {
            out.address_override = value.width == p.Width.W32;
            if value.width == p.Width.W16 then { out.status = target.INVALID; return out; };
        },
    };
    if value.width == p.Width.W16 then {
        if sib_rule != addr.Sib.Standard then { out.status = target.INVALID; return out; };
        encode16(out, value, scale); return out;
    };

    let limit = if mode == p.Mode.Long64 then { 16u } else { 8u };
    let base = 32u; let ip = false;
    match value.base do {
        addr.Base.Absent => { },
        addr.Base.General(number) => {
            if number >= limit then { out.status = target.INVALID; return out; };
            base = number;
        },
        addr.Base.InstructionPointer => { ip = true; },
    };
    let index = 32u;
    let unindexed = false;
    match value.index do {
        addr.Index.Absent => {
            if sib_rule == addr.Sib.Vector or value.scale != 1u then { out.status = target.INVALID; return out; };
        },
        addr.Index.UnindexedSib => {
            if sib_rule == addr.Sib.Vector then { out.status = target.INVALID; return out; };
            unindexed = true;
        },
        addr.Index.General(number) => {
            if sib_rule == addr.Sib.Vector or number == 4u or number >= limit then {
                out.status = target.INVALID; return out;
            };
            index = number;
        },
        addr.Index.Vector(number) => {
            let vector_limit = if mode == p.Mode.Long64 and family == p.Family.Evex then { 32u } else { limit };
            if sib_rule != addr.Sib.Vector or number >= vector_limit then { out.status = target.INVALID; return out; };
            index = number;
        },
    };
    let shift = scale_field(value.scale);
    if shift == 4u then { out.status = target.INVALID; return out; };
    if ip then {
        if mode != p.Mode.Long64 or index < 32u or unindexed or sib_rule != addr.Sib.Standard then {
            out.status = target.INVALID; return out;
        };
        out.rm = 5u;
        out.displacement_size = DisplacementSize.DWord;
        out.displacement = value.displacement;
        # The explicit RIP displacement can be written as a signed value
        # or as its unsigned 32-bit field spelling.
        if value.displacement > 0xffffffffu64 and
           tables.sign(value.displacement & 0xffffffffu64, 32u) != value.displacement then {
            out.status = target.RANGE_ERROR;
        };
        return out;
    };

    let present_base = base < 32u;
    let present_index = index < 32u;
    out.has_sib = sib_rule != addr.Sib.Standard or present_index or unindexed or
        (present_base and (base & 7u) == 4u) or (not present_base and mode == p.Mode.Long64);
    out.base_extension = present_base and (base & 8u) != 0u;
    out.index_extension = present_index and (index & 8u) != 0u;
    out.index_high = present_index and (index & 16u) != 0u;
    let base_field = if present_base then { base & 7u } else { 5u };
    out.rm = if out.has_sib then { 4u } else { base_field };
    if out.has_sib then {
        let ix = if present_index then { index & 7u } else { 4u };
        out.sib = (shift << 6u) | (ix << 3u) | base_field;
    };
    if not present_base then {
        out.displacement_size = DisplacementSize.DWord;
        out.displacement = value.displacement;
        let signed = tables.sign(value.displacement & 0xffffffffu64, 32u) == value.displacement;
        if not signed and (value.width == p.Width.W64 or value.displacement > 0xffffffffu64) then {
            out.status = target.RANGE_ERROR;
        };
        return out;
    };
    displacement(out, value.displacement, disp_factor(scale), DisplacementSize.DWord, base_field == 5u);
    out
};

func force(fields:Encoded, value:addr.Address, scale:addr.Disp8Scale,
           rule:model.X86DisplacementEncoding) {
    if fields.status != target.OK or rule == model.X86DisplacementEncoding.Natural then { return; };
    if rule == model.X86DisplacementEncoding.Byte then {
        match value.base do {
            addr.Base.General(_) => { },
            addr.Base.Absent => {
                if value.width != p.Width.W16 or fields.displacement_size == DisplacementSize.Word and
                   fields.mod == 0u then { fields.status = target.OPERAND_ERROR; return; };
            },
            _ => { fields.status = target.OPERAND_ERROR; return; },
        };
        let factor = disp_factor(scale);
        let quotient = (value.displacement / factor) & 255u64;
        if tables.sign(quotient, 8u) * factor != value.displacement then {
            fields.status = target.RANGE_ERROR; return;
        };
        fields.mod = 1u;
        fields.displacement = quotient;
        fields.displacement_size = DisplacementSize.Byte;
        return;
    };
    let word = value.width == p.Width.W16;
    let wide = if word then { DisplacementSize.Word } else { DisplacementSize.DWord };
    if fields.displacement_size == wide then { return; };
    let bits = if word then { 16u } else { 32u };
    if tables.sign(value.displacement & ((1u64 << (bits as U64)) - 1u64), bits) != value.displacement then {
        fields.status = target.RANGE_ERROR; return;
    };
    fields.mod = 2u;
    fields.displacement = value.displacement;
    fields.displacement_size = wide;
};
export { DisplacementSize, Encoded, encode, force };
