# Byte writer and typed field bindings for the direct X86 encoder.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import target from "../../core/target";
import exec from "../../core/exec";
import model from "../../core/mc";
import p from "./prefix";
import addr from "./address";
import ae from "./address_encode";
import vec from "./prefix_encode";

enum ByteRegister { Ordinary, HighByte, RequiresRex };
union ModRM { Absent, Dynamic, Extension(USize), Exact(USize) };
enum OperandSize { Default, Word, DWord };
enum AddressSize { Inferred, Word, DWord, QWord };
enum SegmentOrder { BeforeRepeat, AfterAddress };
enum ImmediateKind { Plain, Relative };
class Register { valid:Bool, code:USize, byte_register:ByteRegister };
class Options {
    mode:p.Mode, family:p.Family, map:p.Map, selector:p.Selector, control:p.VectorControl,
    form:ModRM, operand_size:OperandSize, address_size:AddressSize, w:Bool, repeat:p.Repeat,
    lock:Bool, no_track:Bool, segment_order:SegmentOrder,
    short:vec.ShortVex, z:Bool, b:Bool,
};
class Buffer { status:USize, bytes:Dsa[UByte], used:USize, };
class Fields {
    out:Buffer, options:Options, opcode:USize, reg:USize, rm:USize, mask:USize, vvvv:USize,
    has_vvvv:Bool, rex_byte:Bool, high_byte:Bool,
    address:ae.Encoded, has_address:Bool, segment:p.Segment,
    forced_displacement:model.X86DisplacementEncoding,
    split_register:USize, has_split_register:Bool,
    relative:Bool, relative_offset:USize, relative_width:USize, relative_target:U64,
};

func create(options:Options, opcode:USize):Fields {
    Fields {
        out = Buffer { status = target.OK, bytes = Dsa[UByte; 15u], used = 0u },
        options = options, opcode = opcode, reg = 0u, rm = 0u, mask = 0u, vvvv = 0u,
        has_vvvv = false, rex_byte = false, high_byte = false,
        address = ae.Encoded { status = target.OK, rm = 0u, mod = 0u, sib = 0u,
            has_sib = false, base_extension = false, index_extension = false, index_high = false,
            address_override = false, displacement = 0u64, displacement_size = ae.DisplacementSize.None },
        has_address = false, segment = p.Segment.Default,
        forced_displacement = model.X86DisplacementEncoding.Natural,
        split_register = 0u, has_split_register = false,
        relative = false, relative_offset = 0u, relative_width = 0u, relative_target = 0u64,
    }
};
func attributes(s:Fields, value:model.Attributes) {
    let options = s.options;
    match value do {
        model.Attributes.X86(attrs) => {
            s.forced_displacement = attrs.displacement;
            options.lock = options.lock or attrs.locked;
            options.no_track = options.no_track or attrs.no_track;
            if options.repeat == p.Repeat.Rep and
               (attrs.repeat == model.X86Repeat.NotEqual or attrs.repeat == model.X86Repeat.Acquire or attrs.repeat == model.X86Repeat.Bounds) then {
                invalid(s); return;
            };
            match attrs.repeat do {
                model.X86Repeat.Equal => { options.repeat = p.Repeat.Rep; },
                model.X86Repeat.Release => { options.repeat = p.Repeat.Rep; },
                model.X86Repeat.NotEqual => { options.repeat = p.Repeat.Repne; },
                model.X86Repeat.Acquire => { options.repeat = p.Repeat.Repne; },
                model.X86Repeat.Bounds => { options.repeat = p.Repeat.Repne; },
                _ => { },
            };
            if attrs.operand_override != model.X86OperandOverride.Natural then {
                if attrs.repeat != model.X86Repeat.Bounds or options.mode == p.Mode.Long64 then { invalid(s); return; };
                let width = if attrs.operand_override == model.X86OperandOverride.Word then { OperandSize.Word } else { OperandSize.DWord };
                if options.operand_size != OperandSize.Default and options.operand_size != width then { invalid(s); return; };
                options.operand_size = width;
            };
            match attrs.address_override do {
                model.X86AddressOverride.Word => {
                    if options.mode == p.Mode.Long64 then { invalid(s); return; };
                    options.address_size = AddressSize.Word;
                },
                model.X86AddressOverride.DWord => { options.address_size = AddressSize.DWord; },
                _ => { },
            };
            match attrs.vector do {
                model.X86VectorEncoding.Natural => { },
                model.X86VectorEncoding.Evex => { if options.family != p.Family.Evex then { invalid(s); }; },
                _ => {
                    if options.family != p.Family.Vex3 then { invalid(s); return; };
                    match attrs.vector do {
                        model.X86VectorEncoding.Vex2 => { options.short = vec.ShortVex.RequireTwoBytes; },
                        model.X86VectorEncoding.Vex3 => { options.short = vec.ShortVex.ForceThreeBytes; },
                        _ => { },
                    };
                },
            };
        },
        _ => { },
    };
    let repeat = options.repeat != p.Repeat.None;
    if options.family != p.Family.Legacy and (options.lock or options.no_track or repeat) then {
        invalid(s); return;
    };
    if repeat and (options.selector == p.Selector.PF2 or options.selector == p.Selector.PF3) then {
        invalid(s);
    };
};
func put_bits(out:Buffer, value:U64, count:USize) {
    if out.status != target.OK then { return; };
    if count > out.bytes.len - out.used then { out.status = target.RANGE_ERROR; return; };
    let i = 0u;
    while i < count do {
        out.bytes[out.used] = ((value >> ((i * 8u) as U64)) & 255u64) as UByte;
        out.used = out.used + 1u;
        i = i + 1u;
    };
};
func put(out:Buffer, value:USize, count:USize) { put_bits(out, value as U64, count); };
func invalid(s:Fields) { s.out.status = target.OPERAND_ERROR; };
func register(s:Fields, reg:Register):USize {
    if not reg.valid then { invalid(s); return 0u; };
    s.rex_byte = s.rex_byte or reg.byte_register == ByteRegister.RequiresRex;
    s.high_byte = s.high_byte or reg.byte_register == ByteRegister.HighByte;
    reg.code
};
func add_memory(s:Fields, value:addr.Address, rule:addr.Sib, factor:addr.Disp8Scale) {
    if s.has_address then { invalid(s); return; };
    s.address = ae.encode(s.options.mode, s.options.family, value, rule, factor);
    ae.force(s.address, value, factor, s.forced_displacement);
    s.has_address = true;
    s.segment = value.segment;
    if s.address.status != target.OK then { s.out.status = s.address.status; };
};
func address_size(options:Options):p.Width {
    match options.address_size do {
        AddressSize.Word => { p.Width.W16 }, AddressSize.DWord => { p.Width.W32 }, AddressSize.QWord => { p.Width.W64 },
        AddressSize.Inferred => {
            match options.mode do {
                p.Mode.Real16 => { p.Width.W16 }, p.Mode.Protected32 => { p.Width.W32 }, p.Mode.Long64 => { p.Width.W64 },
            }
        },
    }
};
func set_rounding(s:Fields, control:U64) {
    match control do {
        0u64 => { s.options.control = p.VectorControl.LL00; },
        1u64 => { s.options.control = p.VectorControl.LL01; },
        2u64 => { s.options.control = p.VectorControl.LL10; },
        3u64 => { s.options.control = p.VectorControl.LL11; },
        _ => { invalid(s); },
    };
};
func segment_byte(segment:p.Segment):USize {
    match segment do {
        p.Segment.Default => { 0u }, p.Segment.CS => { 0x2eu }, p.Segment.SS => { 0x36u },
        p.Segment.DS => { 0x3eu }, p.Segment.ES => { 0x26u }, p.Segment.FS => { 0x64u }, p.Segment.GS => { 0x65u },
    }
};
func legacy_prefixes(s:Fields, reg:USize, b:Bool, x:Bool) {
    let options = s.options; let out = s.out;
    if reg >= 16u or s.rm >= 16u or (options.mode != p.Mode.Long64 and (reg >= 8u or b or x)) then {
        invalid(s); return;
    };
    let op = options.operand_size;
    let op_override = (op == OperandSize.Word and options.mode != p.Mode.Real16) or
        (op == OperandSize.DWord and options.mode == p.Mode.Real16);
    if op_override then { put(out, 0x66u, 1u); };
    if options.lock then { put(out, 0xf0u, 1u); };
    if options.no_track then { put(out, 0x3eu, 1u); };
    match options.selector do {
        p.Selector.Unprefixed => { }, p.Selector.P66 => { put(out, 0x66u, 1u); },
        p.Selector.PF3 => { put(out, 0xf3u, 1u); }, p.Selector.PF2 => { put(out, 0xf2u, 1u); },
    };
    let rex = 0x40u | (if b then { 1u } else { 0u }) | (if x then { 2u } else { 0u }) |
        ((reg & 8u) >> 1u) | (if options.w then { 8u } else { 0u });
    if rex != 0x40u or s.rex_byte then {
        if options.mode != p.Mode.Long64 or s.high_byte then { invalid(s); return; };
        put(out, rex, 1u);
    };
    match options.map do {
        p.Map.Primary => { },
        p.Map.Escape0F => { put(out, 0x0fu, 1u); },
        p.Map.Escape0F38 => { put(out, 0x380fu, 2u); },
        p.Map.Escape0F3A => { put(out, 0x3a0fu, 2u); },
        p.Map.ThreeDNow => { put(out, 0x0f0fu, 2u); },
        _ => { invalid(s); },
    };
};
func header(s:Fields) {
    let options = s.options; let out = s.out;
    let seg = segment_byte(s.segment);
    if not s.has_address and s.forced_displacement != model.X86DisplacementEncoding.Natural then {
        invalid(s); return;
    };
    if seg != 0u and options.segment_order == SegmentOrder.BeforeRepeat then { put(out, seg, 1u); };
    match options.repeat do {
        p.Repeat.None => { }, p.Repeat.Rep => { put(out, 0xf3u, 1u); },
        p.Repeat.Repne => { put(out, 0xf2u, 1u); },
    };
    let modrm = s.address;
    let address = address_size(options);
    let override = if s.has_address then { modrm.address_override } else {
        match options.mode do {
            p.Mode.Real16 => { address != p.Width.W16 },
            p.Mode.Protected32 => { address != p.Width.W32 },
            p.Mode.Long64 => { address != p.Width.W64 },
        }
    };
    if override then { put(out, 0x67u, 1u); };
    if seg != 0u and options.segment_order == SegmentOrder.AfterAddress then { put(out, seg, 1u); };
    let reg = s.reg;
    match options.form do {
        ModRM.Extension(value) => { reg = value; },
        _ => { },
    };
    let base = if s.has_address then { modrm.base_extension } else { (s.rm & 8u) != 0u };
    let index = if s.has_address then { modrm.index_extension } else { (s.rm & 16u) != 0u };
    if options.family == p.Family.Legacy then {
        legacy_prefixes(s, reg, base, index);
    } else {
        if s.high_byte or (s.has_vvvv and modrm.index_high) then { invalid(s); return; };
        let fields = vec.Vector {
            map = options.map, selector = options.selector, control = options.control, w = options.w,
            reg = reg, index_extension = index, base_extension = base, vector_source = s.vvvv,
        };
        let packed = match options.family do {
            p.Family.Evex => {
                vec.encode(options.mode, vec.VectorPrefix.Evex(vec.Evex { prefix = fields, high_index = modrm.index_high,
                    mask = s.mask, zeroing = options.z, broadcast_or_rounding = options.b }), options.short)
            },
            p.Family.Xop => { vec.encode(options.mode, vec.VectorPrefix.Xop(fields), options.short) },
            _ => { vec.encode(options.mode, vec.VectorPrefix.Vex(fields), options.short) },
        };
        if packed.status != target.OK then { invalid(s); return; };
        put(out, packed.bytes, packed.size);
    };
    if options.map != p.Map.ThreeDNow then { put(out, s.opcode, 1u); };
    match options.form do {
        ModRM.Absent => { },
        ModRM.Exact(byte) => { put(out, byte, 1u); },
        _ => {
            let mod = if s.has_address then { modrm.mod } else { 3u };
            let rm = if s.has_address then { modrm.rm } else { s.rm & 7u };
            put(out, (mod << 6u) | ((reg & 7u) << 3u) | rm, 1u);
        },
    };
    if s.has_address then {
        if modrm.has_sib then { put(out, modrm.sib, 1u); };
        let size = match modrm.displacement_size do {
            ae.DisplacementSize.None => { 0u }, ae.DisplacementSize.Byte => { 1u },
            ae.DisplacementSize.Word => { 2u }, ae.DisplacementSize.DWord => { 4u },
        };
        put_bits(out, modrm.displacement, size);
    };
    if options.map == p.Map.ThreeDNow then { put(out, s.opcode, 1u); };
};
func fits(value:U64, count:USize, signed_only:Bool):Bool {
    if count == 8u then { return true; };
    let bits = count * 8u;
    let mask = (1u64 << (bits as U64)) - 1u64;
    (not signed_only and value <= mask) or exec.sign(value & mask, bits) == value
};
func immediate(s:Fields, value:U64, count:USize, kind:ImmediateKind) {
    if kind == ImmediateKind.Relative then {
        if s.relative then { invalid(s); return; };
        s.relative = true; s.relative_width = count; s.relative_offset = s.out.used;
        s.relative_target = value;
        put(s.out, 0u, count);
        return;
    };
    if not fits(value, count, false) then { s.out.status = target.RANGE_ERROR; return; };
    put_bits(s.out, value, count);
};
func finish(s:Fields, pc:U64):Buffer {
    let out = s.out;
    if out.status == target.OK and s.relative then {
        let delta = s.relative_target - (pc + (out.used as U64));
        if s.options.mode != p.Mode.Long64 then {
            let wrap_word = s.relative_width == 2u or
                (s.relative_width == 1u and (s.options.operand_size == OperandSize.Word or
                 (s.options.operand_size == OperandSize.Default and s.options.mode == p.Mode.Real16)));
            let valid_target = if wrap_word then { s.relative_target <= 0xffffu64 }
                               else { s.relative_target <= 0xffffffffu64 };
            if not valid_target then { out.status = target.RANGE_ERROR; };
            delta = if wrap_word then { exec.sign(delta & 0xffffu64, 16u) }
                else { exec.sign(delta & 0xffffffffu64, 32u) };
        };
        if not fits(delta, s.relative_width, true) then { out.status = target.RANGE_ERROR; }
        else {
            let i = 0u;
            while i < s.relative_width do {
                out.bytes[s.relative_offset + i] = ((delta >> ((i * 8u) as U64)) & 255u64) as UByte;
                i = i + 1u;
            };
        };
    };
    if out.status != target.OK then {
        out.used = 0u;
        out.bytes = Dsa[UByte; 0u];
    };
    out
};
export { ByteRegister, ModRM, OperandSize, AddressSize, SegmentOrder, ImmediateKind, Register, Options, Buffer,
    Fields, create, attributes, put, register, add_memory, address_size, set_rounding, header, immediate, finish };
