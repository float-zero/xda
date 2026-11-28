import dex_ns from "../obj/dex/parser";
import common_ns from "../isa/common/instruction";
import dex_isa_ns from "../isa/dalvik/isa";
import word64_ns from "../isa/common/word64";
import { Word64 } from "../isa/common/word64";
import { DexCodeInfo, DexEncodedMethod, DexFile } from "../obj/dex/parser";
import {
    DecodedInstruction, InstructionStream, dis_i2s, dis_signed,
    dis_u2s, instruction_text, invalid_instruction, invalid_instruction_stream,
} from "../isa/common/instruction";
import { DexOpcodeInfo, dex_opcode_info } from "../isa/dalvik/isa";
import strbuf from "std/strbuf";

# instruction/dex_disasm — Dalvik 16-bit code-unit 指令、payload 和类级反汇编。

class DexInstructionDecoder { };
class DexDisassembler { };
class DexOperands { valid: Bool, text: Str };

impl DexInstructionDecoder {
    func decode(bytes: Dsa[UByte], start: USize, code_units: USize): InstructionStream {
        if start > bytes.len or code_units > (bytes.len - start) / 2u then {
            return invalid_instruction_stream();
        } else { };
        let pc = 0u; let count = 0u; let good = code_units > 0u;
        while pc < code_units and good do {
            let item = DexInstructionDecoder.decode_one(bytes, start, code_units, pc);
            if not item.valid or item.length == 0u or item.length > code_units - pc then {
                good = false;
            } else { pc = pc + item.length; count = count + 1u; };
        };
        if not good or pc != code_units then { return invalid_instruction_stream(); } else { };
        let items = Dsa[DecodedInstruction; count]; pc = 0u; let i = 0u;
        while i < count do {
            items[i] = DexInstructionDecoder.decode_one(bytes, start, code_units, pc);
            pc = pc + items[i].length; i = i + 1u;
        };
        if not DexInstructionDecoder.targets_on_boundaries(bytes, start, code_units, items) then {
            return invalid_instruction_stream();
        } else { };
        InstructionStream { valid = true, instructions = items }
    }

    func decode_code(file: DexFile, code: DexCodeInfo): InstructionStream {
        if not file.valid or not code.valid then { return invalid_instruction_stream(); } else { };
        let stream = DexInstructionDecoder.decode(
            file.bytes, code.instructions_offset, code.insns_size);
        if stream.valid
            and DexInstructionDecoder.references_valid(file, code, stream.instructions)
            and DexInstructionDecoder.registers_valid(file.bytes, code, stream.instructions)
            and DexInstructionDecoder.exception_boundaries(code, stream.instructions) then {
            stream
        } else { invalid_instruction_stream() }
    }

    func decode_one(bytes: Dsa[UByte], start: USize, code_units: USize,
                    pc: USize): DecodedInstruction {
        if start > bytes.len or code_units > (bytes.len - start) / 2u or pc >= code_units then {
            return invalid_instruction(pc, 0u);
        };
        let word = DexInstructionDecoder.unit(bytes, start, pc);
        let opcode = word & 0xFFu;
        if opcode == 0u and word != 0u then {
            return DexInstructionDecoder.decode_payload(bytes, start, code_units, pc, word);
        } else { };
        let info = dex_opcode_info(opcode);
        if not info.valid or info.size == 0u or info.size > code_units - pc then {
            return invalid_instruction(pc, opcode);
        } else { };
        if info.branch != dex_isa_ns.DexBranch.None and info.branch != dex_isa_ns.DexBranch.AllowZero and
           DexInstructionDecoder.branch_delta(bytes,start,pc,info.format) == 0i then {
            return invalid_instruction(pc, opcode);
        };
        let operands = DexInstructionDecoder.decode_operands(
            bytes, start, code_units, pc, word, info);
        if not operands.valid then { return invalid_instruction(pc, opcode); };
        DecodedInstruction {
            valid = true, offset = pc, opcode = opcode, length = info.size,
            mnemonic = info.mnemonic, operands = operands.text,
        }
    }

    func decode_payload(bytes: Dsa[UByte], start: USize, code_units: USize,
                        pc: USize, ident: USize): DecodedInstruction {
        if start > bytes.len or code_units > (bytes.len - start) / 2u or
           pc >= code_units or pc % 2u != 0u then { return invalid_instruction(pc, ident); };
        if ident == 0x0100u then {
            if code_units - pc < 4u then { return invalid_instruction(pc, ident); } else { };
            let size = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            if size > (code_units - pc - 4u) / 2u then { return invalid_instruction(pc, ident); };
            let first = dis_signed(DexInstructionDecoder.u4(bytes,start,pc + 2u),32u);
            if size > 0u and first > 2147483647i - ((size - 1u) as ISize) then {
                return invalid_instruction(pc, ident);
            };
            DecodedInstruction {
                valid = true, offset = pc, opcode = ident, length = 4u + size * 2u,
                mnemonic = Str("packed-switch-payload"),
                operands = DexInstructionDecoder.switch_operands(bytes, start, pc, size, true),
            }
        } else if ident == 0x0200u then {
            if code_units - pc < 2u then { return invalid_instruction(pc, ident); } else { };
            let size = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            if size > (code_units - pc - 2u) / 4u then { return invalid_instruction(pc, ident); } else { };
            let i = 0u; let previous = 0i; let sorted = true;
            while i < size and sorted do {
                let key = dis_signed(DexInstructionDecoder.u4(bytes, start, pc + 2u + i * 2u), 32u);
                if i > 0u and key <= previous then { sorted = false; } else { };
                previous = key; i = i + 1u;
            };
            if not sorted then { return invalid_instruction(pc, ident); };
            DecodedInstruction {
                valid = true, offset = pc, opcode = ident, length = 2u + size * 4u,
                mnemonic = Str("sparse-switch-payload"),
                operands = DexInstructionDecoder.switch_operands(bytes, start, pc, size, false),
            }
        } else if ident == 0x0300u then {
            if code_units - pc < 4u then { return invalid_instruction(pc, ident); } else { };
            let width = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            let size = DexInstructionDecoder.u4(bytes, start, pc + 2u);
            if width == 0u or (width != 1u and width != 2u and width != 4u and width != 8u)
                or size > ((code_units - pc - 4u) * 2u) / width then {
                return invalid_instruction(pc, ident);
            } else { };
            let byte_count = size * width; let data_units = (byte_count + 1u) / 2u;
            DecodedInstruction {
                valid = true, offset = pc, opcode = ident, length = 4u + data_units,
                mnemonic = Str("fill-array-data-payload"),
                operands = DexInstructionDecoder.array_operands(bytes, start, pc, width, size),
            }
        } else { invalid_instruction(pc, ident) }
    }

    func switch_operands(bytes: Dsa[UByte], start: USize, pc: USize,
                         size: USize, packed: Bool): Str {
        let out = strbuf.StrBuf.create(64u);
        out.push_str("size=");
        out.push_usize(size);
        let base = if packed then { pc + 4u } else { pc + 2u + size * 2u };
        let first_key = if packed then { dis_signed(DexInstructionDecoder.u4(bytes, start, pc + 2u), 32u) }
            else { 0i };
        let i = 0u;
        while i < size do {
            let key = if packed then { first_key + i as ISize }
                else { dis_signed(DexInstructionDecoder.u4(bytes, start, pc + 2u + i * 2u), 32u) };
            let delta = dis_signed(DexInstructionDecoder.u4(bytes, start, base + i * 2u), 32u);
            out.push_str(", ");
            out.push_str(dis_i2s(key)[..]);
            out.push_byte(58ub);
            out.push_str(dis_i2s(delta)[..]);
            i = i + 1u;
        };
        out.to_str()
    }

    func array_operands(bytes: Dsa[UByte], start: USize, pc: USize,
                        width: USize, size: USize): Str {
        let out = strbuf.StrBuf.create(64u);
        out.push_str("width=");
        out.push_usize(width);
        out.push_str(", size=");
        out.push_usize(size);
        let data_pc = pc + 4u;
        let i = 0u;
        while i < size do {
            let value = if width == 1u then {
                dis_i2s(dis_signed(bytes[start + data_pc * 2u + i] as USize, 8u))
            } else if width == 2u then {
                dis_i2s(dis_signed(DexInstructionDecoder.unit(bytes, start, data_pc + i), 16u))
            } else if width == 4u then {
                dis_i2s(dis_signed(DexInstructionDecoder.u4(bytes, start, data_pc + i * 2u), 32u))
            } else {
                DexInstructionDecoder.u8(bytes, start, data_pc + i * 4u).signed_text(64u)
            };
            out.push_str(", ");
            out.push_str(value[..]);
            i = i + 1u;
        };
        out.to_str()
    }

    func decode_operands(bytes: Dsa[UByte], start: USize, code_units: USize,
                         pc: USize, word: USize, info: DexOpcodeInfo): DexOperands {
        let format = info.format; let a4 = (word >> 8u) & 0xFu; let b4 = word >> 12u;
        let aa = word >> 8u;
        if format == dex_isa_ns.DexFormat.F10x then {
            return DexInstructionDecoder.operands(word >> 8u == 0u, Str(""));
        } else if format == dex_isa_ns.DexFormat.F12x then {
            return DexInstructionDecoder.operands(true,
                dex_reg(a4) + Str(", ") + dex_reg(b4));
        } else if format == dex_isa_ns.DexFormat.F11n then {
            return DexInstructionDecoder.operands(true,
                dex_reg(a4) + Str(", #") + dis_i2s(dis_signed(b4, 4u)));
        } else if format == dex_isa_ns.DexFormat.F11x then {
            return DexInstructionDecoder.operands(true, dex_reg(aa));
        } else if format == dex_isa_ns.DexFormat.F10t then {
            let delta = dis_signed(aa, 8u);
            return DexInstructionDecoder.branch_operands(pc, delta, code_units, Str(""));
        } else if format == dex_isa_ns.DexFormat.F20t then {
            let delta = dis_signed(DexInstructionDecoder.unit(bytes, start, pc + 1u), 16u);
            let value = DexInstructionDecoder.branch_operands(pc, delta, code_units, Str(""));
            value.valid = value.valid and aa == 0u; return value;
        } else if format == dex_isa_ns.DexFormat.F22x then {
            return DexInstructionDecoder.operands(true,
                dex_reg(aa) + Str(", ") + dex_reg(DexInstructionDecoder.unit(bytes, start, pc + 1u)));
        } else if format == dex_isa_ns.DexFormat.F21t then {
            let delta = dis_signed(DexInstructionDecoder.unit(bytes, start, pc + 1u), 16u);
            return DexInstructionDecoder.branch_operands(pc, delta, code_units, dex_reg(aa) + Str(", "));
        } else if format == dex_isa_ns.DexFormat.F21s then {
            let value = dis_signed(DexInstructionDecoder.unit(bytes, start, pc + 1u), 16u);
            return DexInstructionDecoder.operands(true,
                dex_reg(aa) + Str(", #") + dis_i2s(value));
        } else if format == dex_isa_ns.DexFormat.F21h then {
            let raw = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            let text = if info.literal_high == 48u then {
                Word64.make(raw << 16u, 0u).signed_text(64u)
            } else { Word64.make(0u, raw << 16u).signed_text(32u) };
            return DexInstructionDecoder.operands(true, dex_reg(aa) + Str(", #") + text);
        } else if format == dex_isa_ns.DexFormat.F21c then {
            let index = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            return DexInstructionDecoder.operands(true,
                dex_reg(aa) + Str(", ") + dex_ref(info.ref_kind, index));
        } else if format == dex_isa_ns.DexFormat.F23x then {
            let next = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            return DexInstructionDecoder.operands(true, dex_reg(aa) + Str(", ")
                + dex_reg(next & 0xFFu) + Str(", ") + dex_reg(next >> 8u));
        } else if format == dex_isa_ns.DexFormat.F22b then {
            let next = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            return DexInstructionDecoder.operands(true, dex_reg(aa) + Str(", ")
                + dex_reg(next & 0xFFu) + Str(", #")
                + dis_i2s(dis_signed(next >> 8u, 8u)));
        } else if format == dex_isa_ns.DexFormat.F22t then {
            let delta = dis_signed(DexInstructionDecoder.unit(bytes, start, pc + 1u), 16u);
            return DexInstructionDecoder.branch_operands(pc, delta, code_units,
                dex_reg(a4) + Str(", ") + dex_reg(b4) + Str(", "));
        } else if format == dex_isa_ns.DexFormat.F22s then {
            let value = dis_signed(DexInstructionDecoder.unit(bytes, start, pc + 1u), 16u);
            return DexInstructionDecoder.operands(true, dex_reg(a4) + Str(", ")
                + dex_reg(b4) + Str(", #") + dis_i2s(value));
        } else if format == dex_isa_ns.DexFormat.F22c then {
            let index = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            return DexInstructionDecoder.operands(true, dex_reg(a4) + Str(", ")
                + dex_reg(b4) + Str(", ") + dex_ref(info.ref_kind, index));
        } else if format == dex_isa_ns.DexFormat.F30t then {
            let delta = dis_signed(DexInstructionDecoder.u4(bytes, start, pc + 1u), 32u);
            let value = DexInstructionDecoder.branch_operands(pc, delta, code_units, Str(""));
            value.valid = value.valid and aa == 0u; return value;
        } else if format == dex_isa_ns.DexFormat.F32x then {
            return DexInstructionDecoder.operands(aa == 0u,
                dex_reg(DexInstructionDecoder.unit(bytes, start, pc + 1u)) + Str(", ")
                + dex_reg(DexInstructionDecoder.unit(bytes, start, pc + 2u)));
        } else if format == dex_isa_ns.DexFormat.F31i then {
            let value = dis_signed(DexInstructionDecoder.u4(bytes, start, pc + 1u), 32u);
            return DexInstructionDecoder.operands(true,
                dex_reg(aa) + Str(", #") + dis_i2s(value));
        } else if format == dex_isa_ns.DexFormat.F31t then {
            let delta = dis_signed(DexInstructionDecoder.u4(bytes, start, pc + 1u), 32u);
            return DexInstructionDecoder.branch_operands(pc, delta, code_units, dex_reg(aa) + Str(", "));
        } else if format == dex_isa_ns.DexFormat.F31c then {
            let index = DexInstructionDecoder.u4(bytes, start, pc + 1u);
            return DexInstructionDecoder.operands(true,
                dex_reg(aa) + Str(", ") + dex_ref(info.ref_kind, index));
        } else if format == dex_isa_ns.DexFormat.F35c then {
            return DexInstructionDecoder.format_35c(bytes, start, pc, word, info, false);
        } else if format == dex_isa_ns.DexFormat.F3rc then {
            return DexInstructionDecoder.format_range(bytes, start, pc, word, info, false);
        } else if format == dex_isa_ns.DexFormat.F45cc then {
            return DexInstructionDecoder.format_35c(bytes, start, pc, word, info, true);
        } else if format == dex_isa_ns.DexFormat.F4rcc then {
            return DexInstructionDecoder.format_range(bytes, start, pc, word, info, true);
        } else if format == dex_isa_ns.DexFormat.F51l then {
            let raw = DexInstructionDecoder.u8(bytes, start, pc + 1u);
            return DexInstructionDecoder.operands(true,
                dex_reg(aa) + Str(", #") + raw.signed_text(64u));
        } else { };
        DexInstructionDecoder.operands(false, Str(""))
    }

    func format_35c(bytes: Dsa[UByte], start: USize, pc: USize, word: USize,
                    info: DexOpcodeInfo, two_refs: Bool): DexOperands {
        let count = word >> 12u; let g = (word >> 8u) & 0xFu;
        let index = DexInstructionDecoder.unit(bytes, start, pc + 1u);
        let packed = DexInstructionDecoder.unit(bytes, start, pc + 2u);
        if count > 5u then { return DexInstructionDecoder.operands(false, Str("")); } else { };
        let text = Str("{"); let i = 0u;
        while i < count do {
            let reg = if i == 0u then { packed & 0xFu }
                else if i == 1u then { (packed >> 4u) & 0xFu }
                else if i == 2u then { (packed >> 8u) & 0xFu }
                else if i == 3u then { (packed >> 12u) & 0xFu }
                else { g };
            if i > 0u then { text = text + Str(", "); } else { };
            text = text + dex_reg(reg); i = i + 1u;
        };
        text = text + Str("}, ") + dex_ref(info.ref_kind, index);
        if two_refs then {
            text = text + Str(", proto@")
                + dis_u2s(DexInstructionDecoder.unit(bytes, start, pc + 3u));
        } else { };
        DexInstructionDecoder.operands(true, text)
    }

    func format_range(bytes: Dsa[UByte], start: USize, pc: USize, word: USize,
                      info: DexOpcodeInfo, two_refs: Bool): DexOperands {
        let count = word >> 8u; let index = DexInstructionDecoder.unit(bytes, start, pc + 1u);
        let first = DexInstructionDecoder.unit(bytes, start, pc + 2u);
        let good = count == 0u or first <= 0xFFFFu - (count - 1u);
        let text = if count == 0u then { Str("{}") }
            else { Str("{") + dex_reg(first) + Str("..")
                + dex_reg(first + count - 1u) + Str("}") };
        text = text + Str(", ") + dex_ref(info.ref_kind, index);
        if two_refs then {
            text = text + Str(", proto@")
                + dis_u2s(DexInstructionDecoder.unit(bytes, start, pc + 3u));
        } else { };
        DexInstructionDecoder.operands(good, text)
    }

    func branch_delta(bytes:Dsa[UByte], start:USize, pc:USize, form:dex_isa_ns.DexFormat):ISize {
        if form == dex_isa_ns.DexFormat.F10t then {
            dis_signed(DexInstructionDecoder.unit(bytes,start,pc) >> 8u,8u)
        } else if form == dex_isa_ns.DexFormat.F30t or form == dex_isa_ns.DexFormat.F31t then {
            dis_signed(DexInstructionDecoder.u4(bytes,start,pc + 1u),32u)
        } else { dis_signed(DexInstructionDecoder.unit(bytes,start,pc + 1u),16u) }
    }
    func targets_on_boundaries(bytes:Dsa[UByte], start:USize, units:USize, items:Dsa[DecodedInstruction]):Bool {
        let i = 0u;
        while i < items.len do {
            let item = items[i];
            if item.opcode <= 255u then {
                let info = dex_opcode_info(item.opcode);
                let policy = info.branch;
                if policy != dex_isa_ns.DexBranch.None then {
                    let delta = DexInstructionDecoder.branch_delta(bytes,start,item.offset,info.format);
                    if not dex_delta_fits(item.offset,delta,units) then { return false; };
                    let target = dex_branch_target(item.offset,delta);
                    if policy == dex_isa_ns.DexBranch.NonZero or policy == dex_isa_ns.DexBranch.AllowZero then {
                        if not dex_executable_boundary(items,target) then { return false; };
                    } else {
                        if not DexInstructionDecoder.payload_matches(items,target,policy) then { return false; };
                        if policy != dex_isa_ns.DexBranch.ArrayData and
                           not DexInstructionDecoder.switch_targets(bytes,start,units,items,item.offset,target,policy) then {
                            return false;
                        };
                    };
                };
            };
            i = i + 1u;
        };
        true
    }
    func payload_matches(items:Dsa[DecodedInstruction], offset:USize, policy:dex_isa_ns.DexBranch):Bool {
        if offset % 2u != 0u then { return false; };
        let expected = if policy == dex_isa_ns.DexBranch.ArrayData then { 0x0300u }
            else if policy == dex_isa_ns.DexBranch.PackedSwitch then { 0x0100u } else { 0x0200u };
        let index = dex_instruction_index(items,offset);
        index < items.len and items[index].opcode == expected
    }

    func switch_targets(bytes: Dsa[UByte], start: USize, code_units: USize,
                        items: Dsa[DecodedInstruction], switch_pc: USize,
                        payload_pc: USize, policy: dex_isa_ns.DexBranch): Bool {
        let size = DexInstructionDecoder.unit(bytes, start, payload_pc + 1u);
        let target_base = if policy == dex_isa_ns.DexBranch.PackedSwitch then { payload_pc + 4u }
            else { payload_pc + 2u + size * 2u };
        let i = 0u;
        while i < size do {
            let delta = dis_signed(DexInstructionDecoder.u4(
                bytes, start, target_base + i * 2u), 32u);
            if not dex_delta_fits(switch_pc,delta,code_units) or
               not dex_executable_boundary(items,dex_branch_target(switch_pc,delta)) then {
                return false;
            } else { i = i + 1u; };
        };
        target_base <= code_units
    }

    func references_valid(file: DexFile, code: DexCodeInfo,
                          items: Dsa[DecodedInstruction]): Bool {
        let i = 0u;
        while i < items.len do {
            let item = items[i];
            if item.opcode <= 0xFFu then {
                if not dex_isa_ns.dex_version_allows(item.opcode, dex_ns.dex_version_number(file.version)) then { return false; };
                let info = dex_opcode_info(item.opcode);
                if info.ref_kind != dex_isa_ns.DexReference.None then {
                    let index = if info.format == dex_isa_ns.DexFormat.F31c then {
                        DexInstructionDecoder.u4(file.bytes, code.instructions_offset, item.offset + 1u)
                    } else { DexInstructionDecoder.unit(
                        file.bytes, code.instructions_offset, item.offset + 1u) };
                    if not dex_reference_fits(file, info.ref_kind, index) then { return false; } else { };
                } else { };
                if (info.format == dex_isa_ns.DexFormat.F45cc or info.format == dex_isa_ns.DexFormat.F4rcc)
                    and DexInstructionDecoder.unit(file.bytes, code.instructions_offset,
                        item.offset + 3u) >= file.protos.len then { return false; } else { };
            } else { };
            i = i + 1u;
        };
        true
    }

    func registers_valid(bytes: Dsa[UByte], code: DexCodeInfo,
                         items: Dsa[DecodedInstruction]): Bool {
        let i = 0u;
        while i < items.len do {
            let item = items[i];
            if item.opcode <= 0xFFu then {
                let info = dex_opcode_info(item.opcode); let pc = item.offset;
                let word = DexInstructionDecoder.unit(bytes, code.instructions_offset, pc);
                if not DexInstructionDecoder.format_registers_fit(
                    bytes, code.instructions_offset, pc, word, info.format,
                    code.registers_size) then { return false; } else { };
            } else { };
            i = i + 1u;
        };
        true
    }

    func format_registers_fit(bytes: Dsa[UByte], start: USize, pc: USize,
                              word: USize, format: dex_isa_ns.DexFormat, limit: USize): Bool {
        let a4 = (word >> 8u) & 0xFu; let b4 = word >> 12u; let aa = word >> 8u;
        if format == dex_isa_ns.DexFormat.F12x or format == dex_isa_ns.DexFormat.F22t or format == dex_isa_ns.DexFormat.F22s or format == dex_isa_ns.DexFormat.F22c then {
            a4 < limit and b4 < limit
        } else if format == dex_isa_ns.DexFormat.F11n then { a4 < limit }
        else if format == dex_isa_ns.DexFormat.F11x or format == dex_isa_ns.DexFormat.F21t or format == dex_isa_ns.DexFormat.F21s
            or format == dex_isa_ns.DexFormat.F21h or format == dex_isa_ns.DexFormat.F21c or format == dex_isa_ns.DexFormat.F31i or format == dex_isa_ns.DexFormat.F31t
            or format == dex_isa_ns.DexFormat.F31c or format == dex_isa_ns.DexFormat.F51l then { aa < limit }
        else if format == dex_isa_ns.DexFormat.F22x then {
            aa < limit and DexInstructionDecoder.unit(bytes, start, pc + 1u) < limit
        } else if format == dex_isa_ns.DexFormat.F23x then {
            let next = DexInstructionDecoder.unit(bytes, start, pc + 1u);
            aa < limit and (next & 0xFFu) < limit and (next >> 8u) < limit
        } else if format == dex_isa_ns.DexFormat.F22b then {
            aa < limit and (DexInstructionDecoder.unit(bytes, start, pc + 1u) & 0xFFu) < limit
        } else if format == dex_isa_ns.DexFormat.F32x then {
            DexInstructionDecoder.unit(bytes, start, pc + 1u) < limit
                and DexInstructionDecoder.unit(bytes, start, pc + 2u) < limit
        } else if format == dex_isa_ns.DexFormat.F35c or format == dex_isa_ns.DexFormat.F45cc then {
            let count = word >> 12u; let g = (word >> 8u) & 0xFu;
            let packed = DexInstructionDecoder.unit(bytes, start, pc + 2u); let j = 0u;
            while j < count do {
                let reg = if j == 0u then { packed & 0xFu }
                    else if j == 1u then { (packed >> 4u) & 0xFu }
                    else if j == 2u then { (packed >> 8u) & 0xFu }
                    else if j == 3u then { (packed >> 12u) & 0xFu } else { g };
                if reg >= limit then { return false; } else { j = j + 1u; };
            };
            true
        } else if format == dex_isa_ns.DexFormat.F3rc or format == dex_isa_ns.DexFormat.F4rcc then {
            let count = word >> 8u; let first = DexInstructionDecoder.unit(bytes, start, pc + 2u);
            count == 0u or (first < limit and count <= limit - first)
        } else { true }
    }

    func exception_boundaries(code: DexCodeInfo,
                              items: Dsa[DecodedInstruction]): Bool {
        let i = 0u;
        while i < code.tries.len do {
            let item = code.tries[i]; let end = item.start_addr + item.insn_count;
            if not dex_executable_boundary(items, item.start_addr)
                or (end != code.insns_size and not dex_executable_boundary(items, end)) then {
                return false;
            } else { i = i + 1u; };
        };
        i = 0u;
        while i < code.handlers.len do {
            let handler = code.handlers[i]; let j = 0u;
            while j < handler.addresses.len do {
                if not dex_executable_boundary(items, handler.addresses[j]) then {
                    return false;
                } else { j = j + 1u; };
            };
            if handler.has_catch_all
                and not dex_executable_boundary(items, handler.catch_all_addr) then {
                return false;
            } else { i = i + 1u; };
        };
        true
    }

    func branch_operands(pc: USize, delta: ISize, code_units: USize,
                         prefix: Str): DexOperands {
        let good = dex_delta_fits(pc, delta, code_units);
        let target = if not good then { 0u } else if delta < 0i then {
            pc - (((0i - (delta + 1i)) as USize) + 1u)
        } else { pc + (delta as USize) };
        DexInstructionDecoder.operands(good,
            prefix + Str("target=") + dis_u2s(target))
    }
    func operands(valid: Bool, text: Str): DexOperands {
        DexOperands { valid = valid, text = text }
    }
    func unit(bytes: Dsa[UByte], start: USize, pc: USize): USize {
        let offset = start + pc * 2u;
        let lo: USize = bytes[offset]; let hi: USize = bytes[offset + 1u];
        lo + (hi << 8u)
    }
    func u4(bytes: Dsa[UByte], start: USize, pc: USize): USize {
        DexInstructionDecoder.unit(bytes, start, pc)
            | (DexInstructionDecoder.unit(bytes, start, pc + 1u) << 16u)
    }
    func u8(bytes: Dsa[UByte], start: USize, pc: USize): Word64 {
        let lo = DexInstructionDecoder.u4(bytes, start, pc);
        let hi = DexInstructionDecoder.u4(bytes, start, pc + 2u);
        Word64.make(hi, lo)
    }
};

impl DexDisassembler {
    func disassemble(file: DexFile): Str {
        if not file.valid then { return Str("invalid dex\n"); } else { };
        let result = Str(""); let i = 0u;
        while i < file.classes.len do {
            let definition = file.classes[i];
            result = result + Str("class ") + file.type_name(definition.class_idx) + Str("\n");
            let data = file.class_data(definition);
            if data.valid then {
                result = result + DexDisassembler.methods(file, data.direct_methods)
                    + DexDisassembler.methods(file, data.virtual_methods);
            } else { result = result + Str("  invalid class_data\n"); };
            i = i + 1u;
        };
        result
    }

    func methods(file: DexFile, methods: Dsa[DexEncodedMethod]): Str {
        let result = Str(""); let i = 0u;
        while i < methods.len do {
            let encoded = methods[i]; let method = file.methods[encoded.method_idx];
            result = result + Str("  method ") + file.method_name(encoded.method_idx)
                + file.proto_text(method.proto_idx) + Str("\n");
            if encoded.code_offset != 0u then {
                let code = file.parse_code(encoded.code_offset);
                let stream = DexInstructionDecoder.decode_code(file, code);
                if stream.valid then {
                    let j = 0u;
                    while j < stream.instructions.len do {
                        result = result + Str("    ")
                            + instruction_text(stream.instructions[j]) + Str("\n");
                        j = j + 1u;
                    };
                } else { result = result + Str("    invalid code\n"); };
            } else { };
            i = i + 1u;
        };
        result
    }
}

func dex_reg(index: USize): Str { Str("v") + dis_u2s(index) }

func dex_ref(kind: dex_isa_ns.DexReference, index: USize): Str {
    let name = if kind == dex_isa_ns.DexReference.StringId then { Str("string") }
        else if kind == dex_isa_ns.DexReference.TypeId then { Str("type") }
        else if kind == dex_isa_ns.DexReference.FieldId then { Str("field") }
        else if kind == dex_isa_ns.DexReference.MethodId then { Str("method") }
        else if kind == dex_isa_ns.DexReference.ProtoId then { Str("proto") }
        else if kind == dex_isa_ns.DexReference.CallSiteId then { Str("callsite") }
        else if kind == dex_isa_ns.DexReference.MethodHandleId then { Str("methodhandle") } else { Str("ref") };
    name + Str("@") + dis_u2s(index)
}

func dex_delta_fits(pc: USize, delta: ISize, code_units: USize): Bool {
    if delta < 0i then {
        let magnitude = ((0i - (delta + 1i)) as USize) + 1u; magnitude <= pc
    } else {
        let forward = delta as USize; pc <= code_units and forward < code_units - pc
    }
}

func dex_instruction_index(items:Dsa[DecodedInstruction],offset:USize):USize {
    let low = 0u;
    let high = items.len;
    while low < high do {
        let middle = low + (high - low) / 2u;
        let candidate = items[middle].offset;
        if candidate == offset then { return middle; };
        if candidate < offset then { low = middle + 1u; } else { high = middle; };
    };
    items.len
};
func dex_executable_boundary(items:Dsa[DecodedInstruction],offset:USize):Bool {
    let index = dex_instruction_index(items,offset);
    index < items.len and items[index].opcode <= 255u
};

func dex_reference_fits(file: DexFile, kind: dex_isa_ns.DexReference, index: USize): Bool {
    if kind == dex_isa_ns.DexReference.StringId then { index < file.strings.len }
    else if kind == dex_isa_ns.DexReference.TypeId then { index < file.types.len }
    else if kind == dex_isa_ns.DexReference.FieldId then { index < file.fields.len }
    else if kind == dex_isa_ns.DexReference.MethodId then { index < file.methods.len }
    else if kind == dex_isa_ns.DexReference.ProtoId then { index < file.protos.len }
    else if kind == dex_isa_ns.DexReference.CallSiteId then { index < file.map_count(0x0007u) }
    else if kind == dex_isa_ns.DexReference.MethodHandleId then { index < file.map_count(0x0008u) }
    else { true }
}

func dex_branch_target(pc:USize, delta:ISize):USize {
    if delta < 0i then { pc - (((0i - (delta + 1i)) as USize) + 1u) } else { pc + (delta as USize) }
};
