# Architectural prefix field encoding. Values and requirements come from
# target lowering and matched operands.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import p from "./prefix";
import target from "../../core/target";

enum ShortVex { IfRepresentable, RequireTwoBytes, ForceThreeBytes };
class Vector {
    map:p.Map, selector:p.Selector, control:p.VectorControl, w:Bool,
    reg:USize, index_extension:Bool, base_extension:Bool, vector_source:USize,
};
class Evex {
    prefix:Vector, high_index:Bool, mask:USize, zeroing:Bool, broadcast_or_rounding:Bool,
};
union VectorPrefix { Vex(Vector), Xop(Vector), Evex(Evex) };
class Packed {
    status:USize, size:USize, bytes:USize,
};

func failed():Packed { Packed { status = target.INVALID, size = 0u, bytes = 0u } };
func packed(size:USize, first:USize, second:USize, third:USize, fourth:USize):Packed {
    Packed {
        status = target.OK, size = size, bytes = first | (second << 8u) | (third << 16u) | (fourth << 24u),
    }
};
func selector(value:p.Selector):USize {
    match value do {
        p.Selector.Unprefixed => { 0u }, p.Selector.P66 => { 1u }, p.Selector.PF3 => { 2u }, p.Selector.PF2 => { 3u },
    }
};
func control(value:p.VectorControl):USize {
    match value do {
        p.VectorControl.LL00 => { 0u }, p.VectorControl.LL01 => { 1u },
        p.VectorControl.LL10 => { 2u }, p.VectorControl.LL11 => { 3u },
    }
};
func map_number(map:p.Map):USize {
    match map do {
        p.Map.Escape0F => { 1u }, p.Map.Escape0F38 => { 2u }, p.Map.Escape0F3A => { 3u },
        p.Map.Map5 => { 5u }, p.Map.Map6 => { 6u },
        p.Map.Xop8 => { 8u }, p.Map.Xop9 => { 9u }, p.Map.XopA => { 10u },
        _ => { 0u },
    }
};

func vex_or_xop(mode:p.Mode, v:Vector, xop:Bool, short:ShortVex):Packed {
    let map = map_number(v.map);
    let ll = control(v.control);
    if xop then {
        if map < 8u then { return failed(); };
    } else {
        if map == 0u or map > 3u then { return failed(); };
    };
    let limit = if mode == p.Mode.Long64 then { 16u } else { 8u };
    if v.reg >= limit or v.vector_source >= limit or ll > 1u then { return failed(); };
    if mode != p.Mode.Long64 and (v.index_extension or v.base_extension) then { return failed(); };
    let r = if (v.reg & 8u) == 0u then { 0x80u } else { 0u };
    let x = if v.index_extension then { 0u } else { 0x40u };
    let b = if v.base_extension then { 0u } else { 0x20u };
    let w = if v.w then { 0x80u } else { 0u };
    let body = ((v.vector_source ^ 15u) << 3u) | (ll << 2u) | selector(v.selector);
    if not xop and short != ShortVex.ForceThreeBytes and map == 1u and not v.w and
       not v.index_extension and not v.base_extension then {
        return packed(2u, 0xc5u, r | body, 0u, 0u);
    };
    if short == ShortVex.RequireTwoBytes then { return failed(); };
    packed(3u, if xop then { 0x8fu } else { 0xc4u }, r | x | b | map, w | body, 0u)
};
func evex(mode:p.Mode, e:Evex):Packed {
    let v = e.prefix;
    let map = map_number(v.map);
    let limit = if mode == p.Mode.Long64 then { 32u } else { 8u };
    if map == 0u or map == 4u or map > 6u or v.reg >= limit or v.vector_source >= limit or e.mask >= 8u then {
        return failed();
    };
    if mode != p.Mode.Long64 and (v.index_extension or v.base_extension or e.high_index) then { return failed(); };
    # V' can belong to the vector source or to a VSIB index. The caller
    # rejects a form that would require both logical uses.
    let high = (v.vector_source & 16u) != 0u or e.high_index;
    let r = if (v.reg & 8u) == 0u then { 0x80u } else { 0u };
    let x = if v.index_extension then { 0u } else { 0x40u };
    let b = if v.base_extension then { 0u } else { 0x20u };
    let r2 = if (v.reg & 16u) == 0u then { 0x10u } else { 0u };
    let w = if v.w then { 0x80u } else { 0u };
    let v2 = if high then { 0u } else { 8u };
    let z = if e.zeroing then { 0x80u } else { 0u };
    let br = if e.broadcast_or_rounding then { 0x10u } else { 0u };
    packed(4u, 0x62u, r | x | b | r2 | map,
        w | (((v.vector_source & 15u) ^ 15u) << 3u) | 4u | selector(v.selector),
        z | (control(v.control) << 5u) | br | v2 | e.mask)
};

func encode(mode:p.Mode, vector:VectorPrefix, short:ShortVex):Packed {
    match vector do {
        VectorPrefix.Vex(fields) => { vex_or_xop(mode, fields, false, short) },
        VectorPrefix.Xop(fields) => { vex_or_xop(mode, fields, true, short) },
        VectorPrefix.Evex(fields) => { evex(mode, fields) },
    }
};
export { ShortVex, Vector, Evex, VectorPrefix, Packed, encode };
