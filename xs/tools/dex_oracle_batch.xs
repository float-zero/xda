# Stable records from the XS DEX parser, decoder and assembler for the dexlib2 oracle.
import dex from "../xda/obj/dex/parser";
import dalvik from "../xda/xdis/dalvik";
import asm from "../xda/xasm/dalvik";
import common from "../xda/isa/common/instruction";
import reader from "../xda/obj/common/reader";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func column(out: strbuf.StrBuf, value: StrView) {
    out.push_byte(9ub);
    let i = 0u;
    let begin = 0u;
    while i < value.len do {
        let byte = value[i];
        if byte == 9ub or byte == 10ub or byte == 13ub or byte == 92ub then {
            let escaped = if byte == 9ub then { 116ub } else if byte == 10ub then { 110ub }
                else if byte == 13ub then { 114ub } else { 92ub };
            out.push_str(value[begin..i]);
            out.push_byte(92ub);
            out.push_byte(escaped);
            begin = i + 1u;
        };
        i = i + 1u;
    };
    out.push_str(value[begin..]);
};

func number(out: strbuf.StrBuf, value: USize) {
    out.push_byte(9ub);
    out.push_usize(value);
};

func end(out: strbuf.StrBuf) {
    out.push_byte(10ub);
    write_str(out.to_str()[..]);
};

func fields(file: dex.DexFile, items: Dsa[dex.DexEncodedField], category: StrView) {
    let i = 0u;
    while i < items.len do {
        let encoded = items[i];
        let field = file.fields[encoded.field_idx];
        let out = strbuf.StrBuf.create(128u);
        out.push_str("F");
        column(out, category);
        number(out, encoded.field_idx);
        number(out, encoded.access_flags);
        column(out, file.type_name(field.class_idx)[..]);
        column(out, file.string_at(field.name_idx)[..]);
        column(out, file.type_name(field.type_idx)[..]);
        end(out);
        i = i + 1u;
    };
};

func emit_handlers(file: dex.DexFile, code: dex.DexCodeInfo) {
    let i = 0u;
    while i < code.tries.len do {
        let item = code.tries[i];
        let out = strbuf.StrBuf.create(128u);
        out.push_str("T");
        number(out, item.start_addr);
        number(out, item.insn_count);
        let j = 0u;
        while code.handlers[j].offset != item.handler_offset do { j = j + 1u; };
        let handler = code.handlers[j];
        let k = 0u;
        while k < handler.typed_count do {
            column(out, file.type_name(handler.type_indexes[k])[..]);
            number(out, handler.addresses[k]);
            k = k + 1u;
        };
        if handler.has_catch_all then {
            column(out, "-");
            number(out, handler.catch_all_addr);
        };
        end(out);
        i = i + 1u;
    };
};

func emit_code(file: dex.DexFile, code: dex.DexCodeInfo) {
    let decoded = dalvik.DexInstructionDecoder.decode_code(file, code);
    if not decoded.valid then {
        write_str("invalid code or instruction stream\n");
        assert(false, 302);
    };
    let out = strbuf.StrBuf.create(64u);
    out.push_str("K");
    number(out, code.registers_size);
    number(out, code.insns_size);
    end(out);
    emit_handlers(file, code);
    let i = 0u;
    while i < decoded.instructions.len do {
        let item = decoded.instructions[i];
        let line = strbuf.StrBuf.create(128u);
        line.push_str("I");
        number(line, item.offset);
        number(line, item.length);
        column(line, item.mnemonic[..]);
        column(line, item.operands[..]);
        if item.opcode <= 255u then {
            let text = if item.operands.len == 0u then { item.mnemonic } else { item.mnemonic + Str(" ") + item.operands };
            let encoded = asm.assemble_text(text[..], item.offset, code.insns_size, dex.dex_version_number(file.version));
            let hex = "0123456789abcdef";
            assert(encoded.status == common.AssemblyStatus.Ok, 303);
            line.push_byte(9ub);
            let j = 0u;
            while j < encoded.bytes.len do {
                let value = encoded.bytes[j] as USize;
                line.push_byte(hex[value >> 4u]);
                line.push_byte(hex[value & 15u]);
                j = j + 1u;
            };
        };
        end(line);
        i = i + 1u;
    };
};

func methods(file: dex.DexFile, items: Dsa[dex.DexEncodedMethod], category: StrView) {
    let i = 0u;
    while i < items.len do {
        let encoded = items[i];
        let method = file.methods[encoded.method_idx];
        let out = strbuf.StrBuf.create(128u);
        out.push_str("M");
        column(out, category);
        number(out, encoded.method_idx);
        number(out, encoded.access_flags);
        column(out, file.type_name(method.class_idx)[..]);
        column(out, file.method_name(encoded.method_idx)[..]);
        column(out, file.proto_text(method.proto_idx)[..]);
        end(out);
        if encoded.code_offset != 0u then { emit_code(file, file.parse_code(encoded.code_offset)); };
        i = i + 1u;
    };
};

func main(): USize {
    let input = stream.read_all();
    let bytes = Dsa[UByte; input.used];
    let offset = 0u;
    while offset < input.used do { bytes[offset] = input.data[offset]; offset = offset + 1u; };
    let file = dex.DexFile.parse(bytes);
    assert(file.valid and file.checksum_valid, 300);
    let i = 0u;
    while i < file.classes.len do {
        let cls = file.classes[i];
        let out = strbuf.StrBuf.create(128u);
        out.push_str("C");
        column(out, file.type_name(cls.class_idx)[..]);
        number(out, cls.access_flags);
        column(out, file.type_name(cls.superclass_idx)[..]);
        column(out, file.string_at(cls.source_file_idx)[..]);
        if cls.interfaces_offset != 0u then {
            let interfaces = reader.ByteReader.little(file.bytes);
            interfaces.seek(cls.interfaces_offset);
            let count = interfaces.u4();
            let j = 0u;
            while j < count do {
                column(out, file.type_name(interfaces.u2())[..]);
                j = j + 1u;
            };
        };
        end(out);
        let data = file.class_data(cls);
        assert(data.valid, 301);
        fields(file, data.static_fields, "static");
        fields(file, data.instance_fields, "instance");
        methods(file, data.direct_methods, "direct");
        methods(file, data.virtual_methods, "virtual");
        i = i + 1u;
    };
    0u
};
