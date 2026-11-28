import isa from "../../isa/jvm/isa";
import mutf8_ns from "../common/mutf8";
import { Mutf8 } from "../common/mutf8";
import word64_ns from "../../isa/common/word64";
import { Word64 } from "../../isa/common/word64";
import reader_ns from "../common/reader";
import { ByteReader } from "../common/reader";

# format/classfile — JVM class 文件结构解析器。
#
# 覆盖 Java SE 现代常量池 tag 1/3–20、Long/Double 双槽规则、字段/方法/
# 属性表，并可结构化解析 Code 属性。所有计数与偏移在分配或切片前校验。

class CpInfo {
    tag: USize,
    utf8: Str,
    name_index: USize,
    string_index: USize,
    class_index: USize,
    name_and_type_index: USize,
    descriptor_index: USize,
    bits: Word64,                       # Integer/Float/Long/Double 原始位
    reference_kind: USize,             # MethodHandle
    reference_index: USize,
    bootstrap_method_attr_index: USize,# Dynamic/InvokeDynamic
};

class AttributeInfo {
    name_index: USize,
    length: USize,
    data_offset: USize,
};

class MemberInfo {
    access_flags: USize,
    name_index: USize,
    descriptor_index: USize,
    attributes: Dsa[AttributeInfo],
};

class CodeException {
    start_pc: USize,
    end_pc: USize,
    handler_pc: USize,
    catch_type: USize,
};

class CodeInfo {
    valid: Bool,
    max_stack: USize,
    max_locals: USize,
    code_offset: USize,
    code_length: USize,
    exceptions: Dsa[CodeException],
    attributes: Dsa[AttributeInfo],
};

class ClassFile {
    valid: Bool,
    magic: USize,
    minor: USize,
    major: USize,
    pool: Dsa[CpInfo],
    access_flags: USize,
    this_class: USize,
    super_class: USize,
    interfaces: Dsa[USize],
    fields: Dsa[MemberInfo],
    methods: Dsa[MemberInfo],
    attributes: Dsa[AttributeInfo],
    consumed_size: USize,
    bytes: Dsa[UByte],
};

impl CpInfo {
    func blank(tag: USize): CpInfo {
        CpInfo {
            tag = tag, utf8 = Str(""), name_index = 0u, string_index = 0u,
            class_index = 0u, name_and_type_index = 0u,
            descriptor_index = 0u, bits = Word64.zero(), reference_kind = 0u,
            reference_index = 0u, bootstrap_method_attr_index = 0u,
        }
    }
};

impl ClassFile {
    func invalid(bytes: Dsa[UByte]): ClassFile {
        ClassFile {
            valid = false, magic = 0u, minor = 0u, major = 0u,
            pool = Dsa[CpInfo; 0], access_flags = 0u,
            this_class = 0u, super_class = 0u,
            interfaces = Dsa[USize; 0], fields = Dsa[MemberInfo; 0],
            methods = Dsa[MemberInfo; 0],
            attributes = Dsa[AttributeInfo; 0], consumed_size = 0u,
            bytes = bytes,
        }
    }

    func parse(bytes: Dsa[UByte]): ClassFile {
        if bytes.len < 10u then { return ClassFile.invalid(bytes); } else { };
        let reader = ByteReader.big(bytes);
        let magic = reader.u4();
        let minor = reader.u2();
        let major = reader.u2();
        let pool_count = reader.u2();
        if magic != 0xCAFEBABEu or major < 45u
            or (major >= 56u and minor != 0u and minor != 65535u) or pool_count == 0u
            or pool_count > reader.remaining() + 1u then {
            return ClassFile.invalid(bytes);
        } else { };

        # 先初始化所有 slot，使 slot 0 和 Long/Double 的第二槽可安全查询。
        let pool = Dsa[CpInfo; pool_count];
        let fill = 0u;
        while fill < pool_count do {
            pool[fill] = CpInfo.blank(0u);
            fill = fill + 1u;
        };
        let index = 1u;
        while index < pool_count and reader.valid() do {
            let tag = reader.u1();
            if (tag == 15u or tag == 16u or tag == 18u) and major < 51u then { reader.fail(); };
            if (tag == 19u or tag == 20u) and major < 53u then { reader.fail(); };
            if tag == 17u and major < 55u then { reader.fail(); };
            if not reader.valid() then { return ClassFile.invalid(bytes); };
            pool[index] = ClassFile.parse_cp_entry(reader, tag);
            if tag == 5u or tag == 6u then {
                if index + 1u >= pool_count then { reader.fail(); }
                else { index = index + 2u; };
            } else {
                index = index + 1u;
            };
        };
        if not reader.valid() then { return ClassFile.invalid(bytes); } else { };

        let access_flags = reader.u2();
        let this_class = reader.u2();
        let super_class = reader.u2();
        let interfaces_count = reader.u2();
        if not reader.valid() or interfaces_count > reader.remaining() / 2u then {
            return ClassFile.invalid(bytes);
        } else { };
        let interfaces = Dsa[USize; interfaces_count];
        let iface = 0u;
        while iface < interfaces_count do {
            interfaces[iface] = reader.u2(); iface = iface + 1u;
        };

        let fields_count = reader.u2();
        if not reader.valid() or fields_count > reader.remaining() / 8u then {
            return ClassFile.invalid(bytes);
        } else { };
        let fields = Dsa[MemberInfo; fields_count];
        let field_index = 0u;
        while field_index < fields_count and reader.valid() do {
            fields[field_index] = ClassFile.parse_member(reader);
            field_index = field_index + 1u;
        };

        let methods_count = reader.u2();
        if not reader.valid() or methods_count > reader.remaining() / 8u then {
            return ClassFile.invalid(bytes);
        } else { };
        let methods = Dsa[MemberInfo; methods_count];
        let method_index = 0u;
        while method_index < methods_count and reader.valid() do {
            methods[method_index] = ClassFile.parse_member(reader);
            method_index = method_index + 1u;
        };

        let attributes_count = reader.u2();
        if not reader.valid() or attributes_count > reader.remaining() / 6u then {
            return ClassFile.invalid(bytes);
        } else { };
        let attributes = Dsa[AttributeInfo; attributes_count];
        let attr_index = 0u;
        while attr_index < attributes_count and reader.valid() do {
            attributes[attr_index] = ClassFile.parse_attribute(reader);
            attr_index = attr_index + 1u;
        };

        let result = ClassFile {
            valid = reader.valid() and reader.position() == bytes.len,
            magic = magic, minor = minor, major = major, pool = pool,
            access_flags = access_flags, this_class = this_class,
            super_class = super_class, interfaces = interfaces, fields = fields,
            methods = methods, attributes = attributes,
            consumed_size = reader.position(), bytes = bytes,
        };
        result.validate_references();
        result
    }

    func parse_cp_entry(reader: ByteReader, tag: USize): CpInfo {
        let entry = CpInfo.blank(tag);
        if tag == 1u then {
            let decoded = Mutf8.decode(reader.utf8(reader.u2()));
            entry.utf8 = decoded.text;
            if not decoded.valid then { reader.fail(); } else { };
        } else if tag == 3u or tag == 4u then {
            entry.bits = Word64.make(0u, reader.u4());
        } else if tag == 5u or tag == 6u then {
            entry.bits = reader.u8();
        } else if tag == 7u or tag == 19u or tag == 20u then {
            entry.name_index = reader.u2();
        } else if tag == 8u then {
            entry.string_index = reader.u2();
        } else if tag == 9u or tag == 10u or tag == 11u then {
            entry.class_index = reader.u2();
            entry.name_and_type_index = reader.u2();
        } else if tag == 12u then {
            entry.name_index = reader.u2();
            entry.descriptor_index = reader.u2();
        } else if tag == 15u then {
            entry.reference_kind = reader.u1();
            entry.reference_index = reader.u2();
        } else if tag == 16u then {
            entry.descriptor_index = reader.u2();
        } else if tag == 17u or tag == 18u then {
            entry.bootstrap_method_attr_index = reader.u2();
            entry.name_and_type_index = reader.u2();
        } else {
            reader.fail();
        };
        entry
    }

    func parse_member(reader: ByteReader): MemberInfo {
        let access_flags = reader.u2();
        let name_index = reader.u2();
        let descriptor_index = reader.u2();
        let attributes_count = reader.u2();
        if not reader.valid() or attributes_count > reader.remaining() / 6u then {
            reader.fail();
            return MemberInfo {
                access_flags = 0u, name_index = 0u, descriptor_index = 0u,
                attributes = Dsa[AttributeInfo; 0],
            };
        } else { };
        let attributes = Dsa[AttributeInfo; attributes_count];
        let i = 0u;
        while i < attributes_count and reader.valid() do {
            attributes[i] = ClassFile.parse_attribute(reader); i = i + 1u;
        };
        MemberInfo {
            access_flags = access_flags, name_index = name_index,
            descriptor_index = descriptor_index, attributes = attributes,
        }
    }

    func parse_attribute(reader: ByteReader): AttributeInfo {
        let name_index = reader.u2();
        let length = reader.u4();
        let data_offset = reader.position();
        reader.skip(length);
        AttributeInfo {
            name_index = name_index, length = length, data_offset = data_offset,
        }
    }

    func is_tag(self, index: USize, tag: USize): Bool {
        index > 0u and index < self.pool.len and self.pool[index].tag == tag
    }

    func validate_references(self) {
        let cp_i = 1u;
        while cp_i < self.pool.len do {
            let cp = self.pool[cp_i];
            if cp.tag == 1u or cp.tag == 3u or cp.tag == 4u
                or cp.tag == 5u or cp.tag == 6u then { }
            else if cp.tag == 0u then {
                if cp_i == 1u or (self.pool[cp_i - 1u].tag != 5u
                    and self.pool[cp_i - 1u].tag != 6u) then { self.valid = false; }
                else { };
            } else if cp.tag == 7u or cp.tag == 19u or cp.tag == 20u then {
                if not self.is_tag(cp.name_index, 1u) then { self.valid = false; } else { };
            } else if cp.tag == 8u then {
                if not self.is_tag(cp.string_index, 1u) then { self.valid = false; } else { };
            } else if cp.tag == 9u or cp.tag == 10u or cp.tag == 11u then {
                if not self.is_tag(cp.class_index, 7u)
                    or not self.is_tag(cp.name_and_type_index, 12u) then {
                    self.valid = false;
                } else { };
            } else if cp.tag == 12u then {
                if not self.is_tag(cp.name_index, 1u)
                    or not self.is_tag(cp.descriptor_index, 1u) then {
                    self.valid = false;
                } else { };
            } else if cp.tag == 15u then {
                if cp.reference_kind < 1u or cp.reference_kind > 9u
                    or cp.reference_index == 0u
                    or cp.reference_index >= self.pool.len then { self.valid = false; }
                else {
                    let ref = self.pool[cp.reference_index];
                    let kind = cp.reference_kind;
                    let legal = if kind <= 4u then { ref.tag == 9u }
                        else if kind == 9u then { ref.tag == 11u }
                        else if kind == 6u or kind == 7u then { ref.tag == 10u or (self.major >= 52u and ref.tag == 11u) }
                        else { ref.tag == 10u };
                    if not legal then { self.valid = false; };
                };
            } else if cp.tag == 16u then {
                if not self.is_tag(cp.descriptor_index, 1u) then { self.valid = false; }
                else { };
            } else if cp.tag == 17u or cp.tag == 18u then {
                if not self.is_tag(cp.name_and_type_index, 12u) then { self.valid = false; }
                else { };
            } else { self.valid = false; };
            cp_i = cp_i + 1u;
        };
        if not self.is_tag(self.this_class, 7u) then { self.valid = false; } else { };
        if self.super_class != 0u and not self.is_tag(self.super_class, 7u) then {
            self.valid = false;
        } else { };
        let interface_i = 0u;
        while interface_i < self.interfaces.len do {
            if not self.is_tag(self.interfaces[interface_i], 7u) then { self.valid = false; } else { };
            interface_i = interface_i + 1u;
        };
        let field_i = 0u;
        while field_i < self.fields.len do {
            self.validate_member(self.fields[field_i]); field_i = field_i + 1u;
        };
        let method_i = 0u;
        while method_i < self.methods.len do {
            self.validate_member(self.methods[method_i]); method_i = method_i + 1u;
        };
        let class_attr_i = 0u;
        while class_attr_i < self.attributes.len do {
            if not self.is_tag(self.attributes[class_attr_i].name_index, 1u) then {
                self.valid = false;
            } else { };
            class_attr_i = class_attr_i + 1u;
        };
    }

    func validate_member(self, member: MemberInfo) {
        if not self.is_tag(member.name_index, 1u)
            or not self.is_tag(member.descriptor_index, 1u) then {
            self.valid = false;
        } else { };
        let i = 0u;
        while i < member.attributes.len do {
            if not self.is_tag(member.attributes[i].name_index, 1u) then {
                self.valid = false;
            } else { };
            i = i + 1u;
        };
    }

    func utf8_at(self, index: USize): Str {
        if self.is_tag(index, 1u) then { self.pool[index].utf8 } else { Str("") }
    }

    func class_name(self, class_index: USize): Str {
        if self.is_tag(class_index, 7u) then {
            self.utf8_at(self.pool[class_index].name_index)
        } else { Str("") }
    }

    func nat_name(self, nat_index: USize): Str {
        if self.is_tag(nat_index, 12u) then {
            self.utf8_at(self.pool[nat_index].name_index)
        } else { Str("") }
    }

    func nat_descriptor(self, nat_index: USize): Str {
        if self.is_tag(nat_index, 12u) then {
            self.utf8_at(self.pool[nat_index].descriptor_index)
        } else { Str("") }
    }

    func attribute_u2(self, attr: AttributeInfo): USize {
        let r = ByteReader.region(self.bytes, attr.data_offset, attr.length, false);
        r.u2()
    }

    func attribute_u4(self, attr: AttributeInfo): USize {
        let r = ByteReader.region(self.bytes, attr.data_offset, attr.length, false);
        r.u4()
    }

    func member_attribute_index(self, member: MemberInfo, name: StrView): USize {
        let i = 0u;
        while i < member.attributes.len do {
            if self.utf8_at(member.attributes[i].name_index) == Str(name) then { return i; }
            else { i = i + 1u; };
        };
        member.attributes.len
    }

    func class_attribute_index(self, name: StrView): USize {
        let i = 0u;
        while i < self.attributes.len do {
            if self.utf8_at(self.attributes[i].name_index) == Str(name) then { return i; }
            else { i = i + 1u; };
        };
        self.attributes.len
    }

    func parse_code(self, attr: AttributeInfo): CodeInfo {
        if self.utf8_at(attr.name_index) != Str("Code") then {
            return ClassFile.invalid_code();
        } else { };
        let r = ByteReader.region(self.bytes, attr.data_offset, attr.length, false);
        let max_stack = r.u2(); let max_locals = r.u2();
        let code_length = r.u4(); let code_offset = r.position();
        let structure_valid = code_length > 0u and code_length < 65536u;
        r.skip(code_length);
        let exception_count = r.u2();
        if not r.valid() or exception_count > r.remaining() / 8u then {
            return ClassFile.invalid_code();
        } else { };
        let exceptions = Dsa[CodeException; exception_count];
        let exception_i = 0u;
        while exception_i < exception_count do {
            let item = CodeException {
                start_pc = r.u2(), end_pc = r.u2(), handler_pc = r.u2(),
                catch_type = r.u2(),
            };
            if item.start_pc >= item.end_pc or item.end_pc > code_length
                or item.handler_pc >= code_length
                or (item.catch_type != 0u and not self.is_tag(item.catch_type, 7u)) then {
                structure_valid = false;
            } else { };
            exceptions[exception_i] = item;
            exception_i = exception_i + 1u;
        };
        let nested_count = r.u2();
        if not r.valid() or nested_count > r.remaining() / 6u then {
            return ClassFile.invalid_code();
        } else { };
        let nested = Dsa[AttributeInfo; nested_count];
        let nested_i = 0u;
        while nested_i < nested_count and r.valid() do {
            nested[nested_i] = ClassFile.parse_attribute(r);
            if not self.is_tag(nested[nested_i].name_index, 1u) then {
                structure_valid = false;
            } else { };
            nested_i = nested_i + 1u;
        };
        CodeInfo {
            valid = structure_valid and r.valid()
                and r.position() == attr.data_offset + attr.length,
            max_stack = max_stack, max_locals = max_locals,
            code_offset = code_offset, code_length = code_length,
            exceptions = exceptions, attributes = nested,
        }
    }

    func invalid_code(): CodeInfo {
        CodeInfo {
            valid = false, max_stack = 0u, max_locals = 0u,
            code_offset = 0u, code_length = 0u,
            exceptions = Dsa[CodeException; 0],
            attributes = Dsa[AttributeInfo; 0],
        }
    }

    func summary(self): Str {
        let text = Str("class ") + self.class_name(self.this_class) + Str("\n");
        let summary_field_i = 0u;
        while summary_field_i < self.fields.len do {
            let field_member = self.fields[summary_field_i];
            text = text + Str("  field ") + self.utf8_at(field_member.name_index)
                + Str(" : ") + self.utf8_at(field_member.descriptor_index) + Str("\n");
            summary_field_i = summary_field_i + 1u;
        };
        let summary_method_i = 0u;
        while summary_method_i < self.methods.len do {
            let method_member = self.methods[summary_method_i];
            text = text + Str("  method ") + self.utf8_at(method_member.name_index)
                + Str(" : ") + self.utf8_at(method_member.descriptor_index) + Str("\n");
            summary_method_i = summary_method_i + 1u;
        };
        let summary_attr_i = 0u;
        while summary_attr_i < self.attributes.len do {
            let summary_attr = self.attributes[summary_attr_i];
            text = text + Str("  attr ") + self.utf8_at(summary_attr.name_index)
                + Str(" length ") + u2s(summary_attr.length) + Str("\n");
            summary_attr_i = summary_attr_i + 1u;
        };
        text
    }
}

func u2s(value: USize): Str {
    let digits = Dsa[UByte; 10];
    digits[0] = c"0"; digits[1] = c"1"; digits[2] = c"2";
    digits[3] = c"3"; digits[4] = c"4"; digits[5] = c"5";
    digits[6] = c"6"; digits[7] = c"7"; digits[8] = c"8";
    digits[9] = c"9";
    let buffer = Dsa[UByte; 24]; let pos = 24u; let rest = value;
    if rest == 0u then { pos = 23u; buffer[pos] = c"0"; }
    else {
        while rest > 0u do {
            pos = pos - 1u; buffer[pos] = digits[rest % 10u]; rest = rest / 10u;
        };
    };
    Str(buffer[pos..24u])
}

# JVMS §4.4 and §4.9 instruction-specific constant pool domains.
func class_instruction_version(opcode:USize, major:USize):Bool {
    match isa.class_opcode_info(opcode).version do {
        isa.ClassVersion.Any => { true },
        isa.ClassVersion.LegacySubroutine => { major < 51u },
        isa.ClassVersion.DynamicCall => { major >= 51u },
    }
}

func class_array_rank(name:StrView):USize {
    let at = 0u;
    while at < name.len and name[at] == 91ub do { at = at + 1u; };
    at
}

func class_internal_name(name:StrView):Bool {
    if name.len == 0u then { return false; };
    let segment = 0u;
    let at = 0u;
    while at < name.len do {
        let c = name[at];
        if c == 47ub then {
            if at == segment then { return false; };
            segment = at + 1u;
        } else if c == 0ub or c == 46ub or c == 59ub or c == 91ub then { return false; };
        at = at + 1u;
    };
    segment < name.len
}

# Returns the first byte after one complete field type; len+1 denotes failure.
func descriptor_field_end(descriptor:StrView, start:USize):USize {
    if start >= descriptor.len then { return descriptor.len + 1u; };
    let at = start;
    while at < descriptor.len and descriptor[at] == 91ub do { at = at + 1u; };
    if at >= descriptor.len or at - start > 255u then { return descriptor.len + 1u; };
    let c = descriptor[at];
    at = at + 1u;
    if c == 76ub then {
        let name_start = at;
        while at < descriptor.len and descriptor[at] != 59ub do { at = at + 1u; };
        if at >= descriptor.len or not class_internal_name(descriptor[name_start..at]) then {
            return descriptor.len + 1u;
        };
        return at + 1u;
    };
    if c == 66ub or c == 67ub or c == 68ub or c == 70ub or c == 73ub
        or c == 74ub or c == 83ub or c == 90ub then { return at; };
    descriptor.len + 1u
}

func descriptor_method_slots(descriptor:StrView, initial:USize):USize {
    if descriptor.len < 3u or descriptor[0u] != 40ub then { return 256u; };
    let at = 1u;
    let slots = initial;
    while at < descriptor.len do {
        let c = descriptor[at];
        if c == 41ub then {
            at = at + 1u;
            if at >= descriptor.len then { return 256u; };
            if descriptor[at] == 86ub then { return if at + 1u == descriptor.len then { slots } else { 256u }; };
            return if descriptor_field_end(descriptor, at) == descriptor.len then { slots } else { 256u };
        };
        at = descriptor_field_end(descriptor, at);
        if at > descriptor.len then { return 256u; };
        slots = slots + (if c == 68ub or c == 74ub then { 2u } else { 1u });
        if slots > 255u then { return 256u; };
    };
    256u
}

func class_non_special_name(name:StrView):Bool {
    name.len > 0u and name != "<init>"[..] and name != "<clinit>"[..]
}

func reference_class_name(name:StrView, kind:isa.ClassPoolKind, dimensions:USize):Bool {
    let rank = class_array_rank(name);
    if rank == 0u then {
        return kind != isa.ClassPoolKind.ArrayClass and class_internal_name(name);
    };
    if kind == isa.ClassPoolKind.NewClass or descriptor_field_end(name, 0u) != name.len then { return false; };
    if kind == isa.ClassPoolKind.ArrayComponent then { return rank < 255u; };
    if kind == isa.ClassPoolKind.ArrayClass then { return dimensions > 0u and dimensions <= rank; };
    true
}

func class_instruction_reference(file:ClassFile, info:isa.ClassOpcodeInfo, index:USize, extra:USize):Bool {
    if info.pool == isa.ClassPoolKind.None then { return true; };
    if index == 0u or index >= file.pool.len then { return false; };
    let entry = file.pool[index];
    let tag = entry.tag;
    match info.pool do {
        isa.ClassPoolKind.Constant => {
            if tag == 17u then {
                let desc = file.nat_descriptor(entry.name_and_type_index);
                descriptor_field_end(desc[..], 0u) == desc.len and desc[..] != "J"[..] and desc[..] != "D"[..]
            } else if tag == 15u then {
                if entry.reference_kind <= 4u then { true }
                else {
                    if entry.reference_index == 0u or entry.reference_index >= file.pool.len then { return false; };
                    let reference = file.pool[entry.reference_index];
                    let name = file.nat_name(reference.name_and_type_index);
                    if entry.reference_kind == 8u then { name[..] == "<init>"[..] }
                    else { name.len > 0u and name[..] != "<init>"[..] and name[..] != "<clinit>"[..] }
                }
            } else if tag == 16u then {
                descriptor_method_slots(file.utf8_at(entry.descriptor_index)[..], 0u) <= 255u
            } else if tag == 7u then {
                reference_class_name(file.class_name(index)[..], isa.ClassPoolKind.Class, 0u)
            } else { tag == 3u or tag == 4u or tag == 8u }
        },
        isa.ClassPoolKind.Constant2 => {
            if tag == 17u then {
                let desc = file.nat_descriptor(entry.name_and_type_index);
                desc[..] == "J"[..] or desc[..] == "D"[..]
            } else { tag == 5u or tag == 6u }
        },
        isa.ClassPoolKind.Field => {
            if tag != 9u then { return false; };
            let desc = file.nat_descriptor(entry.name_and_type_index);
            descriptor_field_end(desc[..], 0u) == desc.len
        },
        isa.ClassPoolKind.Method => { class_method_reference(file, entry, 10u, false, false, 0u) },
        isa.ClassPoolKind.InvokeSpecial => {
            let expected = if file.major >= 52u and tag == 11u then { 11u } else { 10u };
            class_method_reference(file, entry, expected, false, true, 0u)
        },
        isa.ClassPoolKind.InvokeStatic => {
            let expected = if file.major >= 52u and tag == 11u then { 11u } else { 10u };
            class_method_reference(file, entry, expected, true, false, 0u)
        },
        isa.ClassPoolKind.InterfaceMethod => { class_method_reference(file, entry, 11u, false, false, extra) },
        isa.ClassPoolKind.DynamicCall => { class_method_reference(file, entry, 18u, true, false, 0u) },
        _ => { tag == 7u and reference_class_name(file.class_name(index)[..], info.pool, extra) },
    }
}

func class_method_reference(file:ClassFile, entry:CpInfo, expected:USize, static:Bool,
                            constructors:Bool, expected_slots:USize):Bool {
    if entry.tag != expected then { return false; };
    let name = file.nat_name(entry.name_and_type_index);
    let desc = file.nat_descriptor(entry.name_and_type_index);
    let slots = descriptor_method_slots(desc[..], if static then { 0u } else { 1u });
    if slots > 255u then { return false; };
    if name[..] == "<init>"[..] then {
        return constructors and entry.tag == 10u and desc[..][desc.len - 1u] == 86ub;
    };
    if not class_non_special_name(name[..]) then { return false; };
    if expected_slots != 0u then { return not static and slots == expected_slots; };
    true
}
