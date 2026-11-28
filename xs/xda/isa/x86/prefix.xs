# Prefix field and opcode-map rules from LLVM 17 X86Disassembler and
# X86DisassemblerDecoderCommon.h. SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import machine from "./machine";
import target from "../../core/target";

enum Mode { Real16, Protected32, Long64 };
enum Width { W16, W32, W64 };
enum Repeat { None, Rep, Repne };
enum Segment { Default, CS, SS, DS, ES, FS, GS };
enum Lock { None, Locked, Acquire, Release };
enum Family { Legacy, Vex2, Vex3, Xop, Evex };
enum Selector { Unprefixed, P66, PF3, PF2 };
enum VectorControl { LL00, LL01, LL10, LL11 };
enum Map { Primary, Escape0F, Escape0F38, Escape0F3A, Xop8, Xop9, XopA, ThreeDNow, Map5, Map6, Invalid };
union Opcode { Front(USize), AfterAddress };
class Extension {
    family:Family, selector:Selector, control:VectorControl,
    reg_extension:USize, index_extension:USize, base_extension:USize, reg_high:USize,
    vvvv:USize, mask:USize, w:Bool, zeroing:Bool, broadcast_or_rounding:Bool,
};
class Frame {
    status:USize, map:Map, opcode:Opcode, extension:Extension,
    repeat:Repeat, ordered_elision:Bool, saw_f2:Bool, mandatory:Selector, segment:Segment, lock:Lock, rex:USize,
    operand_override:Bool, address_override:Bool, operand_width:Width, address_width:Width,
};

func default_frame():Frame {
    Frame {
        status = target.OK, map = Map.Primary, opcode = Opcode.Front(0u),
        extension = Extension { family = Family.Legacy, selector = Selector.Unprefixed, control = VectorControl.LL00,
            reg_extension = 0u, index_extension = 0u, base_extension = 0u, reg_high = 0u, vvvv = 0u, mask = 0u,
            w = false, zeroing = false, broadcast_or_rounding = false },
        repeat = Repeat.None, ordered_elision = true, saw_f2 = false, mandatory = Selector.Unprefixed, segment = Segment.Default, lock = Lock.None, rex = 0u,
        operand_override = false, address_override = false, operand_width = Width.W32, address_width = Width.W32,
    }
};

func selector(bits:USize):Selector {
    match bits & 3u do {
        0u => { Selector.Unprefixed }, 1u => { Selector.P66 }, 2u => { Selector.PF3 }, _ => { Selector.PF2 },
    }
};
func control(bits:USize):VectorControl {
    match bits & 3u do {
        0u => { VectorControl.LL00 }, 1u => { VectorControl.LL01 },
        2u => { VectorControl.LL10 }, _ => { VectorControl.LL11 },
    }
};
func vector_map(number:USize, family:Family):Map {
    if family == Family.Xop then {
        return match number do { 8u => { Map.Xop8 }, 9u => { Map.Xop9 }, 10u => { Map.XopA }, _ => { Map.Invalid } };
    };
    match number do {
        1u => { Map.Escape0F }, 2u => { Map.Escape0F38 }, 3u => { Map.Escape0F3A },
        5u => { if family == Family.Evex then { Map.Map5 } else { Map.Invalid } },
        6u => { if family == Family.Evex then { Map.Map6 } else { Map.Invalid } },
        _ => { Map.Invalid },
    }
};

func widths(f:Frame, mode:Mode) {
    let wide = mode == Mode.Long64 and
        (if f.extension.family == Family.Legacy then { (f.rex & 8u) != 0u } else { f.extension.w });
    f.operand_width = if wide then { Width.W64 } else {
        if (mode == Mode.Real16) != f.operand_override then { Width.W16 } else { Width.W32 }
    };
    f.address_width = match mode do {
        Mode.Real16 => { if f.address_override then { Width.W32 } else { Width.W16 } },
        Mode.Protected32 => { if f.address_override then { Width.W16 } else { Width.W32 } },
        Mode.Long64 => { if f.address_override then { Width.W32 } else { Width.W64 } },
    };
};

func peek(c:machine.Cursor):USize {
    if c.pos < c.data.len and c.pos - c.start < 15u then { c.data[c.pos] as USize } else { 256u }
};

func is_rex(byte:USize, mode:Mode):Bool {
    mode == Mode.Long64 and byte >= 0x40u and byte < 0x50u
};

func elision(c:machine.Cursor, byte:USize, next:USize, mode:Mode):Lock {
    if byte != 0xf2u and byte != 0xf3u then { return Lock.None; };
    if next != 0xf0u then {
        let at = c.pos;
        let opcode = 256u;
        while at < c.data.len and at - c.start < 15u do {
            opcode = c.data[at] as USize;
            let decoration = match opcode do {
                0x26u => { true }, 0x2eu => { true }, 0x36u => { true }, 0x3eu => { true },
                0x64u => { true }, 0x65u => { true }, 0x66u => { true }, 0x67u => { true },
                _ => { is_rex(opcode, mode) },
            };
            if not decoration then { break; };
            at = at + 1u;
        };
        let exchange = (opcode & 0xfeu) == 0x86u;
        let release_store = byte == 0xf3u and ((opcode & 0xfeu) == 0x88u or (opcode & 0xfeu) == 0xc6u);
        if not (exchange or release_store) then { return Lock.None; };
        if at + 1u >= c.data.len or at + 1u - c.start >= 15u then { return Lock.None; };
        let modrm = c.data[at + 1u] as USize;
        if (modrm & 0xc0u) == 0xc0u then { return Lock.None; };
        if (opcode & 0xfeu) == 0xc6u and (modrm & 0x38u) != 0u then { return Lock.None; };
    };
    if byte == 0xf2u then { Lock.Acquire } else { Lock.Release }
};

func decode(c:machine.Cursor, mode:Mode):Frame {
    let f = default_frame();
    let rex_seen = false;
    let byte = 0u;
    while true do {
        byte = machine.read(c, 1u);
        if c.error != target.OK then { f.status = c.error; return f; };
        if byte == 0xf0u and c.pos == c.start + 1u then { break; };
        let next = peek(c);
        if byte == 0xf2u or byte == 0xf3u then {
            f.saw_f2 = f.saw_f2 or byte == 0xf2u;
            # LLVM presents HLE as an independent prefix operation.
            let hle = if c.pos == c.start + 1u then { elision(c, byte, next, mode) } else { Lock.None };
            if f.repeat != Repeat.None or f.lock != Lock.None then { f.ordered_elision = false; };
            if hle != Lock.None then {
                f.lock = hle;
                f.opcode = Opcode.Front(byte);
                widths(f, mode);
                return f;
            };
            if (byte == 0xf3u and next == 0x90u) or next == 0x0fu or next == 0x66u or is_rex(next, mode) then {
                f.mandatory = if byte == 0xf2u then { Selector.PF2 } else { Selector.PF3 };
            };
        };
        let legacy = true;
        match byte do {
            0xf0u => {
                if f.lock != Lock.None then { f.ordered_elision = false; };
                f.lock = Lock.Locked;
            },
            0xf2u => { f.repeat = Repeat.Repne; },
            0xf3u => { f.repeat = Repeat.Rep; },
            0x26u => { f.segment = Segment.ES; }, 0x2eu => { f.segment = Segment.CS; },
            0x36u => { f.segment = Segment.SS; }, 0x3eu => { f.segment = Segment.DS; },
            0x64u => { f.segment = Segment.FS; }, 0x65u => { f.segment = Segment.GS; },
            0x66u => {
                f.operand_override = true;
                if f.mandatory == Selector.Unprefixed and (next == 0x0fu or is_rex(next, mode)) then {
                    f.mandatory = Selector.P66;
                };
            },
            0x67u => { f.address_override = true; },
            _ => { legacy = false; },
        };
        if legacy then { f.rex = 0u; continue; };
        if is_rex(byte, mode) then {
            if rex_seen then { f.status = target.INVALID; return f; };
            rex_seen = true;
            f.rex = byte;
            continue;
        };
        break;
    };

    let extensions_start = c.pos;
    if byte == 0xc4u or byte == 0xc5u or byte == 0x62u or byte == 0x8fu then {
        let first = machine.read(c, 1u);
        if c.error != target.OK then { f.status = c.error; return f; };
        let vector = if byte == 0x8fu then { (first & 0x38u) != 0u } else {
            mode == Mode.Long64 or (first & 0xc0u) == 0xc0u
        };
        if vector and byte == 0x62u then {
            let second = machine.read(c, 1u);
            if c.error != target.OK then { f.status = c.error; return f; };
            if (first & 8u) == 0u and (second & 4u) != 0u then {
                let third = machine.read(c, 1u);
                if c.error != target.OK then { f.status = c.error; return f; };
                f.extension.family = Family.Evex;
                f.extension.selector = selector(second);
                f.extension.control = control(third >> 5u);
                f.extension.reg_extension = ((first ^ 0xffu) >> 4u) & 8u;
                f.extension.index_extension = ((first ^ 0xffu) >> 3u) & 8u;
                f.extension.base_extension = ((first ^ 0xffu) >> 2u) & 8u;
                f.extension.reg_high = (first ^ 0xffu) & 16u;
                f.extension.vvvv = (((second ^ 0xffu) >> 3u) & 15u) | (((third ^ 0xffu) & 8u) << 1u);
                f.extension.w = (second & 128u) != 0u;
                f.extension.mask = third & 7u;
                f.extension.zeroing = (third & 128u) != 0u;
                f.extension.broadcast_or_rounding = (third & 16u) != 0u;
                f.map = vector_map(first & 7u, Family.Evex);
            } else {
                if mode == Mode.Long64 then { f.status = target.INVALID; return f; };
                vector = false;
            };
        } else { if vector and byte == 0xc5u then {
            f.extension.family = Family.Vex2;
            f.extension.selector = selector(first);
            f.extension.control = control((first >> 2u) & 1u);
            f.extension.reg_extension = ((first ^ 0xffu) >> 4u) & 8u;
            f.extension.vvvv = ((first ^ 0xffu) >> 3u) & 15u;
            f.map = Map.Escape0F;
        } else { if vector then {
            let second = machine.read(c, 1u);
            if c.error != target.OK then { f.status = c.error; return f; };
            f.extension.family = if byte == 0x8fu then { Family.Xop } else { Family.Vex3 };
            f.extension.selector = selector(second);
            f.extension.control = control((second >> 2u) & 1u);
            f.extension.reg_extension = ((first ^ 0xffu) >> 4u) & 8u;
            f.extension.index_extension = ((first ^ 0xffu) >> 3u) & 8u;
            f.extension.base_extension = ((first ^ 0xffu) >> 2u) & 8u;
            f.extension.vvvv = ((second ^ 0xffu) >> 3u) & 15u;
            f.extension.w = (second & 128u) != 0u;
            f.map = vector_map(first & 31u, f.extension.family);
        }; }; };
        if not vector then { c.pos = extensions_start; };
    };

    widths(f, mode);
    if f.map == Map.Invalid then { f.status = target.INVALID; return f; };
    if f.extension.family != Family.Legacy then {
        if f.rex != 0u then { f.status = target.INVALID; return f; };
        f.opcode = Opcode.Front(machine.read(c, 1u)); f.status = c.error; return f;
    };
    if byte != 0x0fu then { f.opcode = Opcode.Front(byte); return f; };
    byte = machine.read(c, 1u);
    if c.error != target.OK then { f.status = c.error; return f; };
    if byte == 0x0fu then { f.map = Map.ThreeDNow; f.opcode = Opcode.AfterAddress; return f; };
    f.map = Map.Escape0F;
    if byte == 0x38u or byte == 0x3au then {
        f.map = if byte == 0x38u then { Map.Escape0F38 } else { Map.Escape0F3A };
        byte = machine.read(c, 1u);
    };
    f.opcode = Opcode.Front(byte); f.status = c.error;
    f
};

export { Mode, Width, Repeat, Segment, Lock, Family, Selector, VectorControl, Map, Opcode, Extension, Frame, decode };
