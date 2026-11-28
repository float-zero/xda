import word64_ns from "./word64";
import common_ns from "./instruction";
import { Word64 } from "./word64";
import { dis_u2s } from "./instruction";

# Wire discriminants exist only at the ISA boundary.
enum ReferenceKind { Unknown = 0, Type = 1, Method = 2, String = 3, LiteralArray = 4, Field = 5, ConstantPool = 6 };
enum ReferenceFailure { InvalidIndex, InvalidEntity, WrongConstantKind };

union Operand {
    Register(USize),
    Immediate(Word64, Bool, USize),
    Reference(ReferenceKind, USize),
    Invalid,
};

class ResolvedReference { kind: ReferenceKind, index: USize, offset: USize, text: Str };
union ReferenceResult {
    Resolved(ResolvedReference),
    Failed(ReferenceFailure),
};

func decode_reference_kind(wire: USize): ReferenceKind {
    if wire == 1u then { ReferenceKind.Type }
    else if wire == 2u then { ReferenceKind.Method }
    else if wire == 3u then { ReferenceKind.String }
    else if wire == 4u then { ReferenceKind.LiteralArray }
    else if wire == 5u then { ReferenceKind.Field }
    else { ReferenceKind.Unknown }
}

func operand_text(value: Operand): Str {
    match value do {
        Operand.Register(index) => { Str("v") + dis_u2s(index) },
        Operand.Immediate(bits, signed, width) => {
            if signed then { bits.signed_text(width) } else { bits.unsigned_text() }
        },
        Operand.Reference(kind, index) => { dis_u2s(index) },
        Operand.Invalid => { Str("<invalid operand>") },
    }
}
