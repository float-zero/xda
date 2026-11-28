import abc_ns from "./parser";
import reader_ns from "../common/reader";
import structure_ns from "../common/structure";
import mutf8_ns from "../common/mutf8";
import { AbcFile } from "./parser";
import { ByteReader } from "../common/reader";
import { BinaryNode } from "../common/structure";
import { Mutf8 } from "../common/mutf8";

# Referenced entities remain offsets in the tree; accessors below decode them
# on demand. This avoids expanding recursive annotation/class graphs forever.
class AbcDetails { valid: Bool, file: AbcFile, classes: BinaryNode, literals: BinaryNode };
impl AbcDetails {
    func parse(bytes: Dsa[UByte]): AbcDetails {
        let file = AbcFile.parse(bytes);
        let classes = BinaryNode.group("classes", 0u, file.classes.len);
        let literals = BinaryNode.group("literal_arrays", 0u, file.literal_arrays.len);
        let good = file.valid; let i = 0u;
        while good and i < classes.children.len do {
            classes.children[i] = AbcDetails.class_entity(file, file.classes[i]);
            if not classes.children[i].valid then { classes.valid = false; } else { };
            i = i + 1u;
        }; i = 0u;
        while good and i < literals.children.len do {
            literals.children[i] = AbcDetails.literal_array(file, file.literal_arrays[i]);
            if not literals.children[i].valid then { literals.valid = false; } else { };
            i = i + 1u;
        };
        AbcDetails { valid = good and classes.valid and literals.valid, file = file, classes = classes, literals = literals }
    }
    func reader(file: AbcFile, offset: USize): ByteReader {
        let good = file.valid and offset >= 60u and offset < file.bytes.len;
        let length = if good then {
            if file.is_foreign(offset) then { file.foreign_size - (offset - file.foreign_offset) }
            else { file.bytes.len - offset }
        } else { 0u };
        let r = ByteReader.region(file.bytes, offset, length, true);
        if not good then { r.fail(); } else { }; r
    }
    func leb(r: ByteReader, name: StrView): BinaryNode {
        let n = BinaryNode.leaf(name, r.position()); n.value = r.uleb128(); n.finish(r)
    }
    func list(r: ByteReader, name: StrView, count: USize, width: USize): BinaryNode {
        if not r.valid() or width == 0u or count > r.remaining() / width then {
            r.fail(); BinaryNode.bad(name, r.position())
        } else { BinaryNode.group(name, r.position(), count) }
    }
    func string(file: AbcFile, offset: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); let n = BinaryNode.leaf("string", offset);
        let packed = r.uleb128(); let raw = r.cstring(); let decoded = Mutf8.decode(raw);
        n.value = packed >> 1u; n.text = decoded.text;
        if not decoded.valid or decoded.units != n.value or ((packed & 1u) != 0u and not decoded.ascii) then { r.fail(); } else { };
        n.finish(r)
    }
    func class_entity(file: AbcFile, offset: USize): BinaryNode {
        let name = AbcDetails.string(file, offset); let r = AbcDetails.reader(file, offset);
        let n = BinaryNode.group("class", offset, if file.is_foreign(offset) then { 1u } else { 6u });
        n.children[0] = name; n.text = name.text;
        if not name.valid then { r.fail(); return n.finish(r); } else { };
        r.skip(name.length);
        if file.is_foreign(offset) then { return n.finish(r); } else { };
        n.children[1] = BinaryNode.number(r, "super_class_offset", 4u);
        n.children[2] = AbcDetails.leb(r, "access_flags");
        let fields = r.uleb128(); let methods = r.uleb128();
        n.children[3] = AbcDetails.tags(file, r, 0u);
        let fs = AbcDetails.list(r, "fields", fields, 10u); let i = 0u;
        while i < fs.children.len and r.valid() do {
            fs.children[i] = AbcDetails.member(file, r, false); i = i + 1u;
        }; n.children[4] = fs.finish(r);
        let ms = AbcDetails.list(r, "methods", methods, 10u); i = 0u;
        while i < ms.children.len and r.valid() do {
            ms.children[i] = AbcDetails.member(file, r, true); i = i + 1u;
        }; n.children[5] = ms.finish(r); n.finish(r)
    }
    func member(file: AbcFile, r: ByteReader, method: Bool): BinaryNode {
        let foreign = file.is_foreign(r.position());
        let n = BinaryNode.group(if method then { "method" } else { "field" }, r.position(), 5u);
        n.children[0] = BinaryNode.number(r, "class_index", 2u);
        n.children[1] = BinaryNode.number(r, if method then { "proto_index" } else { "type_index" }, 2u);
        n.children[2] = BinaryNode.number(r, "name_offset", 4u);
        let name = AbcDetails.string(file, n.children[2].value); n.text = name.text;
        if not name.valid then { r.fail(); } else { };
        if method or not foreign then { n.children[3] = AbcDetails.leb(r, "access_flags"); } else { };
        if not foreign then { n.children[4] = AbcDetails.tags(file, r, if method then { 2u } else { 1u }); } else { };
        let region = file.region_index_for(n.offset);
        let declaring = file.resolve_class(region, n.children[0].value);
        if declaring < 60u or declaring >= file.file_size then { r.fail(); } else { };
        if method then {
            # Dynamic ABC uses 0xffff when no prototype is stored.
            if n.children[1].value != 0xFFFFu then {
                let prototype = file.resolve_proto(region, n.children[1].value);
                let decoded = AbcDetails.proto(file, prototype); n.append(decoded);
            } else { };
        } else {
            let ty = file.resolve_class(region, n.children[1].value);
            if region >= file.indexes.len or n.children[1].value >= file.indexes[region].class_index_size
                or (ty > 12u and (ty < 60u or ty >= file.file_size)) then { r.fail(); } else { };
            let i = 0u;
            while i < n.children[4].children.len do {
                let tag = n.children[4].children[i];
                if tag.value == 2u and (ty == 8u or ty == 9u or ty == 10u) then {
                    tag.append(AbcDetails.value(file, tag.children[0].value, 8u));
                    if not tag.valid then { r.fail(); } else { };
                } else { }; i = i + 1u;
            };
        };
        n.finish(r)
    }
    func skip_tag(r: ByteReader, owner: USize, tag: USize) {
        if owner == 0u and tag == 1u then {
            let count = r.uleb128();
            if count > r.remaining() / 2u then { r.fail(); } else { r.skip(count * 2u); };
        } else if owner == 1u and tag == 1u then { r.sleb128(); }
        else if owner != 1u and tag == 2u then { r.u1(); }
        else { r.u4(); };
    }
    func tags(file: AbcFile, r: ByteReader, owner: USize): BinaryNode {
        let scan = ByteReader.region(r.data, r.position(), r.remaining(), true);
        let count = 0u; let last = 0u; let done = false;
        let maximum = if owner == 0u then { 7u } else if owner == 1u then { 6u } else { 9u };
        while scan.valid() and not done do {
            let tag = scan.u1();
            if tag == 0u then { done = true; }
            else if tag > maximum or tag < last then { scan.fail(); }
            else {
                let singleton = tag <= 2u or (owner == 0u and tag == 7u)
                    or (owner == 2u and (tag == 4u or tag == 5u or tag == 7u));
                if (singleton and tag == last) or (owner == 1u and tag == 2u and last == 1u) then { scan.fail(); } else { };
                AbcDetails.skip_tag(scan, owner, tag); count = count + 1u; last = tag;
            };
        };
        if not scan.valid() or not done then { r.fail(); return BinaryNode.bad("tags", r.position()); } else { };
        let n = BinaryNode.group("tags", r.position(), count); let i = 0u;
        while i < count and r.valid() do {
            let e = BinaryNode.group("tag", r.position(), 1u); let tag = r.u1(); e.value = tag;
            if owner == 0u and tag == 1u then {
                let list = AbcDetails.list(r, "interfaces", r.uleb128(), 2u); let j = 0u;
                while j < list.children.len and r.valid() do {
                    list.children[j] = BinaryNode.number(r, "class_index", 2u); j = j + 1u;
                }; e.children[0] = list.finish(r);
            } else if owner == 1u and tag == 1u then {
                let value = BinaryNode.leaf("int_value", r.position()); value.wide = r.leb(32u, true);
                value.text = value.wide.signed_text(64u); e.children[0] = value.finish(r);
            } else if owner != 1u and tag == 2u then { e.children[0] = BinaryNode.number(r, "source_language", 1u); }
            else {
                e.children[0] = BinaryNode.number(r, "value_or_offset", 4u);
                if not (owner == 1u and tag == 2u) and (e.children[0].value < 60u or e.children[0].value >= file.file_size) then { r.fail(); } else { };
                if r.valid() then {
                    let at = e.children[0].value;
                    if owner == 0u and tag == 7u then { e.append(AbcDetails.string(file, at)); }
                    else if owner == 2u and tag == 1u then { e.append(AbcDetails.code(file, at)); }
                    else if owner == 2u and tag == 5u then {
                        let debug = AbcDetails.debug_info(file, at);
                        if debug.valid then { debug.append(AbcDetails.line_program(file, debug)); } else { };
                        e.append(debug);
                    } else if owner == 2u and (tag == 4u or tag == 7u) then { e.append(AbcDetails.parameter_annotations(file, at)); }
                    else if tag >= 3u then { e.append(AbcDetails.annotation(file, at)); } else { };
                } else { };
            };
            n.children[i] = e.finish(r); i = i + 1u;
        };
        if r.u1() != 0u then { r.fail(); } else { }; n.finish(r)
    }
    func proto(file: AbcFile, offset: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); let scan = AbcDetails.reader(file, offset);
        let count = 0u; let references = 0u; let done = false;
        if offset % 2u != 0u then { r.fail(); return BinaryNode.bad("proto", offset); } else { };
        while scan.valid() and not done do {
            let word = scan.u2(); let i = 0u;
            while i < 4u and not done do {
                let tag = (word >> (i * 4u)) & 15u;
                if tag == 0u then {
                    done = true;
                    if (word >> (i * 4u)) != 0u then { scan.fail(); } else { };
                } else {
                    if tag == 15u or (count > 0u and tag == 1u) then { scan.fail(); } else { };
                    if tag == 13u then { references = references + 1u; } else { };
                    count = count + 1u;
                }; i = i + 1u;
            };
        };
        if not scan.valid() or count == 0u or references > scan.remaining() / 2u then { r.fail(); return BinaryNode.bad("proto", offset); } else { };
        let n = BinaryNode.group("proto", offset, 2u); let types = BinaryNode.group("types", offset, count);
        let i = 0u; let word = 0u;
        while i < count do {
            if i % 4u == 0u then { word = r.u2(); } else { };
            types.children[i].name = Str("type"); types.children[i].value = (word >> ((i % 4u) * 4u)) & 15u; i = i + 1u;
        };
        r.seek(scan.position()); n.children[0] = types;
        let refs = AbcDetails.list(r, "reference_types", references, 2u); i = 0u;
        while i < refs.children.len do { refs.children[i] = BinaryNode.number(r, "class_index", 2u); i = i + 1u; };
        n.children[1] = refs.finish(r); n.finish(r)
    }
    func annotation(file: AbcFile, offset: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); let n = BinaryNode.group("annotation", offset, 2u);
        n.children[0] = BinaryNode.number(r, "class_index", 2u);
        let count = r.u2(); let pairs = AbcDetails.list(r, "elements", count, 9u); let i = 0u;
        while i < pairs.children.len and r.valid() do {
            let e = BinaryNode.group("element", r.position(), 3u);
            e.children[0] = BinaryNode.number(r, "name_offset", 4u);
            e.children[1] = BinaryNode.number(r, "value_or_offset", 4u);
            let name = AbcDetails.string(file, e.children[0].value); e.text = name.text;
            if not name.valid then { r.fail(); } else { };
            e.length = 8u; pairs.children[i] = e; i = i + 1u;
        }; i = 0u;
        while i < pairs.children.len and r.valid() do {
            let e = pairs.children[i]; e.children[2] = BinaryNode.number(r, "type", 1u);
            let tag = e.children[2].value;
            let legal = (tag >= 49u and tag <= 57u) or (tag >= 65u and tag <= 72u)
                or (tag >= 74u and tag <= 90u) or tag == 64u or tag == 42u;
            if not legal or (tag == 42u and e.children[1].value != 0u) then { r.fail(); } else { };
            e.valid = r.valid();
            if e.valid then { e.append(AbcDetails.annotation_value(file, e.children[1], tag)); } else { };
            i = i + 1u;
        }; n.children[1] = pairs.finish(r); n.finish(r)
    }
    func annotation_value(file: AbcFile, raw: BinaryNode, tag: USize): BinaryNode {
        if tag == 56u or tag == 57u or tag == 66u then {
            return AbcDetails.value(file, raw.value, 8u);
        } else { };
        if tag == 67u then { return AbcDetails.string(file, raw.value); } else { };
        if tag == 74u then { return AbcDetails.method_handle(file, raw.value); } else { };
        if (tag >= 75u and tag <= 90u) or tag == 64u then {
            let width = if tag <= 77u and tag >= 75u then { 1u }
                else if tag == 78u or tag == 79u then { 2u }
                else if tag == 82u or tag == 83u or tag == 85u then { 8u } else { 4u };
            return AbcDetails.value_array(file, raw.value, width);
        } else { };
        let n = BinaryNode.leaf("decoded_value", raw.offset); n.value = raw.value; n.wide = raw.wide; n.length = raw.length;
        if tag == 72u then {
            # Generic array element type is supplied by its annotation type.
            n.known = false;
            if raw.value < 60u or raw.value >= file.file_size then { n.valid = false; } else { };
        } else if tag >= 68u and tag <= 71u then {
            n.name = Str("entity_reference");
            if raw.value < 60u or raw.value >= file.file_size then { n.valid = false; } else { };
        } else if tag == 49u and raw.value > 1u then { n.valid = false; } else { };
        n
    }
    func parameter_annotations(file: AbcFile, offset: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); let n = AbcDetails.list(r, "parameters", r.u4(), 4u); let i = 0u;
        while i < n.children.len and r.valid() do {
            let entries = AbcDetails.list(r, "annotations", r.u4(), 4u); let j = 0u;
            while j < entries.children.len and r.valid() do {
                entries.children[j] = BinaryNode.number(r, "annotation_offset", 4u);
                if entries.children[j].value < 60u or entries.children[j].value >= file.file_size then { r.fail(); } else { };
                if r.valid() then { entries.children[j].append(AbcDetails.annotation(file, entries.children[j].value)); } else { };
                j = j + 1u;
            }; n.children[i] = entries.finish(r); i = i + 1u;
        }; n.finish(r)
    }
    func method_handle(file: AbcFile, offset: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); let n = BinaryNode.group("method_handle", offset, 2u);
        n.children[0] = BinaryNode.number(r, "type", 1u); n.children[1] = AbcDetails.leb(r, "offset");
        if n.children[0].value > 8u or n.children[1].value < 60u or n.children[1].value >= file.file_size then { r.fail(); } else { }; n.finish(r)
    }
    func code(file: AbcFile, offset: USize): BinaryNode {
        let code = file.parse_code(offset);
        if not code.valid then { return BinaryNode.bad("code", offset); } else { };
        let r = AbcDetails.reader(file, offset); let n = BinaryNode.group("code", offset, 6u);
        n.children[0] = AbcDetails.leb(r, "num_vregs"); n.children[1] = AbcDetails.leb(r, "num_args");
        n.children[2] = AbcDetails.leb(r, "code_size"); n.children[3] = AbcDetails.leb(r, "tries_size");
        n.children[4] = BinaryNode.bytes(r, "instructions", code.code_size);
        let tries = BinaryNode.group("tries", r.position(), code.tries.len); let i = 0u;
        while i < tries.children.len and r.valid() do {
            let t = BinaryNode.group("try", r.position(), 3u);
            t.children[0] = AbcDetails.leb(r, "start_pc"); t.children[1] = AbcDetails.leb(r, "length");
            let handlers = AbcDetails.list(r, "catches", r.uleb128(), 3u); let j = 0u;
            while j < handlers.children.len and r.valid() do {
                let h = BinaryNode.group("catch", r.position(), 3u);
                h.children[0] = AbcDetails.leb(r, "type_index"); h.children[1] = AbcDetails.leb(r, "handler_pc");
                h.children[2] = AbcDetails.leb(r, "code_size"); handlers.children[j] = h.finish(r); j = j + 1u;
            }; t.children[2] = handlers.finish(r); tries.children[i] = t.finish(r); i = i + 1u;
        }; n.children[5] = tries.finish(r); n.finish(r)
    }
    # Primitive Value / typed ArrayValue access. The caller supplies the wire
    # width from the field/annotation type; references remain file offsets.
    func value(file: AbcFile, offset: USize, width: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); BinaryNode.number(r, "value", width)
    }
    func value_array(file: AbcFile, offset: USize, width: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset);
        if width != 1u and width != 2u and width != 4u and width != 8u then { r.fail(); return BinaryNode.bad("array", offset); } else { };
        let n = AbcDetails.list(r, "array", r.uleb128(), width); let i = 0u;
        while i < n.children.len and r.valid() do {
            n.children[i] = BinaryNode.number(r, "value", width); i = i + 1u;
        }; n.finish(r)
    }
    func literal_width(tag: USize): USize {
        if tag == 0u or tag == 1u or tag == 8u or tag == 25u or tag == 255u then { 1u }
        else if tag == 9u then { 2u }
        else if tag == 4u then { 8u }
        else if tag == 2u or tag == 3u or (tag >= 5u and tag <= 7u) or (tag >= 22u and tag <= 28u) then { 4u }
        else { 0u }
    }
    func array_width(tag: USize): USize {
        if tag >= 10u and tag <= 12u then { 1u }
        else if tag == 13u or tag == 14u then { 2u }
        else if tag == 15u or tag == 16u or tag == 19u or tag == 21u then { 4u }
        else if tag == 17u or tag == 18u or tag == 20u then { 8u }
        else { 0u }
    }
    func literal_array(file: AbcFile, offset: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); let slots = r.u4();
        if slots % 2u != 0u then { r.fail(); } else { };
        let n = AbcDetails.list(r, "literal_array", slots / 2u, 2u); let i = 0u;
        while i < n.children.len and r.valid() do {
            let e = BinaryNode.group("literal", r.position(), 1u); let tag = r.u1(); e.value = tag;
            let width = AbcDetails.literal_width(tag); let array_width = AbcDetails.array_width(tag);
            if width > 0u then {
                e.children[0] = BinaryNode.number(r, "value", width);
                if tag == 5u then {
                    let name = AbcDetails.string(file, e.children[0].value); e.text = name.text;
                    if not name.valid then { r.fail(); } else { };
                } else { };
                if tag == 1u and e.children[0].value > 1u then { r.fail(); } else { };
            } else if array_width > 0u then {
                let items = AbcDetails.list(r, "array", r.u4(), array_width); let j = 0u;
                while j < items.children.len and r.valid() do {
                    items.children[j] = BinaryNode.number(r, "value", array_width); j = j + 1u;
                }; e.children[0] = items.finish(r);
                if n.children.len != 1u then { r.fail(); } else { };
            } else { r.fail(); e.known = false; };
            n.children[i] = e.finish(r); i = i + 1u;
        }; n.finish(r)
    }
    func debug_info(file: AbcFile, offset: USize): BinaryNode {
        let r = AbcDetails.reader(file, offset); let n = BinaryNode.group("debug_info", offset, 4u);
        n.children[0] = AbcDetails.leb(r, "line_start");
        let names = AbcDetails.list(r, "parameters", r.uleb128(), 1u); let i = 0u;
        while i < names.children.len and r.valid() do {
            names.children[i] = AbcDetails.leb(r, "name_offset");
            if names.children[i].value != 0u then {
                let name = AbcDetails.string(file, names.children[i].value); names.children[i].text = name.text;
                if not name.valid then { r.fail(); } else { };
            } else { }; i = i + 1u;
        }; n.children[1] = names.finish(r);
        let size = r.uleb128(); n.children[2] = BinaryNode.bytes(r, "constant_pool", size);
        n.children[3] = AbcDetails.leb(r, "line_number_program_index");
        if n.children[3].value >= file.line_programs.len then { r.fail(); } else { }; n.finish(r)
    }
    # Decode debug opcodes and their operands from both streams. Signed line
    # deltas are retained separately, so malformed arithmetic cannot overflow.
    func line_program(file: AbcFile, debug: BinaryNode): BinaryNode {
        let index = debug.child("line_number_program_index").value;
        if not debug.valid or index >= file.line_programs.len then { return BinaryNode.bad("line_program", debug.offset); } else { };
        let source = AbcDetails.reader(file, file.line_programs[index]);
        let scan = AbcDetails.reader(file, source.position()); let count = 0u; let done = false;
        while scan.valid() and not done do {
            let op = scan.u1(); count = count + 1u;
            if op == 0u then { done = true; }
            else if op >= 3u and op <= 6u then { scan.sleb128(); } else { };
        };
        if not scan.valid() then { return BinaryNode.bad("line_program", source.position()); } else { };
        let cp = debug.child("constant_pool"); let constants = ByteReader.region(file.bytes, cp.offset, cp.length, true);
        let n = BinaryNode.group("line_program", source.position(), count); let i = 0u;
        while i < count and source.valid() and constants.valid() do {
            let op = source.u1(); let nargs = if op == 3u then { 3u } else if op == 4u then { 4u }
                else if op == 1u or op == 2u or op == 5u or op == 6u or (op >= 9u and op <= 11u) then { 1u } else { 0u };
            let e = BinaryNode.group("opcode", source.position() - 1u, nargs); e.value = op; let j = 0u;
            if op >= 3u and op <= 6u then {
                let reg = BinaryNode.leaf("register", source.position()); reg.wide = source.leb(32u, true);
                reg.text = reg.wide.signed_text(64u); e.children[0] = reg.finish(source); j = 1u;
            } else { };
            while j < nargs and constants.valid() do {
                let arg = BinaryNode.leaf("constant", constants.position());
                if op == 2u then { arg.wide = constants.leb(32u, true); arg.text = arg.wide.signed_text(64u); }
                else { arg.value = constants.uleb128(); };
                e.children[j] = arg.finish(constants); j = j + 1u;
            };
            n.children[i] = e.finish(source); i = i + 1u;
        };
        if not constants.valid() or constants.remaining() != 0u then { source.fail(); } else { }; n.finish(source)
    }
};
