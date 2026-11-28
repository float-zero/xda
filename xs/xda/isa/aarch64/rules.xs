import { U64, USIZE_MAX } from "builtins";
# Typed AArch64 matcher rules emitted from LLVM AsmMatcherInfo.
import sem from "./semantics";
import spelling from "./spelling";
import sysreg from "./system_register";
import names from "../../core/names";
import helpers from "../../gen/aarch64/helpers";
import model from "../../core/mc";
import regs from "../../core/regs";
import matcher from "./matcher";
import opnd from "./opnd";

class RegisterClass { contains:Callable[USize,Bool] };
class TokenClass { contains:Callable[StrView,Bool], contains_imm:Callable[U64,Bool] };
union MatchClass {
    Token(TokenClass),
    Register(RegisterClass),
    Target(sem.Predicate),
    Prefetch(sem.PrefetchDomain),
};
class Render { index:USize, count:USize, action:sem.Conversion };
class Prefetch { index:USize, domain:sem.PrefetchDomain };
class Tie { copy:Bool, source:USize, first:USize, second:USize };
union Convert { Render(Render), Tied(Tie), Register(USize), Immediate(USize), Prefetch(Prefetch) };
class Formal { criterion:USize, parser:sem.ParserRule };
class Shape { classes:Dsa[Formal], conversion:Dsa[Convert] };
class Row {
    mnemonic:USize,
    opcode:USize,
    variant:USize,
    shape:USize,
    predicate:USize,
};
class SystemAliasPair { zero_opcode:USize, register_class:USize };
union SystemAliasOperands { ImplicitZero, Scalar, Pair(SystemAliasPair) };
class SystemAliasValue {
    opcode:USize, encoding:USize, operands:SystemAliasOperands, available:Bool
};
union SystemAlias { Unknown, Invalid, Value(SystemAliasValue) };
enum BitfieldAlias { Insert, Extract, Clear, LeftShift };
class Rules {
    mnemonics:names.Catalog,
    classes:Dsa[MatchClass],
    shapes:Dsa[Shape],
    rows:Dsa[Row],
    enabled:Callable[USize,Dsa[UByte],Bool],
    mnemonic_alias:Callable[StrView,USize,Dsa[UByte],Str],
    system_alias:Callable[StrView,StrView,Dsa[UByte],SystemAlias],
    bitfield_alias:Callable[StrView,matcher.MatchEnvironment,opnd.P,model.Mc,USize],
    literal_pseudo:Callable[StrView,matcher.MatchEnvironment,opnd.P,model.Mc,USize],
    validate_inst:Callable[model.Mc,regs.Regs,Bool],
};

func compare(row_name:StrView, input:StrView):ISize {
    let i = 0u;
    while i < row_name.len and i < input.len do {
        if row_name[i] < input[i] then { return -1; };
        if row_name[i] > input[i] then { return 1; };
        i = i + 1u;
    };
    if row_name.len < input.len then { return -1; };
    if row_name.len > input.len then { return 1; };
    0
};

func valid(m:matcher.MatchEnvironment, criterion:MatchClass, operand:opnd.Opnd):Bool {
    match criterion do {
        MatchClass.Token(rule) => {
            (operand.kind == opnd.K_TOKEN and rule.contains(operand.tok[..])) or
            (operand.kind == opnd.K_IMM and rule.contains_imm(operand.imm))
        },
        MatchClass.Register(rule) => {
            let bare_matrix = operand.kind == opnd.K_MATRIX and
                operand.matrix_kind == sem.MatrixShape.Array and operand.elem_width == 0u;
            (operand.kind == opnd.K_REG or bare_matrix) and rule.contains(operand.reg)
        },
        MatchClass.Target(predicate) => {
            matcher.validate_predicate(m, operand, predicate, 0u) == matcher.MATCH_SUCCESS
        },
        MatchClass.Prefetch(domain) => {
            match prefetch_value(domain, operand) do {
                sem.PrefetchEncoding.Value(_) => { true },
                sem.PrefetchEncoding.Invalid => { false },
            }
        },
    }
};

# The predicate already failed. Check that it had the expected numeric operand kind.
func range_operand(criterion:MatchClass, operand:opnd.Opnd):Bool {
    match criterion do {
        MatchClass.Target(predicate) => {
            match predicate do {
                sem.Predicate.SVEPattern | sem.Predicate.ImmInRange(_) | sem.Predicate.SignedImmediate(_) |
                sem.Predicate.SignedScaledImmediate(_, _) | sem.Predicate.UnsignedScaledImmediate(_, _) => {
                    operand.kind == opnd.K_IMM
                },
                sem.Predicate.SVEAddSubImmediate(_) | sem.Predicate.SVECopyImmediate(_) => {
                    operand.kind == opnd.K_IMM or operand.kind == opnd.K_SHIFTEDIMM
                },
                sem.Predicate.UnsignedScaledRange(_) => { operand.kind == opnd.K_IMMRANGE },
                sem.Predicate.VectorIndex(_) => { operand.kind == opnd.K_VECTORINDEX },
                _ => { false },
            }
        },
        _ => { false },
    }
};

func prefetch_value(domain:sem.PrefetchDomain, operand:opnd.Opnd):sem.PrefetchEncoding {
    if operand.kind == opnd.K_PREFETCH then {
        return helpers.prefetch_encoding(domain, operand.prefetch_hint);
    };
    let width = helpers.prefetch_width(domain);
    if width != 0u and operand.kind == opnd.K_IMM and operand.imm < (1u64 << (width as U64)) then {
        return sem.PrefetchEncoding.Value(operand.imm as USize);
    };
    sem.PrefetchEncoding.Invalid
};

func tied_inputs(m:matcher.MatchEnvironment, bound:Dsa[opnd.Opnd], tie:Tie):Bool {
    tie.first == tie.second or (tie.first < bound.len and tie.second < bound.len and
        equal_registers(m, bound[tie.first], bound[tie.second]))
};

func convert(m:matcher.MatchEnvironment, p:opnd.P, bound:Dsa[opnd.Opnd], mi:model.Mc, conversion:Convert):Bool {
    match conversion do {
        Convert.Render(render) => {
            if render.index >= bound.len then { return false; };
            let count = mi.used;
            let operand = bound[render.index];
            if not matcher.render_operand(m, p, render.action, operand, mi) then { return false; };
            mi.used - count == render.count
        },
        Convert.Tied(tie) => {
            if not tied_inputs(m, bound, tie) then { return false; };
            if tie.copy then {
                if tie.source >= mi.used then { return false; };
                mi.push(mi.operands[tie.source]);
            };
            true
        },
        Convert.Register(reg) => { mi.push_reg(reg); true },
        Convert.Immediate(imm) => { mi.push_imm((imm) as U64); true },
        Convert.Prefetch(rule) => {
            if rule.index >= bound.len then { return false; };
            match prefetch_value(rule.domain, bound[rule.index]) do {
                sem.PrefetchEncoding.Value(value) => { mi.push_imm((value) as U64); true },
                sem.PrefetchEncoding.Invalid => { false },
            }
        },
    }
};

class Bound { value:opnd.Opnd, consumed:USize };

func bind_operand(m:matcher.MatchEnvironment, parser:sem.ParserRule, input:opnd.Opnd,
                  following:opnd.Opnd, has_next:Bool):Bound {
    let result = Bound { value = input, consumed = 1u };
    match parser do {
        sem.ParserRule.Unknown => { return Bound { value = input, consumed = 0u }; },
        sem.ParserRule.Named(domain) => { return bind_named(m, input, domain); },
        sem.ParserRule.NumericAddress => { if input.kind != opnd.K_IMM then { result.consumed = 0u; }; },
        sem.ParserRule.Floating => {
            if input.kind == opnd.K_IMM then {
                if input.imm_expression then { result.consumed = 0u; return result; };
                let value = opnd.opnd();
                value.kind = opnd.K_FPIMM;
                value.fp = USIZE_MAX;
                if input.imm_hex then {
                    if not input.imm_negative and input.imm <= 255u64 then { value.fp = input.imm as USize; };
                } else {
                    let magnitude = input.imm_float_value;
                    if magnitude <= 31u then {
                        value.fp = opnd.encode_fp_units(magnitude * 128u, input.imm_negative);
                    };
                };
                value.fp_exact = value.fp != USIZE_MAX;
                result.value = value;
            } else {
                if input.kind != opnd.K_FPIMM then { result.consumed = 0u; };
            };
        },
        sem.ParserRule.FloatingZero => { },
        sem.ParserRule.SystemRegister => {
            if input.kind != opnd.K_SYSREG then {
                if input.tok.len == 0u then { result.consumed = 0u; }
                else {
                    let register = sysreg.parse(input.tok[..]);
                    match register do {
                        sysreg.Register.Unknown => { result.consumed = 0u; },
                        _ => {
                            let value = opnd.opnd();
                            value.kind = opnd.K_SYSREG;
                            value.system_reg = register;
                            value.tok = input.tok;
                            result.value = value;
                        },
                    };
                };
            };
        },
        sem.ParserRule.SystemCR => { if input.kind != opnd.K_SYSCR then { result.consumed = 0u; }; },
        sem.ParserRule.ImmediateRange => { if input.kind != opnd.K_IMMRANGE then { result.consumed = 0u; }; },
        sem.ParserRule.MatrixRegister => { if input.kind != opnd.K_MATRIX then { result.consumed = 0u; }; },
        sem.ParserRule.MatrixList => { if input.kind != opnd.K_TILELIST then { result.consumed = 0u; }; },
        sem.ParserRule.Predicate(kind) => {
            if input.kind != opnd.K_REG or input.regkind != matcher.register_syntax(kind) then {
                result.consumed = 0u;
            };
        },
        sem.ParserRule.VectorList(kind) => {
            if input.kind != opnd.K_VECTORLIST or input.vl_regkind != matcher.register_syntax(kind) then {
                result.consumed = 0u;
            };
        },
        sem.ParserRule.Vector(options) => {
            if input.kind != opnd.K_REG or input.regkind != opnd.RK_SVE_DATA or
                (options.suffix and input.elem_width == 0u) then { result.consumed = 0u; }
            else { if options.shift and has_next and following.kind == opnd.K_SHIFTEXTEND then {
                return bind_shifted_reg(input, following);
            }; };
        },
        sem.ParserRule.ShiftedScalar => {
            if input.kind != opnd.K_REG or input.regkind != opnd.RK_SCALAR then { result.consumed = 0u; }
            else { if has_next and following.kind == opnd.K_SHIFTEXTEND then {
                return bind_shifted_reg(input, following);
            }; };
        },
        sem.ParserRule.RelatedScalar(equality) => {
            if input.kind != opnd.K_REG or input.regkind != opnd.RK_SCALAR then { result.consumed = 0u; }
            else {
                let bound = opnd.reg_opnd(input.reg, input.regkind);
                bound.equality = equality;
                result.value = bound;
            };
        },
        sem.ParserRule.ScalarAlias(rule) => {
            if input.kind == opnd.K_REG and input.regkind == opnd.RK_SCALAR and
               matcher.reg_in_class_id(m, input.reg, rule.source) then {
                let hardware = m.r.enc.get(input.reg);
                let index = 0u;
                while index < m.r.class_size(rule.destination) do {
                    let register = m.r.class_reg(rule.destination, index);
                    if m.r.enc.get(register) == hardware then {
                        result.value = opnd.reg_opnd(register, input.regkind);
                        return result;
                    };
                    index = index + 1u;
                };
                result.consumed = 0u;
            };
        },
        sem.ParserRule.Condition(inverted) => {
            if input.kind == opnd.K_TOKEN then {
                let cc = spelling.parse_condition(input.tok[..]);
                if cc == spelling.Condition.Invalid or
                    (inverted and (cc == spelling.Condition.AL or cc == spelling.Condition.NV)) then {
                    result.consumed = 0u;
                } else {
                    let value = opnd.opnd();
                    value.kind = opnd.K_CONDCODE;
                    value.cc = if inverted then { (cc as USize) ^ 1u } else { cc as USize };
                    result.value = value;
                };
            } else { if input.kind != opnd.K_CONDCODE then { result.consumed = 0u; }; };
        },
        sem.ParserRule.RegisterPair(class_id) => {
            if not has_next or input.kind != opnd.K_REG or following.kind != opnd.K_REG then {
                result.consumed = 0u;
            } else { return bind_register_tuple(m, input, following, class_id, true); };
        },
        sem.ParserRule.ZeroRegisterPair(reg) => {
            if has_next and input.kind == opnd.K_REG and following.kind == opnd.K_REG and
               input.reg == reg and following.reg == reg then { result.consumed = 2u; }
            else { result.consumed = 0u; };
        },
        sem.ParserRule.RegisterGroup(class_id) => {
            if input.kind != opnd.K_REG then { result.consumed = 0u; }
            else { return bind_register_tuple(m, input, following, class_id, false); };
        },
        sem.ParserRule.NoIndexBase => {
            if input.kind != opnd.K_REG then { result.consumed = 0u; }
            else { if has_next and following.kind == opnd.K_IMM and following.imm == 0u64 then {
                result.consumed = 2u;
            }; };
        },
        sem.ParserRule.ShiftedImmediate => {
            if has_next and following.kind == opnd.K_SHIFTEXTEND then {
                return bind_shifted_imm(input, following);
            };
        },
        sem.ParserRule.Generic => { },
    };
    result
};

func bind_shifted_reg(input:opnd.Opnd, following:opnd.Opnd):Bound {
    let value = opnd.reg_opnd(input.reg, input.regkind);
    value.elem_width = input.elem_width;
    value.shift_type = following.shift_type;
    value.shift_amount = following.shift_amount;
    value.shift_explicit = following.shift_explicit;
    Bound { value = value, consumed = 2u }
};

func bind_register_tuple(m:matcher.MatchEnvironment, first:opnd.Opnd, second:opnd.Opnd,
                         class_id:USize, pair:Bool):Bound {
    let i = 0u;
    while i < m.r.class_size(class_id) do {
        let reg = m.r.class_reg(class_id, i);
        if m.r.sub_reg(reg, 0u) == first.reg and (not pair or m.r.sub_reg(reg, 1u) == second.reg) then {
            return Bound { value = opnd.reg_opnd(reg, opnd.RK_SCALAR),
                consumed = if pair then { 2u } else { 1u } };
        };
        i = i + 1u;
    };
    Bound { value = first, consumed = 0u }
};

func is_subregister(m:matcher.MatchEnvironment, parent:USize, child:USize):Bool {
    let i = 0u;
    while i < m.r.sub_count(parent) do {
        if m.r.sub_reg(parent, i) == child then { return true; };
        i = i + 1u;
    };
    false
};

func equal_registers(m:matcher.MatchEnvironment, a:opnd.Opnd, b:opnd.Opnd):Bool {
    if a.equality == sem.RegisterEquality.Exact and b.equality == sem.RegisterEquality.Exact then {
        return matcher.tied_equal(a, b);
    };
    if a.kind != opnd.K_REG or b.kind != opnd.K_REG then { return false; };
    if a.equality == sem.RegisterEquality.SubRegister then { return is_subregister(m, a.reg, b.reg); };
    if a.equality == sem.RegisterEquality.SuperRegister then { return is_subregister(m, b.reg, a.reg); };
    if b.equality == sem.RegisterEquality.SubRegister then { return is_subregister(m, b.reg, a.reg); };
    is_subregister(m, a.reg, b.reg)
};

func bind_named(m:matcher.MatchEnvironment, input:opnd.Opnd, domain:sem.NamedDomain):Bound {
    let encoding = sem.SystemEncoding.Invalid;
    if input.kind == opnd.K_IMM then {
        if domain == sem.NamedDomain.BarrierXS then { encoding = if input.imm <= 0xffffffffu64 then { helpers.barrier_xs_imm(input.imm as USize) } else { sem.SystemEncoding.Invalid }; }
        else {
            if (domain == sem.NamedDomain.InstructionBarrier or domain == sem.NamedDomain.DataBarrier) and input.imm <= 15u64 then {
                encoding = sem.SystemEncoding.Value(input.imm as USize);
            };
            if domain == sem.NamedDomain.VectorLength and input.imm <= 1u64 then {
                encoding = sem.SystemEncoding.Value(input.imm as USize);
            };
        };
    } else {
        if input.kind == opnd.K_TOKEN then {
            encoding = helpers.named_operand(input.tok[..], domain, m.features);
        };
    };
    match encoding do {
        sem.SystemEncoding.Value(bits) => {
            let value = opnd.opnd();
            value.imm = bits as U64;
            value.kind = match domain do {
                sem.NamedDomain.BTI => { opnd.K_BTIHINT },
                sem.NamedDomain.PSB => { opnd.K_PSBHINT },
                sem.NamedDomain.SVCR => { opnd.K_SVCR },
                sem.NamedDomain.VectorLength => { opnd.K_SVEVECLEN },
                _ => { opnd.K_BARRIER },
            };
            value.barrier = bits; value.bti = bits; value.psb = bits; value.svcr = bits;
            value.barrier_nxs = domain == sem.NamedDomain.BarrierXS;
            Bound { value = value, consumed = 1u }
        },
        sem.SystemEncoding.Invalid => { Bound { value = input, consumed = 0u } },
    }
};

func bind_shifted_imm(input:opnd.Opnd, following:opnd.Opnd):Bound {
    if input.kind != opnd.K_IMM or following.shift_type != opnd.AM_LSL or not following.shift_explicit then {
        return Bound { value = input, consumed = 1u };
    };
    let value = opnd.imm_opnd(input.imm);
    value.kind = opnd.K_SHIFTEDIMM;
    value.imm_shift = following.shift_amount;
    Bound { value = value, consumed = 2u }
};

func token_matches(criterion:MatchClass, text:StrView):Bool {
    match criterion do {
        MatchClass.Token(rule) => { rule.contains(text) },
        _ => { false },
    }
};

func invalid_address(conversion:Convert, bound:Dsa[opnd.Opnd]):Bool {
    match conversion do {
        Convert.Render(render) => {
            if render.index >= bound.len or bound[render.index].kind != opnd.K_IMM then { return false; };
            match render.action do {
                sem.Conversion.BranchTarget26Operands(_) => { true },
                sem.Conversion.BranchTarget14Operands(_) => { true },
                sem.Conversion.PCRelLabel19Operands(_) => { true },
                sem.Conversion.AdrLabelOperands(_) => { true },
                sem.Conversion.AdrpLabelOperands(_) => { true },
                _ => { false },
            }
        },
        _ => { false },
    }
};

# Prefer the written operand reached after the longest matching source prefix.
func invalid_operand(p:opnd.P, input:opnd.Opnd, position:USize):USize {
    if input.source_end > input.source_start and (position > p.matched_operands or
        (position == p.matched_operands and input.source_start > p.operand_start)) then {
        p.matched_operands = position;
        p.operand_start = input.source_start;
        p.operand_end = input.source_end;
    };
    matcher.MATCH_INVALID_OPERAND
};

func match_row(table:Rules, m:matcher.MatchEnvironment, p:opnd.P, mi:model.Mc, row:Row):USize {
    let shape = table.shapes[row.shape];
    let bound = Dsa[opnd.Opnd; shape.classes.len + 1u];
    bound[0u] = p.ops.get(0u);
    let i = 0u;
    let actual = 1u;
    let range = false;
    let range_start = 0u;
    let range_end = 0u;
    while i < shape.classes.len do {
        if actual >= p.ops.used then { return matcher.MATCH_INVALID_OPERAND; };
        let formal = shape.classes[i];
        let criterion = table.classes[formal.criterion];
        let next = actual + 1u;
        let input = p.ops.get(actual);
        if token_matches(criterion, "#0"[..]) then {
            let compound = i + 1u < shape.classes.len and
                token_matches(table.classes[shape.classes[i + 1u].criterion], ".0"[..]);
            let integer_zero = match formal.parser do {
                sem.ParserRule.FloatingZero => {
                    input.kind == opnd.K_IMM and input.imm == 0u64 and not input.imm_hex and not input.imm_negative and not input.imm_expression
                },
                _ => { false },
            };
            if compound and ((input.kind == opnd.K_FPIMM and input.fp_positive_zero) or integer_zero) then {
                bound[i + 1u] = opnd.tok_opnd("#0"[..]);
                bound[i + 2u] = opnd.tok_opnd(".0"[..]);
                i = i + 2u;
                actual = next;
                continue;
            };
        };
        let following = if next < p.ops.used then { p.ops.get(next) } else { input };
        let binding = bind_operand(m, formal.parser, input, following, next < p.ops.used);
        if binding.consumed == 0u then { return invalid_operand(p, input, actual); };
        if not valid(m, criterion, binding.value) then {
            if not range_operand(criterion, binding.value) then { return invalid_operand(p, input, actual); };
            if not range then {
                range_start = input.source_start;
                range_end = input.source_end;
            };
            range = true;
        };
        if binding.value.source_end == 0u and input.source_end > input.source_start then {
            binding.value.source_start = input.source_start;
            binding.value.source_end = p.ops.get(actual + binding.consumed - 1u).source_end;
        };
        bound[i + 1u] = binding.value;
        actual = actual + binding.consumed;
        i = i + 1u;
    };
    if actual != p.ops.used then { return invalid_operand(p, p.ops.get(actual), actual); };
    mi.clear();
    if range then {
        i = 0u;
        while i < shape.conversion.len do {
            match shape.conversion[i] do {
                Convert.Tied(tie) => {
                    if not tied_inputs(m, bound, tie) then {
                        if tie.second < bound.len then { return invalid_operand(p, bound[tie.second], actual); };
                        return matcher.MATCH_INVALID_OPERAND;
                    };
                },
                _ => { },
            };
            i = i + 1u;
        };
        p.range_start = range_start;
        p.range_end = range_end;
        return matcher.MATCH_OPERAND_RANGE;
    };
    mi.opcode = row.opcode;
    i = 0u;
    while i < shape.conversion.len do {
        let conversion = shape.conversion[i];
        if not convert(m, p, bound, mi, conversion) then {
            mi.clear();
            if invalid_address(conversion, bound) then {
                match conversion do {
                    Convert.Render(render) => {
                        let input = bound[render.index];
                        p.range_start = input.source_start;
                        p.range_end = input.source_end;
                    },
                    _ => { },
                };
                return matcher.MATCH_OPERAND_RANGE;
            };
            match conversion do {
                Convert.Tied(tie) => {
                    if tie.second < bound.len then { return invalid_operand(p, bound[tie.second], actual); };
                },
                Convert.Render(render) => {
                    if render.index < bound.len then { return invalid_operand(p, bound[render.index], actual); };
                },
                _ => { },
            };
            return matcher.MATCH_INVALID_OPERAND;
        };
        i = i + 1u;
    };
    if not table.enabled(row.predicate, m.features) then { mi.clear(); return matcher.MATCH_MISSING_FEATURE; };
    matcher.MATCH_SUCCESS
};

func unequal_registers(mi:model.Mc, left:USize, right:USize):Bool {
    mi.is_reg(left) and mi.is_reg(right) and mi.reg(left) != mi.reg(right)
};

func disjoint_registers(r:regs.Regs, mi:model.Mc, parent:USize, child:USize):Bool {
    if not unequal_registers(mi, parent, child) then { return false; };
    let parent_reg = mi.reg(parent);
    let child_reg = mi.reg(child);
    let i = 0u;
    while i < r.sub_count(parent_reg) do {
        if r.sub_reg(parent_reg, i) == child_reg then { return false; };
        i = i + 1u;
    };
    true
};

func equal_immediates(mi:model.Mc, left:USize, right:USize):Bool {
    mi.is_imm(left) and mi.is_imm(right) and mi.val(left) == mi.val(right)
};

func match_system_alias(m:matcher.MatchEnvironment, p:opnd.P, mi:model.Mc,
                        alias:SystemAliasValue):USize {
    let rt = p.ri.xzr;
    let opcode = alias.opcode;
    match alias.operands do {
        SystemAliasOperands.ImplicitZero => {
            if p.ops.used != 2u then { return matcher.MATCH_INVALID_OPERAND; };
        },
        SystemAliasOperands.Scalar => {
            if p.ops.used != 3u then { return matcher.MATCH_INVALID_OPERAND; };
            let register = p.ops.get(2u);
            if register.kind != opnd.K_REG or
                not matcher.reg_in_class_id(m, register.reg, helpers.register_class(helpers.RegisterClass.GPR64)) then {
                return matcher.MATCH_INVALID_OPERAND;
            };
            rt = register.reg;
        },
        SystemAliasOperands.Pair(rule) => {
            if p.ops.used != 4u then { return matcher.MATCH_INVALID_OPERAND; };
            let first = p.ops.get(2u);
            let second = p.ops.get(3u);
            if first.kind != opnd.K_REG or second.kind != opnd.K_REG then { return matcher.MATCH_INVALID_OPERAND; };
            if first.reg == rt and second.reg == rt then { opcode = rule.zero_opcode; }
            else {
                let bound = bind_register_tuple(m, first, second, rule.register_class, true);
                if bound.consumed == 0u then { return matcher.MATCH_INVALID_OPERAND; };
                rt = bound.value.reg;
            };
        },
    };
    if not alias.available then { return matcher.MATCH_MISSING_FEATURE; };
    let bits = alias.encoding;
    mi.opcode = opcode;
    mi.push_imm(((bits >> 11u) & 7u) as U64);
    mi.push_imm(((bits >> 7u) & 15u) as U64);
    mi.push_imm(((bits >> 3u) & 15u) as U64);
    mi.push_imm((bits & 7u) as U64);
    mi.push_reg(rt);
    matcher.MATCH_SUCCESS
};

# Numeric branch of the pre-matcher bitfield rewrites in AArch64AsmParser.
func match_bitfield_alias(env:matcher.MatchEnvironment, p:opnd.P, mi:model.Mc,
                          opcode:USize, width:USize, class_id:USize, tied:Bool,
                          form:BitfieldAlias):Bool {
    let clear = form == BitfieldAlias.Clear;
    let shift = form == BitfieldAlias.LeftShift;
    let argc = if clear or shift then { 4u } else { 5u };
    if p.ops.used != argc then { return false; };
    let dest = p.ops.get(1u);
    let src = if clear then {
        opnd.reg_opnd(if width == 32u then { p.ri.wzr } else { p.ri.xzr }, opnd.RK_SCALAR)
    } else { p.ops.get(2u) };
    if dest.kind != opnd.K_REG or src.kind != opnd.K_REG or
        not matcher.reg_in_class_id(env, dest.reg, class_id) or
        not matcher.reg_in_class_id(env, src.reg, class_id) then { return false; };
    let index = if clear then { 2u } else { 3u };
    let lsb = p.ops.get(index);
    if lsb.kind != opnd.K_IMM or lsb.imm >= (width as U64) then { return false; };
    let rotate = if lsb.imm == 0u64 then { 0u64 } else { (width as U64) - lsb.imm };
    let limit = (width as U64) - 1u64 - lsb.imm;
    if not shift then {
        let extent = p.ops.get(index + 1u);
        if extent.kind != opnd.K_IMM or extent.imm == 0u64 or extent.imm > (width as U64) - lsb.imm then {
            return false;
        };
        limit = extent.imm - 1u64;
        if form == BitfieldAlias.Extract then {
            rotate = lsb.imm;
            limit = limit + lsb.imm;
        };
    };
    mi.opcode = opcode;
    mi.push_reg(dest.reg);
    if tied then { mi.push_reg(dest.reg); };
    mi.push_reg(src.reg);
    mi.push_imm((rotate) as U64);
    mi.push_imm(limit);
    true
};

func match_literal_pseudo(env:matcher.MatchEnvironment, p:opnd.P, mi:model.Mc,
                          opcode:USize, class_id:USize, width:USize):USize {
    let dest = p.ops.get(1u);
    if dest.kind != opnd.K_REG or not matcher.reg_in_class_id(env, dest.reg, class_id) then {
        return matcher.MATCH_MNEMONIC_FAIL;
    };
    let value = p.ops.get(2u).imm;
    if width == 32u and value > 0xffffffffu64 and value < 0xffffffff80000000u64 then {
        return matcher.MATCH_INVALID_OPERAND;
    };
    let shift = 0u64;
    while value > 65535u64 and (value & 65535u64) == 0u64 do {
        value = value >> 16u64;
        shift = shift + 16u64;
    };
    if value > 65535u64 or shift > (width as U64) - 16u64 then { return matcher.MATCH_LITERAL_POOL; };
    mi.opcode = opcode;
    mi.push_reg(dest.reg);
    mi.push_imm((value) as U64);
    mi.push_imm(shift);
    matcher.MATCH_SUCCESS
};

func match_record(table:Rules, m:matcher.MatchEnvironment, p:opnd.P, mi:model.Mc, variant:USize):USize {
    mi.clear();
    if p.ops.used == 0u or p.ops.get(0u).kind != opnd.K_TOKEN then { return matcher.MATCH_MNEMONIC_FAIL; };
    let original = p.ops.get(0u).tok;
    let literal = table.literal_pseudo(original[..], m, p, mi);
    if literal != matcher.MATCH_MNEMONIC_FAIL then { return literal; };
    let bitfield = table.bitfield_alias(original[..], m, p, mi);
    if bitfield == matcher.MATCH_SUCCESS then { return bitfield; };
    let option = if p.ops.used > 1u and p.ops.get(1u).kind == opnd.K_TOKEN then {
        p.ops.get(1u).tok
    } else { Str("") };
    match table.system_alias(original[..], option[..], m.features) do {
        SystemAlias.Unknown => { },
        SystemAlias.Invalid => { return matcher.MATCH_INVALID_OPERAND; },
        SystemAlias.Value(alias) => { return match_system_alias(m, p, mi, alias); },
    };
    let mnemonic = table.mnemonic_alias(original[..], variant, m.features);
    let lo = 0u;
    let hi = table.rows.len;
    while lo < hi do {
        let mid = lo + (hi - lo) / 2u;
        let row = table.rows[mid];
        if row.variant < variant or
            (row.variant == variant and compare(table.mnemonics.get(row.mnemonic)[..], mnemonic[..]) < 0) then {
            lo = mid + 1u;
        } else { hi = mid; };
    };
    let i = lo;
    let blocked = false;
    let range = false;
    while i < table.rows.len do {
        let row = table.rows[i];
        if row.variant != variant or table.mnemonics.get(row.mnemonic)[..] != mnemonic[..] then { break; };
        let result = match_row(table, m, p, mi, row);
        if result == matcher.MATCH_SUCCESS then { return result; };
        if result == matcher.MATCH_MISSING_FEATURE then { blocked = true; };
        if result == matcher.MATCH_OPERAND_RANGE then { range = true; };
        i = i + 1u;
    };
    if blocked then { return matcher.MATCH_MISSING_FEATURE; };
    if range then { return matcher.MATCH_OPERAND_RANGE; };
    matcher.MATCH_INVALID_OPERAND
};

# AArch64AsmParser tries short-form NEON syntax before the long form.
func match_instruction(table:Rules, m:matcher.MatchEnvironment, p:opnd.P, mi:model.Mc):USize {
    let result = match_record(table, m, p, mi, 1u);
    if result == matcher.MATCH_SUCCESS then { return validate_result(table, m, mi); };
    if result == matcher.MATCH_LITERAL_POOL then { return result; };
    let other = match_record(table, m, p, mi, 0u);
    if other == matcher.MATCH_SUCCESS then { return validate_result(table, m, mi); };
    if other == matcher.MATCH_LITERAL_POOL or other == matcher.MATCH_MISSING_FEATURE then { return other; };
    if result == matcher.MATCH_MISSING_FEATURE then { return result; };
    if other == matcher.MATCH_OPERAND_RANGE or result == matcher.MATCH_OPERAND_RANGE then {
        return matcher.MATCH_OPERAND_RANGE;
    };
    other
};

func validate_result(table:Rules, m:matcher.MatchEnvironment, mi:model.Mc):USize {
    if table.validate_inst(mi, m.r) then { return matcher.MATCH_SUCCESS; };
    mi.clear();
    matcher.MATCH_INVALID_OPERAND
};

export { RegisterClass, TokenClass, MatchClass, Render, Prefetch, Tie, Convert, Formal,
    Shape, Row, Rules, SystemAlias, SystemAliasValue, SystemAliasOperands, SystemAliasPair,
    BitfieldAlias, match_instruction, match_bitfield_alias, match_literal_pseudo, unequal_registers,
    disjoint_registers, equal_immediates };
