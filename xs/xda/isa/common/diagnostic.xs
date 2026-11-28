import common_ns from "./instruction";
import operand_ns from "./operand";
import { InstructionStream, invalid_instruction_stream, instruction_text, dis_u2s } from "./instruction";
import { ReferenceKind, ReferenceFailure, Operand } from "./operand";

union CodeLocation { Method, Instruction(USize) };
union DecodeProblem {
    InvalidMethod,
    UnsupportedVersion,
    MalformedCode,
    InvalidControlFlow,
    Reference(ReferenceKind, USize, ReferenceFailure),
};
class DecodeError { location: CodeLocation, problem: DecodeProblem };
union MethodDecodeResult { Decoded(InstructionStream), NoCode, Failed(DecodeError) };
union OperandDecodeResult { Decoded(Dsa[Operand]), Invalid };

class DecodeDiagnostic { };
impl DecodeDiagnostic {
    func listing(result: MethodDecodeResult): Str {
        match result do {
            MethodDecodeResult.NoCode => { Str("    <no code>\n") },
            MethodDecodeResult.Failed(error) => { Str("    <") + DecodeDiagnostic.text(error) + Str(">\n") },
            MethodDecodeResult.Decoded(stream) => {
                let text = Str(""); let i = 0u;
                while i < stream.instructions.len do {
                    text = text + Str("    ") + instruction_text(stream.instructions[i]) + Str("\n"); i = i + 1u;
                }; text
            },
        }
    }
    func method(problem: DecodeProblem): MethodDecodeResult {
        MethodDecodeResult.Failed(DecodeError { location = CodeLocation.Method, problem = problem })
    }
    func instruction(pc: USize, problem: DecodeProblem): MethodDecodeResult {
        MethodDecodeResult.Failed(DecodeError { location = CodeLocation.Instruction(pc), problem = problem })
    }
    # Legacy stream API remains available; new callers can match all three cases.
    func stream(result: MethodDecodeResult): InstructionStream {
        match result do {
            MethodDecodeResult.Decoded(stream) => { stream },
            MethodDecodeResult.NoCode => { invalid_instruction_stream() },
            MethodDecodeResult.Failed(error) => { invalid_instruction_stream() },
        }
    }
    func text(error: DecodeError): Str {
        let text = Str("invalid code");
        match error.location do {
            CodeLocation.Method => { },
            CodeLocation.Instruction(pc) => { text = text + Str(" at pc=") + dis_u2s(pc); },
        };
        match error.problem do {
            DecodeProblem.InvalidMethod => { text + Str(": invalid method") },
            DecodeProblem.UnsupportedVersion => { text + Str(": unsupported instruction-set version") },
            DecodeProblem.MalformedCode => { text + Str(": malformed instruction or Code data") },
            DecodeProblem.InvalidControlFlow => { text + Str(": invalid branch or exception boundary") },
            DecodeProblem.Reference(kind, index, reason) => {
                let label = if kind == ReferenceKind.ConstantPool then { Str("constant_pool") }
                    else if kind == ReferenceKind.String then { Str("string_id") }
                    else if kind == ReferenceKind.Method then { Str("method_id") }
                    else if kind == ReferenceKind.Field then { Str("field_id") }
                    else if kind == ReferenceKind.Type then { Str("type_id") }
                    else { Str("literalarray_id") };
                let why = if reason == ReferenceFailure.InvalidIndex then { Str("invalid index") }
                    else if reason == ReferenceFailure.WrongConstantKind then { Str("wrong constant kind") }
                    else { Str("invalid entity") };
                text + Str(": ") + label + Str(" #") + dis_u2s(index) + Str(" ") + why
            },
        }
    }
}
