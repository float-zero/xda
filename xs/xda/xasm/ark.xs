import isa from "../isa/ark/isa";
import abc from "../xdis/ark";
import common from "../isa/common/instruction";
import operand from "../isa/common/operand";
import bits from "../isa/common/word64";
import numbers from "../isa/common/number";
import codec from "../isa/ark/bits";

class AbcInstructionAssembler { };

impl AbcInstructionAssembler {
    func encode(version:isa.AbcVersion, form:isa.AbcForm, values:Dsa[operand.Operand], pc:USize):common.AssembleResult {
        if not isa.abc_supports_version(version) then { return common.assembly_failure(common.AssemblyStatus.Version); };
        let code = form as USize;
        let info = isa.abc_opcode_info(code >> 8u, code & 255u);
        isa.abc_encode(info, values, pc)
    }
};
export { AbcInstructionAssembler };

func space(byte:UByte):Bool { byte == 32ub or byte == 9ub };
func equals(a:StrView, b:StrView):Bool {
    if a.len != b.len then { return false; };
    let i = 0u;
    while i < a.len do {
        if a[i] != b[i] then { return false; };
        i = i + 1u;
    };
    true
};
func trim(value:StrView):Str {
    let first = 0u; let end = value.len;
    while first < end and space(value[first]) do { first = first + 1u; };
    while end > first and space(value[end - 1u]) do { end = end - 1u; };
    Str(value[first..end])
};
class ParsedOperand { status:common.AssemblyStatus, value:operand.Operand };
func parse_error(status:common.AssemblyStatus):ParsedOperand {
    ParsedOperand { status = status, value = operand.Operand.Invalid }
};
func parse_value(value:operand.Operand):ParsedOperand {
    ParsedOperand { status = common.AssemblyStatus.Ok, value = value }
};
func numeric(field:isa.AbcField, token:StrView, imm_index:USize, id_index:USize):ParsedOperand {
    let width = abc.AbcInstructionDecoder.field_width(field);
    let signed = false;
    let equal_pos = 0u;
    while equal_pos < token.len and token[equal_pos] != 61ub do { equal_pos = equal_pos + 1u; };
    let has_label = equal_pos < token.len;
    let start = if has_label then { equal_pos + 1u } else { 0u };
    let label = if has_label then { trim(token[0u..equal_pos]) } else { Str("") };
    let text = trim(token[start..token.len]);
    let digits_start = 0u;
    if has_label and label.len == 0u then { return parse_error(common.AssemblyStatus.Syntax); };
    match field do {
        isa.AbcField.Register(_) => {
            if label.len != 0u or text.len < 2u or text[0u] != 118ub then {
                return parse_error(common.AssemblyStatus.Operand);
            };
            digits_start = 1u;
        },
        isa.AbcField.Reference(reference) => {
            let expected = abc.AbcInstructionDecoder.id_label(reference.kind);
            if id_index > 1u then { expected = expected + common.dis_u2s(id_index); };
            if label.len != 0u and not equals(label[..], expected[..]) then {
                return parse_error(common.AssemblyStatus.Reference);
            };
        },
        isa.AbcField.Missing => { return parse_error(common.AssemblyStatus.Operand); },
        _ => {
            let expected = Str("imm");
            if imm_index > 1u then { expected = expected + common.dis_u2s(imm_index); };
            if label.len != 0u and not equals(label[..], expected[..]) then {
                return parse_error(common.AssemblyStatus.Operand);
            };
            match field do {
                isa.AbcField.Signed(_) => { signed = true; },
                isa.AbcField.Branch(_) => { signed = true; },
                _ => { },
            };
        },
    };
    let num = numbers.number(text[digits_start..text.len]);
    if num.overflow then { return parse_error(common.AssemblyStatus.Range); };
    if not num.valid then { return parse_error(common.AssemblyStatus.Syntax); };
    let raw = num.bits;
    if num.negative then {
        if not signed then { return parse_error(common.AssemblyStatus.Range); };
        let maximum = bits.Word64.zero();
        maximum.set_bit(width - 1u);
        if maximum.less(raw) then { return parse_error(common.AssemblyStatus.Range); };
        let twos = raw.negated();
        raw = bits.Word64.zero();
        let bit = 0u;
        while bit < width do {
            if twos.bit(bit) != 0u then { raw.set_bit(bit); };
            bit = bit + 1u;
        };
    } else {
        let limit = if signed then { width - 1u } else { width };
        if not codec.fits(raw, limit) then { return parse_error(common.AssemblyStatus.Range); };
    };
    match field do {
        isa.AbcField.Register(_) => { parse_value(operand.Operand.Register(raw.lo)) },
        isa.AbcField.Reference(reference) => { parse_value(operand.Operand.Reference(reference.kind, raw.lo)) },
        _ => { parse_value(operand.Operand.Immediate(raw, signed, width)) },
    }
};
func branch_target(token:StrView, values:Dsa[operand.Operand], pc:USize, index:USize):Bool {
    let i = 0u;
    while i < token.len and token[i] != 61ub do { i = i + 1u; };
    if i == token.len then { return false; };
    let label = trim(token[0u..i]);
    if not equals(label[..], "target") then { return false; };
    let tail = trim(token[i + 1u..token.len]);
    let parsed = numbers.number(tail[..]);
    if not parsed.valid or parsed.negative then { return false; };
    match values[index] do {
        operand.Operand.Immediate(raw, _, width) => {
            let delta = common.dis_signed(raw.lo, width);
            let target = bits.Word64.from_size(abc.AbcInstructionDecoder.target(pc, delta));
            parsed.bits.equals(target.hi, target.lo)
        },
        _ => { false },
    }
};
func text_form(version:isa.AbcVersion, form:isa.AbcForm, tokens:Dsa[Str], count:USize, pc:USize):common.AssembleResult {
    let code = form as USize;
    let info = isa.abc_opcode_info(code >> 8u, code & 255u);
    if info.operand_count != count and (info.branch_slot == info.operand_count or info.operand_count + 1u != count) then {
        return common.assembly_failure(common.AssemblyStatus.Operand);
    };
    let fields = isa.abc_fields(info.layout);
    let values = Dsa[operand.Operand; fields.len];
    let i = 0u; let imm = 0u; let id = 0u;
    while i < fields.len do {
        match fields[i] do {
            isa.AbcField.Register(_) => { },
            isa.AbcField.Reference(_) => { id = id + 1u; },
            _ => { imm = imm + 1u; },
        };
        let parsed = numeric(fields[i], tokens[i][..], imm, id);
        if parsed.status != common.AssemblyStatus.Ok then { return common.assembly_failure(parsed.status); };
        values[i] = parsed.value;
        i = i + 1u;
    };
    let result = AbcInstructionAssembler.encode(version, form, values, pc);
    if result.status == common.AssemblyStatus.Ok and count > fields.len
        and (info.branch_slot == fields.len or not branch_target(tokens[count - 1u][..], values, pc, info.branch_slot)) then {
        return common.assembly_failure(common.AssemblyStatus.Operand);
    };
    result
};
impl AbcInstructionAssembler {
    func assemble_one(version:isa.AbcVersion, text:StrView, pc:USize):common.AssembleResult {
        if not isa.abc_supports_version(version) then { return common.assembly_failure(common.AssemblyStatus.Version); };
        let end = text.len; let i = 0u;
        while i < end do {
            if text[i] == 10ub or text[i] == 13ub then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
            if i + 1u < end and text[i] == 47ub and text[i + 1u] == 47ub then { end = i; };
            i = i + 1u;
        };
        let line = trim(text[0u..end]);
        i = 0u;
        while i < line.len and not space(line[i]) do { i = i + 1u; };
        let forms = isa.abc_forms_named(line[0u..i]);
        if forms.len == 0u then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
        let tokens = Dsa[Str; 7u]; let count = 0u;
        while i < line.len do {
            if count == tokens.len then { return common.assembly_failure(common.AssemblyStatus.Operand); };
            let start = i;
            while i < line.len and line[i] != 44ub do { i = i + 1u; };
            let token = trim(line[start..i]);
            if token.len == 0u then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
            tokens[count] = token;
            count = count + 1u;
            if i < line.len then {
                i = i + 1u;
                if i == line.len then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
            };
        };
        let best = common.AssemblyStatus.Operand;
        i = 0u;
        while i < forms.len do {
            let result = text_form(version, forms[i], tokens, count, pc);
            if result.status == common.AssemblyStatus.Ok then { return result; };
            if best == common.AssemblyStatus.Operand or result.status == common.AssemblyStatus.Range then { best = result.status; };
            i = i + 1u;
        };
        common.assembly_failure(best)
    }
};
