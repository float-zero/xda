# Immediate addressing helpers derived from LLVM ARMDisassembler and ARMMCCodeEmitter.
import { U64 } from "builtins";
import tables from "../../core/exec";
import op from "../../core/operand";

class Address { valid:Bool, memory:op.ArmMemory, };
union AddressEncoding { Encodable(USize), InvalidOperand, OutOfRange };

func decode(t:tables.Tables, source:op.Source, allowed:USize, shift:USize, raw:USize):Address {
    let base = 0u;
    let displacement = op.arm_add(0u64);
    match source do {
        op.Source.ArmMemoryImmediate => {
            base = raw >> 13u;
            let magnitude = raw & 4095u;
            displacement = if (raw & 4096u) != 0u then {
                op.arm_add(magnitude as U64)
            } else { op.arm_subtract(magnitude as U64) };
        },
        op.Source.ThumbMemoryImmediate => {
            base = raw >> 13u;
            displacement = op.arm_add((raw & 4095u) as U64);
        },
        op.Source.ThumbMemoryScaled => {
            base = raw & 7u;
            displacement = op.arm_add(((raw >> 3u) << shift) as U64);
        },
        op.Source.ThumbMemoryStack => { base = 13u; displacement = op.arm_add((raw << shift) as U64); },
        _ => { assert(false, 38); },
    };
    let register = t.registers[op.bank_offset(op.Bank.Integer) + base];
    let value = op.ArmMemory { base = register, displacement = displacement };
    Address { valid = register != 0u and (allowed & (1u << base)) != 0u, memory = value }
};

func encode(t:tables.Tables, o:tables.Operand, value:op.ArmMemory):AddressEncoding {
    let start = op.bank_offset(o.bank);
    let base = 0u;
    while base < 16u and t.registers[start + base] != value.base do { base = base + 1u; };
    if base == 16u or (o.allowed & (1u << base)) == 0u then { return AddressEncoding.InvalidOperand; };
    let offset = 0u64;
    let add = true;
    match value.displacement do {
        op.ArmDisplacement.Add(magnitude) => { offset = magnitude.bits; },
        op.ArmDisplacement.Subtract(magnitude) => { offset = magnitude.bits; add = false; },
    };
    if not add and o.source != op.Source.ArmMemoryImmediate then { return AddressEncoding.OutOfRange; };
    match o.source do {
        op.Source.ArmMemoryImmediate => {
            if offset > 4095u64 then { return AddressEncoding.OutOfRange; };
            AddressEncoding.Encodable((base << 13u) | (if add then { 4096u } else { 0u }) | (offset as USize))
        },
        op.Source.ThumbMemoryImmediate => {
            if offset > 4095u64 then { return AddressEncoding.OutOfRange; };
            AddressEncoding.Encodable((base << 13u) | (offset as USize))
        },
        op.Source.ThumbMemoryScaled => {
            let stride = 1u64 << (o.shift as U64);
            if offset >= 32u64 * stride or (offset & (stride - 1u64)) != 0u64 then { return AddressEncoding.OutOfRange; };
            AddressEncoding.Encodable((((offset >> (o.shift as U64)) << 3u64) as USize) | base)
        },
        op.Source.ThumbMemoryStack => {
            if offset > 1020u64 or (offset & 3u64) != 0u64 then { return AddressEncoding.OutOfRange; };
            AddressEncoding.Encodable((offset >> 2u64) as USize)
        },
        _ => { AddressEncoding.InvalidOperand },
    }
};

export { Address, AddressEncoding, decode, encode };
