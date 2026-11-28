# Address field decoding from LLVM 17 X86Disassembler.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import machine from "./machine";
import prefix from "./prefix";
import tables from "../../core/exec";
import target from "../../core/target";

union Base { Absent, General(USize), InstructionPointer };
union Index { Absent, UnindexedSib, General(USize), Vector(USize) };
enum Sib { Standard, Required, Vector };
enum Disp8Scale { Bytes1, Bytes2, Bytes4, Bytes8, Bytes16, Bytes32, Bytes64 };
class Address {
    status:USize, base:Base, index:Index, scale:USize,
    displacement:U64, width:prefix.Width, segment:prefix.Segment,
};

func scale_bytes(scale:Disp8Scale):USize {
    match scale do {
        Disp8Scale.Bytes1 => { 1u }, Disp8Scale.Bytes2 => { 2u }, Disp8Scale.Bytes4 => { 4u },
        Disp8Scale.Bytes8 => { 8u }, Disp8Scale.Bytes16 => { 16u },
        Disp8Scale.Bytes32 => { 32u }, Disp8Scale.Bytes64 => { 64u },
    }
};

func decode16(a:Address, mod:USize, rm:USize):USize {
    # Legacy 16-bit effective address selection is an architectural field map.
    match rm do {
        0u => { a.base = Base.General(3u); a.index = Index.General(6u); },
        1u => { a.base = Base.General(3u); a.index = Index.General(7u); },
        2u => { a.base = Base.General(5u); a.index = Index.General(6u); },
        3u => { a.base = Base.General(5u); a.index = Index.General(7u); },
        4u => { a.base = Base.General(6u); },
        5u => { a.base = Base.General(7u); },
        6u => {
            if mod == 0u then { return 2u; };
            a.base = Base.General(5u);
        },
        _ => { a.base = Base.General(3u); },
    };
    if mod == 1u then { 1u } else { if mod == 2u then { 2u } else { 0u } }
};

func decode(c:machine.Cursor, mode:prefix.Mode, f:prefix.Frame, modrm:USize,
            sib_rule:Sib, disp8_scale:Disp8Scale):Address {
    let a = Address {
        status = target.OK, base = Base.Absent, index = Index.Absent, scale = 1u,
        displacement = 0u64, width = f.address_width, segment = f.segment,
    };
    let mod = modrm >> 6u;
    let rm = modrm & 7u;
    if mod == 3u then { a.status = target.INVALID; return a; };
    if f.address_width == prefix.Width.W16 then {
        if sib_rule != Sib.Standard then { a.status = target.INVALID; return a; };
        let size = decode16(a, mod, rm);
        if size != 0u then { a.displacement = tables.sign(machine.read_bits(c, size), size * 8u); };
        if size == 1u then { a.displacement = a.displacement * (scale_bytes(disp8_scale) as U64); };
        a.status = c.error; return a;
    };

    let base_extension = f.extension.base_extension;
    let index_extension = f.extension.index_extension;
    if f.extension.family == prefix.Family.Legacy then {
        base_extension = (f.rex & 1u) << 3u;
        index_extension = (f.rex & 2u) << 2u;
    };
    if mode != prefix.Mode.Long64 then {
        base_extension = 0u;
        index_extension = 0u;
    };
    let disp_size = if mod == 1u then { 1u } else { if mod == 2u then { 4u } else { 0u } };
    if rm == 4u then {
        let sib = machine.read(c, 1u);
        if c.error != target.OK then { a.status = c.error; return a; };
        let index = (sib >> 3u) & 7u;
        let base = sib & 7u;
        a.scale = 1u << (sib >> 6u);
        if sib_rule == Sib.Vector then {
            let high_index = if mode == prefix.Mode.Long64 and f.extension.family == prefix.Family.Evex then {
                f.extension.vvvv & 16u
            } else { 0u };
            a.index = Index.Vector(index | index_extension | high_index);
        } else {
            if index != 4u or index_extension != 0u then { a.index = Index.General(index | index_extension); }
            else if sib_rule == Sib.Standard then {
                let no_base = mod == 0u and base == 5u;
                # Preserve a redundant SIB through LLVM's EIZ/RIZ spelling.
                if a.scale != 1u or (no_base and mode != prefix.Mode.Long64) or
                   (not no_base and base != 4u) then { a.index = Index.UnindexedSib; };
            };
        };
        if mod == 0u and base == 5u then { disp_size = 4u; }
        else { a.base = Base.General(base | base_extension); };
    } else {
        if sib_rule != Sib.Standard then { a.status = target.INVALID; return a; };
        if mod == 0u and rm == 5u then {
            disp_size = 4u;
            if mode == prefix.Mode.Long64 then { a.base = Base.InstructionPointer; };
        } else { a.base = Base.General(rm | base_extension); };
    };

    if disp_size != 0u then {
        a.displacement = tables.sign(machine.read_bits(c, disp_size), disp_size * 8u);
        if disp_size == 1u then { a.displacement = a.displacement * (scale_bytes(disp8_scale) as U64); };
    };
    a.status = c.error;
    a
};

export { Base, Index, Sib, Disp8Scale, Address, decode };
