import { ByteReader } from "../../obj/common/reader";

enum ResourceFormat { Restool, RestoolV2 };
enum ResourceType { Values, Animation, Drawable, Layout, Menu, Mipmap, Raw, Xml, Integer,
    String, StringArray, IntegerArray, Boolean, Dimension, Color, Id, Theme, Plural, Float,
    Media, Profile, Svg, Pattern, Symbol };
union ResourceValue { Scalar(Str), Array(Dsa[Str]) };
enum QualifierKind { Language, Region, Density, Direction, Device, Script, ColorMode, Mcc, Mnc, InputDevice, Unknown };
class ResourceQualifier { kind: QualifierKind, type_id: USize, value: USize };
impl ResourceQualifier {
    func read(r: ByteReader): ResourceQualifier {
        let code = r.u4();
        let kind = match code do {
            0u => { QualifierKind.Language }, 1u => { QualifierKind.Region }, 2u => { QualifierKind.Density },
            3u => { QualifierKind.Direction }, 4u => { QualifierKind.Device }, 5u => { QualifierKind.Script },
            6u => { QualifierKind.ColorMode }, 7u => { QualifierKind.Mcc }, 8u => { QualifierKind.Mnc },
            10u => { QualifierKind.InputDevice }, _ => { QualifierKind.Unknown },
        };
        ResourceQualifier { kind = kind, type_id = code, value = r.u4() }
    }
}
class ResourceConfig { id: USize, qualifiers: Dsa[ResourceQualifier] };
class ResourceVariant { config_id: USize, value: ResourceValue };
class ResourceEntry { id: USize, name: Str, type: ResourceType, variants: Dsa[ResourceVariant] };
class ResourceIndex {
    valid: Bool, format: ResourceFormat, version: Str,
    configs: Dsa[ResourceConfig], entries: Dsa[ResourceEntry],
};

# Open-addressed buckets store one-based entry indices so ID zero is representable.
class ResourceIds { keys: Dsa[USize], indexes: Dsa[USize] };
impl ResourceIds {
    func create(count: USize): ResourceIds {
        let n = count * 2u + 1u;
        ResourceIds { keys = Dsa[USize; n], indexes = Dsa[USize; n] }
    }
    func slot(self, id: USize): USize {
        let p = id % self.keys.len;
        while self.indexes[p] != 0u and self.keys[p] != id do { p = (p + 1u) % self.keys.len; };
        p
    }
    func insert(self, id: USize, index: USize): Bool {
        let p = self.slot(id);
        if self.indexes[p] != 0u then { return false; } else { };
        self.keys[p] = id; self.indexes[p] = index + 1u; true
    }
}
impl ResourceIndex {
    func type_of(r: ByteReader): ResourceType {
        match r.u4() do {
            0u => { ResourceType.Values }, 1u => { ResourceType.Animation }, 2u => { ResourceType.Drawable },
            3u => { ResourceType.Layout }, 4u => { ResourceType.Menu }, 5u => { ResourceType.Mipmap },
            6u => { ResourceType.Raw }, 7u => { ResourceType.Xml }, 8u => { ResourceType.Integer },
            9u => { ResourceType.String }, 10u => { ResourceType.StringArray }, 11u => { ResourceType.IntegerArray },
            12u => { ResourceType.Boolean }, 13u => { ResourceType.Dimension }, 14u => { ResourceType.Color },
            15u => { ResourceType.Id }, 16u => { ResourceType.Theme }, 17u => { ResourceType.Plural },
            18u => { ResourceType.Float }, 19u => { ResourceType.Media }, 20u => { ResourceType.Profile },
            21u => { ResourceType.Svg }, 22u => { ResourceType.Pattern }, 23u => { ResourceType.Symbol },
            _ => { r.fail(); ResourceType.Values },
        }
    }
    func section(r: ByteReader, size: USize): ByteReader {
        let start = r.position();
        r.skip(size);
        let child = ByteReader.region(r.data, start, size, true);
        if not r.valid() then { child.fail(); } else { };
        child
    }
    func string(r: ByteReader, terminated: Bool): Str {
        let n = r.u2();
        if not terminated then { return r.utf8(n); } else { };
        if n == 0u then { r.fail(); return Str(""); } else { };
        let s = r.utf8(n - 1u); if r.u1() != 0u then { r.fail(); } else { }; s
    }
    func value(r: ByteReader, ty: ResourceType, legacy: Bool): ResourceValue {
        let array = match ty do {
            ResourceType.StringArray => { true }, ResourceType.IntegerArray => { true },
            ResourceType.Plural => { true }, ResourceType.Theme => { true }, ResourceType.Pattern => { true },
            _ => { false },
        };
        if not array then { return ResourceValue.Scalar(ResourceIndex.string(r, legacy)); } else { };
        let a = ResourceIndex.section(r, r.u2()); let begin = a.position(); let n = 0u;
        let tail = if legacy then { 1u } else { 0u };
        while a.remaining() > tail do {
            let length = a.u2(); a.skip(length); if a.u1() != 0u then { a.fail(); } else { }; n = n + 1u;
        };
        if legacy and a.u1() != 0u then { a.fail(); } else { };
        let values = Dsa[Str; n];
        if not a.valid() then { r.fail(); return ResourceValue.Array(values); } else { };
        a.seek(begin); let i = 0u;
        while i < n do { values[i] = ResourceIndex.string(a, false); a.skip(1u); i = i + 1u; };
        ResourceValue.Array(values)
    }
    func parse(bytes: Dsa[UByte]): ResourceIndex {
        let out = ResourceIndex { valid = false, format = ResourceFormat.Restool, version = Str(""),
            configs = Dsa[ResourceConfig; 0], entries = Dsa[ResourceEntry; 0] };
        let r = ByteReader.little(bytes);
        let header = ResourceIndex.section(r, 128u); out.version = header.cstring();
        let legacy = out.version.len >= 8u and Str(out.version[..8u]) == Str("Restool ");
        if not legacy then {
            if out.version.len < 10u or Str(out.version[..10u]) != Str("RestoolV2 ") then { return out; } else { };
            out.format = ResourceFormat.RestoolV2;
        } else { };
        if not header.valid() or r.u4() != bytes.len then { return out; } else { };
        let n = r.u4(); let data = if legacy then { 0u } else { r.u4() };
        if not r.valid() or n > r.remaining() / 12u then { return out; } else { };
        let offsets = Dsa[USize; n]; out.configs = Dsa[ResourceConfig; n]; let i = 0u;
        while i < n do {
            if r.utf8(4u) != Str("KEYS") then { return out; } else { };
            let field = r.u4(); let count = r.u4();
            if count > r.remaining() / 8u then { return out; } else { };
            let q = Dsa[ResourceQualifier; count]; let j = 0u;
            while j < count do { q[j] = ResourceQualifier.read(r); j = j + 1u; };
            out.configs[i] = ResourceConfig { id = if legacy then { i } else { field }, qualifiers = q };
            offsets[i] = field; i = i + 1u;
        };
        if not r.valid() then { return out; } else { };
        out.valid = if legacy then { out.legacy(bytes, offsets) } else { out.modern(r, data) };
        out
    }
    func modern(self, r: ByteReader, data: USize): Bool {
        let p = r.position(); if r.utf8(4u) != Str("IDSS") then { return false; } else { };
        let size = r.u4();
        if data < p or size != data - p or size < 16u then { return false; } else { };
        let ids = ResourceIndex.section(r, size - 8u);
        let groups = ids.u4(); let count = ids.u4();
        if r.utf8(4u) != Str("DATA") then { return false; } else { };
        let length = r.u4();
        if data > r.data.len or length < 12u or length > r.data.len - data or r.u4() != count
            or count > ids.remaining() / 12u then { return false; } else { };
        let config_ids = ResourceIds.create(self.configs.len); let ci = 0u;
        while ci < self.configs.len do {
            if not config_ids.insert(self.configs[ci].id, ci) then { return false; } else { }; ci = ci + 1u;
        };
        let resource_ids = ResourceIds.create(count);
        let pool = data + length; self.entries = Dsa[ResourceEntry; count]; let k = 0u; let i = 0u;
        while i < groups do {
            let ty = ResourceIndex.type_of(ids); let size = ids.u4();
            if size < 12u or not ids.valid() then { return false; } else { };
            let g = ResourceIndex.section(ids, size - 8u); let n = g.u4(); let j = 0u;
            while j < n do {
                let id = g.u4(); let offset = g.u4(); let name = g.utf8(g.u4());
                if k >= count or not resource_ids.insert(id, k) or not g.valid() or offset < data + 12u or offset > pool then { return false; } else { };
                let entry = ByteReader.region(r.data, offset, pool - offset, true);
                if entry.u4() != id then { return false; } else { };
                let entry_size = entry.u4(); if entry_size < 12u then { return false; } else { };
                let body = ResourceIndex.section(entry, entry_size - 8u); let m = body.u4();
                if not body.valid() or m > body.remaining() / 8u then { return false; } else { };
                let variants = Dsa[ResourceVariant; m]; let v = 0u;
                while v < m do {
                    let cfg = body.u4(); let pos = body.u4();
                    if config_ids.indexes[config_ids.slot(cfg)] == 0u or pos < pool or pos > r.data.len then { return false; } else { };
                    let val = ByteReader.region(r.data, pos, r.data.len - pos, true);
                    variants[v] = ResourceVariant { config_id = cfg, value = ResourceIndex.value(val, ty, false) };
                    if not val.valid() then { return false; } else { }; v = v + 1u;
                };
                if body.remaining() != 0u then { return false; } else { };
                self.entries[k] = ResourceEntry { id = id, name = name, type = ty, variants = variants };
                k = k + 1u; j = j + 1u;
            };
            if not g.valid() or g.remaining() != 0u then { return false; } else { }; i = i + 1u;
        };
        ids.valid() and ids.remaining() == 0u and k == count
    }
    func legacy(self, bytes: Dsa[UByte], offsets: Dsa[USize]): Bool {
        # V1 stores IDs under each configuration; group variants by resource ID.
        let total = 0u; let i = 0u;
        while i < offsets.len do {
            let r = ByteReader.little(bytes); r.seek(offsets[i]);
            if r.utf8(4u) != Str("IDSS") then { return false; } else { };
            let count = r.u4();
            if not r.valid() or count > r.remaining() / 8u or count > bytes.len / 8u - total then { return false; } else { };
            total = total + count; i = i + 1u;
        };
        let known = ResourceIds.create(total); let entries = Dsa[ResourceEntry; total]; let used = 0u; i = 0u;
        while i < offsets.len do {
            let ids = ByteReader.little(bytes); ids.seek(offsets[i]); ids.skip(4u); let count = ids.u4(); let j = 0u;
            while j < count do {
                let id = ids.u4(); let ptr = ids.u4(); let r = ByteReader.little(bytes); r.seek(ptr);
                let item = ResourceIndex.section(r, r.u4()); let ty = ResourceIndex.type_of(item);
                if not item.valid() or item.u4() != id then { return false; } else { };
                let value = ResourceIndex.value(item, ty, true); let name = ResourceIndex.string(item, true);
                if not item.valid() or item.remaining() != 0u then { return false; } else { };
                let variant = ResourceVariant { config_id = i, value = value };
                let encoded = known.indexes[known.slot(id)];
                let k = if encoded == 0u then { used } else { encoded - 1u };
                if k == used then {
                    known.insert(id, k);
                    let vs = Dsa[ResourceVariant; 1]; vs[0] = variant;
                    entries[k] = ResourceEntry { id = id, type = ty, name = name, variants = vs }; used = used + 1u;
                } else {
                    let old = entries[k].variants;
                    if entries[k].name != name or entries[k].type != ty then { return false; } else { };
                    let vs = Dsa[ResourceVariant; old.len + 1u]; let v = 0u;
                    while v < old.len do { vs[v] = old[v]; v = v + 1u; };
                    vs[old.len] = variant; entries[k].variants = vs;
                };
                j = j + 1u;
            }; i = i + 1u;
        };
        self.entries = Dsa[ResourceEntry; used]; i = 0u;
        while i < used do { self.entries[i] = entries[i]; i = i + 1u; }; true
    }
}
