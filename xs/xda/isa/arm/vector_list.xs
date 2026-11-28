# ARMAsmParser vector register list and lane syntax.
import { U64 } from "builtins";
import asm from "../../core/asm";

enum LaneKind { None, All, One };

class Lane {
    kind:LaneKind,
    index:USize,
};

class Member {
    ok:Bool,
    first:USize,
    last:USize,
    lane:Lane,
};

class VectorList {
    ok:Bool,
    first:USize,
    count:USize,
    spacing:USize,
    lane:Lane,
};

func member(text:StrView, mve:Bool):Member {
    let parsed = Member { ok = false, first = 0u, last = 0u,
        lane = Lane { kind = LaneKind.None, index = 0u } };
    let stop = 0u;
    while stop < text.len and text[stop] != 91ub do { stop = stop + 1u; };
    let name = asm.trim(text[0u..stop]);
    if stop < text.len then {
        if text[text.len - 1u] != 93ub then { return parsed; };
        let index = asm.trim(text[stop + 1u..text.len - 1u]);
        if index.len == 0u then { parsed.lane.kind = LaneKind.All; }
        else {
            let value = asm.number(index[..]);
            if not value.ok or value.value > 7u64 then { return parsed; };
            parsed.lane.kind = LaneKind.One;
            parsed.lane.index = value.value as USize;
        };
    };
    if name.len != 2u and name.len != 3u then { return parsed; };
    let bank = name[0u] | 32ub;
    let digits = name[1u..name.len];
    if name[1u] < 48ub or name[1u] > 57ub or (name.len == 3u and name[1u] == 48ub) then { return parsed; };
    let n = asm.number(digits);
    if not n.ok then { return parsed; };
    if bank == 113ub then {
        let limit = if mve then { 8u } else { 16u };
        if n.value >= limit as U64 then { return parsed; };
        parsed.first = if mve then { n.value as USize } else { (n.value as USize) * 2u };
        parsed.last = if mve then { n.value as USize } else { (n.value as USize) * 2u + 1u };
    } else {
        if mve or bank != 100ub or n.value >= 32u64 then { return parsed; };
        parsed.first = n.value as USize;
        parsed.last = n.value as USize;
    };
    parsed.ok = true;
    parsed
};

func parse(text:StrView, mve:Bool):VectorList {
    let result = VectorList { ok = false, first = 0u, count = 0u, spacing = 1u,
        lane = Lane { kind = LaneKind.None, index = 0u } };
    if text.len == 0u then { return result; };
    let enclosed = text[0u] == 123ub;
    if enclosed and (text.len < 3u or text[text.len - 1u] != 125ub) then { return result; };
    if mve and not enclosed then { return result; };
    let start = if enclosed then { 1u } else { 0u };
    let end = if enclosed then { text.len - 1u } else { text.len };
    let previous = 0u;
    let separator = 0ub;
    let spacing_fixed = mve;
    while start < end do {
        let stop = start;
        let indexed = false;
        while stop < end do {
            let ch = text[stop];
            if not indexed and (ch == 44ub or ch == 45ub) then { break; };
            if ch == 91ub then { indexed = true; };
            if ch == 93ub then { indexed = false; };
            stop = stop + 1u;
        };
        let item = member(text[start..stop],mve);
        if not item.ok then { return result; };
        let width = item.last - item.first + 1u;
        if result.count == 0u then {
            result.first = item.first;
            result.count = width;
            result.lane = item.lane;
            spacing_fixed = spacing_fixed or width == 2u;
        } else {
            if item.lane.kind != result.lane.kind or item.lane.index != result.lane.index then { return result; };
            if separator == 45ub then {
                if result.spacing != 1u or item.last < previous then { return result; };
                result.count = result.count + item.last - previous;
                spacing_fixed = true;
            } else {
                if not spacing_fixed then {
                    if width == 1u and item.first == previous + 2u then { result.spacing = 2u; };
                    spacing_fixed = true;
                };
                if item.first != previous + result.spacing or (width == 2u and result.spacing != 1u) then { return result; };
                result.count = result.count + width;
            };
        };
        if result.count > 4u then { return result; };
        previous = item.last;
        if stop == end then { result.ok = true; return result; };
        if not enclosed then { return result; };
        separator = text[stop];
        start = stop + 1u;
    };
    result
};

export { LaneKind, VectorList, parse };
