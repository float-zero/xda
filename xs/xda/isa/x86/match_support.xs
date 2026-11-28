# Primitives called by the directly generated LLVM X86 matcher.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import lex from "./lexer";
import p from "./printing";
import asm from "../../core/asm";
import tables from "../../core/exec";
import op from "../../core/operand";
import model from "../../core/mc";
import feat from "../../core/features";
import prefix from "./prefix";
import enc from "./encode_fields";
import target from "../../core/target";

class Request {
    mode:prefix.Mode, att:Bool, pc:U64, active:feat.PredicateCache, bounds_prefix:Bool,
    status:USize,
};
union Choice { Miss, Found(enc.Buffer) };
export { Request, Choice };

class Scalar { valid:Bool, bits:U64 };
func integer(atom:lex.Atom, att:Bool, allow_bare:Bool):Scalar {
    match atom do {
        lex.Atom.Immediate(bits) => { Scalar { valid = true, bits = bits.bits } },
        lex.Atom.BareNumber(bits) => { Scalar { valid = not att or allow_bare, bits = bits.bits } },
        _ => { Scalar { valid = false, bits = 0u64 } },
    }
};
func signed_extension(bits:U64, source_width:USize, result_width:USize):Bool {
    let mask = (1u64 << (source_width as U64)) - 1u64;
    let expanded = tables.sign(bits & mask, source_width);
    if bits == expanded then { return true; };
    if result_width == 64u then { return false; };
    bits == (expanded & ((1u64 << (result_width as U64)) - 1u64))
};
func register(atom:lex.Atom):USize {
    match atom do {
        lex.Atom.Register(id) => { id },
        lex.Atom.Decorator(lex.Decorator.Mask(reg)) => { reg },
        _ => { 0u },
    }
};
func is_memory(atom:lex.Atom, size:p.MemorySize, att:Bool):Bool {
    match atom do {
        lex.Atom.Memory(m) => { size == p.MemorySize.None or m.size == p.MemorySize.None or size == m.size },
        lex.Atom.BareNumber(_) => { att },
        _ => { false },
    }
};
func absolute_memory(atom:lex.Atom):Bool {
    match atom do {
        lex.Atom.Memory(mem) => { mem.value.base == 0u and mem.value.index == 0u },
        lex.Atom.BareNumber(_) => { true },
        _ => { false },
    }
};
func direct_address(atom:lex.Atom):Bool {
    match atom do { lex.Atom.BareNumber(_) => { true }, _ => { false } }
};
func port_operand(atom:lex.Atom, dx:USize):lex.Atom {
    match atom do {
        lex.Atom.Memory(value) => {
            let m = value.value;
            if m.base == dx and m.index == 0u and m.scale == 1u and
                m.displacement == 0u64 and m.segment == 0u then { return lex.Atom.Register(dx); };
        },
        _ => { },
    };
    atom
};
func indirect_index(atom:lex.Atom):USize {
    match atom do { lex.Atom.Memory(mem) => { mem.value.index }, _ => { 0u } }
};
func memory_base(atom:lex.Atom):USize {
    match atom do { lex.Atom.Memory(mem) => { mem.value.base }, _ => { 0u } }
};
func token(atom:lex.Atom, text:StrView):Bool {
    match atom do { lex.Atom.Token(value) => { asm.equal(value[..], text) }, _ => { false } }
};
func broadcast(atom:lex.Atom, elements:USize):Bool {
    match atom do {
        lex.Atom.Decorator(lex.Decorator.Broadcast(count)) => { count == elements },
        _ => { false },
    }
};
func zeroing(atom:lex.Atom):Bool {
    match atom do { lex.Atom.Decorator(lex.Decorator.Zeroing) => { true }, _ => { false } }
};
func suppression(atom:lex.Atom):Bool {
    match atom do {
        lex.Atom.Decorator(lex.Decorator.RoundingControl(lex.Rounding.Suppress)) => { true },
        _ => { false },
    }
};
func rounding(atom:lex.Atom):Scalar {
    match atom do {
        lex.Atom.Decorator(lex.Decorator.RoundingControl(value)) => {
            match value do {
                lex.Rounding.Nearest => { Scalar { valid = true, bits = 0u64 } },
                lex.Rounding.Down => { Scalar { valid = true, bits = 1u64 } },
                lex.Rounding.Up => { Scalar { valid = true, bits = 2u64 } },
                lex.Rounding.Zero => { Scalar { valid = true, bits = 3u64 } },
                lex.Rounding.Suppress => { Scalar { valid = false, bits = 0u64 } },
            }
        },
        _ => { Scalar { valid = false, bits = 0u64 } },
    }
};
func packed_address(atom:lex.Atom):op.Value {
    match atom do {
        lex.Atom.Memory(mem) => { op.Value.Memory(mem.value) },
        lex.Atom.BareNumber(disp) => {
            op.Value.Memory(op.Memory { base = 0u, index = 0u, scale = 1u, displacement = disp.bits, segment = 0u })
        },
        _ => { op.immediate(0u64) },
    }
};
func equal_registers(left:lex.Atom, right:lex.Atom):Bool {
    let reg = register(left);
    reg != 0u and reg == register(right)
};
export { Scalar, integer, signed_extension, register, is_memory, absolute_memory, direct_address, port_operand,
    indirect_index, memory_base, token, broadcast, zeroing, suppression, rounding,
    packed_address, equal_registers };

func append_mask(out:lex.Line, reg:USize, mask_zero:USize):Bool {
    if reg == mask_zero then { out.valid = false; return false; };
    out.atoms[out.used] = lex.Atom.Token(Str("{"));
    out.atoms[out.used + 1u] = lex.Atom.Register(reg);
    out.atoms[out.used + 2u] = lex.Atom.Token(Str("}"));
    out.used = out.used + 3u;
    true
};

func append(out:lex.Line, atom:lex.Atom) {
    out.atoms[out.used] = atom;
    out.used = out.used + 1u;
};

func normalize(line:lex.Line, mask_zero:USize):lex.Line {
    let out = lex.Line {
        valid = line.valid, mnemonic = line.mnemonic, atoms = Dsa[lex.Atom; line.used * 3u + 1u], used = 0u,
        attributes = line.attributes,
    };
    let i = 0u;
    while i < line.used do {
        let atom = line.atoms[i];
        match atom do {
            lex.Atom.Decorator(lex.Decorator.Mask(reg)) => {
                if not append_mask(out, reg, mask_zero) then { return out; };
                i = i + 1u;
                if i < line.used and zeroing(line.atoms[i]) then { append(out, line.atoms[i]); i = i + 1u; };
                continue;
            },
            lex.Atom.Decorator(lex.Decorator.Zeroing) => {
                if i + 1u < line.used then {
                    match line.atoms[i + 1u] do {
                        lex.Atom.Decorator(lex.Decorator.Mask(reg)) => {
                            if not append_mask(out, reg, mask_zero) then { return out; };
                            append(out, atom);
                            i = i + 2u;
                            continue;
                        },
                        _ => { },
                    };
                };
            },
            _ => { append(out, atom); },
        };
        i = i + 1u;
    };
    out
};

func comparison_alias(line:lex.Line, name:Str, code:USize, att:Bool) {
    line.mnemonic = name;
    if att then {
        let index = line.used;
        while index != 0u do {
            line.atoms[index] = line.atoms[index - 1u];
            index = index - 1u;
        };
        line.atoms[0u] = lex.Atom.Immediate(op.bits64(code as U64));
        line.used = line.used + 1u;
    } else { append(line, lex.Atom.Immediate(op.bits64(code as U64))); };
};

func explicit_vex(attributes:model.Attributes):Bool {
    match attributes do {
        model.Attributes.X86(value) => {
            value.vector == model.X86VectorEncoding.Vex or
            value.vector == model.X86VectorEncoding.Vex2 or
            value.vector == model.X86VectorEncoding.Vex3
        },
        _ => { false },
    }
};
func pointer_default(line:lex.Line, mode:prefix.Mode, size:prefix.Width, immediate:Bool, far_call:Bool):Bool {
    if line.used != 1u then { return true; };
    let natural = match mode do {
        prefix.Mode.Real16 => { prefix.Width.W16 },
        prefix.Mode.Protected32 => { prefix.Width.W32 },
        prefix.Mode.Long64 => { if far_call then { prefix.Width.W32 } else { prefix.Width.W64 } },
    };
    match line.atoms[0u] do {
        lex.Atom.Memory(value) => { value.size != p.MemorySize.None or size == natural },
        lex.Atom.Immediate(_) => { not immediate or size == natural },
        lex.Atom.BareNumber(_) => { not immediate or size == natural },
        _ => { true },
    }
};
func vex_commute(inst:model.Mc, mode:prefix.Mode, first:USize, second:USize, comparison:Bool) {
    if mode != prefix.Mode.Long64 or first >= 8u or second < 8u or second >= 16u then { return; };
    match inst.attributes do {
        model.Attributes.X86(value) => { if value.vector == model.X86VectorEncoding.Vex3 then { return; }; },
        _ => { },
    };
    if comparison and not p.symmetric_comparison(inst.operands[3u]) then { return; };
    let source = inst.operands[1u];
    inst.operands[1u] = inst.operands[2u];
    inst.operands[2u] = source;
};
func prepend(first:enc.Buffer, second:enc.Buffer):enc.Buffer {
    if first.status != target.OK then { return first; };
    if second.status != target.OK then { return second; };
    let size = first.used + second.used;
    if size > 15u then { return enc.Buffer { status = target.RANGE_ERROR, used = 0u, bytes = Dsa[UByte; 0u] }; };
    let data = Dsa[UByte; size];
    let i = 0u;
    while i < first.used do { data[i] = first.bytes[i]; i = i + 1u; };
    let j = 0u;
    while j < second.used do { data[i + j] = second.bytes[j]; j = j + 1u; };
    enc.Buffer { status = target.OK, used = size, bytes = data }
};

func immediate_value(atom:lex.Atom, att:Bool, bare:Bool):op.Value {
    op.immediate(integer(atom, att, bare).bits)
};

func displacement(atom:lex.Atom):op.Value {
    match atom do {
        lex.Atom.Memory(mem) => { op.immediate(mem.value.displacement) },
        lex.Atom.BareNumber(bits) => { op.immediate(bits.bits) },
        _ => { op.immediate(0u64) },
    }
};

func implicit_index(atom:lex.Atom, register1:USize, register2:USize, register3:USize,
                    es:USize, destination:Bool):Bool {
    match atom do {
        lex.Atom.Memory(mem) => {
            let m = mem.value;
            (m.base == register1 or m.base == register2 or m.base == register3) and
                m.index == 0u and m.scale == 1u and m.displacement == 0u64 and
                (not destination or m.segment == 0u or m.segment == es)
        },
        _ => { false },
    }
};

export { normalize, comparison_alias, explicit_vex, pointer_default, vex_commute,
    prepend, immediate_value, displacement, implicit_index };

func implicit_width(mode:prefix.Mode, attributes:model.Attributes):prefix.Width {
    match attributes do {
        model.Attributes.X86(attrs) => {
            match attrs.address_override do {
                model.X86AddressOverride.Word => { return prefix.Width.W16; },
                model.X86AddressOverride.DWord => { return prefix.Width.W32; },
                _ => { },
            };
        },
        _ => { },
    };
    match mode do {
        prefix.Mode.Real16 => { prefix.Width.W16 }, prefix.Mode.Protected32 => { prefix.Width.W32 },
        prefix.Mode.Long64 => { prefix.Width.W64 },
    }
};
func implicit_memory(reg:USize, size:p.MemorySize):lex.Atom {
    lex.Atom.Memory(lex.Memory { size = size, value = op.Memory {
        base = reg, scale = 1u, index = 0u, displacement = 0u64, segment = 0u,
    } })
};
func defaults(line:lex.Line, used:USize):lex.Line {
    lex.Line { valid = line.valid, mnemonic = line.mnemonic, atoms = Dsa[lex.Atom; used],
        used = used, attributes = line.attributes }
};
export { implicit_width, implicit_memory, defaults };

# Resolve an absolute source address through RIP only when the instruction
# has a single normal memory operand and its address cannot be a signed disp32.
class RelativeMemory {
    valid:Bool, target_address:U64, instruction:model.Mc, memory:op.Memory,
};
func relative_memory(inst:model.Mc, rip:USize):RelativeMemory {
    let replacement = model.mc();
    replacement.opcode = inst.opcode;
    replacement.attributes = inst.attributes;
    let memory = op.Memory { base = rip, index = 0u, scale = 1u, displacement = 0u64, segment = 0u };
    let result = RelativeMemory { valid = false, target_address = 0u64, instruction = replacement, memory = memory };
    match inst.attributes do {
        model.Attributes.X86(attrs) => {
            if attrs.address_override != model.X86AddressOverride.None or
               attrs.displacement != model.X86DisplacementEncoding.Natural then { return result; };
        },
        _ => { },
    };
    let seen = false;
    let i = 0u;
    while i < inst.used do {
        let value = inst.operands[i];
        match value do {
            op.Value.Memory(operand) => {
                if seen or operand.base != 0u or operand.index != 0u or operand.scale != 1u or
                   tables.sign(operand.displacement & 0xffffffffu64, 32u) == operand.displacement then {
                    return result;
                };
                memory.segment = operand.segment;
                result.target_address = operand.displacement;
                replacement.push(op.Value.Memory(memory));
                seen = true;
            },
            _ => { replacement.push(value); },
        };
        i = i + 1u;
    };
    result.valid = seen;
    result
};

func finish_relative_memory(memory:RelativeMemory, pc:U64, size:USize):Bool {
    let displacement = memory.target_address - (pc + (size as U64));
    if tables.sign(displacement & 0xffffffffu64,32u) != displacement then { return false; };
    memory.memory.displacement = displacement;
    true
};
export { RelativeMemory, relative_memory, finish_relative_memory };

func bounds_width(mode:prefix.Mode, value:model.X86OperandOverride):prefix.Width {
    match value do {
        model.X86OperandOverride.Word => { prefix.Width.W16 },
        model.X86OperandOverride.DWord => { prefix.Width.W32 },
        _ => { if mode == prefix.Mode.Real16 then { prefix.Width.W16 } else { prefix.Width.W32 } },
    }
};
export { bounds_width };
