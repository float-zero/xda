# Primitive ABC bit I/O. Callers establish field bounds before reading or writing.
import bits from "../common/word64";
import operand from "../common/operand";
import common from "../common/instruction";

func read_u16(bytes:Dsa[UByte], at:USize):USize {
    bytes[at] as USize | ((bytes[at + 1u] as USize) << 8u)
};

func read_u32(bytes:Dsa[UByte], at:USize):USize {
    read_u16(bytes, at) | (read_u16(bytes, at + 2u) << 16u)
};

func write_u16(bytes:Dsa[UByte], at:USize, value:USize) {
    bytes[at] = (value & 255u) as UByte;
    bytes[at + 1u] = ((value >> 8u) & 255u) as UByte;
};

func write_u32(bytes:Dsa[UByte], at:USize, value:USize) {
    write_u16(bytes, at, value & 65535u);
    write_u16(bytes, at + 2u, value >> 16u);
};

func fits(value:bits.Word64, width:USize):Bool {
    if value.hi > 0xffffffffu or value.lo > 0xffffffffu then { return false; };
    if width == 64u then { return true; };
    if width >= 32u then { return (value.hi >> (width - 32u)) == 0u; };
    value.hi == 0u and (value.lo >> width) == 0u
};

class FieldValue { status:common.AssemblyStatus, raw:bits.Word64 };

func field_error(status:common.AssemblyStatus):FieldValue {
    FieldValue { status = status, raw = bits.Word64.zero() }
};

func field_value(raw:bits.Word64, width:USize):FieldValue {
    if not fits(raw, width) then { return field_error(common.AssemblyStatus.Range); };
    FieldValue { status = common.AssemblyStatus.Ok, raw = raw }
};

func register(value:operand.Operand, width:USize):FieldValue {
    match value do {
        operand.Operand.Register(index) => { field_value(bits.Word64.from_size(index), width) },
        _ => { field_error(common.AssemblyStatus.Operand) },
    }
};

func reference(value:operand.Operand, expected:operand.ReferenceKind, width:USize):FieldValue {
    match value do {
        operand.Operand.Reference(kind, index) => {
            if kind != expected then { field_error(common.AssemblyStatus.Reference) }
            else { field_value(bits.Word64.from_size(index), width) }
        },
        _ => { field_error(common.AssemblyStatus.Operand) },
    }
};

func immediate(value:operand.Operand, signed:Bool, width:USize):FieldValue {
    match value do {
        operand.Operand.Immediate(raw, is_signed, actual_width) => {
            if is_signed != signed or actual_width != width then {
                field_error(common.AssemblyStatus.Operand)
            } else { field_value(raw, width) }
        },
        _ => { field_error(common.AssemblyStatus.Operand) },
    }
};

func branch(value:operand.Operand, width:USize, pc:USize):FieldValue {
    let checked = immediate(value, true, width);
    if checked.status == common.AssemblyStatus.Ok then {
        let delta = common.dis_signed(checked.raw.lo, width);
        if (delta < 0i and (((0i - (delta + 1i)) as USize) + 1u) > pc)
            or (delta >= 0i and (delta as USize) > ~0u - pc) then {
            return field_error(common.AssemblyStatus.Range);
        };
    };
    checked
};
