import { U64, USIZE_MAX as BAD } from "builtins";
import constant from "./constant";
import spelling from "./spelling";
import sem from "./semantics";
import sysreg from "./system_register";
import helpers from "../../gen/aarch64/helpers";
import logical from "./logical_imm";
# opnd.xs - assembly operand parsing (AArch64AsmParser.cpp port).
#
# Tokenizes one instruction line into a list of Opnd values equivalent to
# LLVM's AArch64Operand: tokens ('[' ']' '!' '{' '}' '.4s' ...), registers
# (with vector suffix info), immediates, shift/extend operands, memory
# operand groups, vector lists, condition codes, FP immediates, barriers.
# The matcher (matcher.xs) validates these against the generated
# MatchClassKind tables; conversion to MCInst happens in matcher.xs too.

import regs from "../../core/regs";
import scan from "../../core/lexical";
import strbuf from "std/strbuf";


# RegKind (RegKind enum in the .cpp).
const RK_SCALAR:USize = 0u;
const RK_NEON:USize = 1u;
const RK_SVE_DATA:USize = 2u;
const RK_SVE_PRED_COUNTER:USize = 3u;
const RK_SVE_PRED_VECTOR:USize = 4u;
const RK_MATRIX:USize = 5u;
const RK_LOOKUP:USize = 6u;

# Operand kinds (KindTy in the .cpp, plus a few fused ones).
const K_NONE:USize = 0u;
const K_TOKEN:USize = 1u;
const K_REG:USize = 2u;
const K_IMM:USize = 3u;
const K_SHIFTEDIMM:USize = 4u;
const K_IMMRANGE:USize = 5u;
const K_CONDCODE:USize = 6u;
const K_VECTORLIST:USize = 7u;
const K_VECTORINDEX:USize = 8u;
const K_SYSCR:USize = 9u;
const K_SHIFTEXTEND:USize = 10u;
const K_FPIMM:USize = 11u;
const K_BARRIER:USize = 12u;
const K_PSBHINT:USize = 13u;
const K_BTIHINT:USize = 14u;
const K_SVEPATTERN:USize = 15u;
const K_SVEVECLEN:USize = 16u;
const K_SVCR:USize = 17u;
const K_MATRIX:USize = 18u;
const K_TILELIST:USize = 19u;
const K_SYSREG:USize = 20u;
const K_PREFETCH:USize = 21u;
const K_LITERAL:USize = 22u;

# AArch64_AM shift/extend types (AArch64BaseInfo.h ShiftExtendType).
const AM_LSL:USize = 0u;
const AM_LSR:USize = 1u;
const AM_ASR:USize = 2u;
const AM_ROR:USize = 3u;
const AM_MSL:USize = 4u;
const AM_UXTB:USize = 5u;
const AM_UXTH:USize = 6u;
const AM_UXTW:USize = 7u;
const AM_UXTX:USize = 8u;
const AM_SXTB:USize = 9u;
const AM_SXTH:USize = 10u;
const AM_SXTW:USize = 11u;
const AM_SXTX:USize = 12u;

const N_AM_TYPES:USize = 13u;

func am_type_of_name(s:StrView):USize {
    if s == "lsl"[..] then { return AM_LSL; };
    if s == "lsr"[..] then { return AM_LSR; };
    if s == "asr"[..] then { return AM_ASR; };
    if s == "ror"[..] then { return AM_ROR; };
    if s == "msl"[..] then { return AM_MSL; };
    if s == "uxtb"[..] then { return AM_UXTB; };
    if s == "uxth"[..] then { return AM_UXTH; };
    if s == "uxtw"[..] then { return AM_UXTW; };
    if s == "uxtx"[..] then { return AM_UXTX; };
    if s == "sxtb"[..] then { return AM_SXTB; };
    if s == "sxth"[..] then { return AM_SXTH; };
    if s == "sxtw"[..] then { return AM_SXTW; };
    if s == "sxtx"[..] then { return AM_SXTX; };
    BAD
};

func am_is_extend(t:USize):Bool { t >= AM_UXTB and t <= AM_SXTX };
func am_is_shift(t:USize):Bool { t <= AM_MSL };

# AM encodings used in MC operands (shifter/extend immediates):
#   shifter imm: (type << 6) | (amount & 0x3f)   [getShifterImm]
#   arith extend imm: ((type - UXTB) << 3) | amount  [getArithExtendImm]
func get_shifter_imm(t:USize, amount:USize):USize { (t << 6u) | (amount & 0x3fu) };
func get_shift_type(v:USize):USize { (v >> 6u) & 7u };
func get_shift_amount(v:USize):USize { v & 0x3fu };

func get_arith_extend_imm(t:USize, amount:USize):USize {
    ((t - AM_UXTB) << 3u) | amount
};

# 32-bit extends map LSL to UXTW; 64-bit to UXTX.
func get_extend32_imm(t:USize, amount:USize):USize {
    let et = if t == AM_LSL then { AM_UXTW } else { t };
    get_arith_extend_imm(et, amount)
};

func get_extend64_imm(t:USize, amount:USize):USize {
    let et = if t == AM_LSL then { AM_UXTX } else { t };
    get_arith_extend_imm(et, amount)
};

# Condition codes (AArch64CC::CondCode order; index == enum value).
const CC_INVALID:USize = 32u;


# SVE predication patterns (SVEPREDPAT names, subset used by asm).
func svcr_of(s:StrView):USize {
    if s == "sm"[..] then { return 1u; };
    if s == "za"[..] then { return 2u; };
    if s == "smza"[..] then { return 3u; };
    BAD
};

# One parsed operand.
class Opnd {
    source_start:USize,
    source_end:USize,
    kind:USize,
    # token
    tok:Str,
    is_suffix:Bool,
    # register (with optional fused shift/extend)
    reg:USize,
    regkind:USize,
    equality:sem.RegisterEquality,
    elem_width:USize,
    shift_type:USize,
    shift_amount:USize,
    shift_explicit:Bool,
    # immediates
    imm:U64,            # 64-bit value (may hold negative patterns)
    imm_shift:USize,    # shifted-imm amount
    imm_range_last:U64,
    # vector list: first reg + count/stride, element shape
    vl_reg:USize,
    vl_count:USize,
    vl_stride:USize,
    vl_elems:USize,
    vl_width:USize,
    vl_regkind:USize,
    # vector index
    vindex:USize,
    # cond code / barrier / prefetch / psb / bti / sve pattern / svcr
    cc:USize,
    barrier:USize,
    barrier_nxs:Bool,
    psb:USize,
    bti:USize,
    svepp:USize,
    svcr:USize,
    # Exact FP immediate encoding
    fp:USize,
    fp_exact:Bool,
    fp_positive_zero:Bool,
    imm_expression:Bool,
    imm_hex:Bool,
    imm_float_value:USize,
    imm_negative:Bool,
    fp_identity:helpers.ExactFP,
    # matrix
    matrix_kind:sem.MatrixShape,
    tile_mask:USize,
    # syscr immediate c0..c15
    syscr:USize,
    system_reg:sysreg.Register,
    prefetch_hint:helpers.PrefetchHint,
};

func opnd():Opnd {
    Opnd {
        source_start = 0u, source_end = 0u,
        kind = K_NONE, tok = Str(""), is_suffix = false,
        reg = 0u, regkind = RK_SCALAR, equality = sem.RegisterEquality.Exact, elem_width = 0u,
        shift_type = BAD, shift_amount = 0u, shift_explicit = false,
        imm = 0u64, imm_shift = 0u, imm_range_last = 0u64,
        vl_reg = 0u, vl_count = 0u, vl_stride = 0u, vl_elems = 0u,
        vl_width = 0u, vl_regkind = RK_SCALAR,
        vindex = 0u,
        cc = 0u, barrier = 0u, barrier_nxs = false,
        psb = 0u, bti = 0u, svepp = 0u, svcr = 0u,
        fp = 0u, fp_exact = false, fp_positive_zero = false, imm_expression = false, imm_hex = false, imm_float_value = 0u, imm_negative = false,
        fp_identity = helpers.ExactFP.Unknown,
        matrix_kind = sem.MatrixShape.Array, tile_mask = 0u,
        syscr = 0u,
        system_reg = sysreg.Register.Unknown,
        prefetch_hint = helpers.PrefetchHint.Unknown,
    }
};

func tok_opnd(s:StrView):Opnd {
    let o = opnd();
    o.kind = K_TOKEN;
    o.tok = Str(s);
    o
};

func reg_opnd(reg:USize, regkind:USize):Opnd {
    let o = opnd();
    o.kind = K_REG;
    o.reg = reg;
    o.regkind = regkind;
    o
};

func imm_opnd(v:U64):Opnd {
    let o = opnd();
    o.kind = K_IMM;
    o.imm = v;
    o
};

# ---------------------------------------------------------------------------
# Lexer

const T_END:USize = 0u;
const T_IDENT:USize = 1u;
const T_NUM:USize = 2u;
const T_HASH:USize = 3u;
const T_LBRAC:USize = 4u;
const T_RBRAC:USize = 5u;
const T_LCURLY:USize = 6u;
const T_RCURLY:USize = 7u;
const T_COMMA:USize = 8u;
const T_EXCLAIM:USize = 9u;
const T_COLON:USize = 10u;
const T_MINUS:USize = 11u;
const T_PLUS:USize = 12u;
const T_SLASH:USize = 13u;
const T_DOT:USize = 14u;
const T_INVALID:USize = 15u;
const T_EQUAL:USize = 16u;
const T_EXPR_START:USize = 17u;

class Lex {
    src:Str,
    pos:USize,
    tkind:USize,
    tstart:USize,
    tend:USize,
    tnum:USize,
    tfp:Bool,
};

func lex_new(src:StrView):Lex {
    Lex { src = Str(src), pos = 0u, tkind = T_END, tstart = 0u, tend = 0u,
          tnum = 0u, tfp = false }
};

class SymbolSpan { offset:USize, length:USize };
enum MoveWideGroup { Unknown, G0, G1, G2, G3 };
enum MoveWideFixup { Unsigned, Signed, Unchecked, Relocatable };
class MoveWideSymbol {
    mnemonic:Str, reg:Str, group:MoveWideGroup, span:SymbolSpan,
    absolute:Bool, value:U64, fixup:MoveWideFixup,
};
union RelocationOperand { None, Symbol(SymbolSpan), Absolute(MoveWideSymbol) };
union MoveWideOperand { None, Symbol(MoveWideSymbol) };

# On a matcher failure, identify the unmatched memory or register-list delimiter.
func unmatched_delimiter(source:StrView):USize {
    let tokens = lex_new(source);
    let opens = Dsa[USize; source.len];
    let depth = 0u;
    tokens.next();
    while tokens.tkind != T_END do {
        if tokens.tkind == T_LBRAC or tokens.tkind == T_LCURLY then {
            opens[depth] = tokens.tstart;
            depth = depth + 1u;
        } else if tokens.tkind == T_RBRAC or tokens.tkind == T_RCURLY then {
            if depth == 0u then { return tokens.tstart; };
            let open = source[opens[depth - 1u]];
            if (open == 91ub) != (tokens.tkind == T_RBRAC) then { return tokens.tstart; };
            depth = depth - 1u;
        };
        tokens.next();
    };
    if depth > 0u then { return opens[depth - 1u]; };
    BAD
};

func symbol_byte(byte:UByte, directive:Bool):Bool {
    scan.is_ident_byte(byte) or byte == 46ub or byte == 36ub or
        (directive and (byte == 64ub or byte == 63ub))
};

func symbol_end(source:StrView, start:USize, directive:Bool):USize {
    let at = start;
    if at >= source.len then { return start; };
    let first = source[at];
    if first == 34ub then {
        at = at + 1u;
        let symbol = at;
        while at < source.len and source[at] != 34ub and source[at] != 10ub and source[at] != 13ub do {
            if source[at] == 92ub and at + 1u < source.len then { at = at + 1u; };
            at = at + 1u;
        };
        if at >= source.len or source[at] != 34ub or at == symbol then { return start; };
        at = at + 1u;
    } else {
        if not scan.is_alpha_byte(first) and first != 95ub and first != 46ub and first != 36ub and
            not (directive and first == 64ub) then { return start; };
        if directive and first == 46ub and at + 1u < source.len and scan.is_digit_byte(source[at + 1u]) then {
            # LLVM treats a dot and digits as a real unless an identifier
            # character other than an exponent marker follows the digits.
            at = at + 2u;
            while at < source.len and scan.is_digit_byte(source[at]) do { at = at + 1u; };
            if at >= source.len or not symbol_byte(source[at], directive) or
                scan.lower(source[at]) == 101ub then { return start; };
        } else {
            at = at + 1u;
        };
        while at < source.len and symbol_byte(source[at], directive) do { at = at + 1u; };
        if directive and at == start + 1u and (first == 46ub or first == 36ub or first == 64ub) then { return start; };
    };
    at
};

# Move-wide modifiers accepted by LLVM AArch64AsmParser::isMovWSymbolGn.
func move_wide_group(modifier:StrView):MoveWideGroup {
    if modifier == "abs_g0"[..] or modifier == "abs_g0_s"[..] or modifier == "abs_g0_nc"[..] or modifier == "prel_g0"[..] or modifier == "prel_g0_nc"[..] or
        modifier == "gottprel_g0_nc"[..] or modifier == "tprel_g0"[..] or modifier == "tprel_g0_nc"[..] or modifier == "dtprel_g0"[..] or modifier == "dtprel_g0_nc"[..] then { return MoveWideGroup.G0; };
    if modifier == "abs_g1"[..] or modifier == "abs_g1_s"[..] or modifier == "abs_g1_nc"[..] or modifier == "prel_g1"[..] or modifier == "prel_g1_nc"[..] or
        modifier == "gottprel_g1"[..] or modifier == "tprel_g1"[..] or modifier == "tprel_g1_nc"[..] or modifier == "dtprel_g1"[..] or modifier == "dtprel_g1_nc"[..] then { return MoveWideGroup.G1; };
    if modifier == "abs_g2"[..] or modifier == "abs_g2_s"[..] or modifier == "abs_g2_nc"[..] or modifier == "prel_g2"[..] or modifier == "prel_g2_nc"[..] or
        modifier == "tprel_g2"[..] or modifier == "dtprel_g2"[..] then { return MoveWideGroup.G2; };
    if modifier == "abs_g3"[..] or modifier == "prel_g3"[..] then { return MoveWideGroup.G3; };
    MoveWideGroup.Unknown
};

func absolute_move_wide(lexer:Lex, mnemonic:Str, reg:Str, group:MoveWideGroup,
        modifier:StrView, start:USize):MoveWideOperand {
    match lexer.read_constant() do {
        constant.Result.Invalid => { MoveWideOperand.None },
        constant.Result.Success(value) => {
            if lexer.tkind != T_END then { return MoveWideOperand.None; };
            let kind = MoveWideFixup.Relocatable;
            let prefix = 5u;
            let suffix = 6u;
            if modifier.len >= suffix and modifier[0u..prefix] == "abs_g"[..] then {
                kind = MoveWideFixup.Unsigned;
                if modifier[suffix..] == "_s"[..] then { kind = MoveWideFixup.Signed; };
                if modifier[suffix..] == "_nc"[..] then { kind = MoveWideFixup.Unchecked; };
            };
            MoveWideOperand.Symbol(MoveWideSymbol { mnemonic = mnemonic, reg = reg, group = group,
                span = SymbolSpan { offset = start, length = value.used }, absolute = true, value = value.value, fixup = kind })
        },
    }
};

func move_wide_symbol(source:StrView):MoveWideOperand {
    let colon = 0u;
    while colon < source.len and source[colon] != 58ub do { colon = colon + 1u; };
    if colon == source.len then { return MoveWideOperand.None; };
    let lexer = lex_new(source);
    lexer.next();
    if lexer.tkind != T_IDENT then { return MoveWideOperand.None; };
    let mnemonic = lower_str(source[lexer.tstart..lexer.tend]);
    lexer.next();
    if lexer.tkind != T_IDENT then { return MoveWideOperand.None; };
    let reg = lower_str(source[lexer.tstart..lexer.tend]);
    lexer.next();
    if lexer.tkind != T_COMMA then { return MoveWideOperand.None; };
    lexer.next();
    if lexer.tkind == T_HASH then { lexer.next(); };
    if lexer.tkind != T_COLON then { return MoveWideOperand.None; };
    lexer.next();
    if lexer.tkind != T_IDENT then { return MoveWideOperand.None; };
    let modifier = lower_str(source[lexer.tstart..lexer.tend]);
    let group = move_wide_group(modifier[..]);
    if group == MoveWideGroup.Unknown then { return MoveWideOperand.None; };
    lexer.next();
    if lexer.tkind != T_COLON then { return MoveWideOperand.None; };
    lexer.next();
    let start = lexer.tstart;
    let end = symbol_end(source, start, false);
    if end == start then { return absolute_move_wide(lexer, mnemonic, reg, group, modifier[..], start); };
    lexer.pos = end;
    lexer.next();
    if lexer.tkind == T_PLUS or lexer.tkind == T_MINUS then {
        let addendStart = lexer.tstart;
        match lexer.read_constant() do {
            constant.Result.Invalid => { return MoveWideOperand.None; },
            constant.Result.Success(addend) => { end = addendStart + addend.used; },
        };
    };
    if lexer.tkind != T_END then { return MoveWideOperand.None; };
    MoveWideOperand.Symbol(MoveWideSymbol { mnemonic = mnemonic, reg = reg, group = group,
        span = SymbolSpan { offset = start, length = end - start }, absolute = false, value = 0u64, fixup = MoveWideFixup.Relocatable })
};

func skip_directive_space(source:StrView, start:USize):USize {
    let at = start;
    while at < source.len do {
        let byte = source[at];
        if byte == 32ub or byte == 9ub then {
            at = at + 1u;
        } else if byte == 47ub and at + 1u < source.len and source[at + 1u] == 42ub then {
            at = at + 2u;
            while at + 1u < source.len and (source[at] != 42ub or source[at + 1u] != 47ub) do {
                at = at + 1u;
            };
            if at + 1u >= source.len then { return BAD; };
            at = at + 2u;
        } else {
            break;
        };
    };
    at
};

func directive_tail(source:StrView, start:USize):Bool {
    let at = skip_directive_space(source, start);
    if at < source.len and source[at] == 59ub then {
        at = skip_directive_space(source, at + 1u);
    };
    if at == BAD then { return false; };
    let tail = lex_new(source[at..]);
    tail.next();
    tail.tkind == T_END
};

func directive_symbol(source:StrView, name:StrView):RelocationOperand {
    let begin = skip_directive_space(source, 0u);
    if begin == BAD or name.len >= source.len - begin then { return RelocationOperand.None; };
    let end = begin + name.len;
    let i = 0u;
    while i < name.len do {
        if scan.lower(source[begin + i]) != name[i] then { return RelocationOperand.None; };
        i = i + 1u;
    };
    let operand_start = skip_directive_space(source, end);
    if operand_start >= source.len then { return RelocationOperand.None; };
    if operand_start == end and source[operand_start] != 34ub then { return RelocationOperand.None; };
    let at = symbol_end(source, operand_start, true);
    if at == operand_start then { return RelocationOperand.None; };
    if not directive_tail(source, at) then { return RelocationOperand.None; };
    RelocationOperand.Symbol(SymbolSpan { offset = operand_start, length = at - operand_start })
};

impl Lex {
    func text(self):Str { Str(self.src[..][self.tstart..self.tend]) };

    func next(self) {
        let s = self.src[..];
        self.tfp = false;
        while self.pos < s.len do {
            let previous = self.pos;
            while self.pos < s.len and (s[self.pos] == 32ub or s[self.pos] == 9ub or
                s[self.pos] == 10ub or s[self.pos] == 13ub) do {
                self.pos = self.pos + 1u;
            };
            if self.pos + 1u < s.len and s[self.pos] == 47ub and s[self.pos + 1u] == 47ub then {
                while self.pos < s.len and s[self.pos] != 10ub do { self.pos = self.pos + 1u; };
            };
            if self.pos == previous then { break; };
        };
        self.tstart = self.pos;
        if self.pos >= s.len then {
            self.tkind = T_END;
            self.tend = self.pos;
            return;
        };
        let b = s[self.pos];
        if b == 40ub or b == 126ub then {
            self.pos = self.pos + 1u;
            self.tend = self.pos;
            self.tkind = T_EXPR_START;
            return;
        };
        if b == 61ub then {
            self.pos = self.pos + 1u;
            self.tend = self.pos;
            self.tkind = T_EQUAL;
            return;
        };
        if scan.is_alpha_byte(b) or b == 95ub or b == 36ub then {
            self.tkind = T_IDENT;
            while self.pos < s.len do {
                let c = s[self.pos];
                if scan.is_ident_byte(c) or c == 46ub or c == 36ub then {
                    self.pos = self.pos + 1u;
                } else { break; };
            };
            self.tend = self.pos;
            return;
        };
        if scan.is_digit_byte(b) or (b == 46ub and self.pos + 1u < s.len and
                scan.is_digit_byte(s[self.pos + 1u])) then {
            self.tkind = T_NUM;
            if b == 48ub and self.pos + 2u < s.len and
               (s[self.pos + 1u] == 98ub or s[self.pos + 1u] == 66ub) and scan.is_digit_byte(s[self.pos + 2u]) then {
                self.pos = self.pos + 2u;
                let start = self.pos;
                while self.pos < s.len and (s[self.pos] == 48ub or s[self.pos] == 49ub) do {
                    self.pos = self.pos + 1u;
                };
                self.tend = self.pos;
                self.integer(s[start..self.pos], 2u);
                return;
            };
            if b == 48ub and self.pos + 1u < s.len and
               (s[self.pos + 1u] == 120ub or s[self.pos + 1u] == 88ub) then {
                self.pos = self.pos + 2u;
                let d = self.pos;
                while self.pos < s.len do {
                    let c = s[self.pos];
                    let ok = (c >= 48ub and c <= 57ub) or (c >= 97ub and c <= 102ub) or (c >= 65ub and c <= 70ub);
                    if not ok then { break; };
                    self.pos = self.pos + 1u;
                };
                self.tend = self.pos;
                self.integer(s[d..self.pos], 16u);
                return;
            };
            while self.pos < s.len and scan.is_digit_byte(s[self.pos]) do {
                self.pos = self.pos + 1u;
            };
            if self.pos < s.len and s[self.pos] == 46ub then {
                self.tfp = true;
                self.pos = self.pos + 1u;
                while self.pos < s.len and scan.is_digit_byte(s[self.pos]) do {
                    self.pos = self.pos + 1u;
                };
            };
            if self.pos < s.len and (s[self.pos] == 101ub or s[self.pos] == 69ub) then {
                self.tfp = true;
                self.pos = self.pos + 1u;
                if self.pos < s.len and (s[self.pos] == 43ub or s[self.pos] == 45ub) then {
                    self.pos = self.pos + 1u;
                };
                let exponent = self.pos;
                while self.pos < s.len and scan.is_digit_byte(s[self.pos]) do {
                    self.pos = self.pos + 1u;
                };
                if exponent == self.pos then { self.tkind = T_INVALID; };
            };
            if self.tfp then {
                self.tend = self.pos;
                self.tnum = 0u;
                return;
            };
            self.tend = self.pos;
            self.integer(s[self.tstart..self.tend], 10u);
            return;
        };
        self.pos = self.pos + 1u;
        self.tend = self.pos;
        if b == 35ub then { self.tkind = T_HASH; } else {
        if b == 91ub then { self.tkind = T_LBRAC; } else {
        if b == 93ub then { self.tkind = T_RBRAC; } else {
        if b == 123ub then { self.tkind = T_LCURLY; } else {
        if b == 125ub then { self.tkind = T_RCURLY; } else {
        if b == 44ub then { self.tkind = T_COMMA; } else {
        if b == 33ub then { self.tkind = T_EXCLAIM; } else {
        if b == 58ub then { self.tkind = T_COLON; } else {
        if b == 45ub then { self.tkind = T_MINUS; } else {
        if b == 43ub then { self.tkind = T_PLUS; } else {
        if b == 47ub then { self.tkind = T_SLASH; } else {
            self.tkind = T_INVALID;
        } }}}}}}}}}};
    };
    func read_constant(self):constant.Result {
        match constant.fold(self.src, self.tstart) do {
            constant.Result.Invalid => { constant.Result.Invalid },
            constant.Result.Success(value) => {
                self.pos = self.tstart + value.used;
                self.next();
                constant.Result.Success(value)
            },
        }
    };
    func integer(self, text:StrView, radix:USize) {
        if text.len == 0u then { self.tkind = T_INVALID; return; };
        let value = 0u;
        let i = 0u;
        while i < text.len do {
            let b = text[i] as USize;
            let digit = if b <= 57u then { b - 48u } else {
                if b >= 97u then { b - 87u } else { b - 55u }
            };
            value = value * radix + digit;
            # Only the small decimal magnitude is used by FP operand binding.
            # constant.fold validates the complete U64 operand after tokenization.
            if value > 31u then { self.tnum = 32u; return; };
            i = i + 1u;
        };
        self.tnum = value;
    };
};

func scan_dec(v:StrView):USize {
    if v.len == 0u then { return BAD; };
    let out = 0u;
    let i = 0u;
    while i < v.len do {
        if not scan.is_digit_byte(v[i]) then { return BAD; };
        let digit = v[i] as USize - 48u;
        if out > (BAD - digit) / 10u then { return BAD; };
        out = out * 10u + digit;
        i = i + 1u;
    };
    out
};

func lower_str(s:StrView):Str {
    let out = Dsa[UByte; s.len];
    let i = 0u;
    while i < s.len do {
        out[i] = scan.lower(s[i]);
        i = i + 1u;
    };
    Str(out[..])
};

func starts_with(v:StrView, pre:StrView):Bool {
    if pre.len > v.len then { return false; };
    let i = 0u;
    while i < pre.len do {
        if v[i] != pre[i] then { return false; };
        i = i + 1u;
    };
    true
};

# ---------------------------------------------------------------------------
# Register matching

class RInfo {
    r:regs.Regs,
    lookup:Callable[StrView,USize],
    fp:USize,
    lr:USize,
    xzr:USize,
    wzr:USize,
};





impl RInfo {
    func rn_lookup(self, name:StrView):USize { self.lookup(name) };

    # matchRegisterNameAlias: name (already lowercase) + wanted kind
    func match_reg(self, name:StrView, kind:USize):USize {
        if name.len == 0u then { return BAD; };
        let c0 = name[0];
        if kind == RK_SVE_PRED_COUNTER then {
            if not starts_with(name, "pn") then { return BAD; };
            return self.pn(scan_dec(name[2..name.len]));
        };
        if c0 == 118ub and kind == RK_NEON then {
            let n = scan_dec(name[1..name.len]);
            if name.len > 1u then { return self.qn(n); };
            return BAD;
        };
        if c0 == 122ub then {
            if kind == RK_LOOKUP then { return self.rn_lookup(name); };
            if kind == RK_SVE_DATA then { return self.rn_lookup(name); };
            if starts_with(name, "za") and kind == RK_MATRIX then { return self.rn_lookup(name); };
            return BAD;
        };
        if c0 == 112ub and kind == RK_SVE_PRED_VECTOR then {
            return self.rn_lookup(name);
        };
        if c0 == 122ub or c0 == 112ub then { return BAD; };
        if name == "zt0"[..] and kind == RK_LOOKUP then {
            return self.rn_lookup(name);
        };
        let reg = self.rn_lookup(name);
        if reg != BAD then {
            if kind == RK_SCALAR then { return reg; } else { return BAD; };
        };
        if kind != RK_SCALAR then { return BAD; };
        if name == "fp"[..] then { return self.fp; };
        if name == "lr"[..] then { return self.lr; };
        if name == "x31"[..] then { return self.xzr; };
        if name == "w31"[..] then { return self.wzr; };
        BAD
    };

    func pn(self, value:USize):USize {
        if value >= 16u then { return BAD; };
        let base = self.rn_lookup("p0"[..]);
        if base == BAD then { return BAD; };
        base + value
    };
    func qn(self, n:USize):USize {
        if n > 31u then { return BAD; };
        self.r.class_reg(helpers.register_class(helpers.RegisterClass.FPR128), n)
    };
};

# parseVectorKind: ".4s" -> (elems << 8) | width; width-only forms elems=0.
func parse_vector_kind(suffix:StrView, regkind:USize):USize {
    if suffix.len == 0u then { return 0u; };
    let neon = regkind == RK_NEON;
    if suffix == ".1d"[..] and neon then { return (1u << 8u) | 64u; };
    if suffix == ".1q"[..] and neon then { return (1u << 8u) | 128u; };
    if suffix == ".2h"[..] and neon then { return (2u << 8u) | 16u; };
    if suffix == ".2s"[..] and neon then { return (2u << 8u) | 32u; };
    if suffix == ".2d"[..] and neon then { return (2u << 8u) | 64u; };
    if suffix == ".4b"[..] and neon then { return (4u << 8u) | 8u; };
    if suffix == ".4h"[..] and neon then { return (4u << 8u) | 16u; };
    if suffix == ".4s"[..] and neon then { return (4u << 8u) | 32u; };
    if suffix == ".8b"[..] and neon then { return (8u << 8u) | 8u; };
    if suffix == ".8h"[..] and neon then { return (8u << 8u) | 16u; };
    if suffix == ".16b"[..] and neon then { return (16u << 8u) | 8u; };
    if suffix == ".b"[..] then { return 8u; };
    if suffix == ".h"[..] then { return 16u; };
    if suffix == ".s"[..] then { return 32u; };
    if suffix == ".d"[..] then { return 64u; };
    if suffix == ".q"[..] and not neon then { return 128u; };
    BAD
};

func vk_elems(vk:USize):USize { vk >> 8u };
func vk_width(vk:USize):USize { vk & 0xffu };

# ---------------------------------------------------------------------------
# Operand list and parser

class OpndList {
    data:Dsa[Opnd],
    used:USize,
};

func oplist(cap:USize):OpndList {
    OpndList { data = Dsa[Opnd; cap], used = 0u }
};

impl OpndList {
    func push(self, o:Opnd) {
        if self.used >= self.data.len then {
            let next = Dsa[Opnd; self.data.len * 2u + 1u];
            let i = 0u;
            while i < self.used do { next[i] = self.data[i]; i = i + 1u; };
            self.data = next;
        } else { };
        self.data[self.used] = o;
        self.used = self.used + 1u;
    };

    func get(self, i:USize):Opnd { self.data[i] };
};

class P {
    lx:Lex,
    ri:RInfo,
    mnemonic:Str,
    ops:OpndList,
    err:Bool,
    matched_operands:USize,
    operand_start:USize,
    operand_end:USize,
    range_start:USize,
    range_end:USize,
    # Assembly address for PC-relative conversions (absolute-target contract).
    addr:U64,
};

func p_new(ri:RInfo, line:StrView):P {
    P {
        lx = lex_new(line),
        ri = ri,
        mnemonic = Str(""),
        ops = oplist(16u),
        err = false,
        matched_operands = 0u, operand_start = 0u, operand_end = 0u,
        range_start = 0u, range_end = 0u,
        addr = 0u64,
    }
};

# ParseInstruction: mnemonic split + operand loop.
func parse_line(p:P) {
    let lx = p.lx;
    lx.next();
    if lx.tkind != T_IDENT then { p.err = true; return; } else { };
    let name = lower_str(lx.text()[..]);
    let fixed = fix_branch_alias(name);
    let segs = split_dots(fixed);
    if segs.empty_suffix != BAD then {
        lx.tstart = lx.tstart + segs.empty_suffix;
        lx.tend = lx.tstart + 1u;
        p.err = true;
        return;
    };
    lx.next();
    let nseg = segs.used;
    let head = segs.get(0);
    p.ops.push(tok_opnd(head[..]));
    p.mnemonic = head;
    if (head[..] == "b"[..] or head[..] == "bc"[..]) and nseg > 1u then {
        let ccname = segs.get(1);
        let cc = (spelling.parse_condition(ccname[..]) as USize);
        if cc == CC_INVALID then { p.err = true; return; } else { };
        p.ops.push(tok_opnd("."[..]));
        let cop = opnd();
        cop.kind = K_CONDCODE;
        cop.cc = cc;
        p.ops.push(cop);
        let k = 2u;
        while k < nseg do { p.ops.push(tok_opnd(segs.suffix(k)[..])); k = k + 1u; };
    } else {
        let k = 1u;
        while k < nseg do {
            let so = tok_opnd(segs.suffix(k)[..]);
            so.is_suffix = true;
            p.ops.push(so);
            k = k + 1u;
        };
    };
    if lx.tkind == T_END then { return; } else { };
    let running = true;
    while running do {
        parse_one(p);
        if p.err then { return; };
        if lx.tkind == T_RBRAC then {
            p.ops.push(tok_opnd("]"[..]));
            lx.next();
        } else { };
        if lx.tkind == T_EXCLAIM then {
            p.ops.push(tok_opnd("!"[..]));
            lx.next();
        } else { };
        if lx.tkind == T_RCURLY then {
            p.ops.push(tok_opnd("}"[..]));
            lx.next();
        } else { };
        if lx.tkind == T_COMMA then {
            lx.next();
            if lx.tkind == T_END or lx.tkind == T_RBRAC or lx.tkind == T_RCURLY or
                lx.tkind == T_EXCLAIM or lx.tkind == T_COMMA then {
                p.err = true;
                return;
            };
        } else {
            running = false;
        };
    };
    if lx.tkind != T_END then { p.err = true; };
};


func fix_branch_alias(name:Str):Str {
    let s = name[..];
    if s.len < 3u then { return name; };
    if s[0] != 98ub then { return name; };
    let cc = (spelling.parse_condition(s[1..s.len]) as USize);
    if cc == CC_INVALID then { return name; };
    let sb = Dsa[UByte; 16u];
    sb[0] = 98ub;
    sb[1] = 46ub;
    let i = 1u;
    while i < s.len do { sb[i + 1u] = s[i]; i = i + 1u; };
    Str(sb[..s.len + 1u])
};

class Segments { source:Str, starts:regs.UList, ends:regs.UList, used:USize, empty_suffix:USize };
impl Segments {
    func get(self, i:USize):Str { Str(self.source[self.starts.get(i)..self.ends.get(i)]) };
    func suffix(self, i:USize):Str { Str(self.source[self.starts.get(i) - 1u..self.ends.get(i)]) };
};

func split_dots(name:Str):Segments {
    let out = Segments { source = name, starts = regs.ulist(8u), ends = regs.ulist(8u), used = 0u, empty_suffix = BAD };
    let s = name[..];
    let start = 0u;
    let i = 0u;
    while i <= s.len do {
        if i == s.len or s[i] == 46ub then {
            if i < s.len and (i + 1u == s.len or s[i + 1u] == 46ub) then {
                out.empty_suffix = i;
                return out;
            };
            out.starts.push(start);
            out.ends.push(i);
            out.used = out.used + 1u;
            start = i + 1u;
        } else { };
        i = i + 1u;
    };
    out
};

# parseOperand (general path). Custom table-driven parsers are approximated
# by the closed-set keyword handling below (barrier/psb/bti/sve pattern/
# syscr/svcr/fpimm), matching the MCK user classes.
func parse_one(p:P) {
    let first = p.ops.used;
    let start = p.lx.tstart;
    parse_operand(p);
    let stop = p.lx.tstart;
    while stop > start and (p.lx.src[stop - 1u] == 32ub or p.lx.src[stop - 1u] == 9ub) do { stop = stop - 1u; };
    while first < p.ops.used do {
        let operand = p.ops.get(first);
        if operand.source_end == 0u then {
            operand.source_start = start;
            operand.source_end = stop;
        };
        first = first + 1u;
    };
};

func parse_operand(p:P) {
    let lx = p.lx;
    if lx.tkind == T_END then { return; } else { };
    if lx.tkind == T_LBRAC then {
        p.ops.push(tok_opnd("["[..]));
        lx.next();
        parse_one(p);
        return;
    };
    if lx.tkind == T_LCURLY then {
        parse_vector_list(p);
        return;
    };
    if lx.tkind == T_EQUAL then {
        lx.next();
        let start = p.ops.used;
        if lx.tkind == T_HASH then { p.err = true; return; };
        parse_imm_operand(p);
        if p.err or p.ops.used != start + 1u then { p.err = true; return; };
        let literal = p.ops.get(start);
        if literal.kind != K_IMM then { p.err = true; return; };
        literal.kind = K_LITERAL;
        return;
    };
    if lx.tkind == T_IDENT then {
        let raw = lower_str(lx.text()[..]);
        lx.next();
        parse_ident_operand(p, raw[..]);
        return;
    };
    if lx.tkind == T_HASH or lx.tkind == T_NUM or lx.tkind == T_MINUS or lx.tkind == T_PLUS or lx.tkind == T_EXPR_START then {
        parse_imm_operand(p);
        return;
    };
    if lx.tkind == T_RBRAC or lx.tkind == T_EXCLAIM or lx.tkind == T_RCURLY then {
        return;
    };
    p.err = true;
};

# Identifier-position operand: cond code, register (+suffix/index/predication/
# shift-extend), or a closed-set keyword.
func parse_ident_operand(p:P, name:StrView) {
    let lx = p.lx;
    # System CR operands c0..c15. Bound accumulation before host-width
    # overflow can turn a very large decimal token into a valid CR number.
    if name.len >= 2u and name[0] == 99ub then {
        let valid = true; let n = 0u; let i = 1u;
        while i < name.len do {
            if not scan.is_digit_byte(name[i]) then { valid = false; break; };
            n = n * 10u + (name[i] as USize - 48u);
            if n > 15u then { valid = false; break; };
            i = i + 1u;
        };
        if valid then {
            let o = opnd(); o.kind = K_SYSCR; o.syscr = n;
            p.ops.push(o); return;
        };
    };
    if name == "mul"[..] and lx.tkind == T_IDENT and lower_str(lx.text()[..])[..] == "vl"[..] then {
        p.ops.push(tok_opnd("mul"[..]));
        p.ops.push(tok_opnd("vl"[..]));
        lx.next();
        return;
    };
    if name == "mul"[..] and lx.tkind == T_HASH then {
        p.ops.push(tok_opnd("mul"[..]));
        parse_imm_operand(p);
        return;
    };
    # LLVM SVE predicate-pattern spellings.
    let pp = helpers.parse_sve_pattern(name);
    if pp != helpers.SVEPattern.Unknown then {
        let o = opnd();
        o.kind = K_SVEPATTERN;
        o.svepp = pp as USize;
        p.ops.push(o);
        return;
    } else { };
    # register?
    if try_parse_register(p, name) then { return; } else { };
    # shift/extend keyword (e.g. "lsl #16" after an immediate)
    let ty = am_type_of_name(name);
    if ty != BAD then { parse_shift_amount(p, ty); return; };
    let system_reg = sysreg.parse(name);
    match system_reg do {
        sysreg.Register.Unknown => {
            if helpers.is_pstate(name) then {
                let o = opnd();
                o.kind = K_SYSREG;
                o.tok = Str(name);
                p.ops.push(o);
                return;
            };
        },
        _ => {
            let o = opnd();
            o.kind = K_SYSREG;
            o.system_reg = system_reg;
            o.tok = Str(name);
            p.ops.push(o);
            return;
        },
    };
    let hint = helpers.parse_prefetch_hint(name);
    if hint != helpers.PrefetchHint.Unknown then {
        let o = opnd();
        o.kind = K_PREFETCH;
        o.prefetch_hint = hint;
        p.ops.push(o);
        return;
    };
    p.ops.push(tok_opnd(name));
};

# An integer MC expression folds to one numeric operand. Floating forms retain
# their lexical restrictions and do not accept expression syntax.
func parse_imm_operand(p:P) {
    let lx = p.lx;
    if lx.tkind == T_HASH then { lx.next(); };
    let start = lx.tstart;
    let neg = lx.tkind == T_MINUS;
    let plus = lx.tkind == T_PLUS;
    if neg or plus then { lx.next(); };
    if lx.tkind == T_NUM and lx.tfp then {
        if plus then { p.err = true; return; };
        let o = opnd();
        o.kind = K_FPIMM;
        let units = decimal_fp_units(lx.text());
        o.fp = encode_fp_units(units, neg);
        o.fp_exact = o.fp != BAD;
        let text = lx.text();
        o.fp_positive_zero = not neg and units == 0u and scan.index_of(text[..], "."[..], 0u) < text.len;
        if not neg then { o.fp_identity = exact_float(units); };
        p.ops.push(o);
        lx.next();
        return;
    };
    let token_end = lx.tend;
    let float_integer = lx.tnum;
    let plain_integer = lx.tkind == T_NUM;
    let token = lx.text();
    let prefix = token.len > 2u and token[0u] == 48ub;
    let hex = prefix and token[1u] == 120ub;
    let non_fp_radix = prefix and (token[1u] == 88ub or token[1u] == 98ub or token[1u] == 66ub);
    match constant.fold(lx.src, start) do {
        constant.Result.Invalid => { p.err = true; },
        constant.Result.Success(folded) => {
            let value = imm_opnd(folded.value);
            let plain = plain_integer and start + folded.used == token_end;
            value.imm_expression = not plain or plus or non_fp_radix;
            value.imm_float_value = float_integer;
            value.imm_hex = plain and hex;
            value.imm_negative = plain and neg;
            lx.pos = start + folded.used;
            lx.next();
            if lx.tkind == T_COLON then {
                if not plain or neg or plus then { p.err = true; return; };
                lx.next();
                if lx.tkind != T_NUM or lx.tfp then { p.err = true; return; };
                match constant.fold(lx.src, lx.tstart) do {
                    constant.Result.Invalid => { p.err = true; return; },
                    constant.Result.Success(last) => {
                        value.kind = K_IMMRANGE;
                        value.imm_range_last = last.value;
                        lx.pos = lx.tstart + last.used;
                        lx.next();
                    },
                };
            };
            p.ops.push(value);
        },
    };
};

# Decimal text "1.5" -> 8-bit fp imm encoding (BAD if not representable).
# Canonical FP8 values are multiples of 1/128. Parse the decimal into
# scaled integer units while rejecting precision lost by that conversion.
func decimal_fp_units(text:StrView):USize {
    let first = text.len;
    let last = 0u;
    let end = 0u;
    let fractional = 0u;
    let after_dot = false;
    while end < text.len and text[end] != 101ub and text[end] != 69ub do {
        let ch = text[end];
        if ch == 46ub then { after_dot = true; }
        else {
            if after_dot then { fractional = fractional + 1u; };
            if ch != 48ub then {
                if first == text.len then { first = end; };
                last = end;
            };
        };
        end = end + 1u;
    };
    if first == text.len then { return 0u; };
    let exponent = 0;
    if end < text.len then {
        let start = end + 1u;
        let negative = text[start] == 45ub;
        if negative or text[start] == 43ub then { start = start + 1u; };
        let magnitude = scan_dec(text[start..]);
        if magnitude > text.len + 8u then { return BAD; };
        exponent = if negative then { 0 - (magnitude as ISize) } else { magnitude as ISize };
    };
    let trailing = end - last - 1u;
    if scan.index_of(text, "."[..], last + 1u) < end then { trailing = trailing - 1u; };
    let places = (fractional as ISize) - (trailing as ISize) - exponent;
    if places > 9 or places < -3 then { return BAD; };
    let significand = 0u;
    let i = first;
    while i <= last do {
        if text[i] != 46ub then {
            significand = significand * 10u + (text[i] as USize - 48u);
            if significand > 99999999u then { return BAD; };
        };
        i = i + 1u;
    };
    let scaled = significand * 128u;
    while places < 0 do {
        scaled = scaled * 10u;
        places = places + 1;
    };
    let denominator = 1u;
    while places > 0 do {
        denominator = denominator * 10u;
        places = places - 1;
    };
    if scaled % denominator != 0u then { return BAD; };
    scaled / denominator
};

func encode_fp_units(units:USize, neg:Bool):USize {
    let m = units;
    if m < 16u or m > 3968u then { return BAD; };
    let e = 0u;
    while m >= 32u do {
        if m % 2u != 0u then { return BAD; };
        m = m >> 1u;
        e = e + 1u;
    };
    let sign = if neg then { 128u } else { 0u };
    sign | ((e ^ 4u) << 4u) | (m - 16u)
};

# ---------------------------------------------------------------------------
# Register operands (with vector suffix, index, predication, shift/extend)

func try_parse_register(p:P, name:StrView):Bool {
    let dot = scan.index_of(name, "."[..], 0u);
    let head = if dot < name.len then { name[0..dot] } else { name };
    let suffix = if dot < name.len then { name[dot..name.len] } else { name[name.len..name.len] };
    # v/z/p prefixes pick their kinds; anything else tries the scalar trie
    let regkind = guess_regkind(p, head);
    if regkind == BAD then { regkind = RK_SCALAR; } else { };
    if regkind == RK_MATRIX and try_parse_matrix(p, head, suffix) then { return true; };
    let reg = p.ri.match_reg(head, regkind);
    if reg == BAD then { return false; } else { };
    let vk = parse_vector_kind(suffix, regkind);
    if vk == BAD and suffix.len > 0u then { return false; } else { };
    let lx = p.lx;
    let o = reg_opnd(reg, regkind);
    o.tok = Str(name);
    o.elem_width = vk_width(vk);
    p.ops.push(o);
    if suffix.len > 0u and regkind == RK_NEON then { p.ops.push(tok_opnd(suffix)); };
    if lx.tkind == T_LBRAC then {
        if regkind == RK_SVE_PRED_VECTOR then {
            parse_one(p);
            return true;
        } else {
            let io = parse_vector_index(p);
            if p.err then { return true; };
            p.ops.push(if regkind == RK_LOOKUP then { imm_opnd(io.vindex as U64) } else { io });
        };
    };
    # predicate /m or /z suffix
    if lx.tkind == T_SLASH then {
        if (regkind != RK_SVE_PRED_VECTOR and regkind != RK_SVE_PRED_COUNTER) or suffix.len != 0u then { p.err = true; return true; };
        lx.next();
        if lx.tkind == T_IDENT then {
            let t = lower_str(lx.text()[..]);
            lx.next();
            if t[..] == "m"[..] or t[..] == "z"[..] then {
                p.ops.push(tok_opnd("/"[..]));
                p.ops.push(tok_opnd(t[..]));
            } else {
                p.err = true;
                return true;
            };
        } else {
            p.err = true;
            return true;
        };
    } else { };
    try_parse_optional_shift_extend(p);
    true
};

func guess_regkind(p:P, head:StrView):USize {
    if head.len == 0u then { return BAD; };
    let c = head[0];
    if c == 118ub then {
        if head == "vgx2"[..] or head == "vgx4"[..] then { return BAD; };
        return RK_NEON;
    };
    if c == 122ub then {
        if starts_with(head, "zt") then { return RK_LOOKUP; };
        if starts_with(head, "za") then { return RK_MATRIX; };
        return RK_SVE_DATA;
    };
    if c == 112ub then {
        if starts_with(head, "pn") then { return RK_SVE_PRED_COUNTER; };
        return RK_SVE_PRED_VECTOR;
    };
    BAD
};

func parse_vector_index(p:P):Opnd {
    let lx = p.lx;
    let out = opnd();
    out.kind = K_VECTORINDEX;
    lx.next();
    match lx.read_constant() do {
        constant.Result.Invalid => { p.err = true; return out; },
        constant.Result.Success(value) => { if value.value > 0xffffffffu64 then { p.err = true; return out; }; out.vindex = value.value as USize; },
    };
    if lx.tkind != T_RBRAC then { p.err = true; return out; };
    lx.next();
    out
};

# tryParseOptionalShiftExtend: lsl/lsr/... [#amount] or uxtb/... [#amount]
func try_parse_optional_shift_extend(p:P) {
    let lx = p.lx;
    if lx.tkind != T_IDENT then { return; } else { };
    let t = lower_str(lx.text()[..]);
    let ty = am_type_of_name(t[..]);
    if ty == BAD then { return; } else { };
    lx.next();
    parse_shift_amount(p, ty);
};

func parse_shift_amount(p:P, ty:USize) {
    let lx = p.lx;
    let amount = 0u;
    let explicit = false;
    let hash = lx.tkind == T_HASH;
    if hash then { lx.next(); };
    if hash or lx.tkind == T_NUM then {
        let paren = lx.tkind == T_EXPR_START and lx.src[..][lx.tstart] == 40ub;
        if lx.tkind != T_NUM and not paren then { p.err = true; return; };
        match lx.read_constant() do {
            constant.Result.Invalid => { p.err = true; return; },
            constant.Result.Success(value) => { if value.value > 0xffffffffu64 then { p.err = true; return; }; amount = value.value as USize; explicit = true; },
        };
    } else {
        if am_is_shift(ty) then { p.err = true; return; };
    };
    let o = opnd();
    o.kind = K_SHIFTEXTEND;
    o.shift_type = ty;
    o.shift_amount = amount;
    o.shift_explicit = explicit;
    p.ops.push(o);
};

# { v0.4s, ... } / { v0.4s - v3.4s } / { za } / { zt0 }
# NEON/SVE lists produce a single vector-list operand (no braces tokens);
# SME '{ZA...}' groups produce '{' token + inner operands.
func parse_vector_list(p:P) {
    let lx = p.lx;
    lx.next();
    if lx.tkind == T_RCURLY then {
        push_matrix_tile_list(p, 0u);
        lx.next();
        return;
    };
    if lx.tkind == T_IDENT then {
        let t = lower_str(lx.text()[..]);
        let cursor = lx.pos;
        while cursor < lx.src.len and (lx.src[cursor] == 32ub or lx.src[cursor] == 9ub) do { cursor = cursor + 1u; };
        if t[..] == "za"[..] and cursor < lx.src.len and lx.src[cursor] == 125ub then {
            push_matrix_tile_list(p, 255u);
            lx.next(); lx.next();
            return;
        };
        if starts_with(t[..], "za") and cursor < lx.src.len and lx.src[cursor] == 91ub then {
            p.ops.push(tok_opnd("{"[..]));
            parse_one(p);
            return;
        };
        if starts_with(t[..], "za") and t[..] != "za"[..] then {
            parse_matrix_tile_list(p);
            return;
        };
        if t[..] == "za"[..] or t[..] == "zt0"[..] then {
            p.ops.push(tok_opnd("{"[..]));
            let regkind = if t[..] == "zt0"[..] then { RK_LOOKUP } else { RK_MATRIX };
            let reg = p.ri.match_reg(t[..], regkind);
            if reg == BAD then { p.err = true; return; } else { };
            p.ops.push(reg_opnd(reg, regkind));
            lx.next();
            if lx.tkind == T_LBRAC then {
                lx.next();
                parse_one(p);
                if p.err then { return; } else { };
                if lx.tkind == T_COMMA then {
                    lx.next();
                    parse_one(p);
                } else { };
                if lx.tkind == T_RBRAC then { lx.next(); } else { };
            } else { };
            if lx.tkind == T_RCURLY then {
                p.ops.push(tok_opnd("}"[..]));
                lx.next();
            } else { };
            return;
        } else { };
    } else { };
    # vector register list: single operand, braces consumed silently
    if lx.tkind != T_IDENT then { p.err = true; return; } else { };
    let first = lower_str(lx.text()[..]);
    let fv = first[..];
    let dot = scan.index_of(fv, "."[..], 0u);
    let head = Str(if dot < fv.len then { fv[0..dot] } else { fv });
    let suffix = Str(if dot < fv.len then { fv[dot..fv.len] } else { fv[fv.len..fv.len] });
    let regkind = guess_regkind(p, head[..]);
    if regkind != RK_NEON and regkind != RK_SVE_DATA and regkind != RK_SVE_PRED_VECTOR then { p.err = true; return; } else { };
    let vk = parse_vector_kind(suffix, regkind);
    if vk == BAD then { p.err = true; return; } else { };
    let reg0 = p.ri.match_reg(head, regkind);
    if reg0 == BAD then { p.err = true; return; } else { };
    lx.next();
    let o = opnd();
    o.kind = K_VECTORLIST;
    o.vl_reg = reg0;
    o.vl_regkind = regkind;
    o.vl_elems = vk_elems(vk);
    o.vl_width = vk_width(vk);
    o.vl_count = 1u;
    o.vl_stride = 1u;
    let period = if regkind == RK_SVE_PRED_VECTOR then { 16u } else { 32u };
    let previous = p.ri.r.enc.get(reg0);
    let first_reg = previous;
    if lx.tkind == T_MINUS then {
        lx.next();
        let end = vector_list_register(p, regkind, suffix[..]);
        if end == BAD then { p.err = true; return; };
        let span = (p.ri.r.enc.get(end) + period - first_reg) % period;
        o.vl_count = span + 1u;
    } else {
        while lx.tkind == T_COMMA do {
            lx.next();
            let next = vector_list_register(p, regkind, suffix[..]);
            if next == BAD or o.vl_count >= 4u then { p.err = true; return; };
            let encoding = p.ri.r.enc.get(next);
            let stride = (encoding + period - previous) % period;
            if stride == 0u then { p.err = true; return; };
            if o.vl_count == 1u then { o.vl_stride = stride; };
            if stride != o.vl_stride then { p.err = true; return; };
            o.vl_count = o.vl_count + 1u;
            previous = encoding;
        };
    };
    if lx.tkind != T_RCURLY or o.vl_count > 4u then { p.err = true; return; };
    lx.next();
    p.ops.push(o);
    if lx.tkind == T_LBRAC then {
        let elem = parse_vector_index(p);
        if p.err then { return; };
        p.ops.push(elem);
    };
};

func push_matrix_tile_list(p:P, mask:USize) {
    let o = opnd();
    o.kind = K_TILELIST;
    o.tile_mask = mask;
    p.ops.push(o);
};

func parse_matrix_tile_list(p:P) {
    let lx = p.lx;
    let width = 0u;
    let mask = 0u;
    while lx.tkind == T_IDENT do {
        let text = lower_str(lx.text()[..]);
        let dot = scan.index_of(text[..], "."[..], 0u);
        if dot <= 2u or dot >= text.len or not starts_with(text[..], "za") then {
            p.err = true; return;
        };
        let tile_id = scan_dec(text[2u..dot]);
        let element = vk_width(parse_vector_kind(text[dot..], RK_MATRIX));
        if element != 8u and element != 16u and element != 32u and element != 64u then {
            p.err = true; return;
        };
        let step = element / 8u;
        if tile_id >= step or (width != 0u and width != element) or p.ri.rn_lookup(text[..]) == BAD then {
            p.err = true; return;
        };
        width = element;
        let lane = tile_id;
        while lane < 8u do { mask = mask | (1u << lane); lane = lane + step; };
        lx.next();
        if lx.tkind != T_COMMA then { break; };
        lx.next();
        if lx.tkind != T_IDENT then { p.err = true; return; };
    };
    if lx.tkind != T_RCURLY then { p.err = true; return; };
    lx.next();
    push_matrix_tile_list(p, mask);
};

# ---------------------------------------------------------------------------
# Logical immediates (processLogicalImmediate port)

# The operand parser's 32-bit conversion preserves its existing truncation ABI.
func encode_logical_imm(imm:U64, regsize:USize):USize {
    if regsize == 32u then { imm = imm & 0xffffffffu64; };
    logical.encode(imm, regsize)
};

func vector_list_register(p:P, kind:USize, suffix:StrView):USize {
    let lx = p.lx;
    if lx.tkind != T_IDENT then { return BAD; };
    let name = lower_str(lx.text()[..]);
    let found = scan.index_of(name[..], "."[..], 0u);
    let dot = if found == BAD then { name.len } else { found };
    if dot == name.len then {
        if suffix.len != 0u then { return BAD; };
    } else {
        if name[dot..] != suffix then { return BAD; };
    };
    let reg = p.ri.match_reg(name[..dot], kind);
    if reg == BAD then { return BAD; };
    lx.next();
    reg
};

func try_parse_matrix(p:P, head:StrView, suffix:StrView):Bool {
    if not starts_with(head, "za") then { return false; };
    let qualified = suffix.len != 0u;
    let kind = parse_vector_kind(suffix, RK_MATRIX);
    if kind == BAD then { return false; };
    let matrix = sem.MatrixShape.Array;
    let end = head.len;
    if end > 2u then {
        matrix = sem.MatrixShape.Tile;
        if head[end - 1u] == 104ub or head[end - 1u] == 118ub then {
            matrix = if head[end - 1u] == 104ub then { sem.MatrixShape.Row } else { sem.MatrixShape.Column };
            end = end - 1u;
        };
        if not qualified then { return false; };
    };
    let name = Dsa[UByte; end + suffix.len];
    let i = 0u;
    while i < end do { name[i] = head[i]; i = i + 1u; };
    i = 0u;
    while i < suffix.len do { name[end + i] = suffix[i]; i = i + 1u; };
    let n = Str(name[..]);
    let reg = if matrix == sem.MatrixShape.Array then { p.ri.rn_lookup("za"[..]) }
        else { p.ri.rn_lookup(n[..]) };
    if reg == BAD then { return false; };
    let value = reg_opnd(reg, RK_MATRIX);
    value.kind = K_MATRIX;
    value.matrix_kind = matrix;
    value.elem_width = vk_width(kind);
    p.ops.push(value);
    if p.lx.tkind == T_LBRAC then { parse_one(p); };
    true
};

func exact_float(units:USize):helpers.ExactFP {
    if units == BAD then { return helpers.ExactFP.Unknown; };
    let text = strbuf.StrBuf.create(16u);
    text.push_usize(units / 128u);
    let fractional = units % 128u;
    if fractional != 0u then { text.push_byte(46ub); };
    while fractional != 0u do {
        fractional = fractional * 10u;
        text.push_byte((48u + fractional / 128u) as UByte);
        fractional = fractional % 128u;
    };
    helpers.exact_fp(text.to_str()[..])
};
