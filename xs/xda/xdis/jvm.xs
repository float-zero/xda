import strbuf from "std/strbuf";
import diagnostic_ns from "../isa/common/diagnostic";
import { DecodeDiagnostic, DecodeProblem, MethodDecodeResult, OperandDecodeResult } from "../isa/common/diagnostic";
import operand_ns from "../isa/common/operand";
import { ReferenceKind, ReferenceFailure, ReferenceResult, ResolvedReference } from "../isa/common/operand";
import classfile_ns from "../obj/class/parser";
import common_ns from "../isa/common/instruction";
import class_isa_ns from "../isa/jvm/isa";
import { ClassFile, CodeInfo, MemberInfo } from "../obj/class/parser";
import { class_opcode_info } from "../isa/jvm/isa";
import {
    DecodedInstruction, InstructionStream, dis_i2s, dis_signed, dis_u2s, dis_quote,
    instruction_boundary, instruction_text, invalid_instruction, invalid_instruction_stream,
} from "../isa/common/instruction";

# instruction/class_disasm — JVM Code 字节流解码与 class 级反汇编。

class ClassInstructionDecoder { };
class ClassDisassembler { };
class ClassOperands { valid: Bool, text: Str };

impl ClassInstructionDecoder {
    func decode(bytes: Dsa[UByte], start: USize, length: USize): InstructionStream {
        if start > bytes.len or length > bytes.len - start or length > 65535u then {
            return invalid_instruction_stream();
        } else { };
        let pc = 0u; let count = 0u; let good = true;
        while pc < length and good do {
            let item = ClassInstructionDecoder.decode_one(bytes, start, length, pc);
            if not item.valid or item.length == 0u or item.length > length - pc then {
                good = false;
            } else { pc = pc + item.length; count = count + 1u; };
        };
        if not good or pc != length then { return invalid_instruction_stream(); } else { };
        let items = Dsa[DecodedInstruction; count];
        pc = 0u; let i = 0u;
        while i < count do {
            items[i] = ClassInstructionDecoder.decode_one(bytes, start, length, pc);
            pc = pc + items[i].length; i = i + 1u;
        };
        if not ClassInstructionDecoder.targets_on_boundaries(bytes, start, items) then {
            return invalid_instruction_stream();
        } else { };
        InstructionStream { valid = true, instructions = items }
    }

    func decode_method(file: ClassFile, method: MemberInfo): InstructionStream {
        DecodeDiagnostic.stream(ClassInstructionDecoder.inspect_method(file, method))
    }
    func inspect_method(file: ClassFile, method: MemberInfo): MethodDecodeResult {
        if not file.valid then { return DecodeDiagnostic.method(DecodeProblem.InvalidMethod); } else { };
        let attr_i = file.member_attribute_index(method, "Code");
        if attr_i >= method.attributes.len then { return MethodDecodeResult.NoCode; } else { };
        let code = file.parse_code(method.attributes[attr_i]);
        if not code.valid then { return DecodeDiagnostic.method(DecodeProblem.MalformedCode); } else { };
        let stream = ClassInstructionDecoder.decode(file.bytes, code.code_offset, code.code_length);
        if not stream.valid then {
            let pc = 0u;
            while pc < code.code_length do {
                let item = ClassInstructionDecoder.decode_one(file.bytes, code.code_offset, code.code_length, pc);
                if not item.valid or item.length == 0u then {
                    return DecodeDiagnostic.instruction(pc, DecodeProblem.MalformedCode);
                } else { }; pc = pc + item.length;
            };
            return DecodeDiagnostic.method(DecodeProblem.InvalidControlFlow);
        } else { };
        if not ClassInstructionDecoder.exception_boundaries(code, stream.instructions) then {
            return DecodeDiagnostic.method(DecodeProblem.InvalidControlFlow);
        } else { };
        ClassDisassembler.resolve_stream_result(file, code, stream)
    }

    func decode_one(bytes: Dsa[UByte], start: USize, code_length: USize,
                    pc: USize): DecodedInstruction {
        if start > bytes.len or code_length > bytes.len - start or code_length > 65535u or pc >= code_length then {
            return invalid_instruction(pc, 0u);
        };
        let opcode: USize = bytes[start + pc];
        let info = class_opcode_info(opcode);
        if not info.valid then { return invalid_instruction(pc, opcode); } else { };
        if info.layout == class_isa_ns.ClassLayout.TableSwitch then {
            return ClassInstructionDecoder.decode_table_switch(bytes, start, code_length, pc, opcode);
        } else if info.layout == class_isa_ns.ClassLayout.LookupSwitch then {
            return ClassInstructionDecoder.decode_lookup_switch(bytes, start, code_length, pc, opcode);
        } else if info.layout == class_isa_ns.ClassLayout.Wide then {
            return ClassInstructionDecoder.decode_wide(bytes, start, code_length, pc, opcode);
        } else { };
        if info.size == 0u or info.size > code_length - pc then {
            return invalid_instruction(pc, opcode);
        } else { };

        let decoded = ClassInstructionDecoder.decode_operands(
            bytes, start, code_length, pc, opcode);
        DecodedInstruction {
            valid = decoded.valid, offset = pc, opcode = opcode, length = info.size,
            mnemonic = info.mnemonic, operands = decoded.text,
        }
    }

    func decode_operands(bytes: Dsa[UByte], start: USize, code_length: USize,
                         pc: USize, opcode: USize): ClassOperands {
        let at = start + pc + 1u;
        let layout = class_opcode_info(opcode).layout;
        match layout do {
            class_isa_ns.ClassLayout.Plain => { ClassInstructionDecoder.good_operands(Str("")) },
            class_isa_ns.ClassLayout.SignedByte => {
                ClassInstructionDecoder.good_operands(dis_i2s(dis_signed(bytes[at], 8u)))
            },
            class_isa_ns.ClassLayout.SignedShort => {
                ClassInstructionDecoder.good_operands(dis_i2s(dis_signed(ClassInstructionDecoder.be2(bytes, at), 16u)))
            },
            class_isa_ns.ClassLayout.Local => { ClassInstructionDecoder.good_operands(dis_u2s(bytes[at])) },
            class_isa_ns.ClassLayout.Increment => {
                ClassInstructionDecoder.good_operands(dis_u2s(bytes[at]) + Str(", ") + dis_i2s(dis_signed(bytes[at + 1u], 8u)))
            },
            class_isa_ns.ClassLayout.PoolByte => {
                ClassOperands { valid = bytes[at] > 0ub, text = Str("#") + dis_u2s(bytes[at]) }
            },
            class_isa_ns.ClassLayout.PoolShort => {
                let index = ClassInstructionDecoder.be2(bytes, at);
                ClassOperands { valid = index > 0u, text = Str("#") + dis_u2s(index) }
            },
            class_isa_ns.ClassLayout.BranchShort => {
                ClassInstructionDecoder.branch_text(pc, dis_signed(ClassInstructionDecoder.be2(bytes, at), 16u), code_length)
            },
            class_isa_ns.ClassLayout.BranchWord => {
                ClassInstructionDecoder.branch_text(pc, dis_signed(ClassInstructionDecoder.be4(bytes, at), 32u), code_length)
            },
            class_isa_ns.ClassLayout.InvokeInterface => {
                let index = ClassInstructionDecoder.be2(bytes, at);
                let count = bytes[at + 2u] as USize;
                ClassOperands { valid = index > 0u and count > 0u and bytes[at + 3u] == 0ub,
                    text = Str("#") + dis_u2s(index) + Str(", count=") + dis_u2s(count) }
            },
            class_isa_ns.ClassLayout.InvokeDynamic => {
                let index = ClassInstructionDecoder.be2(bytes, at);
                ClassOperands { valid = index > 0u and ClassInstructionDecoder.be2(bytes, at + 2u) == 0u,
                    text = Str("#") + dis_u2s(index) }
            },
            class_isa_ns.ClassLayout.MultiArray => {
                let index = ClassInstructionDecoder.be2(bytes, at);
                let dims = bytes[at + 2u] as USize;
                ClassOperands { valid = index > 0u and dims > 0u,
                    text = Str("#") + dis_u2s(index) + Str(", dimensions=") + dis_u2s(dims) }
            },
            class_isa_ns.ClassLayout.ArrayType => {
                let atype = bytes[at] as USize;
                ClassOperands { valid = atype >= 4u and atype <= 11u, text = Str("atype=") + dis_u2s(atype) }
            },
            _ => { ClassOperands { valid = false, text = Str("") } },
        }
    }

    func branch_text(pc:USize, delta:ISize, code_length:USize):ClassOperands {
        if not ClassInstructionDecoder.target_ok(pc, delta, code_length) then {
            return ClassOperands { valid = false, text = Str("") };
        };
        ClassInstructionDecoder.good_operands(Str("target=") + dis_i2s((pc as ISize) + delta))
    }

    func good_operands(text: Str): ClassOperands {
        ClassOperands { valid = true, text = text }
    }

    func decode_wide(bytes: Dsa[UByte], start: USize, code_length: USize,
                     pc: USize, opcode: USize): DecodedInstruction {
        if code_length - pc < 2u then { return invalid_instruction(pc, opcode); } else { };
        let embedded: USize = bytes[start + pc + 1u];
        let embedded_info = class_opcode_info(embedded);
        let increment = embedded_info.layout == class_isa_ns.ClassLayout.Increment;
        let allowed = embedded_info.layout == class_isa_ns.ClassLayout.Local or increment;
        let length = if increment then { 6u } else { 4u };
        if not allowed or length > code_length - pc then {
            return invalid_instruction(pc, opcode);
        } else { };
        let operands = dis_u2s(ClassInstructionDecoder.be2(bytes, start + pc + 2u));
        if increment then {
            operands = operands + Str(", ")
                + dis_i2s(dis_signed(ClassInstructionDecoder.be2(bytes, start + pc + 4u), 16u));
        } else { };
        DecodedInstruction {
            valid = true, offset = pc, opcode = opcode, length = length,
            mnemonic = Str("wide.") + embedded_info.mnemonic, operands = operands,
        }
    }

    func decode_table_switch(bytes: Dsa[UByte], start: USize, code_length: USize,
                             pc: USize, opcode: USize): DecodedInstruction {
        let cursor = pc + 1u;
        while cursor % 4u != 0u do {
            if cursor >= code_length or bytes[start + cursor] != 0ub then { return invalid_instruction(pc, opcode); };
            cursor = cursor + 1u;
        };
        if cursor > code_length or 12u > code_length - cursor then {
            return invalid_instruction(pc, opcode);
        } else { };
        let default_delta = dis_signed(ClassInstructionDecoder.be4(bytes, start + cursor), 32u);
        let low = dis_signed(ClassInstructionDecoder.be4(bytes, start + cursor + 4u), 32u);
        let high = dis_signed(ClassInstructionDecoder.be4(bytes, start + cursor + 8u), 32u);
        if high < low then { return invalid_instruction(pc, opcode); } else { };
        let table = cursor + 12u;
        # Bias signed keys before subtracting: high-low+1 can overflow ISize on i686.
        let low_key = ClassInstructionDecoder.be4(bytes, start + cursor + 4u) ^ 0x80000000u;
        let high_key = ClassInstructionDecoder.be4(bytes, start + cursor + 8u) ^ 0x80000000u;
        let distance = high_key - low_key;
        if table > code_length or distance >= (code_length - table) / 4u then {
            return invalid_instruction(pc, opcode);
        } else { };
        let count = distance + 1u;
        let valid = ClassInstructionDecoder.target_ok(pc, default_delta, code_length);
        let i = 0u;
        while i < count and valid do {
            let delta = dis_signed(ClassInstructionDecoder.be4(bytes, start + table + i * 4u), 32u);
            valid = ClassInstructionDecoder.target_ok(pc, delta, code_length); i = i + 1u;
        };
        if not valid then { return invalid_instruction(pc, opcode); };
        let length = table + count * 4u - pc;
        let out = strbuf.StrBuf.create(64u);
        out.push_str("low="); out.push_str(dis_i2s(low));
        out.push_str(", high="); out.push_str(dis_i2s(high));
        out.push_str(", default="); out.push_str(dis_i2s((pc as ISize) + default_delta));
        i = 0u;
        while i < count do {
            let delta = dis_signed(ClassInstructionDecoder.be4(bytes, start + table + i * 4u), 32u);
            out.push_str(", "); out.push_str(dis_i2s(low + i as ISize));
            out.push_str(":"); out.push_str(dis_i2s((pc as ISize) + delta));
            i = i + 1u;
        };
        DecodedInstruction {
            valid = valid, offset = pc, opcode = opcode, length = length,
            mnemonic = Str("tableswitch"), operands = out.to_str(),
        }
    }

    func decode_lookup_switch(bytes: Dsa[UByte], start: USize, code_length: USize,
                              pc: USize, opcode: USize): DecodedInstruction {
        let cursor = pc + 1u;
        while cursor % 4u != 0u do {
            if cursor >= code_length or bytes[start + cursor] != 0ub then { return invalid_instruction(pc, opcode); };
            cursor = cursor + 1u;
        };
        if cursor > code_length or 8u > code_length - cursor then {
            return invalid_instruction(pc, opcode);
        } else { };
        let default_delta = dis_signed(ClassInstructionDecoder.be4(bytes, start + cursor), 32u);
        let pairs_signed = dis_signed(ClassInstructionDecoder.be4(bytes, start + cursor + 4u), 32u);
        if pairs_signed < 0i then { return invalid_instruction(pc, opcode); } else { };
        let pairs = pairs_signed as USize; let table = cursor + 8u;
        if table > code_length or pairs > (code_length - table) / 8u then {
            return invalid_instruction(pc, opcode);
        } else { };
        let valid = ClassInstructionDecoder.target_ok(pc, default_delta, code_length);
        let previous = 0i; let i = 0u;
        while i < pairs and valid do {
            let match_value = dis_signed(ClassInstructionDecoder.be4(bytes, start + table + i * 8u), 32u);
            let delta = dis_signed(ClassInstructionDecoder.be4(bytes, start + table + i * 8u + 4u), 32u);
            if i > 0u and match_value <= previous then { valid = false; }
            else { previous = match_value; valid = ClassInstructionDecoder.target_ok(pc, delta, code_length); };
            i = i + 1u;
        };
        if not valid then { return invalid_instruction(pc, opcode); };
        let length = table + pairs * 8u - pc;
        let out = strbuf.StrBuf.create(64u);
        out.push_str("pairs="); out.push_str(dis_u2s(pairs));
        out.push_str(", default="); out.push_str(dis_i2s((pc as ISize) + default_delta));
        i = 0u;
        while i < pairs do {
            let key = dis_signed(ClassInstructionDecoder.be4(bytes, start + table + i * 8u), 32u);
            let delta = dis_signed(ClassInstructionDecoder.be4(bytes, start + table + i * 8u + 4u), 32u);
            out.push_str(", "); out.push_str(dis_i2s(key));
            out.push_str(":"); out.push_str(dis_i2s((pc as ISize) + delta));
            i = i + 1u;
        };
        DecodedInstruction {
            valid = valid, offset = pc, opcode = opcode, length = length,
            mnemonic = Str("lookupswitch"), operands = out.to_str(),
        }
    }

    func target_ok(pc: USize, delta: ISize, code_length: USize): Bool {
        if pc >= code_length then { return false; };
        if delta >= 0i then { delta < (code_length - pc) as ISize }
        else { delta >= 0i - (pc as ISize) }
    }

    func targets_on_boundaries(bytes: Dsa[UByte], start: USize,
                               items: Dsa[DecodedInstruction]): Bool {
        let i = 0u;
        while i < items.len do {
            let item = items[i]; let opcode = item.opcode;
            if (opcode >= 0x99u and opcode <= 0xA8u)
                or opcode == 0xC6u or opcode == 0xC7u then {
                let delta = dis_signed(
                    ClassInstructionDecoder.be2(bytes, start + item.offset + 1u), 16u);
                if not instruction_boundary(
                    items, (item.offset as ISize) + delta) then { return false; } else { };
            } else if opcode == 0xC8u or opcode == 0xC9u then {
                let delta = dis_signed(
                    ClassInstructionDecoder.be4(bytes, start + item.offset + 1u), 32u);
                if not instruction_boundary(
                    items, (item.offset as ISize) + delta) then { return false; } else { };
            } else if opcode == 0xAAu then {
                if not ClassInstructionDecoder.table_targets_on_boundaries(
                    bytes, start, item.offset, items) then { return false; } else { };
            } else if opcode == 0xABu then {
                if not ClassInstructionDecoder.lookup_targets_on_boundaries(
                    bytes, start, item.offset, items) then { return false; } else { };
            } else { };
            i = i + 1u;
        };
        true
    }

    func table_targets_on_boundaries(bytes: Dsa[UByte], start: USize, pc: USize,
                                     items: Dsa[DecodedInstruction]): Bool {
        let cursor = pc + 1u;
        while cursor % 4u != 0u do { cursor = cursor + 1u; };
        let default_delta = dis_signed(
            ClassInstructionDecoder.be4(bytes, start + cursor), 32u);
        let low = dis_signed(ClassInstructionDecoder.be4(bytes, start + cursor + 4u), 32u);
        let high = dis_signed(ClassInstructionDecoder.be4(bytes, start + cursor + 8u), 32u);
        if not instruction_boundary(items, (pc as ISize) + default_delta) then {
            return false;
        } else { };
        let count = (high - low + 1i) as USize; let i = 0u; let table = cursor + 12u;
        while i < count do {
            let delta = dis_signed(
                ClassInstructionDecoder.be4(bytes, start + table + i * 4u), 32u);
            if not instruction_boundary(items, (pc as ISize) + delta) then {
                return false;
            } else { i = i + 1u; };
        };
        true
    }

    func lookup_targets_on_boundaries(bytes: Dsa[UByte], start: USize, pc: USize,
                                      items: Dsa[DecodedInstruction]): Bool {
        let cursor = pc + 1u;
        while cursor % 4u != 0u do { cursor = cursor + 1u; };
        let default_delta = dis_signed(
            ClassInstructionDecoder.be4(bytes, start + cursor), 32u);
        let pairs = ClassInstructionDecoder.be4(bytes, start + cursor + 4u);
        if not instruction_boundary(items, (pc as ISize) + default_delta) then {
            return false;
        } else { };
        let i = 0u; let table = cursor + 8u;
        while i < pairs do {
            let delta = dis_signed(
                ClassInstructionDecoder.be4(bytes, start + table + i * 8u + 4u), 32u);
            if not instruction_boundary(items, (pc as ISize) + delta) then {
                return false;
            } else { i = i + 1u; };
        };
        true
    }

    func exception_boundaries(code: CodeInfo,
                              items: Dsa[DecodedInstruction]): Bool {
        let i = 0u;
        while i < code.exceptions.len do {
            let item = code.exceptions[i];
            if not instruction_boundary(items, item.start_pc as ISize)
                or (item.end_pc != code.code_length
                    and not instruction_boundary(items, item.end_pc as ISize))
                or not instruction_boundary(items, item.handler_pc as ISize) then {
                return false;
            } else { i = i + 1u; };
        };
        true
    }

    func be2(bytes: Dsa[UByte], offset: USize): USize {
        ((bytes[offset] as USize) << 8u) | (bytes[offset + 1u] as USize)
    }

    func be4(bytes: Dsa[UByte], offset: USize): USize {
        ((bytes[offset] as USize) << 24u) | ((bytes[offset + 1u] as USize) << 16u)
            | ((bytes[offset + 2u] as USize) << 8u) | (bytes[offset + 3u] as USize)
    }
};

impl ClassDisassembler {
    func reference(file: ClassFile, index: USize): ReferenceResult {
        if index == 0u or index >= file.pool.len then {
            return ReferenceResult.Failed(ReferenceFailure.InvalidIndex);
        } else { };
        let tag = file.pool[index].tag;
        if tag == 0u or tag == 2u or tag == 12u or tag == 13u or tag == 14u or tag > 18u then {
            return ReferenceResult.Failed(ReferenceFailure.WrongConstantKind);
        } else { };
        ReferenceResult.Resolved(ResolvedReference { kind = ReferenceKind.ConstantPool,
            index = index, offset = 0u, text = ClassDisassembler.constant(file, index, 0u) })
    }

    func constant(file: ClassFile, index: USize, depth: USize): Str {
        if index == 0u or index >= file.pool.len or depth > 4u then { return Str("<invalid constant>"); } else { };
        let cp = file.pool[index];
        if cp.tag == 1u then { return dis_quote(cp.utf8); } else { };
        if cp.tag == 3u then { return cp.bits.signed_text(32u); } else { };
        if cp.tag == 5u then { return cp.bits.signed_text(64u); } else { };
        if cp.tag == 4u or cp.tag == 6u then { return Str("bits=") + cp.bits.unsigned_text(); } else { };
        if cp.tag == 7u then { return file.class_name(index); } else { };
        if cp.tag == 8u then { return dis_quote(file.utf8_at(cp.string_index)); } else { };
        if cp.tag >= 9u and cp.tag <= 11u then {
            return file.class_name(cp.class_index) + Str(".") + file.nat_name(cp.name_and_type_index)
                + Str(":") + file.nat_descriptor(cp.name_and_type_index);
        } else { };
        if cp.tag == 15u then {
            return Str("handle[") + dis_u2s(cp.reference_kind) + Str("] ")
                + ClassDisassembler.constant(file, cp.reference_index, depth + 1u);
        } else { };
        if cp.tag == 16u then { return file.utf8_at(cp.descriptor_index); } else { };
        if cp.tag == 17u or cp.tag == 18u then {
            return Str("bootstrap#") + dis_u2s(cp.bootstrap_method_attr_index) + Str(" ")
                + file.nat_name(cp.name_and_type_index) + Str(":") + file.nat_descriptor(cp.name_and_type_index);
        } else { }; Str("<unsupported constant>")
    }
    func resolve_stream(file: ClassFile, code: CodeInfo, stream: InstructionStream): InstructionStream {
        DecodeDiagnostic.stream(ClassDisassembler.resolve_stream_result(file, code, stream))
    }
    func resolve_stream_result(file: ClassFile, code: CodeInfo, stream: InstructionStream): MethodDecodeResult {
        let i = 0u;
        while i < stream.instructions.len do {
            let item = stream.instructions[i];
            let root = class_opcode_info(item.opcode);
            let at = code.code_offset + item.offset + 1u;
            let info = if root.layout == class_isa_ns.ClassLayout.Wide then { class_opcode_info(file.bytes[at]) } else { root };
            if not classfile_ns.class_instruction_version(info.opcode, file.major) then {
                return DecodeDiagnostic.instruction(item.offset, DecodeProblem.MalformedCode);
            };
            if info.pool != class_isa_ns.ClassPoolKind.None then {
                let index = if info.layout == class_isa_ns.ClassLayout.PoolByte then { file.bytes[at] as USize }
                    else { ClassInstructionDecoder.be2(file.bytes, at) };
                if index == 0u or index >= file.pool.len then {
                    return DecodeDiagnostic.instruction(item.offset, DecodeProblem.Reference(ReferenceKind.ConstantPool, index, ReferenceFailure.InvalidIndex));
                };
                let extra = if info.layout == class_isa_ns.ClassLayout.InvokeInterface or info.layout == class_isa_ns.ClassLayout.MultiArray
                    then { file.bytes[at + 2u] as USize } else { 0u };
                if not classfile_ns.class_instruction_reference(file, info, index, extra) then {
                    return DecodeDiagnostic.instruction(item.offset, DecodeProblem.Reference(ReferenceKind.ConstantPool, index, ReferenceFailure.WrongConstantKind));
                };
                match ClassDisassembler.reference(file, index) do {
                    ReferenceResult.Resolved(symbol) => { item.operands = item.operands + Str(" // ") + symbol.text; },
                    ReferenceResult.Failed(reason) => { return DecodeDiagnostic.instruction(item.offset, DecodeProblem.Reference(ReferenceKind.ConstantPool, index, reason)); },
                };
            } else { }; i = i + 1u;
        }; MethodDecodeResult.Decoded(stream)
    }
    func disassemble(file: ClassFile): Str {
        if not file.valid then { return Str("invalid class\n"); } else { };
        let text = Str("class ") + file.class_name(file.this_class) + Str("\n");
        let i = 0u;
        while i < file.methods.len do {
            let method = file.methods[i];
            text = text + Str("  method ") + file.utf8_at(method.name_index)
                + file.utf8_at(method.descriptor_index) + Str("\n");
            text = text + DecodeDiagnostic.listing(ClassInstructionDecoder.inspect_method(file, method));
            i = i + 1u;
        };
        text
    }
};
