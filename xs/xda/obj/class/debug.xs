import { ClassDetails } from "./details";
import { BinaryNode } from "../common/structure";

union ClassSourceFile {
    Missing,
    Present(Str),
    Malformed,
};

class ClassSourceLine {
    pc: USize,
    line: USize,
};

union ClassLocalType {
    Descriptor(Str),
    Signature(Str),
};

class ClassLocalDebug {
    start_pc: USize,
    end_pc: USize,
    slot: USize,
    name: Str,
    type: ClassLocalType,
};

class ClassMethodDebug {
    valid: Bool,
    has_code: Bool,
    lines: Dsa[ClassSourceLine],
    locals: Dsa[ClassLocalDebug],
};

class ClassDebug { };

impl ClassDebug {
    func source_file(details: ClassDetails): ClassSourceFile {
        if not details.file.valid then { return ClassSourceFile.Malformed; };
        let attrs = details.root.children[0].children;
        let found = false;
        let name = Str("");
        let i = 0u;
        while i < attrs.len do {
            let attr = attrs[i];
            if attr.name == Str("SourceFile") then {
                if found or not attr.valid then { return ClassSourceFile.Malformed; };
                found = true;
                name = attr.text;
            };
            i = i + 1u;
        };
        if found then { ClassSourceFile.Present(name) } else { ClassSourceFile.Missing }
    }

    func empty_method(valid: Bool, has_code: Bool): ClassMethodDebug {
        ClassMethodDebug { valid = valid, has_code = has_code,
            lines = Dsa[ClassSourceLine; 0], locals = Dsa[ClassLocalDebug; 0] }
    }

    func method(details: ClassDetails, method_index: USize): ClassMethodDebug {
        if not details.file.valid or method_index >= details.file.methods.len then {
            return ClassDebug.empty_method(false, false);
        };
        let method = details.root.children[2].children[method_index];
        let code = method.child("Code"[..]);
        if not code.valid then {
            let member = details.file.methods[method_index];
            let found = details.file.member_attribute_index(member, "Code"[..]) < member.attributes.len;
            return ClassDebug.empty_method(not found, found);
        };
        ClassDebug.code_debug(code)
    }

    func code_debug(code: BinaryNode): ClassMethodDebug {
        let code_length = code.children[2].length;
        let max_locals = code.children[1].value;
        let attrs = code.children[4].children;
        let line_count = 0u;
        let local_count = 0u;
        let i = 0u;
        while i < attrs.len do {
            let attr = attrs[i];
            if attr.name == Str("LineNumberTable") then {
                line_count = line_count + attr.children.len;
            } else if attr.name == Str("LocalVariableTable") or attr.name == Str("LocalVariableTypeTable") then {
                local_count = local_count + attr.children.len;
            };
            i = i + 1u;
        };
        let result = ClassMethodDebug { valid = true, has_code = true,
            lines = Dsa[ClassSourceLine; line_count], locals = Dsa[ClassLocalDebug; local_count] };
        let line_index = 0u;
        let local_index = 0u;
        i = 0u;
        while i < attrs.len do {
            let attr = attrs[i];
            let j = 0u;
            if attr.name == Str("LineNumberTable") then {
                while j < attr.children.len do {
                    let row = attr.children[j].children;
                    let pc = row[0].value;
                    if pc >= code_length then { return ClassDebug.empty_method(false, true); };
                    result.lines[line_index] = ClassSourceLine { pc = pc, line = row[1].value };
                    line_index = line_index + 1u;
                    j = j + 1u;
                };
            } else if attr.name == Str("LocalVariableTable") or attr.name == Str("LocalVariableTypeTable") then {
                let signature = attr.name == Str("LocalVariableTypeTable");
                while j < attr.children.len do {
                    let row = attr.children[j].children;
                    let start = row[0].value;
                    let length = row[1].value;
                    let slot = row[4].value;
                    let two_slots = not signature and (row[3].text == Str("J") or row[3].text == Str("D"));
                    if start >= code_length or length > code_length - start or slot >= max_locals
                        or (two_slots and max_locals - slot < 2u) then {
                        return ClassDebug.empty_method(false, true);
                    };
                    let kind = if signature then { ClassLocalType.Signature(row[3].text) }
                        else { ClassLocalType.Descriptor(row[3].text) };
                    result.locals[local_index] = ClassLocalDebug { start_pc = start, end_pc = start + length,
                        slot = slot, name = row[2].text, type = kind };
                    local_index = local_index + 1u;
                    j = j + 1u;
                };
            };
            i = i + 1u;
        };
        result
    }
};
