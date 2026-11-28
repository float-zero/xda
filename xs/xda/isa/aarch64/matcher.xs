import { U64, USIZE_MAX as BAD } from "builtins";
import exec from "../../core/exec";
import sem from "./semantics";
import sysreg from "./system_register";
import helpers from "../../gen/aarch64/helpers";
import model from "../../core/mc";
# matcher.xs - MatchInstructionImpl engine (AsmMatcher .inc driven).
#
# equal_range over MatchTable0/1 by mnemonic, per-entry validation of the
# 14 formal operand classes against parsed operands (validateOperandClass
# port over mck_pred predicates + register-class subclass checks), then
# conversion of the operand vector into an MCInst by interpreting the
# ConversionTable micro-ops (add*Operands dispatch).

import decode from "./decode";
import regs from "../../core/regs";
import opnd from "./opnd";


# Diagnostic codes (MCTargetAsmParser + AArch64 enum).
const MATCH_SUCCESS:USize = 4u;
const MATCH_INVALID_OPERAND:USize = 0u;
const MATCH_MNEMONIC_FAIL:USize = 3u;
const MATCH_MISSING_FEATURE:USize = 2u;
const MATCH_INVALID_TIED:USize = 1u;

class MatchEnvironment { r:regs.Regs, features:Dsa[UByte] };





# Optional operands: subclass of OptionalMatchClass (id 1).

# mck kind type accessors


# token class matching: exact text then subclass acceptance

# --- validateOperandClass -----------------------------------------------------

# Typed predicate dispatch (mck_pred holds the stable 1-based LLVM helper ID).
# Returns MATCH_SUCCESS, MATCH_INVALID_OPERAND, or a near-miss diag.


# Executes the closed predicate union lowered by the custom backend.

func validate_predicate(m:MatchEnvironment, o:opnd.Opnd, predicate:sem.Predicate, nd:USize):USize {
    match predicate do {
        sem.Predicate.Imm => {
        if o.kind == opnd.K_IMM then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.ImmInRange(bounds) => {
        let lo = bounds.low;
        let hi = bounds.high;
        if o.kind == opnd.K_IMM and in_range(o.imm, lo, hi) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.AddSubImm => {
        let shifted = shifted_value(o, 12u);
        return predicate_result(shifted.valid and shifted.value <= 4095u64, nd);
            },
        sem.Predicate.AddSubImmNeg => {
        let shifted = shifted_value(o, 12u);
        return predicate_result(shifted.valid and is_neg_addsub(shifted.value), nd);
            },
        sem.Predicate.AdrLabel => {
        if o.kind == opnd.K_IMM then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.CondCode => {
        if o.kind == opnd.K_CONDCODE then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.FPImm => {
        return predicate_result(o.kind == opnd.K_FPIMM and o.fp_exact and o.fp <= 255u, nd);
            },
        sem.Predicate.Barrier => {
        if o.kind == opnd.K_BARRIER then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.PSBHint => {
        if o.kind == opnd.K_PSBHINT then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.BTIHint => {
        if o.kind == opnd.K_BTIHINT then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.SysCR => {
        if o.kind == opnd.K_SYSCR then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.SystemRegister(direction) => {
            if o.kind != opnd.K_SYSREG then { return no_or_near(nd); };
            match sysreg.encoding(o.system_reg, direction, m.features) do {
                sem.SystemEncoding.Value(_) => { return MATCH_SUCCESS; },
                sem.SystemEncoding.Invalid => { return no_or_near(nd); },
            };
        },
        sem.Predicate.SVCR => {
        if o.kind == opnd.K_SVCR then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.SVEPattern => {
        if o.kind == opnd.K_SVEPATTERN or (o.kind == opnd.K_IMM and o.imm < 32u64) then {
            return MATCH_SUCCESS;
        };
        return no_or_near(nd);
            },
        sem.Predicate.SVEPredicateVector(width, class_id) => {
        if o.kind == opnd.K_REG and o.regkind == opnd.RK_SVE_PRED_VECTOR and
            o.elem_width == width and reg_in_class_id(m, o.reg, class_id) then {
            return MATCH_SUCCESS;
        };
        return no_or_near(nd);
            },
        sem.Predicate.SignedScaledImmediate(width, scale) => {
        if o.kind == opnd.K_IMM then {
            let raw = o.imm;
            let absolute = if raw >> 63u64 != 0u64 then { 0u64 - raw } else { raw };
            if exec.remainder(absolute, scale as U64) == 0u64 then {
                let scaled = if raw >> 63u64 != 0u64 then { 0u64 - absolute / (scale as U64) } else { absolute / (scale as U64) };
                if fits_signed(scaled, width) then { return MATCH_SUCCESS; };
            };
        };
        return no_or_near(nd);
            },
        sem.Predicate.Shifter => {
        if o.kind == opnd.K_SHIFTEXTEND and opnd.am_is_shift(o.shift_type) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.Extend => {
        if o.kind == opnd.K_SHIFTEXTEND and opnd.am_is_extend(o.shift_type) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.ArithmeticExtend(bank) => {
            if o.kind != opnd.K_SHIFTEXTEND or o.shift_amount > 4u then { return no_or_near(nd); };
            let ty = o.shift_type;
            let x = ty == opnd.AM_UXTX or ty == opnd.AM_SXTX or ty == opnd.AM_LSL;
            let w = opnd.am_is_extend(ty) and not x;
            return predicate_result(match bank do {
                sem.ArithmeticExtendKind.Any => { w or x },
                sem.ArithmeticExtendKind.WSource => { w },
                sem.ArithmeticExtendKind.XSource => { x },
            }, nd);
        },
        sem.Predicate.Reg => {
        if o.kind == opnd.K_REG then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.UImm12Offset(parameter) => {
            return predicate_result(o.kind == opnd.K_IMM and scaled_unsigned(o.imm, 12u, parameter), nd);
        },
        sem.Predicate.BranchTarget => {
        if o.kind == opnd.K_IMM then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.LogicalImm64 => {
        if o.kind == opnd.K_IMM and opnd.encode_logical_imm(o.imm, 64u) != BAD then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.LogicalImm32 => {
        if o.kind == opnd.K_IMM and opnd.encode_logical_imm(o.imm, 32u) != BAD then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.MOVZMovAlias => {
        # <RegWidth, Shift>
        if o.kind == opnd.K_IMM then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.MOVNMovAlias => {
        if o.kind == opnd.K_IMM then { return MATCH_SUCCESS; } else { return no_or_near(nd); };
            },
        sem.Predicate.MoveWideAlias(rule) => {
            return predicate_result(o.kind == opnd.K_IMM and move_wide_alias(o.imm, rule), nd);
        },
        sem.Predicate.GPR64as32 => {
        if o.kind == opnd.K_REG and o.regkind == opnd.RK_SCALAR then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.VectorIndex(bounds) => {
        # <lo, hi>
        let lo = bounds.low;
        let hi = bounds.high;
        if o.kind == opnd.K_VECTORINDEX and (o.vindex as U64) >= lo and (o.vindex as U64) <= hi then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.NeonVectorReg => {
        if o.kind == opnd.K_REG and o.regkind == opnd.RK_NEON then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.NeonVectorRegLo(fpr128_lo, fpr64_lo) => {
        # LLVM isNeonVectorRegLo: neon register in FPR128_lo or FPR64_lo
        # (v0-v15/d0-d15); the class ids come from the generated reg bank.
        if o.kind == opnd.K_REG and o.regkind == opnd.RK_NEON and
           (reg_in_class_id(m, o.reg, fpr128_lo) or reg_in_class_id(m, o.reg, fpr64_lo)) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.TypedVectorList(shape) => {
        # <RegKind::X, count, elems, width>
        if o.kind == opnd.K_VECTORLIST then {
            if o.vl_count == shape.count and o.vl_elems == shape.elements and o.vl_width == shape.width then { return MATCH_SUCCESS; } else { };
        } else { };
        return no_or_near(nd);
            },
        sem.Predicate.GPR64WithShiftExtend(class_id) => {
        # <RC, shift>: register in RC (amount checks deferred)
        if o.kind == opnd.K_REG and reg_in_class(m, o, class_id) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.GPR64(class_id) => {
        if o.kind == opnd.K_REG and reg_in_class(m, o, class_id) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.FPRasZPR(class_id) => {
        if o.kind == opnd.K_REG and reg_in_class(m, o, class_id) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.ArithmeticShifter(parameter) => {
        let width = parameter;
        let kind = o.shift_type;
        let valid = kind == opnd.AM_LSL or kind == opnd.AM_LSR or kind == opnd.AM_ASR;
        if o.kind == opnd.K_SHIFTEXTEND and valid and o.shift_amount < width then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.LogicalShifter(parameter) => {
        let width = parameter;
        let kind = o.shift_type;
        let valid = kind == opnd.AM_LSL or kind == opnd.AM_LSR or kind == opnd.AM_ASR or kind == opnd.AM_ROR;
        if o.kind == opnd.K_SHIFTEXTEND and valid and o.shift_amount < width then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.MovImm32Shifter => {
        if o.kind == opnd.K_SHIFTEXTEND and o.shift_type == opnd.AM_LSL and
           (o.shift_amount == 0u or o.shift_amount == 16u) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.MovImm64Shifter => {
        if o.kind == opnd.K_SHIFTEXTEND and o.shift_type == opnd.AM_LSL and
           (o.shift_amount == 0u or o.shift_amount == 16u or
            o.shift_amount == 32u or o.shift_amount == 48u) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.Prefetch => {
        if o.kind == opnd.K_IMM and o.imm <= 31u64 then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.SImm9OffsetFB(parameter) => {
            return predicate_result(o.kind == opnd.K_IMM and simm_in(o.imm, 256u64) and
                not scaled_unsigned(o.imm, 12u, parameter / 8u), nd);
        },
        sem.Predicate.SImm7Offset(parameter) => {
        let scale = parameter;
        if o.kind == opnd.K_IMM and simm_scaled_in(o.imm, 64u64, scale as U64) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.SImm9Offset => {
        if o.kind == opnd.K_IMM and simm_in(o.imm, 256u64) then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.GPR64sp0 => {
        if o.kind == opnd.K_REG and o.regkind == opnd.RK_SCALAR then {
            return MATCH_SUCCESS;
        } else { return no_or_near(nd); };
            },
        sem.Predicate.RegisterRule(rule) => { return predicate_result(register_rule(m, o, rule), nd); },
        sem.Predicate.ShiftedVectorRegister(rule) => {
            return predicate_result(register_rule(m, o, rule.vector) and
                o.shift_amount == rule.amount and (o.shift_type == register_shift(rule.shift) or
                    (o.shift_type == BAD and rule.shift == sem.RegisterShift.LSL)), nd);
        },
        sem.Predicate.RelatedVectorList(rule) => { return predicate_result(vector_list_rule(m, o, rule), nd); },
        sem.Predicate.MatrixRule(rule) => {
            return predicate_result(o.kind == opnd.K_MATRIX and o.matrix_kind == rule.shape and
                o.elem_width == rule.width and reg_in_class_id(m, o.reg, rule.register_class), nd);
        },
        sem.Predicate.SignedImmediate(width) => {
            return predicate_result(o.kind == opnd.K_IMM and fits_signed(o.imm, width), nd);
        },
        sem.Predicate.UnsignedScaledImmediate(width, scale) => {
            return predicate_result(o.kind == opnd.K_IMM and scaled_unsigned(o.imm, width, scale), nd);
        },
        sem.Predicate.UnsignedScaledRange(rule) => {
            return predicate_result(o.kind == opnd.K_IMMRANGE and
                scaled_unsigned(o.imm, rule.bits, rule.scale) and o.imm_range_last == o.imm + (rule.offset as U64), nd);
        },
        sem.Predicate.LogicalImmediate(width) => {
            return predicate_result(o.kind == opnd.K_IMM and logical_immediate(o.imm, width) != BAD, nd);
        },
        sem.Predicate.SVELogicalPreferred(width) => {
            return predicate_result(o.kind == opnd.K_IMM and logical_immediate(o.imm, width) != BAD and
                not sve_immediate(o, width, true), nd);
        },
        sem.Predicate.SVECopyImmediate(width) => { return predicate_result(sve_immediate(o, width, true), nd); },
        sem.Predicate.SVEAddSubImmediate(width) => { return predicate_result(sve_immediate(o, width, false), nd); },
        sem.Predicate.MemExtend(width, word) => {
            let ty = o.shift_type;
            let kind_ok = if word then { ty == opnd.AM_UXTW or ty == opnd.AM_SXTW }
                else { ty == opnd.AM_LSL or ty == opnd.AM_SXTX };
            return predicate_result(o.kind == opnd.K_SHIFTEXTEND and kind_ok and
                (o.shift_amount == 0u or (o.shift_amount <= 4u and (8u << o.shift_amount) == width)), nd);
        },
        sem.Predicate.LogicalVectorShift(max) => {
            return predicate_result(o.kind == opnd.K_SHIFTEXTEND and o.shift_type == opnd.AM_LSL and
                o.shift_amount <= max and o.shift_amount % 8u == 0u, nd);
        },
        sem.Predicate.MoveVectorShift => {
            return predicate_result(o.kind == opnd.K_SHIFTEXTEND and o.shift_type == opnd.AM_MSL and
                (o.shift_amount == 8u or o.shift_amount == 16u), nd);
        },
        sem.Predicate.ComplexRotation(step, offset) => {
            return predicate_result(o.kind == opnd.K_IMM and o.imm < 360u64 and o.imm >= (offset as U64) and
                exec.remainder(o.imm - (offset as U64), step as U64) == 0u64, nd);
        },
        sem.Predicate.SIMDBitMask => { return predicate_result(o.kind == opnd.K_IMM and simd_mask(o.imm) != BAD, nd); },
        sem.Predicate.ExactRegister(reg) => { return predicate_result(o.kind == opnd.K_REG and o.reg == reg, nd); },
        sem.Predicate.VectorLengthSpecifier => {
            return predicate_result((o.kind == opnd.K_SVEVECLEN or o.kind == opnd.K_IMM) and o.imm <= 1u64, nd);
        },
        sem.Predicate.MatrixTileList => { return predicate_result(o.kind == opnd.K_TILELIST and o.tile_mask <= 255u, nd); },
        sem.Predicate.ExactFloat(pair) => {
            let id = o.fp_identity as USize;
            return predicate_result(o.kind == opnd.K_FPIMM and (id == pair.zero or id == pair.one), nd);
        },
        sem.Predicate.ProcessorState(narrow) => {
            if o.kind != opnd.K_SYSREG then { return no_or_near(nd); };
            match helpers.pstate_encoding(o.tok[..], narrow, m.features) do {
                sem.SystemEncoding.Value(_) => { return MATCH_SUCCESS; },
                sem.SystemEncoding.Invalid => { return no_or_near(nd); },
            };
        },
        sem.Predicate.Unsupported => { return MATCH_INVALID_OPERAND; },
    }; MATCH_INVALID_OPERAND
};

func no_or_near(nd:USize):USize {
    if nd != 0u then { nd } else { MATCH_INVALID_OPERAND }
};

# Register-class membership for generated operand predicates.
func reg_in_class(m:MatchEnvironment, o:opnd.Opnd, class_id:USize):Bool {
    reg_in_class_id(m, o.reg, class_id)
};

func reg_in_class_id(m:MatchEnvironment, reg:USize, class_id:USize):Bool {
    let size = m.r.class_size(class_id);
    let i = 0u;
    while i < size do {
        if m.r.class_reg(class_id, i) == reg then { return true; };
        i = i + 1u;
    };
    false
};

func is_neg_addsub(v:U64):Bool {
    # negative addsub imm: two's complement of 0..4095 (sign-extended -4096..-1)
    let neg = 0u64 - v;
    neg >= 1u64 and neg <= 4095u64
};

func in_range(v:U64, lo:U64, hi:U64):Bool {
    # values may be negative stored as two's complement; range is small
    if lo == 0u64 then { return v <= hi; };
    v >= lo and v <= hi
};

# "<a, b>" parsing at prefix length

# --- mnemonic equal_range ------------------------------------------------------

# Compares mnemonic entry i's text against `name` (generated enum display).
# Returns 0 (equal), 1 (entry < name) or MAX (entry > name), dictionary
# order over bytes then length.

# --- MatchInstructionImpl ------------------------------------------------------

# Matches operand vector against MatchTable0 (variant 0) or 1.
# Returns MATCH_* code; fills `mi` on success.


# Parsed-operand equality for tie checks (AArch64AsmParser::areEqualRegs):
# vector lists compare count/start/stride; scalars compare register ids;
# anything else is not equal.
func tied_equal(a:opnd.Opnd, b:opnd.Opnd):Bool {
    if a.kind == opnd.K_VECTORLIST then {
        if b.kind != opnd.K_VECTORLIST then { return false; } else { };
        a.vl_count == b.vl_count and a.vl_reg == b.vl_reg and a.vl_stride == b.vl_stride
    } else {
        if a.kind != opnd.K_REG then { return false; } else { };
        if b.kind != opnd.K_REG then { return false; } else { };
        a.reg == b.reg
    }
};

# Every CVT_Tied cell whose two parsed source indices differ requires the
# parsed operands to be syntactically identical registers. Out-of-range or
# unbound signatures fail closed (the candidate is rejected upstream by
# convert, this only guards the walk itself).

# --- PC-relative conversions (absolute-target contract) -------------------------

# v interpreted as a two's-complement value of `width` bits.
func fits_signed(v:U64, width:USize):Bool {
    let half = 1u64 << ((width - 1u) as U64);
    v < half or v >= 0u64 - half
};

func sext_to(v:U64, width:USize):U64 {
    let half = 1u64 << ((width - 1u) as U64);
    if v & half != 0u64 then { v | (0u64 - half) } else { v }
};

# B/BL/B.cond/TBZ/... : target - pc, word-scaled, signed `width`-bit field.
func branch_word_target(p:opnd.P, o:opnd.Opnd, mi:model.Mc, width:USize):Bool {
    if o.kind != opnd.K_IMM then { return false; } else { };
    let off = o.imm - p.addr;
    if off & 3u64 != 0u64 then { return false; } else { };
    if not fits_signed(off, width + 2u) then { return false; } else { };
    let imm = sext_to(off >> 2u64, width);
    mi.push_imm((imm) as U64);
    true
};

# --- convertToMCInst (ConversionTable micro-ops) --------------------------------



# Operand conversion dispatch over generated typed helper operations.

func render_operand(m:MatchEnvironment, p:opnd.P, conversion:sem.Conversion, o:opnd.Opnd, mi:model.Mc):Bool {
    match conversion do {
        sem.Conversion.SysCROperands => {
        if o.kind != opnd.K_SYSCR or o.syscr > 15u then { return false; } else { };
        mi.push_imm((o.syscr) as U64);
        return true;
            },
        sem.Conversion.SystemRegister(direction) => {
            if o.kind != opnd.K_SYSREG then { return false; };
            match sysreg.encoding(o.system_reg, direction, m.features) do {
                sem.SystemEncoding.Value(value) => { mi.push_imm((value) as U64); return true; },
                sem.SystemEncoding.Invalid => { return false; },
            };
        },
        sem.Conversion.RegOperands => {
        if o.kind == opnd.K_REG then { mi.push_reg(o.reg); } else { return false; };
        return true;
            },
        sem.Conversion.VectorReg64Operands => {
        # v-register: MC operand is the register itself
        if o.kind == opnd.K_REG then { mi.push_reg(o.reg); } else { return false; };
        return true;
            },
        sem.Conversion.ImmOperands => {
        if o.kind == opnd.K_IMM or o.kind == opnd.K_SVEVECLEN then { mi.push_imm((o.imm) as U64); return true; };
        if o.kind == opnd.K_SVEPATTERN then { mi.push_imm((o.svepp) as U64); return true; };
        return false;
            },
        sem.Conversion.ImmScaledOperands(scale) => {
        if o.kind != opnd.K_IMM then { return false; };
        let raw = o.imm;
        mi.push_imm((if raw >> 63u64 != 0u64 then { 0u64 - (0u64 - raw) / (scale as U64) } else { raw / (scale as U64) }) as U64);
        return true;
            },
        sem.Conversion.ImmScaledRangeOperands(parameter) => {
        let scale = parameter;
        if o.kind == opnd.K_IMMRANGE and scale != 0u then { mi.push_imm((o.imm / (scale as U64)) as U64); }
        else { return false; };
        return true;
            },
        sem.Conversion.CondCodeOperands => {
        if o.kind == opnd.K_CONDCODE then { mi.push_imm((o.cc) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.BarrierOperands => {
        if o.kind == opnd.K_BARRIER then { mi.push_imm((o.barrier) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.FPImmOperands => {
        if o.kind == opnd.K_FPIMM and o.fp_exact and o.fp <= 255u then { mi.push_imm((o.fp) as U64); }
        else { return false; };
        return true;
            },
        sem.Conversion.PSBHintOperands => {
        if o.kind == opnd.K_PSBHINT then { mi.push_imm((o.psb) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.BTIHintOperands => {
        if o.kind == opnd.K_BTIHINT then { mi.push_imm((o.bti) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.SVCROperands => {
        if o.kind == opnd.K_SVCR then { mi.push_imm((o.svcr) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.PrefetchOperands => {
        if o.kind == opnd.K_IMM then { mi.push_imm((o.imm) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.VectorIndexOperands => {
        if o.kind == opnd.K_VECTORINDEX then { mi.push_imm((o.vindex) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.BranchTarget26Operands(width) => {
        return branch_word_target(p, o, mi, width);
            },
        sem.Conversion.BranchTarget14Operands(width) => {
        return branch_word_target(p, o, mi, width);
            },
        sem.Conversion.PCRelLabel19Operands(width) => {
        return branch_word_target(p, o, mi, width);
            },
        sem.Conversion.UImm12OffsetOperands(parameter) => {
        let scale = parameter;
        if o.kind == opnd.K_IMM then { mi.push_imm((o.imm / (scale as U64)) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.AdrLabelOperands(width) => {
        # ADR: target - pc, signed byte offset (addAdrLabelOperands).
        if o.kind != opnd.K_IMM then { return false; } else { };
        let off = o.imm - p.addr;
        if not fits_signed(off, width) then { return false; } else { };
        mi.push_imm((off) as U64);
        return true;
            },
        sem.Conversion.AdrpLabelOperands(width) => {
        # The absolute target denotes a page. The instruction PC may be inside one.
        if o.kind != opnd.K_IMM then { return false; } else { };
        if (o.imm & 4095u64) != 0u64 then { return false; };
        let raw = o.imm - (p.addr & (0u64 - 4096u64));
        if not fits_signed(raw, width + 12u) then { return false; } else { };
        let pages = sext_to(raw >> 12u64, width);
        mi.push_imm((pages) as U64);
        return true;
            },
        sem.Conversion.ShifterOperands => {
        if o.kind == opnd.K_SHIFTEXTEND then {
            mi.push_imm((opnd.get_shifter_imm(o.shift_type, o.shift_amount)) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.ExtendOperands => {
        if o.kind == opnd.K_SHIFTEXTEND then {
            mi.push_imm((opnd.get_extend32_imm(o.shift_type, o.shift_amount)) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.Extend64Operands => {
        if o.kind == opnd.K_SHIFTEXTEND then {
            mi.push_imm((opnd.get_extend64_imm(o.shift_type, o.shift_amount)) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.MemExtendOperands => {
        # sign/zero + do-shift pair from the extend operand
        if o.kind == opnd.K_SHIFTEXTEND then {
            let sxt = if o.shift_type >= opnd.AM_SXTB then { 1u } else { 0u };
            mi.push_imm((sxt) as U64);
            mi.push_imm((if o.shift_amount != 0u then { 1u } else { 0u }) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.VectorListOperands => {
        # one MC operand per register in the list
        if o.kind == opnd.K_VECTORLIST then {
            let n = o.vl_count;
            let reg0 = o.vl_reg;
            let i = 0u;
            while i < n do {
                mi.push_reg(reg0 + i);
                i = i + 1u;
            };
        } else { return false; };
        return true;
            },
        sem.Conversion.StridedVectorListOperands => {
        if o.kind == opnd.K_VECTORLIST then {
            let n = o.vl_count;
            let reg0 = o.vl_reg;
            let i = 0u;
            while i < n do {
                mi.push_reg(reg0 + i * o.vl_stride);
                i = i + 1u;
            };
        } else { return false; };
        return true;
            },
        sem.Conversion.MOVZMovAliasOperands(parameter) => {
        let shift = parameter;
        if o.kind == opnd.K_IMM then {
            mi.push_imm(((o.imm >> (shift as U64)) & 0xffffu64) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.MOVNMovAliasOperands(parameter) => {
        let shift = parameter;
        if o.kind == opnd.K_IMM then {
            mi.push_imm((((~o.imm) >> (shift as U64)) & 0xffffu64) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.ImmWithOptionalShiftOperands => {
        # two MC operands: imm + shifter (lsl #0 default; explicit shifts
        # come through separate shifter operands elsewhere)
        if o.kind == opnd.K_IMM then { mi.push_imm((o.imm) as U64); } else { return false; };
        mi.push_imm((0u) as U64);
        return true;
            },
        sem.Conversion.ShiftedImmediateOperands(rule) => {
            let shifted = shifted_value(o, rule.width);
            if not shifted.valid then { return false; };
            mi.push_imm((if rule.negate then { 0u64 - shifted.value } else { shifted.value }) as U64);
            mi.push_imm((shifted.shift) as U64);
            return true;
        },
        sem.Conversion.LogicalImmOperands64 => {
        if o.kind == opnd.K_IMM then {
            mi.push_imm((opnd.encode_logical_imm(o.imm, 64u)) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.LogicalImmOperands32 => {
        if o.kind == opnd.K_IMM then {
            mi.push_imm((opnd.encode_logical_imm(o.imm & 0xffffffffu64, 32u)) as U64);
        } else { return false; };
        return true;
            },
        sem.Conversion.ImmNegWithOptionalShiftOperands => {
        if o.kind == opnd.K_IMM then { mi.push_imm((0u64 - o.imm) as U64); } else { return false; };
        return true;
            },
        sem.Conversion.MOVZMovAliasOperandsNoOp => { return false; },
        sem.Conversion.LogicalImmediateOperands(width, invert) => {
            if o.kind != opnd.K_IMM then { return false; };
            let value = if invert then { (0u64 - 1u64) ^ o.imm } else { o.imm };
            let bits = logical_immediate(if invert and width < 64u then { value & ((1u64 << (width as U64)) - 1u64) } else { value }, width);
            if bits == BAD then { return false; };
            mi.push_imm((bits) as U64);
            return true;
        },
        sem.Conversion.MappedRegisterOperands(rule) => {
            if o.kind != opnd.K_REG or not reg_in_class_id(m, o.reg, rule.source) then { return false; };
            let id = m.r.class_reg(rule.destination, m.r.enc.get(o.reg));
            if id == BAD then { return false; };
            mi.push_reg(id); return true;
        },
        sem.Conversion.VectorTupleOperands(class_id) => { return vector_tuple(m, mi, o, class_id); },
        sem.Conversion.MatrixOperand => {
            if o.kind != opnd.K_MATRIX then { return false; };
            mi.push_reg(o.reg); return true;
        },
        sem.Conversion.MatrixTileListOperand => {
            if o.kind != opnd.K_TILELIST or o.tile_mask > 255u then { return false; };
            mi.push_imm((o.tile_mask) as U64); return true;
        },
        sem.Conversion.ComplexRotationOperands(step, offset) => {
            if o.kind != opnd.K_IMM or o.imm < (offset as U64) or o.imm >= 360u64 or exec.remainder(o.imm - (offset as U64), step as U64) != 0u64 then {
                return false;
            };
            mi.push_imm(((o.imm - (offset as U64)) / (step as U64)) as U64); return true;
        },
        sem.Conversion.SIMDBitMaskOperand => {
            if o.kind != opnd.K_IMM then { return false; };
            let value = simd_mask(o.imm);
            if value == BAD then { return false; };
            mi.push_imm((value) as U64); return true;
        },
        sem.Conversion.MemExtendExplicitZero => {
            if o.kind != opnd.K_SHIFTEXTEND then { return false; };
            mi.push_imm((if o.shift_type == opnd.AM_SXTW or o.shift_type == opnd.AM_SXTX then { 1u } else { 0u }) as U64);
            mi.push_imm((if o.shift_explicit then { 1u } else { 0u }) as U64);
            return true;
        },
        sem.Conversion.ExactFloatOperand(pair) => {
            if o.kind != opnd.K_FPIMM then { return false; };
            let id = o.fp_identity as USize;
            if id != pair.zero and id != pair.one then { return false; };
            mi.push_imm((if id == pair.zero then { 0u } else { 1u }) as U64);
            return true;
        },
        sem.Conversion.ProcessorStateOperand(narrow) => {
            if o.kind != opnd.K_SYSREG then { return false; };
            match helpers.pstate_encoding(o.tok[..], narrow, m.features) do {
                sem.SystemEncoding.Value(bits) => { mi.push_imm((bits) as U64); return true; },
                sem.SystemEncoding.Invalid => { return false; },
            };
        },
        sem.Conversion.Unsupported => { return false; },
    };
    true
};

# Signed immediate range helpers: v in [-bound, bound-1] (two's complement).
func simm_in(v:U64, bound:U64):Bool {
    if v <= bound - 1u64 then { return true; };
    let neg = 0u64 - v;
    neg >= 1u64 and neg <= bound
};

func simm_scaled_in(v:U64, bound:U64, scale:U64):Bool {
    if v <= (bound - 1u64) * scale then { return true; };
    let neg = 0u64 - v;
    neg >= 1u64 and neg <= bound * scale
};

func predicate_result(found:Bool, near:USize):USize {
    if found then { MATCH_SUCCESS } else { no_or_near(near) }
};

func register_syntax(kind:sem.RegisterSyntax):USize {
    match kind do {
        sem.RegisterSyntax.Scalar => { opnd.RK_SCALAR },
        sem.RegisterSyntax.Neon => { opnd.RK_NEON },
        sem.RegisterSyntax.SVEData => { opnd.RK_SVE_DATA },
        sem.RegisterSyntax.SVEPredicate => { opnd.RK_SVE_PRED_VECTOR },
        sem.RegisterSyntax.SVECounter => { opnd.RK_SVE_PRED_COUNTER },
    }
};

func register_shift(kind:sem.RegisterShift):USize {
    match kind do {
        sem.RegisterShift.LSL => { opnd.AM_LSL },
        sem.RegisterShift.UXTW => { opnd.AM_UXTW },
        sem.RegisterShift.SXTW => { opnd.AM_SXTW },
    }
};

func register_rule(m:MatchEnvironment, o:opnd.Opnd, rule:sem.RegisterRule):Bool {
    o.kind == opnd.K_REG and o.regkind == register_syntax(rule.syntax) and
        o.elem_width == rule.width and reg_in_class_id(m, o.reg, rule.register_class)
};

func vector_list_rule(m:MatchEnvironment, o:opnd.Opnd, rule:sem.ListRule):Bool {
    if o.kind != opnd.K_VECTORLIST or o.vl_count != rule.count or
        o.vl_regkind != register_syntax(rule.syntax) or o.vl_elems != rule.elements then { return false; };
    if rule.constraint == sem.ListConstraint.ImplicitType then { return true; };
    if o.vl_width != rule.width or o.vl_stride != rule.stride then { return false; };
    let base = m.r.enc.get(o.vl_reg);
    if rule.constraint == sem.ListConstraint.Aligned then { return base % rule.count == 0u; };
    if rule.constraint == sem.ListConstraint.Strided then { return base % 16u < rule.stride; };
    true
};

func vector_tuple(m:MatchEnvironment, mi:model.Mc, o:opnd.Opnd, class_id:USize):Bool {
    if o.kind != opnd.K_VECTORLIST then { return false; };
    let start = m.r.enc.get(o.vl_reg);
    let i = 0u;
    while i < m.r.class_size(class_id) do {
        let tuple = m.r.class_reg(class_id, i);
        if o.vl_count == 1u then {
            if m.r.enc.get(tuple) == start then { mi.push_reg(tuple); return true; };
        } else {
            if m.r.sub_count(tuple) >= o.vl_count and
                m.r.enc.get(m.r.sub_reg(tuple, 0u)) == start then {
                let part = 1u;
                let matches = true;
                let period = if o.vl_regkind == opnd.RK_SVE_PRED_VECTOR then { 16u } else { 32u };
                while part < o.vl_count do {
                    let required = (start + part * o.vl_stride) % period;
                    if m.r.enc.get(m.r.sub_reg(tuple, part)) != required then { matches = false; break; };
                    part = part + 1u;
                };
                if matches then { mi.push_reg(tuple); return true; };
            };
        };
        i = i + 1u;
    };
    false
};

func scaled_unsigned(value:U64, width:USize, scale:USize):Bool {
    width < 64u and scale != 0u and exec.remainder(value, scale as U64) == 0u64 and value / (scale as U64) < (1u64 << (width as U64))
};

func sign_resize(value:U64, width:USize):U64 {
    if width == 64u then { return value; };
    let mask = (1u64 << (width as U64)) - 1u64;
    let bits = value & mask;
    if (bits & (1u64 << ((width - 1u) as U64))) == 0u64 then { return bits; };
    bits | ((0u64 - 1u64) ^ mask)
};

func logical_immediate(value:U64, width:USize):USize {
    if width == 64u then { return opnd.encode_logical_imm(value, 64u); };
    let mask = (1u64 << (width as U64)) - 1u64;
    let bits = value & mask;
    # LLVM accepts a logical mask written with either all-zero or all-one upper bits.
    let upper = (0u64 - 1u64) ^ mask;
    if (value & upper) != 0u64 and (value & upper) != upper then { return BAD; };
    let storage = bits;
    let size = width;
    while size < 32u do { storage = storage | (storage << (size as U64)); size = size * 2u; };
    opnd.encode_logical_imm(storage, 32u)
};

func sve_immediate(o:opnd.Opnd, width:USize, copy:Bool):Bool {
    let shifted = shifted_value(o, 8u);
    if not shifted.valid or (width == 8u and shifted.shift != 0u) then { return false; };
    let value = shifted.value << (shifted.shift as U64);
    if not copy then {
        if shifted.shift != 0u and shifted.value != sign_resize(shifted.value, 8u) and
            shifted.value > 255u64 then { return false; };
        return value <= 255u64 or (width > 8u and value <= 65280u64 and (value & 255u64) == 0u64);
    };
    # LLVM AArch64_AM::isSVECpyImm allows uniform bits outside the element,
    # then compares the signed element with the sign-extended encoded byte.
    let outside_mask = (0u64 - 1u64) ^ ((0u64 - 1u64) >> ((64u - width) as U64));
    let outside = value & outside_mask;
    if outside != 0u64 and outside != outside_mask then { return false; };
    let element = sign_resize(value, width);
    if (value & 255u64) != 0u64 then { return element == sign_resize(value, 8u); };
    if (value & 65280u64) != 0u64 then { return element == sign_resize(value, 16u); };
    value == 0u64
};

func simd_mask(value:U64):USize {
    let bits = 0u;
    let i = 0u;
    while i < 8u do {
        let byte = (value >> ((8u * i) as U64)) & 255u64;
        if byte == 255u64 then { bits = bits | (1u << i); }
        else { if byte != 0u64 then { return BAD; }; };
        i = i + 1u;
    };
    bits
};

func move_wide_alias(value:U64, rule:sem.MoveAlias):Bool {
    let mask = if rule.width == 32u then { 0xffffffffu64 } else { 0xffffffffffffffffu64 };
    let selected = 0xffffu64 << (rule.shift as U64);
    let candidate = value & mask;
    if rule.inverted then {
        let lane = 0u;
        while lane < rule.width do {
            if value & ~(0xffffu64 << (lane as U64)) == 0u64 then { return false; };
            lane = lane + 16u;
        };
        candidate = (~value) & mask;
    };
    (candidate != 0u64 or rule.shift == 0u) and (candidate & ~selected) == 0u64
};

class ShiftedValue { valid:Bool, value:U64, shift:USize };

func shifted_value(o:opnd.Opnd, width:USize):ShiftedValue {
    if o.kind == opnd.K_SHIFTEDIMM then {
        return ShiftedValue {
            valid = o.imm_shift == width or o.imm_shift == 0u,
            value = o.imm, shift = o.imm_shift
        };
    };
    if o.kind == opnd.K_IMM then {
        if o.imm != 0u64 and (o.imm & ((1u64 << (width as U64)) - 1u64)) == 0u64 then {
            let value = o.imm >> (width as U64);
            if o.imm >> 63u64 != 0u64 then { value = value | (0xffffffffffffffffu64 << ((64u - width) as U64)); };
            return ShiftedValue { valid = true, value = value, shift = width };
        };
        return ShiftedValue { valid = true, value = o.imm, shift = 0u };
    };
    ShiftedValue { valid = false, value = 0u64, shift = 0u }
};

const MATCH_LITERAL_POOL:USize = 4096u;
const MATCH_OPERAND_RANGE:USize = 4097u;
