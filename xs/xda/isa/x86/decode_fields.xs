# Generic field extraction for direct LLVM X86 operand lowering.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import prefix from "./prefix";
import machine from "./machine";
import addr from "./address";
import tables from "../../core/exec";
import target from "../../core/target";

enum ByteCount { One, Two, Four, Eight, ImmediateSize, AddressSize, RelativeSize };
enum ImmediateSign { Unsigned, Signed };
enum RegisterField { ModReg, ModRM, Opcode, Vector, Mask, FPStack };
class Fields {
    cursor:machine.Cursor, frame:prefix.Frame, mode:prefix.Mode,
    opcode:USize, modrm:USize, has_modrm:Bool, status:USize, vector_source_used:Bool, vector_high_used:Bool,
    shared_imm:USize, pc:U64,
};

func create(c:machine.Cursor, f:prefix.Frame, mode:prefix.Mode, opcode:USize):Fields {
    Fields { cursor = c, frame = f, mode = mode, opcode = opcode, modrm = 0u, has_modrm = false,
        status = f.status, vector_source_used = false, vector_high_used = false, shared_imm = 0u, pc = 0u64 }
};

func require_modrm(s:Fields):USize {
    if not s.has_modrm then {
        s.modrm = machine.read(s.cursor, 1u);
        s.has_modrm = s.cursor.error == target.OK;
    };
    s.modrm
};

func address(s:Fields, sib:addr.Sib, scale:addr.Disp8Scale):addr.Address {
    let modrm = require_modrm(s);
    let value = addr.decode(s.cursor, s.mode, s.frame, modrm, sib, scale);
    if value.status != target.OK then { s.status = value.status; };
    if sib == addr.Sib.Vector then { s.vector_high_used = true; };
    value
};

func register_index(s:Fields, field:RegisterField):USize {
    let f = s.frame;
    let legacy = f.extension.family == prefix.Family.Legacy;
    let reg = 0u;
    let base = 0u;
    if s.mode == prefix.Mode.Long64 then {
        reg = if legacy then { (f.rex & 4u) << 1u } else { f.extension.reg_extension };
        base = if legacy then { (f.rex & 1u) << 3u } else { f.extension.base_extension };
    };
    let evex64 = s.mode == prefix.Mode.Long64 and f.extension.family == prefix.Family.Evex;
    match field do {
        RegisterField.ModReg => {
            let modrm = require_modrm(s);
            ((modrm >> 3u) & 7u) | reg | (if evex64 then { f.extension.reg_high } else { 0u })
        },
        RegisterField.ModRM => {
            let modrm = require_modrm(s);
            if modrm < 192u then { s.status = target.INVALID; return 0u; };
            (modrm & 7u) | base | (if evex64 then { f.extension.index_extension << 1u } else { 0u })
        },
        RegisterField.Opcode => { (s.opcode & 7u) | base },
        RegisterField.Vector => {
            if legacy then { s.status = target.INVALID; return 0u; };
            s.vector_source_used = true;
            if s.mode == prefix.Mode.Long64 then { f.extension.vvvv } else { f.extension.vvvv & 7u }
        },
        RegisterField.Mask => {
            if f.extension.family != prefix.Family.Evex then { s.status = target.INVALID; return 0u; };
            f.extension.mask
        },
        RegisterField.FPStack => { require_modrm(s) & 7u },
    }
};

func width_bytes(width:prefix.Width):USize {
    match width do {
        prefix.Width.W16 => { 2u }, prefix.Width.W32 => { 4u }, prefix.Width.W64 => { 8u },
    }
};

func immediate_size(s:Fields, count:ByteCount):USize {
    match count do {
        ByteCount.One => { 1u }, ByteCount.Two => { 2u }, ByteCount.Four => { 4u }, ByteCount.Eight => { 8u },
        ByteCount.ImmediateSize => {
            # The generic immediate width follows 16/32-bit operand size; full
            # 64-bit immediates are an explicit encoding field.
            if s.frame.operand_width == prefix.Width.W16 then { 2u } else { 4u }
        },
        ByteCount.AddressSize => { width_bytes(s.frame.address_width) },
        ByteCount.RelativeSize => {
            if s.mode != prefix.Mode.Long64 and s.frame.operand_width == prefix.Width.W16 then { 2u } else { 4u }
        },
    }
};

func immediate(s:Fields, count:ByteCount, sign:ImmediateSign):U64 {
    let size = immediate_size(s, count);
    let data = machine.read_bits(s.cursor, size);
    if sign == ImmediateSign.Signed then { tables.sign(data, size * 8u) } else { data }
};

func immediate_register(s:Fields):USize {
    s.shared_imm = machine.read(s.cursor, 1u);
    (s.shared_imm >> 4u) & (if s.mode == prefix.Mode.Long64 then { 15u } else { 7u })
};

func split_immediate(s:Fields):USize { s.shared_imm & 15u };
func condition(s:Fields):USize { s.opcode & 15u };
func rounding(s:Fields):USize {
    if s.frame.extension.family != prefix.Family.Evex then { s.status = target.INVALID; return 0u; };
    match s.frame.extension.control do {
        prefix.VectorControl.LL00 => { 0u }, prefix.VectorControl.LL01 => { 1u },
        prefix.VectorControl.LL10 => { 2u }, prefix.VectorControl.LL11 => { 3u },
    }
};

func relative(s:Fields, displacement:U64, immediate:ByteCount):U64 {
    let result = displacement + s.pc + ((s.cursor.pos - s.cursor.start) as U64);
    if s.mode == prefix.Mode.Long64 then { return result; };
    if immediate == ByteCount.Two or
       (immediate == ByteCount.RelativeSize and s.frame.operand_width == prefix.Width.W16) or
       (immediate == ByteCount.One and
        (if s.frame.repeat == prefix.Repeat.Repne then { s.frame.operand_width == prefix.Width.W16 }
         else { s.mode == prefix.Mode.Real16 })) then { return result & 65535u64; };
    result & 0xffffffffu64
};

func finish(s:Fields):USize {
    if s.cursor.error != target.OK then { return s.cursor.error; };
    if s.status != target.OK then { return s.status; };
    let unused = if s.vector_high_used then { s.frame.extension.vvvv & 15u } else { s.frame.extension.vvvv };
    if unused != 0u and not s.vector_source_used then { return target.INVALID; };
    target.OK
};

export { ByteCount, ImmediateSign, RegisterField, Fields, create, require_modrm, address,
    register_index, width_bytes, immediate, immediate_register, split_immediate, condition, rounding, relative, finish };
