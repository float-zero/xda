import reader_ns from "../common/reader";
import utf from "../common/mutf8";
import { ByteReader, table_fits } from "../common/reader";

# format/dex — Android DEX 035..040 小端容器解析器。
# 格式层解析索引表、class_data、code_item 和异常表，但不解释 Dalvik opcode。

class DexStringId { data_offset: USize };
class DexTypeId { descriptor_idx: USize };
class DexProtoId {
    shorty_idx: USize,
    return_type_idx: USize,
    parameters_offset: USize,
};
class DexFieldId {
    class_idx: USize,
    type_idx: USize,
    name_idx: USize,
};
class DexMethodId {
    class_idx: USize,
    proto_idx: USize,
    name_idx: USize,
};
class DexClassDef {
    class_idx: USize,
    access_flags: USize,
    superclass_idx: USize,
    interfaces_offset: USize,
    source_file_idx: USize,
    annotations_offset: USize,
    class_data_offset: USize,
    static_values_offset: USize,
};
class DexMapItem {
    kind: USize,
    size: USize,
    offset: USize,
};
class DexEncodedField {
    field_idx: USize,
    access_flags: USize,
};
class DexEncodedMethod {
    method_idx: USize,
    access_flags: USize,
    code_offset: USize,
};
class DexClassData {
    valid: Bool,
    offset: USize,
    next_offset: USize,
    static_fields: Dsa[DexEncodedField],
    instance_fields: Dsa[DexEncodedField],
    direct_methods: Dsa[DexEncodedMethod],
    virtual_methods: Dsa[DexEncodedMethod],
};
class DexTryItem {
    start_addr: USize,
    insn_count: USize,
    handler_offset: USize,
};
class DexCatchHandler {
    offset: USize,
    typed_count: USize,
    type_indexes: Dsa[USize],
    addresses: Dsa[USize],
    has_catch_all: Bool,
    catch_all_addr: USize,
};
class DexCodeInfo {
    valid: Bool,
    offset: USize,
    registers_size: USize,
    ins_size: USize,
    outs_size: USize,
    tries_size: USize,
    debug_info_offset: USize,
    insns_size: USize,
    instructions_offset: USize,
    end_offset: USize,
    tries: Dsa[DexTryItem],
    handlers: Dsa[DexCatchHandler],
};

class DexFile {
    valid: Bool,
    checksum_valid: Bool,
    checksum: USize,
    calculated_checksum: USize,
    version: Str,
    file_size: USize,
    header_size: USize,
    endian_tag: USize,
    map_offset: USize,
    data_size: USize,
    data_offset: USize,
    strings: Dsa[DexStringId],
    types: Dsa[DexTypeId],
    protos: Dsa[DexProtoId],
    fields: Dsa[DexFieldId],
    methods: Dsa[DexMethodId],
    classes: Dsa[DexClassDef],
    maps: Dsa[DexMapItem],
    bytes: Dsa[UByte],
};

impl DexFile {
    func parse(bytes: Dsa[UByte]): DexFile {
        if bytes.len < 112u or bytes[0] != c"d" or bytes[1] != c"e"
            or bytes[2] != c"x" or bytes[3] != 10ub or bytes[7] != 0ub
            or not dex_version_supported(bytes) then {
            return DexFile.invalid(bytes);
        } else { };
        let r = ByteReader.little(bytes); r.seek(8u);
        let checksum = r.u4(); r.skip(20u);
        let file_size = r.u4(); let header_size = r.u4();
        let endian_tag = r.u4();
        let link_size = r.u4(); let link_offset = r.u4();
        let map_offset = r.u4();
        let string_count = r.u4(); let string_offset = r.u4();
        let type_count = r.u4(); let type_offset = r.u4();
        let proto_count = r.u4(); let proto_offset = r.u4();
        let field_count = r.u4(); let field_offset = r.u4();
        let method_count = r.u4(); let method_offset = r.u4();
        let class_count = r.u4(); let class_offset = r.u4();
        let data_size = r.u4(); let data_offset = r.u4();
        if not r.valid() or file_size != bytes.len or header_size != 112u
            or endian_tag != 0x12345678u
            or not dex_optional_section_fits(file_size, link_offset, link_size, 1u, 4u)
            or not dex_table_fits(file_size, string_offset, string_count, 4u)
            or not dex_table_fits(file_size, type_offset, type_count, 4u)
            or not dex_table_fits(file_size, proto_offset, proto_count, 12u)
            or not dex_table_fits(file_size, field_offset, field_count, 8u)
            or not dex_table_fits(file_size, method_offset, method_count, 8u)
            or not dex_table_fits(file_size, class_offset, class_count, 32u)
            or data_size == 0u or data_offset % 4u != 0u
            or not table_fits(file_size, data_offset, data_size, 1u)
            or map_offset < data_offset or map_offset - data_offset >= data_size
            or map_offset % 4u != 0u then {
            return DexFile.invalid(bytes);
        } else { };
        let calculated = dex_adler32(bytes, 12u, file_size);
        let result = DexFile {
            valid = checksum == calculated, checksum_valid = checksum == calculated,
            checksum = checksum, calculated_checksum = calculated,
            version = Str(bytes[4u..7u]), file_size = file_size,
            header_size = header_size, endian_tag = endian_tag,
            map_offset = map_offset, data_size = data_size, data_offset = data_offset,
            strings = Dsa[DexStringId; 0], types = Dsa[DexTypeId; 0],
            protos = Dsa[DexProtoId; 0], fields = Dsa[DexFieldId; 0],
            methods = Dsa[DexMethodId; 0], classes = Dsa[DexClassDef; 0],
            maps = Dsa[DexMapItem; 0], bytes = bytes,
        };
        result.load_strings(string_offset, string_count);
        result.load_types(type_offset, type_count);
        result.load_protos(proto_offset, proto_count);
        result.load_fields(field_offset, field_count);
        result.load_methods(method_offset, method_count);
        result.load_classes(class_offset, class_count);
        result.load_maps(map_offset);
        result
    }

    func load_strings(self, offset: USize, count: USize) {
        let values = Dsa[DexStringId; count]; let r = ByteReader.little(self.bytes);
        r.seek(offset); let i = 0u;
        while i < count do {
            let data_offset = r.u4();
            if not self.read_string(data_offset).valid then { self.valid = false; };
            values[i] = DexStringId { data_offset = data_offset }; i = i + 1u;
        };
        self.strings = values;
    }

    func load_types(self, offset: USize, count: USize) {
        let values = Dsa[DexTypeId; count]; let r = ByteReader.little(self.bytes);
        r.seek(offset); let i = 0u;
        while i < count do {
            let descriptor = r.u4();
            if descriptor >= self.strings.len then { self.valid = false; } else { };
            values[i] = DexTypeId { descriptor_idx = descriptor }; i = i + 1u;
        };
        self.types = values;
    }

    func load_protos(self, offset: USize, count: USize) {
        let values = Dsa[DexProtoId; count]; let r = ByteReader.little(self.bytes);
        r.seek(offset); let i = 0u;
        while i < count do {
            let shorty = r.u4(); let result = r.u4(); let parameters = r.u4();
            if shorty >= self.strings.len or result >= self.types.len
                or not self.type_list_valid(parameters) then { self.valid = false; } else { };
            values[i] = DexProtoId {
                shorty_idx = shorty, return_type_idx = result,
                parameters_offset = parameters,
            }; i = i + 1u;
        };
        self.protos = values;
    }

    func load_fields(self, offset: USize, count: USize) {
        let values = Dsa[DexFieldId; count]; let r = ByteReader.little(self.bytes);
        r.seek(offset); let i = 0u;
        while i < count do {
            let class_idx = r.u2(); let type_idx = r.u2(); let name_idx = r.u4();
            if class_idx >= self.types.len or type_idx >= self.types.len
                or name_idx >= self.strings.len then { self.valid = false; } else { };
            values[i] = DexFieldId {
                class_idx = class_idx, type_idx = type_idx, name_idx = name_idx,
            }; i = i + 1u;
        };
        self.fields = values;
    }

    func load_methods(self, offset: USize, count: USize) {
        let values = Dsa[DexMethodId; count]; let r = ByteReader.little(self.bytes);
        r.seek(offset); let i = 0u;
        while i < count do {
            let class_idx = r.u2(); let proto_idx = r.u2(); let name_idx = r.u4();
            if class_idx >= self.types.len or proto_idx >= self.protos.len
                or name_idx >= self.strings.len then { self.valid = false; } else { };
            values[i] = DexMethodId {
                class_idx = class_idx, proto_idx = proto_idx, name_idx = name_idx,
            }; i = i + 1u;
        };
        self.methods = values;
    }

    func load_classes(self, offset: USize, count: USize) {
        let values = Dsa[DexClassDef; count]; let r = ByteReader.little(self.bytes);
        r.seek(offset); let i = 0u; let no_index = 0xFFFFFFFFu;
        while i < count do {
            let class_idx = r.u4(); let access = r.u4(); let super_idx = r.u4();
            let interfaces = r.u4(); let source = r.u4(); let annotations = r.u4();
            let class_data = r.u4(); let static_values = r.u4();
            if class_idx >= self.types.len
                or (super_idx != no_index and super_idx >= self.types.len)
                or (source != no_index and source >= self.strings.len)
                or not self.type_list_valid(interfaces)
                or not self.optional_data_offset(annotations, 1u)
                or not self.optional_data_offset(class_data, 1u)
                or not self.optional_data_offset(static_values, 1u) then {
                self.valid = false;
            } else { };
            values[i] = DexClassDef {
                class_idx = class_idx, access_flags = access,
                superclass_idx = super_idx, interfaces_offset = interfaces,
                source_file_idx = source, annotations_offset = annotations,
                class_data_offset = class_data, static_values_offset = static_values,
            }; i = i + 1u;
        };
        self.classes = values;
    }

    func load_maps(self, offset: USize) {
        let r = ByteReader.region(self.bytes, offset, self.data_offset + self.data_size - offset, true);
        let count = r.u4();
        if not r.valid() or count == 0u or count > r.remaining() / 12u then {
            self.valid = false; return;
        } else { };
        let values = Dsa[DexMapItem; count]; let i = 0u; let previous = 0u;
        while i < count do {
            let kind = r.u2(); let unused = r.u2(); let size = r.u4(); let item_offset = r.u4();
            if unused != 0u or size == 0u or item_offset >= self.file_size
                or (i > 0u and item_offset <= previous) then { self.valid = false; } else { };
            if kind == 0x0007u or kind == 0x0008u then {
                let width = if kind == 0x0007u then { 4u } else { 8u };
                if dex_version_number(self.version) < 38u or
                   not dex_optional_section_fits(self.file_size,item_offset,size,width,4u) then {
                    self.valid = false;
                };
            };
            values[i] = DexMapItem { kind = kind, size = size, offset = item_offset };
            previous = item_offset; i = i + 1u;
        };
        self.maps = values;
    }

    func read_string(self, offset:USize):utf.Mutf8 {
        let invalid = utf.Mutf8 { valid = false, text = Str(""), units = 0u, ascii = false };
        if not self.data_contains(offset,2u) then { return invalid; };
        let end = self.data_offset + self.data_size;
        let r = ByteReader.region(self.bytes,offset,end - offset,true);
        let units = r.uleb128();
        let raw = r.cstring();
        if not r.valid() then { return invalid; };
        let value = utf.Mutf8.decode(raw);
        if not value.valid or units != value.units then { return invalid; };
        value
    }
    func string_at(self, index: USize): Str {
        if index >= self.strings.len then { return Str(""); };
        self.read_string(self.strings[index].data_offset).text
    }

    func type_name(self, index: USize): Str {
        if index < self.types.len then { self.string_at(self.types[index].descriptor_idx) }
        else { Str("") }
    }

    func proto_text(self, index: USize): Str {
        if index >= self.protos.len then { return Str(""); } else { };
        let proto = self.protos[index]; let result = Str("(");
        if proto.parameters_offset != 0u then {
            let r = ByteReader.region(self.bytes, proto.parameters_offset,
                self.data_offset + self.data_size - proto.parameters_offset, true);
            let count = r.u4(); let i = 0u;
            while i < count and r.valid() do { result = result + self.type_name(r.u2()); i = i + 1u; };
        } else { };
        result + Str(")") + self.type_name(proto.return_type_idx)
    }

    func method_name(self, index: USize): Str {
        if index < self.methods.len then { self.string_at(self.methods[index].name_idx) }
        else { Str("") }
    }

    func map_count(self, kind: USize): USize {
        let i = 0u;
        while i < self.maps.len do {
            if self.maps[i].kind == kind then { return self.maps[i].size; }
            else { i = i + 1u; };
        };
        0u
    }

    func class_data(self, definition: DexClassDef): DexClassData {
        let offset = definition.class_data_offset;
        if offset == 0u then {
            return DexClassData {
                valid = true, offset = 0u, next_offset = 0u,
                static_fields = Dsa[DexEncodedField; 0],
                instance_fields = Dsa[DexEncodedField; 0],
                direct_methods = Dsa[DexEncodedMethod; 0],
                virtual_methods = Dsa[DexEncodedMethod; 0],
            };
        } else if not self.data_contains(offset, 4u) then {
            return DexFile.invalid_class_data(offset);
        } else { };
        let r = ByteReader.region(self.bytes, offset,
            self.data_offset + self.data_size - offset, true);
        let static_count = r.uleb128(); let instance_count = r.uleb128();
        let direct_count = r.uleb128(); let virtual_count = r.uleb128();
        if not r.valid() or static_count > r.remaining() / 2u
            or instance_count > r.remaining() / 2u
            or direct_count > r.remaining() / 3u
            or virtual_count > r.remaining() / 3u then {
            return DexFile.invalid_class_data(offset);
        } else { };
        let static_fields = Dsa[DexEncodedField; static_count];
        let instance_fields = Dsa[DexEncodedField; instance_count];
        let direct_methods = Dsa[DexEncodedMethod; direct_count];
        let virtual_methods = Dsa[DexEncodedMethod; virtual_count];
        let fill = 0u;
        while fill < static_fields.len do {
            static_fields[fill] = DexFile.invalid_encoded_field(); fill = fill + 1u;
        };
        fill = 0u; while fill < instance_fields.len do {
            instance_fields[fill] = DexFile.invalid_encoded_field(); fill = fill + 1u;
        };
        fill = 0u; while fill < direct_methods.len do {
            direct_methods[fill] = DexFile.invalid_encoded_method(); fill = fill + 1u;
        };
        fill = 0u; while fill < virtual_methods.len do {
            virtual_methods[fill] = DexFile.invalid_encoded_method(); fill = fill + 1u;
        };
        let good = DexFile.read_fields(r, static_fields, self.fields.len)
            and DexFile.read_fields(r, instance_fields, self.fields.len)
            and DexFile.read_methods(r, direct_methods, self.methods.len, self)
            and DexFile.read_methods(r, virtual_methods, self.methods.len, self);
        DexClassData {
            valid = good and r.valid(), offset = offset, next_offset = r.position(),
            static_fields = static_fields, instance_fields = instance_fields,
            direct_methods = direct_methods, virtual_methods = virtual_methods,
        }
    }

    func parse_code(self, offset: USize): DexCodeInfo {
        if offset == 0u or offset % 4u != 0u or not self.data_contains(offset, 16u) then {
            return DexFile.invalid_code(offset);
        } else { };
        let data_end = self.data_offset + self.data_size;
        let r = ByteReader.region(self.bytes, offset, data_end - offset, true);
        let registers = r.u2(); let ins = r.u2(); let outs = r.u2(); let tries_size = r.u2();
        let debug_offset = r.u4(); let insns_size = r.u4();
        let instructions_offset = r.position();
        if insns_size == 0u or insns_size > r.remaining() / 2u
            or not self.optional_data_offset(debug_offset, 1u) then {
            return DexFile.invalid_code(offset);
        } else { };
        r.skip(insns_size * 2u);
        if tries_size > 0u and (insns_size & 1u) != 0u then {
            if r.u2() != 0u then { r.fail(); } else { };
        } else { };
        if not r.valid() or tries_size > r.remaining() / 8u then {
            return DexFile.invalid_code(offset);
        } else { };
        let tries = Dsa[DexTryItem; tries_size]; let i = 0u;
        while i < tries_size do {
            let start = r.u4(); let count = r.u2(); let handler = r.u2();
            if count == 0u or start >= insns_size or count > insns_size - start then {
                r.fail();
            } else { };
            tries[i] = DexTryItem {
                start_addr = start, insn_count = count, handler_offset = handler,
            }; i = i + 1u;
        };
        if not r.valid() then { return DexFile.invalid_code(offset); } else { };
        if tries_size == 0u then {
            return DexCodeInfo {
                valid = true, offset = offset, registers_size = registers,
                ins_size = ins, outs_size = outs, tries_size = tries_size,
                debug_info_offset = debug_offset, insns_size = insns_size,
                instructions_offset = instructions_offset, end_offset = r.position(),
                tries = tries, handlers = Dsa[DexCatchHandler; 0],
            };
        } else { };
        let handlers_offset = r.position(); let handler_count = r.uleb128();
        if not r.valid() or handler_count == 0u or handler_count > r.remaining() then {
            return DexFile.invalid_code(offset);
        } else { };
        let handlers = Dsa[DexCatchHandler; handler_count]; i = 0u;
        while i < handlers.len do {
            handlers[i] = DexFile.invalid_handler(); i = i + 1u;
        }; i = 0u;
        let isize_min = -2147483647i - 1i;
        while i < handler_count and r.valid() do {
            let relative = r.position() - handlers_offset;
            let signed_count = r.sleb128();
            if not r.valid() or signed_count == isize_min then { return DexFile.invalid_code(offset); } else { };
            let typed_count = if signed_count < 0i then { (0i - signed_count) as USize }
                else { signed_count as USize };
            if typed_count > r.remaining() / 2u then { return DexFile.invalid_code(offset); } else { };
            let types = Dsa[USize; typed_count]; let addresses = Dsa[USize; typed_count];
            let pair = 0u;
            while pair < typed_count and r.valid() do {
                let type_idx = r.uleb128(); let address = r.uleb128();
                if type_idx >= self.types.len or address >= insns_size then { r.fail(); } else { };
                types[pair] = type_idx; addresses[pair] = address; pair = pair + 1u;
            };
            let has_catch_all = signed_count <= 0i; let catch_all = if has_catch_all then {
                r.uleb128()
            } else { 0u };
            if has_catch_all and catch_all >= insns_size then { r.fail(); } else { };
            handlers[i] = DexCatchHandler {
                offset = relative, typed_count = typed_count,
                type_indexes = types, addresses = addresses,
                has_catch_all = has_catch_all, catch_all_addr = catch_all,
            }; i = i + 1u;
        };
        let try_i = 0u;
        while try_i < tries.len and r.valid() do {
            let found = false; let handler_i = 0u;
            while handler_i < handlers.len and not found do {
                if handlers[handler_i].offset == tries[try_i].handler_offset then { found = true; }
                else { handler_i = handler_i + 1u; };
            };
            if not found then { r.fail(); } else { };
            try_i = try_i + 1u;
        };
        DexCodeInfo {
            valid = r.valid(), offset = offset, registers_size = registers,
            ins_size = ins, outs_size = outs, tries_size = tries_size,
            debug_info_offset = debug_offset, insns_size = insns_size,
            instructions_offset = instructions_offset, end_offset = r.position(),
            tries = tries, handlers = handlers,
        }
    }

    func data_contains(self, offset: USize, length: USize): Bool {
        let end = self.data_offset + self.data_size;
        offset >= self.data_offset and offset <= end and length <= end - offset
    }
    func optional_data_offset(self, offset: USize, length: USize): Bool {
        offset == 0u or self.data_contains(offset, length)
    }
    func type_list_valid(self, offset: USize): Bool {
        if offset == 0u then { return true; }
        else if offset % 4u != 0u or not self.data_contains(offset, 4u) then { return false; }
        else { };
        let r = ByteReader.region(self.bytes, offset,
            self.data_offset + self.data_size - offset, true);
        let count = r.u4();
        if not r.valid() or count > r.remaining() / 2u then { return false; } else { };
        let i = 0u;
        while i < count do { if r.u2() >= self.types.len then { return false; } else { }; i = i + 1u; };
        r.valid()
    }

    func read_fields(r: ByteReader, output: Dsa[DexEncodedField], limit: USize): Bool {
        let i = 0u; let index = 0u; let good = true;
        while i < output.len and good do {
            let delta = r.uleb128(); let access = r.uleb128();
            if not r.valid() or (i > 0u and delta == 0u)
                or index >= limit or delta >= limit - index then { good = false; }
            else {
                index = index + delta;
                output[i] = DexEncodedField { field_idx = index, access_flags = access };
                i = i + 1u;
            };
        };
        good and i == output.len
    }

    func read_methods(r: ByteReader, output: Dsa[DexEncodedMethod], limit: USize,
                      file: DexFile): Bool {
        let i = 0u; let index = 0u; let good = true;
        while i < output.len and good do {
            let delta = r.uleb128(); let access = r.uleb128(); let code = r.uleb128();
            if not r.valid() or (i > 0u and delta == 0u)
                or index >= limit or delta >= limit - index
                or (code != 0u and (code % 4u != 0u or not file.data_contains(code, 16u))) then {
                good = false;
            } else {
                index = index + delta;
                output[i] = DexEncodedMethod {
                    method_idx = index, access_flags = access, code_offset = code,
                }; i = i + 1u;
            };
        };
        good and i == output.len
    }

    func invalid(bytes: Dsa[UByte]): DexFile {
        DexFile {
            valid = false, checksum_valid = false, checksum = 0u,
            calculated_checksum = 0u, version = Str(""), file_size = 0u,
            header_size = 0u, endian_tag = 0u, map_offset = 0u,
            data_size = 0u, data_offset = 0u,
            strings = Dsa[DexStringId; 0], types = Dsa[DexTypeId; 0],
            protos = Dsa[DexProtoId; 0], fields = Dsa[DexFieldId; 0],
            methods = Dsa[DexMethodId; 0], classes = Dsa[DexClassDef; 0],
            maps = Dsa[DexMapItem; 0], bytes = bytes,
        }
    }
    func invalid_class_data(offset: USize): DexClassData {
        DexClassData {
            valid = false, offset = offset, next_offset = offset,
            static_fields = Dsa[DexEncodedField; 0],
            instance_fields = Dsa[DexEncodedField; 0],
            direct_methods = Dsa[DexEncodedMethod; 0],
            virtual_methods = Dsa[DexEncodedMethod; 0],
        }
    }
    func invalid_encoded_field(): DexEncodedField {
        DexEncodedField { field_idx = 0u, access_flags = 0u }
    }
    func invalid_encoded_method(): DexEncodedMethod {
        DexEncodedMethod { method_idx = 0u, access_flags = 0u, code_offset = 0u }
    }
    func invalid_handler(): DexCatchHandler {
        DexCatchHandler {
            offset = 0u, typed_count = 0u,
            type_indexes = Dsa[USize; 0], addresses = Dsa[USize; 0],
            has_catch_all = false, catch_all_addr = 0u,
        }
    }
    func invalid_code(offset: USize): DexCodeInfo {
        DexCodeInfo {
            valid = false, offset = offset, registers_size = 0u, ins_size = 0u,
            outs_size = 0u, tries_size = 0u, debug_info_offset = 0u,
            insns_size = 0u, instructions_offset = offset, end_offset = offset,
            tries = Dsa[DexTryItem; 0], handlers = Dsa[DexCatchHandler; 0],
        }
    }
}

func dex_version_supported(bytes: Dsa[UByte]): Bool {
    bytes[4] == c"0" and bytes[5] == c"3"
        and (bytes[6] == c"5" or bytes[6] == c"7" or bytes[6] == c"8"
            or bytes[6] == c"9")
        or (bytes[4] == c"0" and bytes[5] == c"4" and bytes[6] == c"0")
}

func dex_table_fits(size: USize, offset: USize, count: USize, width: USize): Bool {
    if count == 0u then { offset == 0u }
    else { offset % 4u == 0u and table_fits(size, offset, count, width) }
}

func dex_optional_section_fits(size: USize, offset: USize, count: USize,
                               width: USize, alignment: USize): Bool {
    if count == 0u then { offset == 0u }
    else { offset % alignment == 0u and table_fits(size, offset, count, width) }
}

func dex_adler32(bytes: Dsa[UByte], start: USize, end: USize): USize {
    if start > end or end > bytes.len then { return 0u; } else { };
    let a = 1u; let b = 0u; let i = start;
    while i < end do {
        a = (a + bytes[i]) % 65521u; b = (b + a) % 65521u; i = i + 1u;
    };
    (b << 16u) | a
}

func dex_version_number(version:Str):USize {
    if version.len != 3u then { return 0u; };
    let bytes = version[..];
    if bytes[0u] != 48ub or bytes[1u] < 48ub or bytes[1u] > 57ub or bytes[2u] < 48ub or bytes[2u] > 57ub then { return 0u; };
    ((bytes[1u] - 48ub) as USize) * 10u + ((bytes[2u] - 48ub) as USize)
};
