import input from "../xda/stream";
import { ByteReader } from "../xda/obj/common/reader";
import { ClassFile, AttributeInfo } from "../xda/obj/class/parser";
import { ClassDetails } from "../xda/obj/class/details";
import { ClassDebug, ClassSourceFile, ClassLocalType } from "../xda/obj/class/debug";
import { ClassInstructionDecoder } from "../xda/xdis/jvm";
import { DecodeDiagnostic, MethodDecodeResult } from "../xda/isa/common/diagnostic";
import { dis_u2s } from "../xda/isa/common/instruction";
import strbuf from "std/strbuf";

func push(out: strbuf.StrBuf, text: Str) {
    out.push_str(text[..]);
};

func attributes(out: strbuf.StrBuf, file: ClassFile, entries: Dsa[AttributeInfo]) {
    let i = 0u;
    while i < entries.len do {
        let attr = entries[i];
        push(out, Str("A\t") + file.utf8_at(attr.name_index) + Str("\t") + dis_u2s(attr.length) + Str("\n"));
        i = i + 1u;
    };
};

func debug_rows(out: strbuf.StrBuf, details: ClassDetails, method_index: USize) {
    let debug = ClassDebug.method(details, method_index);
    if not debug.valid or not debug.has_code then {
        push(out, Str("Invalid Class method debug metadata\n"));
        return;
    };
    let i = 0u;
    while i < debug.lines.len do {
        let line = debug.lines[i];
        push(out, Str("L\t") + dis_u2s(line.pc) + Str("\t") + dis_u2s(line.line) + Str("\n"));
        i = i + 1u;
    };
    i = 0u;
    while i < debug.locals.len do {
        let local = debug.locals[i];
        let row = dis_u2s(local.start_pc) + Str("\t") + dis_u2s(local.end_pc) + Str("\t")
            + dis_u2s(local.slot) + Str("\t") + local.name + Str("\t");
        match local.type do {
            ClassLocalType.Descriptor(value) => { push(out, Str("V\t") + row + value + Str("\n")); },
            ClassLocalType.Signature(value) => { push(out, Str("G\t") + row + value + Str("\n")); },
        };
        i = i + 1u;
    };
};

func inspect(bytes: Dsa[UByte]): Str {
    let out = strbuf.StrBuf.create(4096u);
    let details = ClassDetails.parse(bytes);
    let file = details.file;
    if not file.valid then { return Str("Invalid ClassFile\n"); };
    push(out, Str("C\t") + file.class_name(file.this_class) + Str("\t") + file.class_name(file.super_class)
        + Str("\t") + dis_u2s(file.major) + Str("\t") + dis_u2s(file.minor)
        + Str("\t") + dis_u2s(file.access_flags) + Str("\t") + dis_u2s(file.pool.len) + Str("\n"));
    match ClassDebug.source_file(details) do {
        ClassSourceFile.Present(name) => { push(out, Str("S\t") + name + Str("\n")); },
        ClassSourceFile.Missing => { },
        ClassSourceFile.Malformed => { push(out, Str("Invalid Class source metadata\n")); },
    };
    if not details.valid then { push(out, Str("Invalid ClassDetails\n")); };
    let i = 0u;
    while i < file.interfaces.len do {
        push(out, Str("F\t") + file.class_name(file.interfaces[i]) + Str("\n"));
        i = i + 1u;
    };
    attributes(out, file, file.attributes);
    i = 0u;
    while i < file.fields.len do {
        let field = file.fields[i];
        push(out, Str("D\t") + file.utf8_at(field.name_index) + Str("\t")
            + file.utf8_at(field.descriptor_index) + Str("\t") + dis_u2s(field.access_flags) + Str("\n"));
        attributes(out, file, field.attributes);
        i = i + 1u;
    };
    i = 0u;
    while i < file.methods.len do {
        let method = file.methods[i];
        push(out, Str("M\t") + file.utf8_at(method.name_index) + Str("\t")
            + file.utf8_at(method.descriptor_index) + Str("\t") + dis_u2s(method.access_flags) + Str("\n"));
        attributes(out, file, method.attributes);
        match ClassInstructionDecoder.inspect_method(file, method) do {
            MethodDecodeResult.NoCode => { push(out, Str("N\n")); },
            MethodDecodeResult.Failed(error) => {
                push(out, Str("Error\t") + DecodeDiagnostic.text(error) + Str("\n"));
            },
            MethodDecodeResult.Decoded(stream) => {
                let code = file.parse_code(method.attributes[file.member_attribute_index(method, "Code"[..])]);
                push(out, Str("B\t") + dis_u2s(code.max_stack) + Str("\t") + dis_u2s(code.max_locals)
                    + Str("\t") + dis_u2s(code.code_length) + Str("\n"));
                let j = 0u;
                while j < code.exceptions.len do {
                    let entry = code.exceptions[j];
                    push(out, Str("E\t") + dis_u2s(entry.start_pc) + Str("\t") + dis_u2s(entry.end_pc)
                        + Str("\t") + dis_u2s(entry.handler_pc) + Str("\t") + dis_u2s(entry.catch_type) + Str("\n"));
                    j = j + 1u;
                };
                attributes(out, file, code.attributes);
                debug_rows(out, details, i);
                j = 0u;
                while j < stream.instructions.len do {
                    let op = stream.instructions[j];
                    push(out, Str("I\t") + dis_u2s(op.offset) + Str("\t") + dis_u2s(op.length)
                        + Str("\t") + dis_u2s(op.opcode) + Str("\t") + op.mnemonic
                        + Str("\t") + op.operands + Str("\n"));
                    j = j + 1u;
                };
            },
        };
        i = i + 1u;
    };
    out.to_str()
};

func main(): USize {
    let stdin = input.read_all();
    let reader = ByteReader.region(stdin.data, 0u, stdin.used, false);
    while reader.remaining() > 0u do {
        let size = reader.u4();
        assert(reader.valid() and size > 0u and size <= reader.remaining(), 1i);
        let bytes = Dsa[UByte; size];
        let i = 0u;
        while i < size do { bytes[i] = reader.u1() as UByte; i = i + 1u; };
        let listing = inspect(bytes);
        write_str(listing[..]);
    };
    0u
};
