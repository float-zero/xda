import { U64 } from "builtins";
import number_format from "../../core/number_format";
import sem from "./semantics";
import spelling from "./spelling";
import helpers from "../../gen/aarch64/helpers";
import names from "../../core/names";
import printing from "../../core/printing";
# AArch64 printing helpers and generated numeric commands. No .inc parser.

import logical from "./logical_imm";

import model from "../../core/mc";


import regs from "../../core/regs";


import decode from "./decode";

import strbuf from "std/strbuf";

import itoa from "std/itoa";















































class PrintState {
    r:regs.Regs,
    feats:Dsa[UByte],
    address:U64,
    reg_names:names.Catalog,
    reg_vreg:names.Catalog,
    op_xzr:USize,
    op_x0:USize,
    op_sp:USize,
    op_wsp:USize,
    op_w0:USize,
    op_p0:USize,
};













func am_shift_value(imm:USize):USize { imm & 0x3fu };

func am_shift_type(imm:USize):USize { (imm >> 6u) & 0x7u };

func am_arith_shift_value(imm:USize):USize { imm & 0x7u };

func am_arith_extend_type(imm:USize):USize { (imm >> 3u) & 0x7u };

func decode_logical_imm(value:USize, width:USize):U64 { logical.decode(value, width) };

func fp_imm_float(imm:USize):f32 {
    let sign = if (imm >> 7u) != 0u then { -1.0 } else { 1.0 };
    let exp = ((imm >> 4u) & 7u) as ISize + 0 - 3;
    let mant = (imm & 0xfu) as f32;
    let val = (1.0 + mant / 16.0) * pow2f(exp);
    sign * val
};

func pow2f(e:ISize):f32 {
    let r = 1.0;
    let i = 0;
    if e >= 0 then {
        while i < e do { r = r * 2.0; i = i + 1; };
    } else {
        let j = 0 - e;
        while i < j do { r = r / 2.0; i = i + 1; };
    };
    r
};

func fmt_fp(b:strbuf.StrBuf, v:f32):USize {
    if v < 0.0 then { b.push_byte(45ub); v = 0.0 - v; } else { };
    let int_part = v as USize;
    b.push_usize(int_part);
    b.push_byte(46ub);
    let frac = v - int_part as f32;
    let digits = Dsa[UByte; 9u];
    let nd = 0u;
    let last_nz = 0u;
    while nd < 9u do {
        frac = frac * 10.0;
        let d = frac as USize;
        if d > 9u then { d = 9u; } else { };
        digits[nd] = (d + 48u) as UByte;
        if d != 0u then { last_nz = nd + 1u; } else { };
        frac = frac - d as f32;
        nd = nd + 1u;
    };
    let keep = if last_nz == 0u then { 1u } else { last_nz };
    let i = 0u;
    while i < keep do { b.push_byte(digits[i]); i = i + 1u; };
    0u
};

func print_reg(w:PrintState, b:strbuf.StrBuf, reg:USize) {
    let name = w.reg_names.get(reg);
    if name[..].len == 0u then { b.push_str("?"); } else { b.push_str(name[..]); };
};

func print_reg_vreg(w:PrintState, b:strbuf.StrBuf, reg:USize) {
    if reg >= w.reg_vreg.used then { print_reg(w, b, reg); return; };
    let name = w.reg_vreg.get(reg);
    if name[..].len == 0u then { print_reg(w, b, reg); } else { b.push_str(name[..]); };
};









func sext_print(v:U64, bits:USize):U64 {
    if bits == 8u then {
        if (v & 0x80u64) != 0u64 then { v | 0xffffffffffffff00u64 } else { v }
    } else {
        if bits == 16u then {
            if (v & 0x8000u64) != 0u64 then { v | 0xffffffffffff0000u64 } else { v }
        } else { v }
    }
};

func print_gpr64as32(w:PrintState, b:strbuf.StrBuf, reg:USize) {
    # Print x register as w (reg enum X0 + n -> W0 + n by class index).
    let cx = helpers.register_class(helpers.RegisterClass.GPR64);
    let cw = helpers.register_class(helpers.RegisterClass.GPR32);
    let n = w.r.encoding(reg);
    let wreg = w.r.class_reg(cw, n);
    if wreg == regs.BAD then { print_reg(w, b, reg); } else { print_reg(w, b, wreg); };
};

func valid_gpr64x8(w:PrintState, reg:USize):Bool {
    w.r.sub_count(reg) == 8u and register_has_class(w, reg, helpers.RegisterClass.GPR64x8Class)
};

func print_gpr64x8(w:PrintState, b:strbuf.StrBuf, reg:USize) {
    print_reg(w, b, w.r.sub_reg(reg, 0u));
};

func sve_reg(w:PrintState, b:strbuf.StrBuf, reg:USize, kind:USize) {
    print_reg(w, b, reg);
    if kind != 0u then {
        b.push_byte(46ub);
        b.push_byte(kind as UByte);
    } else { };
};

func print_shifter(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize) {
    let val = (mi.val(op) as USize);
    let ty = am_shift_type(val);
    let amount = am_shift_value(val);
    if ty == 0u and amount == 0u then { return; } else { };
    b.push_str(", ");
    b.push_str(spelling.shift(ty).name());
    b.push_str(" #");
    b.push_usize(amount);
};

func print_arith_extend(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize) {
    let val = (mi.val(op) as USize);
    let ext = am_arith_extend_type(val);
    let shift = am_arith_shift_value(val);
    if ext == 2u or ext == 3u then {
        let dest = (mi.val(0u) as USize);
        let src1 = (mi.val(1u) as USize);
        let sp_case = (ext == 3u and (dest == w.op_sp or src1 == w.op_sp)) or
                      (ext == 2u and (dest == w.op_wsp or src1 == w.op_wsp));
        if sp_case then {
            if shift != 0u then {
                b.push_str(", lsl #");
                b.push_usize(shift);
            } else { };
            return;
        } else { };
    } else { };
    b.push_str(", ");
    b.push_str(spelling.extend(ext).name());
    if shift != 0u then {
        b.push_str(" #");
        b.push_usize(shift);
    } else { };
};

func print_addsub_imm(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize) {
    let val = (mi.val(op) as USize) & 0xfffu;
    b.push_str("#");
    b.push_usize(val);
    let shift = am_shift_value((mi.val(op + 1u) as USize));
    if shift != 0u then {
        print_shifter(w, b, mi, op + 1u);
    } else { };
};

func exact_fpimm(b:strbuf.StrBuf, t:USize) {
    b.push_str("#");
    let pos = t >> 8u;
    if pos == 0u then { b.push_str("0.0"); } else {
    if pos == 1u then { b.push_str("0.5"); } else {
    if pos == 2u then { b.push_str("1.0"); } else { b.push_str("2.0"); }}};
};

func post_inc(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize, imm:USize) {
    if mi.is_reg(op) then {
        if (mi.val(op) as USize) == w.op_xzr then {
            b.push_str("#");
            b.push_usize(imm);
        } else {
            print_reg(w, b, mi.reg(op));
        };
    } else { };
};

func imm8_opt_lsl(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize, t:USize) {
    let imm = (mi.val(op) as USize);
    let shift = (mi.val(op + 1u) as USize);
    let val = imm & 0xffu;
    b.push_str("#");
    number_format.write_unsigned(b, val as U64);
    if shift != 0u then {
        b.push_str(", lsl #");
        b.push_usize(shift);
    } else { };
};

func pred_as_counter(w:PrintState, b:strbuf.StrBuf, reg:USize, size:USize) {
    let cp = helpers.register_class(helpers.RegisterClass.PPR);
    let n = w.r.encoding(reg);
    b.push_str("pn");
    b.push_usize(n);
    if size == 8u then { b.push_str(".b"); } else {
    if size == 16u then { b.push_str(".h"); } else {
    if size == 32u then { b.push_str(".s"); } else {
    if size == 64u then { b.push_str(".d"); } else { }}}};
};

func mem_extend(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize, kind:USize, width:USize) {
    let sign = (mi.val(op) as USize) != 0u;
    let do_shift = (mi.val(op + 1u) as USize) != 0u;
    mem_extend_impl(b, sign, do_shift, width, kind);
};

func mem_extend_impl(b:strbuf.StrBuf, sign:Bool, do_shift:Bool, width:USize, kind:USize) {
    let is_lsl = not sign and kind == 120u;
    if is_lsl then {
        b.push_str("lsl");
    } else {
        if sign then { b.push_byte(115ub); } else { b.push_byte(117ub); };
        b.push_str("xt");
        b.push_byte(kind as UByte);
    };
    if do_shift or is_lsl then {
        b.push_str(" #");
        b.push_usize(log2(width / 8u));
    } else { };
};

func log2(v:USize):USize {
    let r = 0u;
    let x = v;
    while x > 1u do { x = x >> 1u; r = r + 1u; };
    r
};

func reg_shift_extend(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize, t:USize) {
    print_reg(w, b, mi.reg(op));
    let suffix = t & 0xffu;
    if suffix == 115u or suffix == 100u then {
        b.push_byte(46ub);
        b.push_byte(suffix as UByte);
    } else { };
    let sign = (t >> 24u) != 0u;
    let width = (t >> 16u) & 0xffu;
    let kind = (t >> 8u) & 0xffu;
    let do_shift = width != 8u;
    if sign or do_shift or kind == 119u then {
        b.push_str(", ");
        mem_extend_impl(b, sign, do_shift, width, kind);
    } else { };
};

func typed_vec_list(w:PrintState, b:strbuf.StrBuf, reg:USize, lanes:USize, kind:USize) {
    b.push_str("{ ");
    # A ZPR's V register and high half are not vector-list members.
    let zpr = helpers.register_class(helpers.RegisterClass.ZPR);
    let z = 0u;
    while z < w.r.class_size(zpr) do {
        if w.r.class_reg(zpr, z) == reg then {
            sve_reg(w, b, reg, kind);
            b.push_str(" }");
            return;
        };
        z = z + 1u;
    };
    let members = w.r.sub_count(reg);
    let count = if members > 1u then { members } else { 1u };
    let i = 0u;
    while i < count do {
        let member = if members > 1u then { w.r.sub_reg(reg, i) } else { reg };
        print_reg_vreg(w, b, member);
        b.push_byte(46ub);
        if lanes != 0u then { b.push_usize(lanes); };
        b.push_byte(kind as UByte);
        if i + 1u < count then { b.push_str(", "); };
        i = i + 1u;
    };
    b.push_str(" }");
};

func gpr_seq_pairs(w:PrintState, b:strbuf.StrBuf, reg:USize, size:USize) {
    let members = w.r.sub_count(reg);
    if members < 2u then { print_reg(w, b, reg); return; };
    let i = 0u;
    while i < members do {
        if i != 0u then { b.push_str(", "); };
        print_reg(w, b, w.r.sub_reg(reg, i));
        i = i + 1u;
    };
};

func complex_rot(b:strbuf.StrBuf, imm:USize, amt:USize, rot:USize) {
    let v = imm * amt + rot;
    b.push_str("#");
    b.push_usize(v);
};

func zpr_as_fpr(w:PrintState, b:strbuf.StrBuf, reg:USize, width:USize) {
    let kind = match width do {
        8u => { helpers.RegisterClass.FPR8 },
        16u => { helpers.RegisterClass.FPR16 },
        32u => { helpers.RegisterClass.FPR32 },
        64u => { helpers.RegisterClass.FPR64 },
        128u => { helpers.RegisterClass.FPR128 },
        _ => { b.push_str("?"); return; },
    };
    let scalar = w.r.class_reg(helpers.register_class(kind), w.r.encoding(reg));
    print_reg(w, b, scalar);
};

func prefetch(b:strbuf.StrBuf, op:USize, sve:USize) {
    let value = if sve == 1u and op == 6u then { 8u } else { op };
    let identity = if sve == 1u and op > 6u then { spelling.Prefetch.Invalid } else { spelling.prefetch(value) };
    let n = identity.to_str();
    if n[..].len > 0u then {
        b.push_str(n[..]);
    } else {
        b.push_str("#");
        b.push_usize(op);
    };
};


func sve_pattern(b:strbuf.StrBuf, pat:USize) {
    let name = helpers.sve_pattern_from_id(pat).name();
    if name.len != 0u then { b.push_str(name[..]); }
    else { b.push_str("#"); b.push_usize(pat); };
};

func sve_veclen(b:strbuf.StrBuf, v:USize) {
    if v == 0u then { b.push_str("#"); b.push_usize(0u); } else { }
};

func psb_hint(b:strbuf.StrBuf, v:USize) {
    if v == 0x11u then { b.push_str("csync"); } else {
        b.push_str("#");
        b.push_usize(v);
    };
};

func bti_hint(b:strbuf.StrBuf, v:USize) {
    let op = v ^ 32u;
    if op == 0u then { b.push_str("c"); } else {
    if op == 1u then { b.push_str("j"); } else {
    if op == 2u then { b.push_str("c"); } else {
    if op == 3u then { b.push_str("jc"); } else {
    if op == 8u then { b.push_str("d"); } else {
    if op == 9u then { b.push_str("jd"); } else {
        b.push_str("#");
        b.push_usize(op);
    }}}}}}
};

func barrier_opt(b:strbuf.StrBuf, v:USize) {
    if v == 11u then { b.push_str("ish"); } else {
    if v == 9u then { b.push_str("osh"); } else {
    if v == 10u then { b.push_str("nsh"); } else {
    if v == 12u then { b.push_str("ishst"); } else {
    if v == 8u then { b.push_str("oshst"); } else {
    if v == 13u then { b.push_str("ssbb"); } else {
    if v == 14u then { b.push_str("pssbb"); } else {
    if v == 3u then { b.push_str("full"); } else {
        b.push_str("#");
        b.push_usize(v);
    }}}}}}}}
};

func sysreg(w:PrintState, b:strbuf.StrBuf, v:USize, direction:sem.SystemDirection) {
    let named = helpers.system_register_spelling(v, direction, w.feats);
    if named != helpers.SystemRegister.Unknown then {
        b.push_str(named.name()[..]);
        return;
    };
    # Fallback: S<op0>_<op1>_C<CRn>_<CRm>_<op2> from the encoded value.
    let op0 = (v >> 14u) & 3u;
    let op1 = (v >> 11u) & 7u;
    let crn = (v >> 7u) & 15u;
    let crm = (v >> 3u) & 15u;
    let op2 = v & 7u;
    b.push_str("S");
    b.push_usize(op0);
    b.push_byte(95ub);
    b.push_usize(op1);
    b.push_str("_C");
    b.push_usize(crn);
    b.push_str("_C");
    b.push_usize(crm);
    b.push_byte(95ub);
    b.push_usize(op2);
};

func matrix_tile_list(b:strbuf.StrBuf, mask:USize) {
    b.push_byte(123ub);
    let first = true;
    let i = 0u;
    while i < 8u do {
        if (mask & (1u << i)) != 0u then {
            if not first then { b.push_str(", "); } else { first = false; };
            b.push_str("za");
            b.push_byte(104ub);
            b.push_usize(i);
        } else { };
        i = i + 1u;
    };
    b.push_byte(125ub);
};

func print_operand_m(w:PrintState, mi:model.Mc, op:USize, t:USize, b:strbuf.StrBuf) {
    if mi.is_reg(op) then {
        if t == 1u then {
            print_gpr64as32(w, b, mi.reg(op));
        } else {
            if t == 2u then {
                print_gpr64x8(w, b, mi.reg(op));
            } else {
                print_reg(w, b, mi.reg(op));
            };
        };
    } else {
        b.push_str("#");
        number_format.write_signed(b, mi.val(op));
    };
};

func imm_range_scale(b:strbuf.StrBuf, v:USize, t:USize) {
    let first = ((t >> 8u) as U64) * (v as U64);
    number_format.write_signed(b, first);
    b.push_str(":");
    number_format.write_signed(b, first + ((t & 0xffu) as U64));
};

func am_indexed_wb(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize, t:USize) {
    b.push_str("[");
    print_reg(w, b, mi.reg(op));
    b.push_str(", #");
    number_format.write_signed(b, mi.val(op + 1u) * (t as U64));
    b.push_str("]");
};


func feature_on(w:PrintState, bit:USize):Bool {
    bit < w.feats.len and w.feats[bit] != 0ub
};





# Helpers for record-derived writer programs. The generated program supplies
# exact operand positions and helper parameters.
func record_print_imm(b:strbuf.StrBuf, value:U64) {
    b.push_str("#");
    number_format.write_signed(b, value);
};

func record_print_hex(b:strbuf.StrBuf, value:U64) {
    b.push_str("#0x");
    number_format.write_hex(b, value);
};

func record_print_pc(w:PrintState, b:strbuf.StrBuf, value:U64, kind:sem.LabelKind) {
    let target = match kind do {
        sem.LabelKind.ByteOffset => { w.address + value },
        sem.LabelKind.WordOffset => { w.address + value * 4u64 },
        sem.LabelKind.PageOffset => { (w.address & (0u64 - 4096u64)) + value * 4096u64 },
        sem.LabelKind.Unsupported => { return; },
    };
    record_print_hex(b, target);
};

func record_print_prefetch(w:PrintState, b:strbuf.StrBuf, value:USize, domain:sem.PrefetchDomain) {
    let hint = helpers.prefetch_spelling(domain, value, w.feats);
    if hint == helpers.PrefetchHint.Unknown then { record_print_imm(b, value as U64); return; };
    b.push_str(hint.name()[..]);
};

func record_print_matrix_vector(w:PrintState, b:strbuf.StrBuf, reg:USize, vertical:Bool) {
    let name = w.reg_names.get(reg);
    let i = 0u;
    while i < name.len and name[i] != 46ub do { i = i + 1u; };
    b.push_str(name[..i]);
    b.push_str(if vertical then { "v"[..] } else { "h"[..] });
    b.push_str(name[i..]);
};

func record_print_imm8_lsl(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize, signed:Bool) {
    let value = mi.val(op) & 255u64;
    let shift = am_shift_value((mi.val(op + 1u) as USize));
    let bits = if signed then { sext_print(value, 8u) } else { value };
    record_print_imm(b, bits << (shift as U64));
};

func record_print_simd10(b:strbuf.StrBuf, value:USize) {
    let mask = 0u64;
    let i = 0u;
    while i < 8u do {
        if (value & (1u << i)) != 0u then { mask = mask | (255u64 << ((8u * i) as U64)); };
        i = i + 1u;
    };
    record_print_hex(b, mask);
};

func record_print_sve_logical(b:strbuf.StrBuf, encoding:USize, width:USize) {
    let value = decode_logical_imm(encoding, 64u) & ((0u64 - 1u64) >> ((64u - width) as U64));
    let s = resize_signed(value, width);
    if sext_print(s & 65535u64, 16u) == s then { record_print_imm(b, s); return; };
    if value <= 65535u64 then { record_print_imm(b, value); return; };
    record_print_hex(b, value);
};

func record_register_in_class(w:PrintState, mi:model.Mc, op:USize, id:USize):Bool {
    if not mi.is_reg(op) then { return false; };
    let reg = (mi.val(op) as USize);
    let i = 0u;
    while i < w.r.class_size(id) do {
        if w.r.class_reg(id, i) == reg then { return true; };
        i = i + 1u;
    };
    false
};

func same_elements(value:U64, width:USize):Bool {
    if width == 64u then { return true; };
    let mask = (1u64 << (width as U64)) - 1u64;
    let first = value & mask;
    let shift = width;
    while shift < 64u do {
        if ((value >> (shift as U64)) & mask) != first then { return false; };
        shift = shift + width;
    };
    true
};

func sve_copy_imm(value:U64, width:USize):Bool {
    let v = resize_signed(value, width);
    if (v & 255u64) != 0u64 then { return sext_print(v & 255u64, 8u) == v; };
    if (v & 65280u64) != 0u64 then { return sext_print(v & 65535u64, 16u) == v; };
    v == 0u64
};

func record_sve_logical_alias(mi:model.Mc, op:USize, width:USize, prefer_mask:Bool):Bool {
    if not mi.is_imm(op) then { return false; };
    let value = decode_logical_imm((mi.val(op) as USize), 64u);
    if value == 0u64 or not same_elements(value, width) then { return false; };
    if not prefer_mask then { return true; };
    if sve_copy_imm(value, 64u) then { return false; };
    if same_elements(value, 32u) and sve_copy_imm(value, 32u) then { return false; };
    if same_elements(value, 16u) and sve_copy_imm(value, 16u) then { return false; };
    if same_elements(value, 8u) and sve_copy_imm(value, 8u) then { return false; };
    true
};

func exact_fp_choice(b:strbuf.StrBuf, value:USize, zero:StrView, one:StrView) {
    b.push_str("#");
    b.push_str(if value == 0u then { zero } else { one });
};

func record_print_signed(b:strbuf.StrBuf, value:U64, width:USize) {
    record_print_imm(b, resize_signed(value, width));
};

func resize_signed(value:U64, width:USize):U64 {
    if width == 64u then { return value; };
    let low = value & ((1u64 << (width as U64)) - 1u64);
    if (low & (1u64 << ((width - 1u) as U64))) == 0u64 then { return low; };
    low | ((0u64 - 1u64) << (width as U64))
};

func record_print_fp(b:strbuf.StrBuf, value:USize) {
    b.push_str("#");
    if (value & 128u) != 0u then { b.push_byte(45ub); };
    let exp = ((value >> 4u) & 7u) ^ 4u;
    let digits = (16u + (value & 15u)) << exp;
    b.push_usize(digits / 128u);
    b.push_byte(46ub);
    let remainder = digits % 128u;
    let i = 0u;
    while i < 8u do {
        remainder = remainder * 10u;
        b.push_byte((48u + remainder / 128u) as UByte);
        remainder = remainder % 128u;
        i = i + 1u;
    };
};

func record_print_cr(b:strbuf.StrBuf, value:USize) {
    b.push_str("c");
    b.push_usize(value);
};

func record_print_cc(b:strbuf.StrBuf, value:USize) {
    b.push_str(spelling.condition(value).name());
};

func record_print_index(b:strbuf.StrBuf, value:USize) {
    b.push_usize(value);
};

func record_print_lane(b:strbuf.StrBuf, value:USize) {
    b.push_str("[");
    b.push_usize(value);
    b.push_str("]");
};

func record_print_register_pair(w:PrintState, b:strbuf.StrBuf, reg:USize) {
    print_reg(w, b, reg);
    b.push_str(", ");
    print_reg(w, b, reg);
};

func record_print_logical(b:strbuf.StrBuf, value:USize, width:USize) {
    if width == 8u or width == 16u then {
        record_print_hex(b, decode_logical_imm(value, 32u) & ((1u64 << (width as U64)) - 1u64));
    } else {
        record_print_hex(b, decode_logical_imm(value, width));
    };
};

func record_print_range(b:strbuf.StrBuf, value:U64, scale:USize, offset:USize) {
    let low = value * (scale as U64);
    number_format.write_signed(b, low);
    b.push_str(":");
    number_format.write_signed(b, low + (offset as U64));
};

func record_print_shift_extend(w:PrintState, b:strbuf.StrBuf, mi:model.Mc, op:USize,
                               sign:Bool, width:USize, kind:USize, suffix:USize) {
    sve_reg(w, b, mi.reg(op), suffix);
    let do_shift = width != 8u;
    if sign or do_shift or kind == 119u then {
        b.push_str(", ");
        mem_extend_impl(b, sign, do_shift, width, kind);
    };
};

func record_print_option(b:strbuf.StrBuf, value:USize, domain:sem.NamedDomain) {
    let name = helpers.named_operand_text(value, domain);
    if name.len == 0u then { record_print_imm(b, value as U64); }
    else { b.push_str(name[..]); };
};

func record_print_matrix_list(w:PrintState, b:strbuf.StrBuf, value:USize) {
    let class_id = helpers.register_class(helpers.RegisterClass.MPR64);
    let i = 0u;
    let first = true;
    b.push_byte(123ub);
    while i < 8u do {
        if (value & (1u << i)) != 0u then {
            if not first then { b.push_str(", "); };
            print_reg(w, b, w.r.class_reg(class_id, i));
            first = false;
        };
        i = i + 1u;
    };
    b.push_byte(125ub);
};

func register_has_class(w:PrintState, reg:USize, kind:helpers.RegisterClass):Bool {
    let ci = helpers.register_class(kind);
    let j = 0u;
    while j < w.r.class_size(ci) do {
        if w.r.class_reg(ci, j) == reg then { return true; };
        j = j + 1u;
    };
    false
};

func record_print_vector_list(w:PrintState, b:strbuf.StrBuf, reg:USize, lanes:USize, suffix:USize) {
    let count = 1u;
    if register_has_class(w, reg, helpers.RegisterClass.QQ) or
       register_has_class(w, reg, helpers.RegisterClass.DD) or
       register_has_class(w, reg, helpers.RegisterClass.ZPR2) or
       register_has_class(w, reg, helpers.RegisterClass.ZPR2Strided) or
       register_has_class(w, reg, helpers.RegisterClass.PPR2) then { count = 2u; };
    if register_has_class(w, reg, helpers.RegisterClass.QQQ) or
       register_has_class(w, reg, helpers.RegisterClass.DDD) or
       register_has_class(w, reg, helpers.RegisterClass.ZPR3) then { count = 3u; };
    if register_has_class(w, reg, helpers.RegisterClass.QQQQ) or
       register_has_class(w, reg, helpers.RegisterClass.DDDD) or
       register_has_class(w, reg, helpers.RegisterClass.ZPR4) or
       register_has_class(w, reg, helpers.RegisterClass.ZPR4Strided) then { count = 4u; };
    let first = if count == 1u then { reg } else { w.r.sub_reg(reg, 0u) };
    let sve = register_has_class(w, first, helpers.RegisterClass.ZPR) or
              register_has_class(w, first, helpers.RegisterClass.PPR);
    let strided = register_has_class(w, reg, helpers.RegisterClass.ZPR2Strided) or
                  register_has_class(w, reg, helpers.RegisterClass.ZPR4Strided);
    let last = if count == 1u then { first } else { w.r.sub_reg(reg, count - 1u) };
    let range = sve and not strided and count > 2u and w.r.enc.get(last) > w.r.enc.get(first);
    b.push_str("{ ");
    let i = 0u;
    while i < count do {
        let member = if count == 1u then { reg } else { w.r.sub_reg(reg, i) };
        if sve then { print_reg(w, b, member); } else { print_reg_vreg(w, b, member); };
        if suffix != 0u then {
            b.push_byte(46ub);
            if lanes != 0u then { b.push_usize(lanes); };
            b.push_byte(suffix as UByte);
        };
        if range and i == 0u then { b.push_str(" - "); i = count - 1u; continue; };
        i = i + 1u;
        if i < count then { b.push_str(", "); };
    };
    b.push_str(" }");
};

# AArch64InstPrinter::printInst bitfield and wide-move alias priorities.

func record_print_registers(w:PrintState, mi:model.Mc, b:strbuf.StrBuf,
                            mnemonic:StrView, src:USize, word_source:Bool) {
    b.push_str(mnemonic); b.push_str("\t");
    print_reg(w, b, mi.reg(0u));
    b.push_str(", ");
    if word_source then { print_gpr64as32(w, b, mi.reg(src)); }
    else { print_reg(w, b, mi.reg(src)); };
};

func record_any_move_zero(value:U64, width:USize):Bool {
    let shift = 0u;
    while shift < width do {
        if (value & ((0u64 - 1u64) ^ (65535u64 << (shift as U64)))) == 0u64 then { return true; };
        shift = shift + 16u;
    };
    false
};

func record_try_move(w:PrintState, mi:model.Mc, b:strbuf.StrBuf,
                     width:USize, kind:sem.MoveAliasKind):Bool {
    if not mi.is_reg(0u) or not mi.is_imm(2u) then { return false; };
    let mask = (0u64 - 1u64) >> ((64u - width) as U64);
    let value = 0u64;
    if kind == sem.MoveAliasKind.Logical then {
        let zero = if width == 64u then { w.op_xzr }
            else { w.r.class_reg(helpers.register_class(helpers.RegisterClass.GPR32), 31u) };
        if not mi.is_reg(1u) or mi.reg(1u) != zero then { return false; };
        value = decode_logical_imm((mi.val(2u) as USize), width);
        if value == 0u64 or record_any_move_zero(value, width) or
           record_any_move_zero(mask ^ value, width) then { return false; };
    } else {
        if not mi.is_imm(1u) then { return false; };
        let shift = (mi.val(2u) as USize);
        let bits = mi.val(1u);
        if bits > 65535u64 or shift >= width or shift % 16u != 0u or (bits == 0u64 and shift != 0u) then {
            return false;
        };
        value = bits << (shift as U64);
        if kind == sem.MoveAliasKind.Ones then {
            value = mask ^ value;
            if record_any_move_zero(value, width) then { return false; };
        };
    };
    b.push_str("mov\t"); print_reg(w, b, mi.reg(0u)); b.push_str(", ");
    record_print_imm(b, resize_signed(value, width));
    true
};

func record_print_system_alias(w:PrintState, mi:model.Mc, b:strbuf.StrBuf,
                               text:StrView, needs_reg:Bool):Bool {
    if needs_reg and not mi.is_reg(4u) then { return false; };
    b.push_str("\t");
    b.push_str(text);
    if needs_reg then {
        b.push_str(", ");
        print_reg(w, b, mi.reg(4u));
    };
    true
};

func record_try_range_prefetch(w:PrintState, mi:model.Mc, b:strbuf.StrBuf,
                               option:Bool, name:StrView):Bool {
    if not mi.is_imm(0u) or ((mi.val(0u) as USize) & 24u) != 24u or
        not mi.is_reg(1u) or not mi.is_reg(2u) or
        not mi.is_imm(3u) or (mi.val(3u) as USize) > 1u or
        not mi.is_imm(4u) or (mi.val(4u) as USize) > 1u then { return false; };
    let rm = (mi.val(2u) as USize);
    if not option then {
        let destination = helpers.register_class(helpers.RegisterClass.GPR64);
        let position = 0u;
        let found = false;
        while position < w.r.class_size(destination) do {
            let candidate = w.r.class_reg(destination, position);
            if w.r.enc.get(candidate) == w.r.enc.get(rm) then {
                rm = candidate;
                found = true;
                break;
            };
            position = position + 1u;
        };
        if not found then { return false; };
    };
    let code = ((mi.val(3u) as USize) << 5u) | (if option then { 16u } else { 0u }) |
        ((mi.val(4u) as USize) << 3u) | ((mi.val(0u) as USize) & 7u);
    b.push_str("\t");
    b.push_str(name);
    b.push_str(" ");
    record_print_prefetch(w, b, code, sem.PrefetchDomain.Range);
    b.push_str(", ");
    print_reg(w, b, rm);
    b.push_str(", [");
    print_reg(w, b, mi.reg(1u));
    b.push_str("]");
    true
};

func record_print_paired_system_alias(w:PrintState, mi:model.Mc, b:strbuf.StrBuf,
                                      text:StrView):Bool {
    if not mi.is_reg(4u) then { return false; };
    let reg = (mi.val(4u) as USize);
    if reg != w.op_xzr and w.r.sub_count(reg) != 2u then { return false; };
    b.push_str("\t");
    b.push_str(text);
    b.push_str(", ");
    if reg == w.op_xzr then { record_print_register_pair(w, b, reg); }
    else { gpr_seq_pairs(w, b, reg, 64u); };
    true
};

func record_bitfield_case(w:PrintState, mi:model.Mc, width:USize,
                          kind:sem.BitfieldAliasKind, clear_alias:Bool):sem.BitfieldPrintCase {
    let insert = kind == sem.BitfieldAliasKind.Insert;
    let source = if insert then { 2u } else { 1u };
    let rotate = source + 1u;
    if not mi.is_reg(0u) or not mi.is_reg(source) or not mi.is_imm(rotate) or
       not mi.is_imm(rotate + 1u) then { return sem.BitfieldPrintCase.None; };
    let r = (mi.val(rotate) as USize);
    let s = (mi.val(rotate + 1u) as USize);
    if r >= width or s >= width then { return sem.BitfieldPrintCase.None; };
    let sign = kind == sem.BitfieldAliasKind.Signed;
    if not insert and r == 0u then {
        if s == 7u and (sign or width == 32u) then { return sem.BitfieldPrintCase.ExtendByte; };
        if s == 15u and (sign or width == 32u) then { return sem.BitfieldPrintCase.ExtendHalf; };
        if s == 31u and sign and width == 64u then { return sem.BitfieldPrintCase.ExtendWord; };
    };
    if insert then {
        let zero = if width == 64u then { w.op_xzr }
            else { w.r.class_reg(helpers.register_class(helpers.RegisterClass.GPR32), 31u) };
        if clear_alias and (mi.val(source) as USize) == zero and (r == 0u or s < r) then {
            return sem.BitfieldPrintCase.Clear;
        };
        if s < r then { return sem.BitfieldPrintCase.Insert; };
    } else {
        if not sign and s != width - 1u and s + 1u == r then { return sem.BitfieldPrintCase.LeftShift; };
        if s == width - 1u then { return sem.BitfieldPrintCase.RightShift; };
        if s < r then { return sem.BitfieldPrintCase.Insert; };
    };
    sem.BitfieldPrintCase.Extract
};

func record_print_bitfield(w:PrintState, mi:model.Mc, b:strbuf.StrBuf, mnemonic:StrView,
                          width:USize, kind:sem.BitfieldAliasKind, selected:sem.BitfieldPrintCase):Bool {
    if selected == sem.BitfieldPrintCase.None then { return false; };
    let source = if kind == sem.BitfieldAliasKind.Insert then { 2u } else { 1u };
    let r = (mi.val(source + 1u) as USize);
    let s = (mi.val(source + 2u) as USize);
    if selected == sem.BitfieldPrintCase.ExtendByte or selected == sem.BitfieldPrintCase.ExtendHalf or
       selected == sem.BitfieldPrintCase.ExtendWord then {
        record_print_registers(w, mi, b, mnemonic, source, true);
        return true;
    };
    let lsb = r;
    let size = 0u;
    if selected == sem.BitfieldPrintCase.Clear then {
        b.push_str(mnemonic);
        b.push_str("\t");
        print_reg(w, b, mi.reg(0u));
    } else { record_print_registers(w, mi, b, mnemonic, source, false); };
    if selected == sem.BitfieldPrintCase.Insert or selected == sem.BitfieldPrintCase.Clear then {
        lsb = (width - r) % width;
        size = s + 1u;
    };
    if selected == sem.BitfieldPrintCase.Extract then { size = s - r + 1u; };
    if selected == sem.BitfieldPrintCase.LeftShift then { lsb = width - 1u - s; };
    b.push_str(", ");
    record_print_imm(b, lsb as U64);
    if size != 0u then {
        b.push_str(", ");
        record_print_imm(b, size as U64);
    };
    true
};
