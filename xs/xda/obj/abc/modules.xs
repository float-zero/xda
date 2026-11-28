import { AbcFile, AbcFieldInfo, AbcFieldValue } from "./parser";
import { AbcDetails } from "./details";
import { ByteReader } from "../common/reader";
import { BinaryNode } from "../common/structure";

const NO_MODULE_INDEX: USize = 0xFFFFFFFFu;

enum AbcModuleBindingKind {
    RegularImport, NamespaceImport, LocalExport, IndirectExport, StarExport,
};

impl AbcModuleBindingKind {
    func name(self): StrView {
        match self do {
            AbcModuleBindingKind.RegularImport => { "REGULAR_IMPORT" },
            AbcModuleBindingKind.NamespaceImport => { "NAMESPACE_IMPORT" },
            AbcModuleBindingKind.LocalExport => { "LOCAL_EXPORT" },
            AbcModuleBindingKind.IndirectExport => { "INDIRECT_EXPORT" },
            AbcModuleBindingKind.StarExport => { "STAR_EXPORT" },
        }
    }

    func width(self): USize {
        match self do {
            AbcModuleBindingKind.RegularImport => { 10u },
            AbcModuleBindingKind.NamespaceImport => { 6u },
            AbcModuleBindingKind.LocalExport => { 8u },
            AbcModuleBindingKind.IndirectExport => { 10u },
            AbcModuleBindingKind.StarExport => { 2u },
        }
    }
};

class AbcModuleBinding {
    kind: AbcModuleBindingKind,
    offset: USize,
    local_name: BinaryNode,
    import_name: BinaryNode,
    export_name: BinaryNode,
    request_index: USize,
    slot: USize,
};

class AbcModuleRecord {
    valid: Bool,
    present: Bool,
    owner: Str,
    offset: USize,
    length: USize,
    requests: Dsa[BinaryNode],
    regular_imports: Dsa[AbcModuleBinding],
    namespace_imports: Dsa[AbcModuleBinding],
    local_exports: Dsa[AbcModuleBinding],
    indirect_exports: Dsa[AbcModuleBinding],
    star_exports: Dsa[AbcModuleBinding],
};

impl AbcModuleRecord {
    func empty(valid: Bool, present: Bool, owner: Str, offset: USize): AbcModuleRecord {
        AbcModuleRecord {
            valid = valid, present = present, owner = owner, offset = offset, length = 0u,
            requests = Dsa[BinaryNode; 0],
            regular_imports = Dsa[AbcModuleBinding; 0],
            namespace_imports = Dsa[AbcModuleBinding; 0],
            local_exports = Dsa[AbcModuleBinding; 0],
            indirect_exports = Dsa[AbcModuleBinding; 0],
            star_exports = Dsa[AbcModuleBinding; 0],
        }
    }

    func from_field(file:AbcFile, owner:Str, field:AbcFieldInfo):AbcModuleRecord {
        let region = file.region_index_for(field.offset);
        if not field.valid or region >= file.indexes.len or field.type_index >= file.indexes[region].class_index_size
            or file.resolve_class(region, field.type_index) != 6u then {
            return AbcModuleRecord.empty(false, true, owner, 0u);
        };
        let module_index = match field.initial_value do {
            AbcFieldValue.Absent => { return AbcModuleRecord.empty(false, true, owner, 0u); },
            AbcFieldValue.Integer(value) => { (value as USize) & NO_MODULE_INDEX },
            AbcFieldValue.Raw(value) => { value },
        };
        if module_index == NO_MODULE_INDEX then { return AbcModuleRecord.empty(true, false, owner, 0u); };
        # ModuleDataExtractor uses the global literal index through version 0.0.0.2.
        if file.version0 == 0u and file.version1 == 0u and file.version2 == 0u and file.version3 <= 2u then {
            if module_index >= file.literal_arrays.len then {
                return AbcModuleRecord.empty(false, true, owner, 0u);
            };
            module_index = file.literal_arrays[module_index];
        };
        AbcModuleRecord.at(file, owner, module_index)
    }

    # ModuleDataAccessor wire order. These are distinct from tagged literal arrays.
    func at(file: AbcFile, owner: Str, offset: USize): AbcModuleRecord {
        let result = AbcModuleRecord.empty(false, true, owner, offset);
        let r = AbcDetails.reader(file, offset);
        if file.is_foreign(offset) then { r.fail(); };
        let literal_count = r.u4();
        let request_count = r.u4();
        if not r.valid() or request_count > r.remaining() / 4u then { return result; };
        result.requests = Dsa[BinaryNode; request_count];
        let i = 0u;
        while i < request_count and r.valid() do {
            result.requests[i] = AbcModuleRecord.read_name(file, r);
            i = i + 1u;
        };
        result.regular_imports = AbcModuleRecord.read_bindings(file, r, AbcModuleBindingKind.RegularImport, request_count);
        result.namespace_imports = AbcModuleRecord.read_bindings(file, r, AbcModuleBindingKind.NamespaceImport, request_count);
        result.local_exports = AbcModuleRecord.read_bindings(file, r, AbcModuleBindingKind.LocalExport, request_count);
        result.indirect_exports = AbcModuleRecord.read_bindings(file, r, AbcModuleBindingKind.IndirectExport, request_count);
        result.star_exports = AbcModuleRecord.read_bindings(file, r, AbcModuleBindingKind.StarExport, request_count);
        result.length = r.position() - offset;
        result.valid = r.valid() and literal_count == 6u + request_count
            + 3u * result.regular_imports.len + 2u * result.namespace_imports.len
            + 2u * result.local_exports.len + 3u * result.indirect_exports.len + result.star_exports.len;
        result
    }

    func read_name(file: AbcFile, r: ByteReader): BinaryNode {
        let name = AbcDetails.string(file, r.u4());
        if not name.valid then { r.fail(); };
        name
    }

    func read_bindings(file: AbcFile, r: ByteReader, kind: AbcModuleBindingKind,
        requests: USize): Dsa[AbcModuleBinding] {
        let count = r.u4();
        if not r.valid() or count > r.remaining() / kind.width() then {
            r.fail(); return Dsa[AbcModuleBinding; 0];
        };
        let out = Dsa[AbcModuleBinding; count];
        let i = 0u;
        let local_slot = 0u;
        while i < count and r.valid() do {
            let absent = BinaryNode.bad("name", 0u);
            let binding = AbcModuleBinding {
                kind = kind, offset = r.position(), local_name = absent, import_name = absent,
                export_name = absent, request_index = NO_MODULE_INDEX, slot = NO_MODULE_INDEX,
            };
            match kind do {
                AbcModuleBindingKind.RegularImport => {
                    binding.local_name = AbcModuleRecord.read_name(file, r);
                    binding.import_name = AbcModuleRecord.read_name(file, r);
                    binding.slot = i;
                },
                AbcModuleBindingKind.NamespaceImport => {
                    binding.local_name = AbcModuleRecord.read_name(file, r);
                },
                AbcModuleBindingKind.LocalExport => {
                    binding.local_name = AbcModuleRecord.read_name(file, r);
                    binding.export_name = AbcModuleRecord.read_name(file, r);
                    # Consecutive aliases of the same local binding share a runtime slot.
                    if i > 0u and out[i - 1u].local_name.text != binding.local_name.text then {
                        local_slot = local_slot + 1u;
                    };
                    binding.slot = local_slot;
                },
                AbcModuleBindingKind.IndirectExport => {
                    binding.export_name = AbcModuleRecord.read_name(file, r);
                    binding.import_name = AbcModuleRecord.read_name(file, r);
                },
                AbcModuleBindingKind.StarExport => { },
            };
            if kind != AbcModuleBindingKind.LocalExport then {
                binding.request_index = r.u2();
                if binding.request_index >= requests then { r.fail(); };
            };
            out[i] = binding;
            i = i + 1u;
        };
        out
    }

    func request_at(self, index: USize): BinaryNode {
        if self.valid and index < self.requests.len then { self.requests[index] }
        else { BinaryNode.bad("module_request", self.offset) }
    }

    # Returns the first export entry for the slot. Aliases remain in local_exports.
    func local_slot(self, index: USize): BinaryNode {
        let i = 0u;
        while self.valid and i < self.local_exports.len do {
            let binding = self.local_exports[i];
            if binding.slot == index then { return binding.local_name; };
            i = i + 1u;
        };
        BinaryNode.bad("local_module_slot", self.offset)
    }

    func external_slot(self, index: USize): BinaryNode {
        if self.valid and index < self.regular_imports.len then { self.regular_imports[index].local_name }
        else { BinaryNode.bad("external_module_slot", self.offset) }
    }
};

# In a merged ABC each application record has one moduleRecordIdx field.
# In an unmerged ABC _ESModuleRecord stores an offset under each module's name.
class AbcModuleTable { valid:Bool, modules:Dsa[AbcModuleRecord] };
impl AbcModuleTable {
    func for_record(file:AbcFile, class_offset:USize):AbcModuleTable {
        let result = AbcModuleTable { valid = false, modules = Dsa[AbcModuleRecord; 0] };
        if not file.valid then { return result; };
        let cls = file.class_info(class_offset);
        if not cls.valid then { return result; };
        if cls.foreign or file.file_type() != 0u then { result.valid = true; return result; };
        let separate = cls.name == Str("L_ESModuleRecord;");
        let r = AbcDetails.reader(file, cls.data_offset);
        AbcFile.class_tags(r);
        if not r.valid() or cls.field_count > r.remaining() / 10u then { return result; };
        let capacity = if separate then { cls.field_count } else { 1u };
        let records = Dsa[AbcModuleRecord; capacity];
        let found = false; let used = 0u; let i = 0u;
        while i < cls.field_count do {
            let field = file.parse_field(r);
            if not field.valid then { return result; };
            if separate or field.name == Str("moduleRecordIdx") then {
                if not separate and found then { return result; };
                found = true;
                let owner = if separate then { field.name } else { cls.name };
                let record = AbcModuleRecord.from_field(file, owner, field);
                if not record.valid then { return result; };
                if record.present then { records[used] = record; used = used + 1u; };
            };
            i = i + 1u;
        };
        let modules = Dsa[AbcModuleRecord; used]; i = 0u;
        while i < used do { modules[i] = records[i]; i = i + 1u; };
        AbcModuleTable { valid = true, modules = modules }
    }
};
