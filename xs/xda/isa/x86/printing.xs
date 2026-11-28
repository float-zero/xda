# Formatting primitives for the LLVM X86 writer. Punctuation from each
# instruction's AsmWriter program is emitted by TableGen.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import names from "../../core/names";
import op from "../../core/operand";
import model from "../../core/mc";
import numbers from "../../core/number_format";
import strbuf from "std/strbuf";

enum Flavor { Intel, Att };
enum MemorySize { None, Byte, Word, DWord, QWord, TByte, XmmWord, YmmWord, ZmmWord };
enum Component { Whole, Base, Scale, Index, Displacement, Segment };
# Condition names from LLVM 17 X86InstPrinterCommon::printSSEAVXCC and
# printVPCOMMnemonic. The TableGen writer supplies the grammar for each row.
enum Comparison { SSE, AVX, XOP, AVX512Integer };
enum VectorCondition { Unknown, CC_eq, CC_lt, CC_le, CC_unord, CC_neq, CC_nlt, CC_nle, CC_ord, CC_eq_uq, CC_nge, CC_ngt, CC_false, CC_neq_oq, CC_ge, CC_gt, CC_true, CC_eq_os, CC_lt_oq, CC_le_oq, CC_unord_s, CC_neq_us, CC_nlt_uq, CC_nle_uq, CC_ord_s, CC_eq_us, CC_nge_uq, CC_ngt_uq, CC_false_os, CC_neq_os, CC_ge_oq, CC_gt_oq, CC_true_us };
impl VectorCondition {
    func name(self):Str {
        match self do {
            VectorCondition.Unknown => { "" },
            VectorCondition.CC_eq => { "eq" },
            VectorCondition.CC_lt => { "lt" },
            VectorCondition.CC_le => { "le" },
            VectorCondition.CC_unord => { "unord" },
            VectorCondition.CC_neq => { "neq" },
            VectorCondition.CC_nlt => { "nlt" },
            VectorCondition.CC_nle => { "nle" },
            VectorCondition.CC_ord => { "ord" },
            VectorCondition.CC_eq_uq => { "eq_uq" },
            VectorCondition.CC_nge => { "nge" },
            VectorCondition.CC_ngt => { "ngt" },
            VectorCondition.CC_false => { "false" },
            VectorCondition.CC_neq_oq => { "neq_oq" },
            VectorCondition.CC_ge => { "ge" },
            VectorCondition.CC_gt => { "gt" },
            VectorCondition.CC_true => { "true" },
            VectorCondition.CC_eq_os => { "eq_os" },
            VectorCondition.CC_lt_oq => { "lt_oq" },
            VectorCondition.CC_le_oq => { "le_oq" },
            VectorCondition.CC_unord_s => { "unord_s" },
            VectorCondition.CC_neq_us => { "neq_us" },
            VectorCondition.CC_nlt_uq => { "nlt_uq" },
            VectorCondition.CC_nle_uq => { "nle_uq" },
            VectorCondition.CC_ord_s => { "ord_s" },
            VectorCondition.CC_eq_us => { "eq_us" },
            VectorCondition.CC_nge_uq => { "nge_uq" },
            VectorCondition.CC_ngt_uq => { "ngt_uq" },
            VectorCondition.CC_false_os => { "false_os" },
            VectorCondition.CC_neq_os => { "neq_os" },
            VectorCondition.CC_ge_oq => { "ge_oq" },
            VectorCondition.CC_gt_oq => { "gt_oq" },
            VectorCondition.CC_true_us => { "true_us" },
        }
    };
};
func ordered_condition(code:USize):VectorCondition {
    match code do {
        0u => { VectorCondition.CC_eq },
        1u => { VectorCondition.CC_lt },
        2u => { VectorCondition.CC_le },
        3u => { VectorCondition.CC_unord },
        4u => { VectorCondition.CC_neq },
        5u => { VectorCondition.CC_nlt },
        6u => { VectorCondition.CC_nle },
        7u => { VectorCondition.CC_ord },
        8u => { VectorCondition.CC_eq_uq },
        9u => { VectorCondition.CC_nge },
        10u => { VectorCondition.CC_ngt },
        11u => { VectorCondition.CC_false },
        12u => { VectorCondition.CC_neq_oq },
        13u => { VectorCondition.CC_ge },
        14u => { VectorCondition.CC_gt },
        15u => { VectorCondition.CC_true },
        16u => { VectorCondition.CC_eq_os },
        17u => { VectorCondition.CC_lt_oq },
        18u => { VectorCondition.CC_le_oq },
        19u => { VectorCondition.CC_unord_s },
        20u => { VectorCondition.CC_neq_us },
        21u => { VectorCondition.CC_nlt_uq },
        22u => { VectorCondition.CC_nle_uq },
        23u => { VectorCondition.CC_ord_s },
        24u => { VectorCondition.CC_eq_us },
        25u => { VectorCondition.CC_nge_uq },
        26u => { VectorCondition.CC_ngt_uq },
        27u => { VectorCondition.CC_false_os },
        28u => { VectorCondition.CC_neq_os },
        29u => { VectorCondition.CC_ge_oq },
        30u => { VectorCondition.CC_gt_oq },
        31u => { VectorCondition.CC_true_us },
        _ => { VectorCondition.Unknown },
    }
};
func xop_condition(code:USize):VectorCondition {
    match code do {
        0u => { VectorCondition.CC_lt },
        1u => { VectorCondition.CC_le },
        2u => { VectorCondition.CC_gt },
        3u => { VectorCondition.CC_ge },
        4u => { VectorCondition.CC_eq },
        5u => { VectorCondition.CC_neq },
        6u => { VectorCondition.CC_false },
        7u => { VectorCondition.CC_true },
        _ => { VectorCondition.Unknown },
    }
};
func comparison_suffix(value:op.Value, grammar:Comparison):Str {
    match value do {
        op.Value.Immediate(payload) => {
            let code = payload.bits;
            let condition = match grammar do {
                Comparison.SSE => { if code < 8u64 then { ordered_condition(code as USize) } else { VectorCondition.Unknown } },
                Comparison.AVX => { if code < 32u64 then { ordered_condition(code as USize) } else { VectorCondition.Unknown } },
                Comparison.XOP => { if code < 8u64 then { xop_condition(code as USize) } else { VectorCondition.Unknown } },
                Comparison.AVX512Integer => {
                    if code < 7u64 and code != 3u64 then { ordered_condition(code as USize) }
                    else { VectorCondition.Unknown }
                },
            };
            condition.name()
        },
        _ => { "" },
    }
};
func symmetric_comparison(value:op.Value):Bool {
    match value do {
        op.Value.Immediate(payload) => {
            let code = payload.bits;
            match ordered_condition((code & 7u64) as USize) do {
                VectorCondition.CC_eq => { true },
                VectorCondition.CC_unord => { true },
                VectorCondition.CC_neq => { true },
                VectorCondition.CC_ord => { true },
                _ => { false },
            }
        },
        _ => { false },
    }
};
class Output { text:strbuf.StrBuf, registers:names.Catalog, flavor:Flavor, valid:Bool };
func create(registers:names.Catalog, flavor:Flavor):Output {
    Output { text = strbuf.StrBuf.create(128u), registers = registers, flavor = flavor, valid = true }
};
func integer(out:Output, value:U64) { numbers.write_signed(out.text, value); };
func register(out:Output, value:USize) {
    if value == 0u or value >= out.registers.used then { out.valid = false; return; };
    if out.flavor == Flavor.Att then { out.text.push_str("%"); };
    out.text.push_str(out.registers.get(value)[..]);
};
func segment(out:Output, value:USize) {
    if value != 0u then { register(out, value); out.text.push_str(":"); };
};
func size_text(out:Output, size:MemorySize) {
    out.text.push_str(match size do {
        MemorySize.None => { "" }, MemorySize.Byte => { "byte ptr " },
        MemorySize.Word => { "word ptr " }, MemorySize.DWord => { "dword ptr " },
        MemorySize.QWord => { "qword ptr " }, MemorySize.TByte => { "tbyte ptr " },
        MemorySize.XmmWord => { "xmmword ptr " }, MemorySize.YmmWord => { "ymmword ptr " },
        MemorySize.ZmmWord => { "zmmword ptr " },
    });
};
func intel_memory(out:Output, m:op.Memory) {
    out.text.push_str("[");
    let term = m.base != 0u;
    if term then { register(out, m.base); };
    if m.index != 0u then {
        if term then { out.text.push_str(" + "); };
        if m.scale != 1u or not term then { out.text.push_usize(m.scale); out.text.push_str("*"); };
        register(out, m.index); term = true;
    };
    if m.displacement != 0u64 or not term then {
        if term then {
            if (m.displacement >> 63u64) != 0u64 then {
                out.text.push_str(" - "); numbers.write_unsigned(out.text, 0u64 - m.displacement);
            } else { out.text.push_str(" + "); numbers.write_unsigned(out.text, m.displacement); };
        } else { integer(out, m.displacement); };
    };
    out.text.push_str("]");
};
func att_memory(out:Output, m:op.Memory) {
    let has_register = m.base != 0u or m.index != 0u;
    if m.displacement != 0u64 or not has_register then { integer(out, m.displacement); };
    if not has_register then { return; };
    out.text.push_str("(");
    if m.base != 0u then { register(out, m.base); };
    if m.index != 0u then {
        out.text.push_str(","); register(out, m.index);
        if m.scale != 1u then { out.text.push_str(","); out.text.push_usize(m.scale); };
    };
    out.text.push_str(")");
};
func memory(out:Output, value:op.Value, size:MemorySize) {
    match value do {
        op.Value.Memory(m) => {
            if out.flavor == Flavor.Intel then { size_text(out, size); };
            segment(out, m.segment);
            if out.flavor == Flavor.Intel then { intel_memory(out, m); } else { att_memory(out, m); };
        },
        _ => { out.valid = false; },
    };
};
func destination(out:Output, value:op.Value, size:MemorySize) {
    match value do {
        op.Value.Memory(m) => {
            if out.flavor == Flavor.Intel then {
                size_text(out, size); out.text.push_str("es:"); intel_memory(out, m);
            } else {
                out.text.push_str("%es:"); att_memory(out, m);
            };
        },
        _ => { out.valid = false; },
    };
};
func component(value:op.Value, field:Component):op.Value {
    if field == Component.Whole then { return value; };
    match value do {
        op.Value.Memory(m) => {
            match field do {
                Component.Whole => { value },
                Component.Base => { op.Value.Register(m.base) },
                Component.Scale => { op.immediate(m.scale as U64) },
                Component.Index => { op.Value.Register(m.index) },
                Component.Displacement => { op.immediate(m.displacement) },
                Component.Segment => { op.Value.Register(m.segment) },
            }
        },
        _ => { value },
    }
};
func has_immediate(value:op.Value, expected:U64):Bool {
    match value do { op.Value.Immediate(bits) => { bits.bits == expected }, _ => { false } }
};
func scalar(out:Output, value:op.Value) {
    match value do {
        op.Value.Register(id) => { register(out, id); },
        op.Value.Immediate(imm) => {
            if out.flavor == Flavor.Att then { out.text.push_str("$"); };
            integer(out, imm.bits);
        },
        _ => { out.valid = false; },
    };
};
func relative(out:Output, value:op.Value) {
    match value do {
        op.Value.Immediate(address) => { out.text.push_str("0x"); numbers.write_hex(out.text, address.bits); },
        _ => { out.valid = false; },
    };
};
func unsigned_byte(out:Output, value:op.Value) {
    match value do {
        op.Value.Immediate(imm) => {
            if out.flavor == Flavor.Att then { out.text.push_str("$"); };
            numbers.write_unsigned(out.text, imm.bits & 255u64);
        },
        _ => { out.valid = false; },
    };
};
func rounding(out:Output, value:op.Value) {
    match value do {
        op.Value.Immediate(imm) => {
            match imm.bits do {
                0u64 => { out.text.push_str("{rn-sae}"); },
                1u64 => { out.text.push_str("{rd-sae}"); },
                2u64 => { out.text.push_str("{ru-sae}"); },
                3u64 => { out.text.push_str("{rz-sae}"); },
                _ => { out.valid = false; },
            };
        },
        _ => { out.valid = false; },
    };
};
func finish(out:Output):Str {
    if out.valid then { out.text.to_str() } else { Str("") }
};
func flags(out:Output, inst:model.Mc, lock:Bool, no_track:Bool, explicit_address_width:Bool) {
    let repeat = model.X86Repeat.None;
    let override = model.X86AddressOverride.None;
    let operand = model.X86OperandOverride.Natural;
    match inst.attributes do {
        model.Attributes.X86(attrs) => {
            lock = lock or attrs.locked;
            no_track = no_track or attrs.no_track;
            repeat = attrs.repeat;
            override = attrs.address_override;
            operand = attrs.operand_override;
        },
        _ => { },
    };
    let elision = repeat == model.X86Repeat.Acquire or repeat == model.X86Repeat.Release;
    if lock and not elision then { out.text.push_str("lock "); };
    if no_track then { out.text.push_str("notrack "); };
    match repeat do {
        model.X86Repeat.Equal => { out.text.push_str("rep "); },
        model.X86Repeat.NotEqual => { out.text.push_str("repne "); },
        model.X86Repeat.Acquire => { out.text.push_str("xacquire "); },
        model.X86Repeat.Release => { out.text.push_str("xrelease "); },
        model.X86Repeat.Bounds => {
            match operand do {
                model.X86OperandOverride.Word => { out.text.push_str("data16 "); },
                model.X86OperandOverride.DWord => { out.text.push_str("data32 "); },
                _ => { },
            };
            out.text.push_str("bnd ");
        },
        _ => { },
    };
    if lock and elision then { out.text.push_str("lock "); };
    if explicit_address_width or override == model.X86AddressOverride.None then { return; };
    let i = 0u;
    while i < inst.used do {
        match inst.operands[i] do {
            op.Value.Memory(m) => { if m.base != 0u or m.index != 0u then { return; }; },
            _ => { },
        };
        i = i + 1u;
    };
    if override == model.X86AddressOverride.Word then { out.text.push_str("addr16 "); }
    else { out.text.push_str("addr32 "); };
};
export { Flavor, MemorySize, Component, Comparison, Output, create, component, scalar, memory, destination,
    relative, unsigned_byte, rounding, has_immediate, comparison_suffix, symmetric_comparison, finish, flags };
