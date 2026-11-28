import diagnostic_ns from "../isa/common/diagnostic";
import { DecodeDiagnostic, DecodeProblem, MethodDecodeResult, OperandDecodeResult } from "../isa/common/diagnostic";
import operand_ns from "../isa/common/operand";
import { Operand, ReferenceKind, ReferenceFailure, ReferenceResult, ResolvedReference } from "../isa/common/operand";
import abc_details_ns from "../obj/abc/details";
import { AbcDetails } from "../obj/abc/details";
import abc_ns from "../obj/abc/parser";
import common_ns from "../isa/common/instruction";
import abc_isa_ns from "../isa/ark/isa";
import { AbcCodeInfo, AbcFile, AbcMethodInfo } from "../obj/abc/parser";
import { AbcField, AbcOpcodeInfo, AbcVersion, abc_decode_operands, abc_is_prefix, abc_opcode_info, abc_supports_version } from "../isa/ark/isa";
import {
    DecodedInstruction, InstructionStream, dis_signed, dis_u2s, dis_quote,
    instruction_boundary, instruction_text, invalid_instruction, invalid_instruction_stream,
} from "../isa/common/instruction";

# instruction/abc_disasm — Ark/Panda 普通及前缀 opcode 解码与 ABC 类反汇编。

class AbcInstructionDecoder { };
class AbcDisassembler { };

impl AbcInstructionDecoder {
    func supports(file: AbcFile): Bool {
        abc_supports_version(AbcVersion {
            major = file.version0, minor = file.version1,
            patch = file.version2, build = file.version3,
        })
    }
    # Region-relative IDs require the owning method, not the Code entity.
    func decode_method(file: AbcFile, method: AbcMethodInfo): InstructionStream {
        DecodeDiagnostic.stream(AbcInstructionDecoder.inspect_method(file, method))
    }
    func inspect_method(file: AbcFile, method: AbcMethodInfo): MethodDecodeResult {
        if not file.valid or not method.valid then { return DecodeDiagnostic.method(DecodeProblem.InvalidMethod); } else { };
        if not AbcInstructionDecoder.supports(file) then { return DecodeDiagnostic.method(DecodeProblem.UnsupportedVersion); } else { };
        if method.code_offset == 0u then { return MethodDecodeResult.NoCode; } else { };
        let code = file.parse_code(method.code_offset);
        if not code.valid then { return DecodeDiagnostic.method(DecodeProblem.MalformedCode); } else { };
        let stream = AbcInstructionDecoder.decode_code(file, code);
        if not stream.valid then {
            let pc = 0u;
            while pc < code.code_size do {
                let item = AbcInstructionDecoder.decode_one(file.bytes, code.instructions_offset, code.code_size, pc);
                if not item.valid or item.length == 0u then {
                    return DecodeDiagnostic.instruction(pc, DecodeProblem.MalformedCode);
                } else { }; pc = pc + item.length;
            };
            return DecodeDiagnostic.method(DecodeProblem.InvalidControlFlow);
        } else { };
        let region = file.region_index_for(method.offset); let i = 0u;
        while i < stream.instructions.len do {
            let item = stream.instructions[i]; let prefix = item.opcode >> 8u;
            let info = abc_opcode_info(prefix, item.opcode & 255u);
            let opcode_bytes = if prefix == 0u then { 1u } else { 2u };
            let values = abc_decode_operands(info, file.bytes, code.instructions_offset + item.offset + opcode_bytes);
            let k = 0u;
            while k < values.len do {
                match values[k] do {
                    Operand.Reference(kind, index) => {
                        match AbcDisassembler.reference(file, region, index, kind) do {
                            ReferenceResult.Resolved(symbol) => { item.operands = item.operands + Str(" // ") + symbol.text; },
                            ReferenceResult.Failed(reason) => {
                                return DecodeDiagnostic.instruction(item.offset, DecodeProblem.Reference(kind, index, reason));
                            },
                        };
                    },
                    _ => { },
                }; k = k + 1u;
            }; i = i + 1u;
        }; MethodDecodeResult.Decoded(stream)
    }
    # Safe public access to typed operands; no text reparsing or unchecked reads.
    func operand_values(bytes: Dsa[UByte], start: USize, length: USize, pc: USize): OperandDecodeResult {
        if start > bytes.len or length > bytes.len - start or pc >= length then { return OperandDecodeResult.Invalid; } else { };
        let item = AbcInstructionDecoder.decode_one(bytes, start, length, pc);
        if not item.valid then { return OperandDecodeResult.Invalid; } else { };
        let prefix = item.opcode >> 8u; let info = abc_opcode_info(prefix, item.opcode & 255u);
        let opcode_bytes = if prefix == 0u then { 1u } else { 2u };
        OperandDecodeResult.Decoded(abc_decode_operands(info, bytes, start + pc + opcode_bytes))
    }
    func decode(bytes: Dsa[UByte], start: USize, length: USize): InstructionStream {
        if start > bytes.len or length > bytes.len - start then {
            return invalid_instruction_stream();
        } else { };
        let pc = 0u; let count = 0u; let good = true;
        while pc < length and good do {
            let item = AbcInstructionDecoder.decode_one(bytes, start, length, pc);
            if not item.valid or item.length == 0u or item.length > length - pc then {
                good = false;
            } else { pc = pc + item.length; count = count + 1u; };
        };
        if not good or pc != length then { return invalid_instruction_stream(); } else { };
        let items = Dsa[DecodedInstruction; count];
        pc = 0u; let i = 0u;
        while i < count do {
            items[i] = AbcInstructionDecoder.decode_one(bytes, start, length, pc);
            pc = pc + items[i].length; i = i + 1u;
        };
        if not AbcInstructionDecoder.targets_on_boundaries(bytes, start, items) then {
            return invalid_instruction_stream();
        } else { };
        InstructionStream { valid = true, instructions = items }
    }

    func decode_code(file: AbcFile, code: AbcCodeInfo): InstructionStream {
        if not file.valid or not code.valid or not AbcInstructionDecoder.supports(file) then { invalid_instruction_stream() }
        else {
            let stream = AbcInstructionDecoder.decode(
                file.bytes, code.instructions_offset, code.code_size);
            if stream.valid
                and AbcInstructionDecoder.exception_boundaries(code, stream.instructions) then {
                stream
            } else { invalid_instruction_stream() }
        }
    }

    func decode_one(bytes: Dsa[UByte], start: USize, code_length: USize,
                    pc: USize): DecodedInstruction {
        if start > bytes.len or code_length > bytes.len - start or pc >= code_length then { return invalid_instruction(pc, 0u); } else { };
        let first: USize = bytes[start + pc];
        let prefix = 0u; let opcode = first; let opcode_bytes = 1u;
        if abc_is_prefix(first) then {
            if code_length - pc < 2u then { return invalid_instruction(pc, first); } else { };
            prefix = first; opcode = bytes[start + pc + 1u] as USize; opcode_bytes = 2u;
        } else { };
        let info = abc_opcode_info(prefix, opcode);
        let combined = if prefix == 0u then { opcode } else { (prefix << 8u) | opcode };
        if not info.valid or info.size < opcode_bytes or info.size > code_length - pc then {
            return invalid_instruction(pc, combined);
        } else { };

        let values = abc_decode_operands(info, bytes, start + pc + opcode_bytes);
        let text = AbcInstructionDecoder.operands_text(values);
        let valid = true;
        if info.branch_slot < values.len then {
            let delta = AbcInstructionDecoder.branch_delta(values[info.branch_slot]);
            valid = AbcInstructionDecoder.target_ok(pc, delta, code_length);
            if valid then {
                text = text + Str(", target=") + dis_u2s(AbcInstructionDecoder.target(pc, delta));
            };
        };
        DecodedInstruction {
            valid = valid, offset = pc, opcode = combined, length = info.size,
            mnemonic = info.mnemonic, operands = text,
        }
    }

    func branch_delta(value:Operand):ISize {
        match value do {
            Operand.Immediate(raw, _, width) => { dis_signed(raw.lo, width) },
            _ => { assert(false, 49); 0i },
        }
    }

    func operands_text(values:Dsa[Operand]):Str {
        let text = Str("");
        let imm_i = 0u; let id_i = 0u; let i = 0u;
        while i < values.len do {
            let value = values[i];
            match value do {
                Operand.Immediate(_, _, _) => { imm_i = imm_i + 1u; },
                Operand.Reference(_, _) => { id_i = id_i + 1u; },
                _ => { },
            };
            if i > 0u then { text = text + Str(", "); } else { };
            text = text + AbcInstructionDecoder.operand_text(value, imm_i, id_i);
            i = i + 1u;
        };
        text
    }

    func field_width(field: AbcField): USize {
        match field do {
            AbcField.Register(width) => { width },
            AbcField.Signed(width) => { width },
            AbcField.Unsigned(width) => { width },
            AbcField.FloatBits(width) => { width },
            AbcField.Branch(width) => { width },
            AbcField.Reference(reference) => { reference.width },
            AbcField.Missing => { 0u },
        }
    }

    func operand_text(value: Operand, imm_index: USize, id_index: USize): Str {
        match value do {
            Operand.Register(index) => { Str("v") + dis_u2s(index) },
            Operand.Immediate(raw, signed, width) => {
                let label = if imm_index == 1u then { Str("imm") } else { Str("imm") + dis_u2s(imm_index) };
                label + Str("=") + (if signed then { raw.signed_text(width) } else { raw.unsigned_text() })
            },
            Operand.Reference(kind, index) => {
                let label = AbcInstructionDecoder.id_label(kind);
                if id_index > 1u then { label = label + dis_u2s(id_index); } else { };
                label + Str("=") + dis_u2s(index)
            },
            Operand.Invalid => { Str("<invalid operand>") },
        }
    }

    func id_label(kind: ReferenceKind): Str {
        if kind == ReferenceKind.Type then { Str("type_id") }
        else if kind == ReferenceKind.Method then { Str("method_id") }
        else if kind == ReferenceKind.String then { Str("string_id") }
        else if kind == ReferenceKind.LiteralArray then { Str("literalarray_id") }
        else if kind == ReferenceKind.Field then { Str("field_id") }
        else { Str("id") }
    }

    func target_ok(pc: USize, delta: ISize, code_length: USize): Bool {
        if delta < 0i then { ((0i - (delta + 1i)) as USize) + 1u <= pc }
        else { (delta as USize) < code_length - pc }
    }

    func target(pc: USize, delta: ISize): USize {
        if delta < 0i then { pc - (((0i - (delta + 1i)) as USize) + 1u) }
        else { pc + (delta as USize) }
    }

    func targets_on_boundaries(bytes: Dsa[UByte], start: USize,
                               items: Dsa[DecodedInstruction]): Bool {
        let i = 0u;
        while i < items.len do {
            let item = items[i];
            let prefix = item.opcode >> 8u; let opcode = item.opcode & 0xFFu;
            let info = abc_opcode_info(prefix, opcode);
            if info.branch_slot < info.operand_count then {
                let opcode_bytes = if prefix == 0u then { 1u } else { 2u };
                let values = abc_decode_operands(info, bytes, start + item.offset + opcode_bytes);
                let delta = AbcInstructionDecoder.branch_delta(values[info.branch_slot]);
                if not instruction_boundary(items, AbcInstructionDecoder.target(item.offset, delta) as ISize) then {
                    return false;
                } else { };
            } else { };
            i = i + 1u;
        };
        true
    }

    func exception_boundaries(code: AbcCodeInfo,
                              items: Dsa[DecodedInstruction]): Bool {
        let try_i = 0u;
        while try_i < code.tries.len do {
            let try_block = code.tries[try_i];
            if try_block.catches.len == 0u
                or not instruction_boundary(items, try_block.start_pc as ISize)
                or try_block.length > code.code_size - try_block.start_pc
                or (try_block.start_pc + try_block.length != code.code_size
                    and not instruction_boundary(items, (try_block.start_pc + try_block.length) as ISize)) then {
                return false;
            } else { };
            let catch_i = 0u;
            while catch_i < try_block.catches.len do {
                let handler = try_block.catches[catch_i];
                let handler_end = handler.handler_pc + handler.code_size;
                if not instruction_boundary(items, handler.handler_pc as ISize)
                    or (handler_end != code.code_size
                        and not instruction_boundary(items, handler_end as ISize)) then {
                    return false;
                } else { catch_i = catch_i + 1u; };
            };
            try_i = try_i + 1u;
        };
        true
    }


};

impl AbcDisassembler {
    func reference(file: AbcFile, region: USize, index: USize, kind: ReferenceKind): ReferenceResult {
        if not file.valid or region >= file.indexes.len then {
            return ReferenceResult.Failed(ReferenceFailure.InvalidIndex);
        } else { };
        let header = file.indexes[region];
        let count = if kind == ReferenceKind.Type then { header.class_index_size }
            else if kind == ReferenceKind.Field then { header.field_index_size } else { header.method_index_size };
        if index >= count then { return ReferenceResult.Failed(ReferenceFailure.InvalidIndex); } else { };
        # Ark dynamic bytecode shares the method index for method/string/literal IDs.
        let offset = if kind == ReferenceKind.Type then { file.resolve_class(region, index) }
            else if kind == ReferenceKind.Field then { file.resolve_field(region, index) }
            else { file.resolve_method(region, index) };
        let valid = offset >= 60u and offset < file.file_size; let text = Str("");
        if valid then {
            if kind == ReferenceKind.String or kind == ReferenceKind.Type then {
                let name = AbcDetails.string(file, offset); valid = name.valid;
                text = if kind == ReferenceKind.String then { dis_quote(name.text) } else { name.text };
            } else if kind == ReferenceKind.Method or kind == ReferenceKind.Field then {
                let r = AbcDetails.reader(file, offset); let class_index = r.u2(); r.u2(); let name_offset = r.u4();
                let owner = file.class_info(file.resolve_class(file.region_index_for(offset), class_index));
                let name = AbcDetails.string(file, name_offset);
                valid = r.valid() and owner.valid and name.valid; text = owner.name + Str(".") + name.text;
            } else if kind == ReferenceKind.LiteralArray then {
                let literal = AbcDetails.literal_array(file, offset); valid = literal.valid;
                text = Str("literalarray@") + dis_u2s(offset) + Str(" entries=") + dis_u2s(literal.children.len);
            } else { valid = false; };
        } else { };
        if valid then {
            ReferenceResult.Resolved(ResolvedReference { kind = kind, index = index, offset = offset, text = text })
        } else { ReferenceResult.Failed(ReferenceFailure.InvalidEntity) }
    }
    func disassemble(file: AbcFile): Str {
        if not file.valid then { return Str("invalid abc\n"); } else { };
        if not AbcInstructionDecoder.supports(file) then { return Str("unsupported abc instruction-set version\n"); } else { };
        let text = Str(""); let class_i = 0u;
        while class_i < file.classes.len do {
            let cls = file.class_info(file.classes[class_i]);
            if cls.valid and not cls.foreign then {
                text = text + Str("record ") + cls.name + Str("\n");
                let body = file.class_body(cls.offset);
                if not body.valid then { text = text + Str("  <invalid class body>\n"); }
                else {
                    let method_i = 0u;
                    while method_i < body.methods.len do {
                        let method = body.methods[method_i];
                        text = text + Str("  function ") + method.name + Str("\n");
                        text = text + DecodeDiagnostic.listing(AbcInstructionDecoder.inspect_method(file, method));
                        method_i = method_i + 1u;
                    };
                };
            } else { };
            class_i = class_i + 1u;
        };
        text
    }
};

export { AbcInstructionDecoder, AbcDisassembler };
