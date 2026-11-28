import mutf8_ns from "../common/mutf8";
import { Mutf8 } from "../common/mutf8";
import reader_ns from "../common/reader";
import { ByteReader, table_fits } from "../common/reader";

# format/abc — 鸿蒙 Ark/Panda .abc 文件结构解析器。
# 整数按规范使用 little-endian；支持 60 字节 Header、Region/IndexHeader、
# 全局索引数组、Adler-32 校验和，以及 Class/ForeignClass 起始信息。

class AbcIndexHeader {
    start: USize,
    end: USize,
    class_index_size: USize,
    class_index_offset: USize,
    method_index_size: USize,
    method_index_offset: USize,
    field_index_size: USize,
    field_index_offset: USize,
    proto_index_size: USize,
    proto_index_offset: USize,
};

class AbcClassInfo {
    valid: Bool,
    foreign: Bool,
    offset: USize,
    name: Str,
    utf16_length: USize,
    ascii: Bool,
    super_class_offset: USize,
    access_flags: USize,
    field_count: USize,
    method_count: USize,
    data_offset: USize,
};

class AbcFieldInfo {
    valid:Bool, offset:USize, class_index:USize, type_index:USize,
    name:Str, access_flags:USize, initial_value:AbcFieldValue,
};
union AbcFieldValue { Absent, Integer(ISize), Raw(USize) };

class AbcMethodInfo {
    valid: Bool,
    offset: USize,
    class_index: USize,
    proto_index: USize,
    name_offset: USize,
    name: Str,
    access_flags: USize,
    code_offset: USize,
    debug_offset: USize,
    next_offset: USize,
};

class AbcCatchBlock {
    type_index: USize,
    handler_pc: USize,
    code_size: USize,
};

class AbcTryBlock {
    start_pc: USize,
    length: USize,
    catches: Dsa[AbcCatchBlock],
};

class AbcCodeInfo {
    valid: Bool,
    offset: USize,
    num_vregs: USize,
    num_args: USize,
    code_size: USize,
    tries_size: USize,
    instructions_offset: USize,
    end_offset: USize,
    tries: Dsa[AbcTryBlock],
};

class AbcClassBody {
    source_file_offset: USize,
    valid: Bool,
    fields: Dsa[AbcFieldInfo],
    methods: Dsa[AbcMethodInfo],
};

class AbcFile {
    valid: Bool,
    checksum_valid: Bool,
    checksum: USize,
    calculated_checksum: USize,
    version0: USize,
    version1: USize,
    version2: USize,
    version3: USize,
    file_size: USize,
    foreign_offset: USize,
    foreign_size: USize,
    class_count: USize,
    class_index_offset: USize,
    line_program_count: USize,
    line_program_index_offset: USize,
    literal_array_count: USize,
    literal_array_index_offset: USize,
    index_count: USize,
    index_section_offset: USize,
    classes: Dsa[USize],
    line_programs: Dsa[USize],
    literal_arrays: Dsa[USize],
    indexes: Dsa[AbcIndexHeader],
    bytes: Dsa[UByte],
};

impl AbcFile {
    func invalid(bytes: Dsa[UByte]): AbcFile {
        AbcFile {
            valid = false, checksum_valid = false, checksum = 0u,
            calculated_checksum = 0u,
            version0 = 0u, version1 = 0u, version2 = 0u, version3 = 0u,
            file_size = 0u, foreign_offset = 0u, foreign_size = 0u,
            class_count = 0u, class_index_offset = 0u,
            line_program_count = 0u, line_program_index_offset = 0u,
            literal_array_count = 0u, literal_array_index_offset = 0u,
            index_count = 0u, index_section_offset = 0u,
            classes = Dsa[USize; 0], line_programs = Dsa[USize; 0],
            literal_arrays = Dsa[USize; 0],
            indexes = Dsa[AbcIndexHeader; 0], bytes = bytes,
        }
    }

    func parse(bytes: Dsa[UByte]): AbcFile {
        if bytes.len < 60u or bytes[0] != c"P" or bytes[1] != c"A"
            or bytes[2] != c"N" or bytes[3] != c"D" or bytes[4] != c"A"
            or bytes[5] != 0ub or bytes[6] != 0ub or bytes[7] != 0ub then {
            return AbcFile.invalid(bytes);
        } else { };

        let r = ByteReader.little(bytes);
        r.seek(8u);
        let checksum = r.u4();
        let v0 = r.u1(); let v1 = r.u1(); let v2 = r.u1(); let v3 = r.u1();
        let file_size = r.u4();
        let foreign_off = r.u4(); let foreign_size = r.u4();
        let class_count = r.u4(); let class_off = r.u4();
        let lnp_count = r.u4(); let lnp_off = r.u4();
        let literal_count = r.u4(); let literal_off = r.u4();
        let index_count = r.u4(); let index_off = r.u4();
        # 不可信 file_size 不能参与后续计数分配。
        if not r.valid() or file_size != bytes.len or file_size < 60u then {
            return AbcFile.invalid(bytes);
        } else { };
        let calculated = if file_size >= 12u and file_size <= bytes.len then {
            abc_adler32(bytes, 12u, file_size)
        } else { 0u };
        let checksum_ok = checksum == calculated;
        let result = AbcFile {
            valid = checksum_ok,
            checksum_valid = checksum_ok, checksum = checksum,
            calculated_checksum = calculated,
            version0 = v0, version1 = v1, version2 = v2, version3 = v3,
            file_size = file_size, foreign_offset = foreign_off,
            foreign_size = foreign_size, class_count = class_count,
            class_index_offset = class_off, line_program_count = lnp_count,
            line_program_index_offset = lnp_off,
            literal_array_count = literal_count,
            literal_array_index_offset = literal_off, index_count = index_count,
            index_section_offset = index_off,
            classes = Dsa[USize; 0], line_programs = Dsa[USize; 0],
            literal_arrays = Dsa[USize; 0],
            indexes = Dsa[AbcIndexHeader; 0], bytes = bytes,
        };

        if not table_fits(file_size, foreign_off, foreign_size, 1u) then {
            result.valid = false;
        } else { };
        result.classes = result.parse_offset_table(class_off, class_count);
        result.line_programs = result.parse_offset_table(lnp_off, lnp_count);

        # 新格式可把已废弃的 literal-array 头字段保留为 0xffffffff。
        if literal_count == 0xFFFFFFFFu and literal_off == 0xFFFFFFFFu then {
            result.literal_arrays = Dsa[USize; 0];
        } else {
            result.literal_arrays = result.parse_offset_table(literal_off, literal_count);
        };

        if not table_fits(file_size, index_off, index_count, 40u) then {
            result.valid = false;
        } else {
            let indexes = Dsa[AbcIndexHeader; index_count];
            let i = 0u; let previous_end = 0u;
            while i < index_count do {
                let ir = ByteReader.region(bytes, index_off + i * 40u, 40u, true);
                let item = AbcIndexHeader {
                    start = ir.u4(), end = ir.u4(),
                    class_index_size = ir.u4(), class_index_offset = ir.u4(),
                    method_index_size = ir.u4(), method_index_offset = ir.u4(),
                    field_index_size = ir.u4(), field_index_offset = ir.u4(),
                    proto_index_size = ir.u4(), proto_index_offset = ir.u4(),
                };
                # Dynamic ABC omits unused field/prototype index tables as paired sentinels.
                if result.file_type() == 0u then {
                    if item.field_index_size == 0xffffffffu and item.field_index_offset == 0xffffffffu then {
                        item.field_index_size = 0u; item.field_index_offset = 0u;
                    };
                    if item.proto_index_size == 0xffffffffu and item.proto_index_offset == 0xffffffffu then {
                        item.proto_index_size = 0u; item.proto_index_offset = 0u;
                    };
                };
                if not ir.valid() or item.start >= item.end or item.end > file_size
                    or (i > 0u and item.start < previous_end)
                    or item.class_index_size > 65536u
                    or item.method_index_size > 65536u
                    or item.field_index_size > 65536u
                    or item.proto_index_size > 65536u
                    or not table_fits(file_size, item.class_index_offset,
                        item.class_index_size, 4u)
                    or not table_fits(file_size, item.method_index_offset,
                        item.method_index_size, 4u)
                    or not table_fits(file_size, item.field_index_offset,
                        item.field_index_size, 4u)
                    or not table_fits(file_size, item.proto_index_offset,
                        item.proto_index_size, 4u) then {
                    result.valid = false;
                } else { };
                indexes[i] = item;
                previous_end = item.end;
                i = i + 1u;
            };
            result.indexes = indexes;
        };
        result
    }

    func parse_offset_table(self, offset: USize, count: USize): Dsa[USize] {
        if not table_fits(self.file_size, offset, count, 4u) then {
            self.valid = false;
            return Dsa[USize; 0];
        } else { };
        let values = Dsa[USize; count];
        let r = ByteReader.region(self.bytes, offset, count * 4u, true);
        let i = 0u;
        while i < count do {
            let entity = r.u4();
            if entity < 60u or entity >= self.file_size then { self.valid = false; }
            else { };
            values[i] = entity;
            i = i + 1u;
        };
        values
    }

    # 0 = dynamic，1 = static；version[1] 的 static 标志与旧版 0006
    # 兼容 OpenHarmony runtime_core 的 GetFileType 规则。
    func file_type(self): USize {
        if self.version1 == 1u or (self.version0 == 0u and self.version1 == 0u
            and self.version2 == 0u and self.version3 == 6u) then { 1u }
        else { 0u }
    }

    func is_foreign(self, offset: USize): Bool {
        offset >= self.foreign_offset and offset - self.foreign_offset < self.foreign_size
    }

    func region_index_for(self, entity_offset: USize): USize {
        let i = 0u;
        while i < self.indexes.len do {
            if entity_offset >= self.indexes[i].start
                and entity_offset < self.indexes[i].end then { return i; }
            else { i = i + 1u; };
        };
        self.indexes.len
    }

    func offset_at(self, offset: USize, count: USize, index: USize): USize {
        if index >= count or not table_fits(self.file_size, offset, count, 4u) then {
            return 0u;
        } else { };
        let r = ByteReader.region(self.bytes, offset + index * 4u, 4u, true);
        r.u4()
    }

    func resolve_class(self, region: USize, index: USize): USize {
        if region >= self.indexes.len then { 0u }
        else {
            let h = self.indexes[region];
            self.offset_at(h.class_index_offset, h.class_index_size, index)
        }
    }

    func resolve_method(self, region: USize, index: USize): USize {
        if region >= self.indexes.len then { 0u }
        else {
            let h = self.indexes[region];
            self.offset_at(h.method_index_offset, h.method_index_size, index)
        }
    }

    func resolve_field(self, region: USize, index: USize): USize {
        if region >= self.indexes.len then { 0u }
        else {
            let h = self.indexes[region];
            self.offset_at(h.field_index_offset, h.field_index_size, index)
        }
    }

    func resolve_proto(self, region: USize, index: USize): USize {
        if region >= self.indexes.len then { 0u }
        else {
            let h = self.indexes[region];
            self.offset_at(h.proto_index_offset, h.proto_index_size, index)
        }
    }

    # Class 和 ForeignClass 都以 MUTF-8 String 开头。
    func class_info(self, offset: USize): AbcClassInfo {
        if offset < 60u or offset >= self.file_size then {
            return AbcFile.invalid_class(offset);
        } else { };
        let r = ByteReader.region(self.bytes, offset, self.file_size - offset, true);
        let packed_length = r.uleb128();
        let decoded = Mutf8.decode(r.cstring());
        let name = decoded.text;
        let foreign = self.is_foreign(offset);
        let super_offset = if foreign then { 0u } else { r.u4() };
        let access_flags = if foreign then { 0u } else { r.uleb128() };
        let field_count = if foreign then { 0u } else { r.uleb128() };
        let method_count = if foreign then { 0u } else { r.uleb128() };
        AbcClassInfo {
            valid = r.valid() and decoded.valid and decoded.units == (packed_length >> 1u)
                and ((packed_length & 1u) == 0u or decoded.ascii),
            foreign = foreign, offset = offset, name = name,
            utf16_length = packed_length >> 1u,
            ascii = (packed_length & 1u) != 0u,
            super_class_offset = super_offset, access_flags = access_flags,
            field_count = field_count, method_count = method_count,
            data_offset = r.position(),
        }
    }

    # 读取 ABC String；返回值不包含结尾 NUL。
    func string_at(self, offset: USize): Str {
        if offset < 60u or offset >= self.file_size then { Str("") }
        else {
            let r = ByteReader.region(self.bytes, offset, self.file_size - offset, true);
            let packed = r.uleb128();
            let value = Mutf8.decode(r.cstring());
            if r.valid() and value.valid and value.units == (packed >> 1u)
                and ((packed & 1u) == 0u or value.ascii) then { value.text } else { Str("") }
        }
    }

    # Class 数据之后顺序保存 Field[] 和 Method[]。格式层负责安全地走过
    # TaggedValue，使指令层只看到已经验证的 Method/Code 区间。
    func class_body(self, class_offset: USize): AbcClassBody {
        let cls = self.class_info(class_offset);
        if not self.valid or not cls.valid or cls.foreign
            or cls.field_count > self.file_size or cls.method_count > self.file_size then {
            return AbcFile.invalid_body();
        } else { };
        let r = ByteReader.region(self.bytes, cls.data_offset,
            self.file_size - cls.data_offset, true);
        let source_file_offset = AbcFile.class_tags(r);
        if cls.field_count > r.remaining() / 10u then { return AbcFile.invalid_body(); };
        let fields = Dsa[AbcFieldInfo; cls.field_count];
        let field_i = 0u;
        while field_i < cls.field_count and r.valid() do {
            fields[field_i] = self.parse_field(r); field_i = field_i + 1u;
        };
        if not r.valid() then { return AbcFile.invalid_body(); } else { };

        if cls.method_count > r.remaining() / 10u then { return AbcFile.invalid_body(); };
        let methods = Dsa[AbcMethodInfo; cls.method_count];
        let fill = 0u;
        while fill < methods.len do {
            methods[fill] = AbcFile.invalid_method(r.position()); fill = fill + 1u;
        };
        let method_i = 0u;
        while method_i < methods.len and r.valid() do {
            methods[method_i] = self.parse_method(r); method_i = method_i + 1u;
        };
        AbcClassBody { source_file_offset = source_file_offset, valid = r.valid(), fields = fields, methods = methods }
    }

    func parse_code(self, offset: USize): AbcCodeInfo {
        if not self.valid or offset < 60u or offset >= self.file_size then {
            return AbcFile.invalid_code(offset);
        } else { };
        let r = ByteReader.region(self.bytes, offset, self.file_size - offset, true);
        let num_vregs = r.uleb128(); let num_args = r.uleb128();
        let code_size = r.uleb128(); let tries_size = r.uleb128();
        let instructions_offset = r.position();
        if code_size > r.remaining() then { return AbcFile.invalid_code(offset); } else { };
        r.skip(code_size);
        if tries_size > r.remaining() / 3u then { return AbcFile.invalid_code(offset); } else { };
        let tries = Dsa[AbcTryBlock; tries_size];
        let fill = 0u;
        while fill < tries.len do {
            tries[fill] = AbcFile.invalid_try(); fill = fill + 1u;
        };
        let structure_valid = code_size > 0u;
        let try_i = 0u;
        while try_i < tries_size and r.valid() do {
            let start_pc = r.uleb128(); let length = r.uleb128();
            let catch_count = r.uleb128();
            if start_pc >= code_size or length > code_size - start_pc then {
                structure_valid = false;
            } else { };
            if catch_count > r.remaining() / 3u then {
                r.fail();
            }
            else {
                let catches = Dsa[AbcCatchBlock; catch_count];
                let catch_i = 0u;
                while catch_i < catch_count and r.valid() do {
                    let type_index = r.uleb128(); let handler_pc = r.uleb128();
                    let handler_size = r.uleb128();
                    if handler_pc >= code_size
                        or handler_size > code_size - handler_pc
                        or (type_index == 0u and catch_i + 1u != catch_count) then {
                        structure_valid = false;
                    } else { };
                    catches[catch_i] = AbcCatchBlock {
                        type_index = type_index, handler_pc = handler_pc,
                        code_size = handler_size,
                    };
                    catch_i = catch_i + 1u;
                };
                tries[try_i] = AbcTryBlock {
                    start_pc = start_pc, length = length, catches = catches,
                };
            };
            try_i = try_i + 1u;
        };
        AbcCodeInfo {
            valid = structure_valid and r.valid(), offset = offset, num_vregs = num_vregs,
            num_args = num_args, code_size = code_size, tries_size = tries_size,
            instructions_offset = instructions_offset, end_offset = r.position(),
            tries = tries,
        }
    }

    func parse_method(self, r: ByteReader): AbcMethodInfo {
        let offset = r.position();
        let class_index = r.u2(); let proto_index = r.u2();
        let name_offset = r.u4(); let access_flags = r.uleb128();
        let code_offset = 0u; let debug_offset = 0u; let done = self.is_foreign(offset); let last_tag = 0u;
        while r.valid() and not done do {
            let tag = r.u1();
            if tag == 0u then { done = true; }
            else if tag < last_tag or tag > 9u then { r.fail(); }
            else {
                if tag == 1u then { code_offset = r.u4(); }
                else if tag == 5u then { debug_offset = r.u4(); }
                else if tag == 2u then { r.u1(); }
                else { r.u4(); };
                last_tag = tag;
            };
        };
        let name = self.string_at(name_offset);
        AbcMethodInfo {
            valid = r.valid() and name.len > 0u,
            offset = offset, class_index = class_index, proto_index = proto_index,
            name_offset = name_offset, name = name, access_flags = access_flags,
            code_offset = code_offset, debug_offset = debug_offset, next_offset = r.position(),
        }
    }

    func class_tags(r: ByteReader): USize {
        let source_file = 0u;
        let done = false; let last_tag = 0u;
        while r.valid() and not done do {
            let tag = r.u1();
            if tag == 0u then { done = true; }
            else if tag < last_tag or tag > 7u then { r.fail(); }
            else {
                if tag == 1u then {
                    let count = r.uleb128();
                    if count > r.remaining() / 2u then { r.fail(); }
                    else { r.skip(count * 2u); };
                } else if tag == 2u then { r.u1(); }
                else if tag == 7u then { source_file = r.u4(); }
                else { r.u4(); };
                last_tag = tag;
            };
        };
        source_file
    }

    func method_at(self, offset:USize):AbcMethodInfo {
        if not self.valid or offset < 60u or offset >= self.file_size then { return AbcFile.invalid_method(offset); };
        let size = if self.is_foreign(offset) then { self.foreign_size - (offset - self.foreign_offset) } else { self.file_size - offset };
        let r = ByteReader.region(self.bytes, offset, size, true);
        self.parse_method(r)
    }

    func parse_field(self, r:ByteReader):AbcFieldInfo {
        let offset = r.position(); let owner = r.u2(); let ty = r.u2();
        let name = self.string_at(r.u4()); let flags = r.uleb128();
        let value = AbcFieldValue.Absent;
        let done = false; let last = 0u;
        while r.valid() and not done do {
            let tag = r.u1();
            if tag == 0u then { done = true; }
            else if tag < last or tag > 6u or (last != 0u and tag <= 2u) then { r.fail(); }
            else {
                if tag == 1u then { value = AbcFieldValue.Integer(r.sleb128()); }
                else if tag == 2u then { value = AbcFieldValue.Raw(r.u4()); }
                else { r.u4(); };
                last = tag;
            };
        };
        if name.len == 0u then { r.fail(); };
        AbcFieldInfo { valid = r.valid(), offset = offset, class_index = owner, type_index = ty,
            name = name, access_flags = flags, initial_value = value }
    }

    func invalid_body(): AbcClassBody {
        AbcClassBody { source_file_offset = 0u, valid = false, fields = Dsa[AbcFieldInfo; 0], methods = Dsa[AbcMethodInfo; 0] }
    }

    func invalid_method(offset: USize): AbcMethodInfo {
        AbcMethodInfo {
            valid = false, offset = offset, class_index = 0u, proto_index = 0u,
            name_offset = 0u, name = Str(""), access_flags = 0u,
            code_offset = 0u, debug_offset = 0u, next_offset = offset,
        }
    }

    func invalid_code(offset: USize): AbcCodeInfo {
        AbcCodeInfo {
            valid = false, offset = offset, num_vregs = 0u, num_args = 0u,
            code_size = 0u, tries_size = 0u, instructions_offset = 0u,
            end_offset = offset, tries = Dsa[AbcTryBlock; 0],
        }
    }

    func invalid_try(): AbcTryBlock {
        AbcTryBlock {
            start_pc = 0u, length = 0u, catches = Dsa[AbcCatchBlock; 0],
        }
    }

    func invalid_class(offset: USize): AbcClassInfo {
        AbcClassInfo {
            valid = false, foreign = false, offset = offset, name = Str(""),
            utf16_length = 0u, ascii = false, super_class_offset = 0u,
            access_flags = 0u, field_count = 0u, method_count = 0u,
            data_offset = 0u,
        }
    }
}

func abc_adler32(bytes: Dsa[UByte], start: USize, end: USize): USize {
    if start > end or end > bytes.len then { return 0u; } else { };
    let a = 1u; let b = 0u; let i = start;
    while i < end do {
        let byte: USize = bytes[i];
        a = (a + byte) % 65521u;
        b = (b + a) % 65521u;
        i = i + 1u;
    };
    (b << 16u) | a
}
