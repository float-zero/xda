import classfile_ns from "./parser";
import reader_ns from "../common/reader";
import structure_ns from "../common/structure";
import { ClassFile, AttributeInfo } from "./parser";
import { ByteReader } from "../common/reader";
import { BinaryNode } from "../common/structure";

# JVMS 4.7 standard attributes. Unknown attributes preserve their byte ranges.
# This is structural decoding, not a JVM bytecode type verifier.
class ClassDetails { valid: Bool, file: ClassFile, root: BinaryNode };
impl ClassDetails {
    func parse(bytes: Dsa[UByte]): ClassDetails {
        let file = ClassFile.parse(bytes);
        let root = BinaryNode.group("class", 0u, 3u);
        if not file.valid then { root.valid = false; }
        else {
            root.children[0] = ClassDetails.attributes(file, file.attributes, 0u);
            let fields = BinaryNode.group("fields", 0u, file.fields.len);
            let i = 0u;
            while i < file.fields.len do {
                fields.children[i] = ClassDetails.attributes(file, file.fields[i].attributes, 0u);
                fields.children[i].name = file.utf8_at(file.fields[i].name_index);
                if not fields.children[i].valid then { fields.valid = false; } else { };
                i = i + 1u;
            };
            root.children[1] = fields;
            let methods = BinaryNode.group("methods", 0u, file.methods.len); i = 0u;
            while i < file.methods.len do {
                methods.children[i] = ClassDetails.attributes(file, file.methods[i].attributes, 0u);
                methods.children[i].name = file.utf8_at(file.methods[i].name_index);
                if not methods.children[i].valid then { methods.valid = false; } else { };
                i = i + 1u;
            };
            root.children[2] = methods;
            root.valid = root.children[0].valid and fields.valid and methods.valid;
        };
        root.length = bytes.len;
        ClassDetails { valid = root.valid, file = file, root = root }
    }
    func attributes(file: ClassFile, attrs: Dsa[AttributeInfo], depth: USize): BinaryNode {
        let n = BinaryNode.group("attributes", 0u, attrs.len); let i = 0u;
        while i < attrs.len do {
            n.children[i] = ClassDetails.attribute(file, attrs[i], depth);
            if not n.children[i].valid then { n.valid = false; } else { };
            i = i + 1u;
        }; n
    }
    func cp(r: ByteReader, file: ClassFile, name: StrView, tag: USize, zero: Bool): BinaryNode {
        let n = BinaryNode.number(r, name, 2u); let index = n.value;
        if index == 0u and zero then { }
        else if index == 0u or index >= file.pool.len then { r.fail(); }
        else if file.pool[index].tag == 0u or (tag != 0u and file.pool[index].tag != tag) then { r.fail(); }
        else {
            if file.pool[index].tag == 1u then { n.text = file.pool[index].utf8; } else { };
        };
        n.valid = r.valid(); n
    }
    func counted(r: ByteReader, name: StrView, count: USize, minimum: USize): BinaryNode {
        if not r.valid() or (minimum > 0u and count > r.remaining() / minimum) then {
            r.fail(); BinaryNode.bad(name, r.position())
        } else { BinaryNode.group(name, r.position(), count) }
    }
    func cp_table(r: ByteReader, file: ClassFile, name: StrView, tag: USize): BinaryNode {
        let count = r.u2(); let n = ClassDetails.counted(r, name, count, 2u); let i = 0u;
        while i < n.children.len and r.valid() do {
            n.children[i] = ClassDetails.cp(r, file, "index", tag, false); i = i + 1u;
        }; n.finish(r)
    }
    func attribute(file: ClassFile, attr: AttributeInfo, depth: USize): BinaryNode {
        let name = file.utf8_at(attr.name_index);
        if depth >= 64u or not file.is_tag(attr.name_index, 1u) then {
            return BinaryNode.bad(name, attr.data_offset);
        } else { };
        let r = ByteReader.region(file.bytes, attr.data_offset, attr.length, false);
        let n = ClassDetails.payload(file, r, name, depth + 1u);
        n.name = name; n.offset = attr.data_offset; n.length = attr.length;
        if not r.valid() or r.remaining() != 0u then { n.valid = false; } else { };
        n
    }
    func payload(file: ClassFile, r: ByteReader, name: Str, depth: USize): BinaryNode {
        if name == Str("Synthetic") or name == Str("Deprecated") then {
            return BinaryNode.leaf(name, r.position());
        } else { }; if name == Str("ConstantValue") then {
            let n = ClassDetails.cp(r, file, "constantvalue_index", 0u, false);
            if n.valid then {
                let tag = file.pool[n.value].tag;
                if tag != 3u and tag != 4u and tag != 5u and tag != 6u and tag != 8u then { n.valid = false; } else { };
            } else { }; return n;
        } else { }; if name == Str("Signature") or name == Str("SourceFile") then {
            return ClassDetails.cp(r, file, "index", 1u, false);
        } else { }; if name == Str("NestHost") or name == Str("ModuleMainClass") then {
            return ClassDetails.cp(r, file, "class_index", 7u, false);
        } else { }; if name == Str("Exceptions") or name == Str("NestMembers") or name == Str("PermittedSubclasses") then {
            return ClassDetails.cp_table(r, file, "classes", 7u);
        } else { }; if name == Str("ModulePackages") then {
            return ClassDetails.cp_table(r, file, "packages", 20u);
        } else { }; if name == Str("EnclosingMethod") then {
            let n = BinaryNode.group(name, r.position(), 2u);
            n.children[0] = ClassDetails.cp(r, file, "class_index", 7u, false);
            n.children[1] = ClassDetails.cp(r, file, "method_index", 12u, true); return n.finish(r);
        } else { }; if name == Str("Code") then { return ClassDetails.code(file, r, depth); }
        else { }; if name == Str("StackMapTable") then { return ClassDetails.stack_map(file, r); }
        else { }; if name == Str("InnerClasses") or name == Str("LineNumberTable")
            or name == Str("LocalVariableTable") or name == Str("LocalVariableTypeTable")
            or name == Str("MethodParameters") or name == Str("BootstrapMethods") then {
            return ClassDetails.table(file, r, name);
        } else { }; if name == Str("RuntimeVisibleAnnotations") or name == Str("RuntimeInvisibleAnnotations") then {
            return ClassDetails.annotations(file, r, r.u2(), false, depth);
        } else { }; if name == Str("RuntimeVisibleTypeAnnotations") or name == Str("RuntimeInvisibleTypeAnnotations") then {
            return ClassDetails.annotations(file, r, r.u2(), true, depth);
        } else { }; if name == Str("RuntimeVisibleParameterAnnotations") or name == Str("RuntimeInvisibleParameterAnnotations") then {
            let n = ClassDetails.counted(r, "parameters", r.u1(), 2u); let i = 0u;
            while i < n.children.len and r.valid() do {
                n.children[i] = ClassDetails.annotations(file, r, r.u2(), false, depth); i = i + 1u;
            }; return n.finish(r);
        } else { }; if name == Str("AnnotationDefault") then { return ClassDetails.element(file, r, depth); }
        else { }; if name == Str("Record") then {
            let n = ClassDetails.counted(r, "components", r.u2(), 6u); let i = 0u;
            while i < n.children.len and r.valid() do {
                let item = BinaryNode.group("component", r.position(), 3u);
                item.children[0] = ClassDetails.cp(r, file, "name_index", 1u, false);
                item.children[1] = ClassDetails.cp(r, file, "descriptor_index", 1u, false);
                item.children[2] = ClassDetails.nested(file, r, depth);
                n.children[i] = item.finish(r); i = i + 1u;
            }; return n.finish(r);
        } else { }; if name == Str("Module") then { return ClassDetails.module_info(file, r); }
        else { };
        let n = BinaryNode.bytes(r, name, r.remaining());
        n.known = name == Str("SourceDebugExtension"); n
    }
    func nested(file: ClassFile, r: ByteReader, depth: USize): BinaryNode {
        let n = ClassDetails.counted(r, "attributes", r.u2(), 6u); let i = 0u;
        while i < n.children.len and r.valid() do {
            let attr = ClassFile.parse_attribute(r);
            if not r.valid() then { n.valid = false; }
            else { n.children[i] = ClassDetails.attribute(file, attr, depth); };
            i = i + 1u;
        }; n.finish(r)
    }
    func code(file: ClassFile, r: ByteReader, depth: USize): BinaryNode {
        let n = BinaryNode.group("Code", r.position(), 5u);
        n.children[0] = BinaryNode.number(r, "max_stack", 2u);
        n.children[1] = BinaryNode.number(r, "max_locals", 2u);
        let length = r.u4();
        if length == 0u or length >= 65536u then { r.fail(); } else { };
        n.children[2] = BinaryNode.bytes(r, "code", length);
        let exceptions = ClassDetails.counted(r, "exceptions", r.u2(), 8u); let i = 0u;
        while i < exceptions.children.len and r.valid() do {
            let e = BinaryNode.group("handler", r.position(), 4u);
            e.children[0] = BinaryNode.number(r, "start_pc", 2u);
            e.children[1] = BinaryNode.number(r, "end_pc", 2u);
            e.children[2] = BinaryNode.number(r, "handler_pc", 2u);
            e.children[3] = ClassDetails.cp(r, file, "catch_type", 7u, true);
            if e.children[0].value >= e.children[1].value or e.children[1].value > length
                or e.children[2].value >= length then { r.fail(); } else { };
            exceptions.children[i] = e.finish(r); i = i + 1u;
        };
        n.children[3] = exceptions.finish(r);
        n.children[4] = ClassDetails.nested(file, r, depth); n.finish(r)
    }
    func table(file: ClassFile, r: ByteReader, name: Str): BinaryNode {
        let count = if name == Str("MethodParameters") then { r.u1() } else { r.u2() };
        let minimum = if name == Str("InnerClasses") then { 8u }
            else if name == Str("LocalVariableTable") or name == Str("LocalVariableTypeTable") then { 10u } else { 4u };
        let n = ClassDetails.counted(r, name, count, minimum); let i = 0u;
        while i < n.children.len and r.valid() do {
            let fields = if name == Str("InnerClasses") then { 4u }
                else if minimum == 10u then { 5u } else { 2u };
            let item = BinaryNode.group("entry", r.position(), fields);
            if name == Str("InnerClasses") then {
                item.children[0] = ClassDetails.cp(r, file, "inner_class_info_index", 7u, false);
                item.children[1] = ClassDetails.cp(r, file, "outer_class_info_index", 7u, true);
                item.children[2] = ClassDetails.cp(r, file, "inner_name_index", 1u, true);
                item.children[3] = BinaryNode.number(r, "inner_class_access_flags", 2u);
            } else if name == Str("BootstrapMethods") then {
                item.children[0] = ClassDetails.cp(r, file, "bootstrap_method_ref", 15u, false);
                item.children[1] = ClassDetails.cp_table(r, file, "arguments", 0u);
            } else if name == Str("MethodParameters") then {
                item.children[0] = ClassDetails.cp(r, file, "name_index", 1u, true);
                item.children[1] = BinaryNode.number(r, "access_flags", 2u);
            } else {
                item.children[0] = BinaryNode.number(r, "start_pc", 2u);
                if fields == 2u then { item.children[1] = BinaryNode.number(r, "line_number", 2u); }
                else {
                    item.children[1] = BinaryNode.number(r, "length", 2u);
                    item.children[2] = ClassDetails.cp(r, file, "name_index", 1u, false);
                    item.children[3] = ClassDetails.cp(r, file, "descriptor_or_signature_index", 1u, false);
                    item.children[4] = BinaryNode.number(r, "index", 2u);
                };
            };
            n.children[i] = item.finish(r); i = i + 1u;
        }; n.finish(r)
    }
    func verification(file: ClassFile, r: ByteReader): BinaryNode {
        let n = BinaryNode.number(r, "verification_type", 1u);
        if n.value == 7u then {
            n.children = Dsa[BinaryNode; 1]; n.children[0] = ClassDetails.cp(r, file, "cpool_index", 7u, false);
        } else if n.value == 8u then {
            n.children = Dsa[BinaryNode; 1]; n.children[0] = BinaryNode.number(r, "offset", 2u);
        } else if n.value > 8u then { r.fail(); } else { }; n.finish(r)
    }
    func verification_list(file: ClassFile, r: ByteReader, count: USize): BinaryNode {
        let n = ClassDetails.counted(r, "types", count, 1u); let i = 0u;
        while i < n.children.len and r.valid() do {
            n.children[i] = ClassDetails.verification(file, r); i = i + 1u;
        }; n.finish(r)
    }
    func stack_map(file: ClassFile, r: ByteReader): BinaryNode {
        let n = ClassDetails.counted(r, "frames", r.u2(), 1u); let i = 0u;
        while i < n.children.len and r.valid() do {
            let frame = BinaryNode.group("frame", r.position(), 3u); let tag = r.u1(); frame.value = tag;
            let delta = 0u; let locals = 0u; let stack = 0u;
            if tag <= 63u then { delta = tag; }
            else if tag <= 127u then { delta = tag - 64u; stack = 1u; }
            else if tag >= 247u then {
                delta = r.u2();
                if tag == 247u then { stack = 1u; }
                else if tag >= 252u and tag <= 254u then { locals = tag - 251u; }
                else if tag == 255u then { locals = r.u2(); } else { };
            } else { r.fail(); };
            frame.children[0].name = Str("offset_delta"); frame.children[0].value = delta;
            frame.children[1] = ClassDetails.verification_list(file, r, locals);
            if tag == 255u then { stack = r.u2(); } else { };
            frame.children[2] = ClassDetails.verification_list(file, r, stack);
            n.children[i] = frame.finish(r); i = i + 1u;
        }; n.finish(r)
    }
    func annotations(file: ClassFile, r: ByteReader, count: USize, typed: Bool, depth: USize): BinaryNode {
        let n = ClassDetails.counted(r, "annotations", count, 4u); let i = 0u;
        while i < n.children.len and r.valid() do {
            n.children[i] = ClassDetails.annotation(file, r, typed, depth); i = i + 1u;
        }; n.finish(r)
    }
    func annotation(file: ClassFile, r: ByteReader, typed: Bool, depth: USize): BinaryNode {
        if depth >= 64u then { r.fail(); return BinaryNode.bad("annotation", r.position()); } else { };
        let n = BinaryNode.group("annotation", r.position(), if typed then { 4u } else { 2u }); let base = 0u;
        if typed then {
            n.children[0] = ClassDetails.target(r);
            let path = ClassDetails.counted(r, "type_path", r.u1(), 2u); let i = 0u;
            while i < path.children.len and r.valid() do {
                let item = BinaryNode.group("path", r.position(), 2u);
                item.children[0] = BinaryNode.number(r, "kind", 1u);
                item.children[1] = BinaryNode.number(r, "type_argument_index", 1u);
                if item.children[0].value > 3u or (item.children[0].value != 3u and item.children[1].value != 0u) then { r.fail(); } else { };
                path.children[i] = item.finish(r); i = i + 1u;
            };
            n.children[1] = path.finish(r); base = 2u;
        } else { };
        n.children[base] = ClassDetails.cp(r, file, "type_index", 1u, false);
        let pairs = ClassDetails.counted(r, "elements", r.u2(), 3u); let i = 0u;
        while i < pairs.children.len and r.valid() do {
            let item = BinaryNode.group("element", r.position(), 2u);
            item.children[0] = ClassDetails.cp(r, file, "element_name_index", 1u, false);
            item.children[1] = ClassDetails.element(file, r, depth + 1u);
            pairs.children[i] = item.finish(r); i = i + 1u;
        };
        n.children[base + 1u] = pairs.finish(r); n.finish(r)
    }
    func element(file: ClassFile, r: ByteReader, depth: USize): BinaryNode {
        if depth >= 64u then { r.fail(); return BinaryNode.bad("element_value", r.position()); } else { };
        let n = BinaryNode.group("element_value", r.position(), 1u); let tag = r.u1(); n.value = tag;
        if tag == 64u then { n.children[0] = ClassDetails.annotation(file, r, false, depth + 1u); }
        else if tag == 91u then {
            let items = ClassDetails.counted(r, "array", r.u2(), 1u); let i = 0u;
            while i < items.children.len and r.valid() do {
                items.children[i] = ClassDetails.element(file, r, depth + 1u); i = i + 1u;
            }; n.children[0] = items.finish(r);
        } else if tag == 101u then {
            let e = BinaryNode.group("enum", r.position(), 2u);
            e.children[0] = ClassDetails.cp(r, file, "type_name_index", 1u, false);
            e.children[1] = ClassDetails.cp(r, file, "const_name_index", 1u, false); n.children[0] = e.finish(r);
        } else {
            let cp_tag = if tag == 66u or tag == 67u or tag == 73u or tag == 83u or tag == 90u then { 3u }
                else if tag == 68u then { 6u } else if tag == 70u then { 4u }
                else if tag == 74u then { 5u } else if tag == 99u or tag == 115u then { 1u } else { 0u };
            if cp_tag == 0u then { r.fail(); }
            else { n.children[0] = ClassDetails.cp(r, file, "constant_index", cp_tag, false); };
        }; n.finish(r)
    }
    func target(r: ByteReader): BinaryNode {
        let n = BinaryNode.number(r, "target", 1u); let tag = n.value;
        if tag == 64u or tag == 65u then {
            let list = ClassDetails.counted(r, "localvar_target", r.u2(), 6u); let i = 0u;
            while i < list.children.len and r.valid() do {
                let e = BinaryNode.group("range", r.position(), 3u);
                e.children[0] = BinaryNode.number(r, "start_pc", 2u);
                e.children[1] = BinaryNode.number(r, "length", 2u);
                e.children[2] = BinaryNode.number(r, "index", 2u); list.children[i] = e.finish(r); i = i + 1u;
            }; n.children = Dsa[BinaryNode; 1]; n.children[0] = list.finish(r);
        } else {
            let count = 0u; let width = 1u;
            if tag <= 1u or tag == 22u then { count = 1u; }
            else if tag == 16u or tag == 23u or (tag >= 66u and tag <= 70u) then { count = 1u; width = 2u; }
            else if tag == 17u or tag == 18u then { count = 2u; }
            else if tag >= 71u and tag <= 75u then { count = 2u; width = 2u; }
            else if tag < 19u or tag > 21u then { r.fail(); } else { };
            let fields = BinaryNode.group("target_info", r.position(), count); let i = 0u;
            while i < count and r.valid() do {
                fields.children[i] = BinaryNode.number(r, "index", if i == 1u then { 1u } else { width }); i = i + 1u;
            }; n.children = fields.children;
        }; n.finish(r)
    }
    func module_info(file: ClassFile, r: ByteReader): BinaryNode {
        let n = BinaryNode.group("Module", r.position(), 8u);
        n.children[0] = ClassDetails.cp(r, file, "module_name_index", 19u, false);
        n.children[1] = BinaryNode.number(r, "module_flags", 2u);
        n.children[2] = ClassDetails.cp(r, file, "module_version_index", 1u, true);
        let requires = ClassDetails.counted(r, "requires", r.u2(), 6u); let i = 0u;
        while i < requires.children.len and r.valid() do {
            let e = BinaryNode.group("requires", r.position(), 3u);
            e.children[0] = ClassDetails.cp(r, file, "requires_index", 19u, false);
            e.children[1] = BinaryNode.number(r, "requires_flags", 2u);
            e.children[2] = ClassDetails.cp(r, file, "requires_version_index", 1u, true);
            requires.children[i] = e.finish(r); i = i + 1u;
        }; n.children[3] = requires.finish(r);
        let section = 4u;
        while section <= 5u do {
            let entries = ClassDetails.counted(r, if section == 4u then { "exports" } else { "opens" }, r.u2(), 6u); i = 0u;
            while i < entries.children.len and r.valid() do {
                let e = BinaryNode.group("entry", r.position(), 3u);
                e.children[0] = ClassDetails.cp(r, file, "package_index", 20u, false);
                e.children[1] = BinaryNode.number(r, "flags", 2u);
                e.children[2] = ClassDetails.cp_table(r, file, "to", 19u);
                entries.children[i] = e.finish(r); i = i + 1u;
            }; n.children[section] = entries.finish(r); section = section + 1u;
        };
        n.children[6] = ClassDetails.cp_table(r, file, "uses", 7u);
        let provides = ClassDetails.counted(r, "provides", r.u2(), 4u); i = 0u;
        while i < provides.children.len and r.valid() do {
            let e = BinaryNode.group("provides", r.position(), 2u);
            e.children[0] = ClassDetails.cp(r, file, "provides_index", 7u, false);
            e.children[1] = ClassDetails.cp_table(r, file, "with", 7u);
            if e.children[1].children.len == 0u then { r.fail(); } else { };
            provides.children[i] = e.finish(r); i = i + 1u;
        }; n.children[7] = provides.finish(r); n.finish(r)
    }
};
