import elf_ns from "./parser";
import reader_ns from "../common/reader";
import structure_ns from "../common/structure";
import word64_ns from "../../isa/common/word64";
import { ElfFile } from "./parser";
import { ByteReader, table_fits } from "../common/reader";
import { BinaryNode } from "../common/structure";
import { Word64 } from "../../isa/common/word64";

class ElfDetails { valid: Bool, file: ElfFile, sections: BinaryNode, segments: BinaryNode };
impl ElfDetails {
    func parse(bytes: Dsa[UByte]): ElfDetails {
        let file = ElfFile.parse(bytes);
        let sections = BinaryNode.group("sections", 0u, file.sections.len);
        let segments = BinaryNode.group("segments", 0u, file.programs.len);
        let good = file.valid; let i = 0u;
        while good and i < file.sections.len do {
            sections.children[i] = ElfDetails.section(file, i);
            if not sections.children[i].valid then { sections.valid = false; } else { };
            i = i + 1u;
        }; i = 0u;
        while good and i < file.programs.len do {
            let p = file.programs[i];
            let r = ByteReader.region(bytes, p.offset, p.file_size, file.data_encoding == 1u);
            let n = BinaryNode.leaf("segment", p.offset);
            if p.kind == 2u then { n = ElfDetails.dynamic(file, r, file.elf_class * 8u, file.sections.len); }
            else if p.kind == 3u then {
                n.text = r.cstring();
                if r.remaining() != 0u then { r.fail(); } else { }; n = n.finish(r);
            } else if p.kind == 4u then { n = ElfDetails.notes(r); }
            else { n = BinaryNode.bytes(r, "raw", r.remaining()); n.known = p.kind == 0u or p.kind == 1u or p.kind == 6u or p.kind == 7u; };
            if p.kind == 1u and p.memory_size.less(Word64.from_size(p.file_size)) then { n.valid = false; } else { };
            segments.children[i] = n;
            if not n.valid then { segments.valid = false; } else { };
            i = i + 1u;
        };
        ElfDetails { valid = good and sections.valid and segments.valid, file = file, sections = sections, segments = segments }
    }
    func reader(file: ElfFile, index: USize): ByteReader {
        let conversion = ByteReader.little(file.bytes);
        if index >= file.sections.len then { conversion.fail(); return conversion; } else { };
        let s = file.sections[index]; let size = conversion.index(s.size);
        let r = ByteReader.region(file.bytes, s.offset, size, file.data_encoding == 1u);
        if not conversion.valid() or s.kind == 8u then { r.fail(); } else { }; r
    }
    func string(file: ElfFile, section: USize, offset: USize): BinaryNode {
        let n = BinaryNode.leaf("string", offset);
        if section >= file.sections.len then { n.valid = false; return n; } else { };
        if file.sections[section].kind != 3u then { n.valid = false; return n; } else { };
        let r = ElfDetails.reader(file, section);
        if offset >= r.remaining() then { n.valid = false; return n; } else { };
        r.skip(offset); n.offset = r.position(); n.text = r.cstring(); n.finish(r)
    }
    func section(file: ElfFile, index: USize): BinaryNode {
        let s = file.sections[index];
        if s.kind == 0u or s.kind == 8u then {
            let n = BinaryNode.leaf(s.name, s.offset); n.wide = s.size; return n;
        } else { };
        let r = ElfDetails.reader(file, index);
        let stride = r.index(s.entry_size);
        if not r.valid() then { return BinaryNode.bad(s.name, s.offset); } else { };
        let n = BinaryNode.leaf(s.name, s.offset);
        if (s.flags.lo & 0x800u) != 0u then {
            n = ElfDetails.compressed(file, r);
        } else if s.kind == 2u or s.kind == 11u then { n = ElfDetails.symbols(file, index, r, stride); }
        else if s.kind == 4u or s.kind == 9u then { n = ElfDetails.relocations(file, index, r, stride); }
        else if s.kind == 6u then { n = ElfDetails.dynamic(file, r, stride, s.link); }
        else if s.kind == 7u then { n = ElfDetails.notes(r); }
        else if s.kind == 17u or s.kind == 18u or s.kind == 19u or s.kind == 14u or s.kind == 15u or s.kind == 16u then {
            let width = if s.kind == 17u or s.kind == 18u then { 4u } else { file.elf_class * 4u };
            n = ElfDetails.words(r, width);
            if s.kind == 17u and (s.link >= file.sections.len or n.children.len == 0u) then { n.valid = false; } else { };
        } else if s.kind == 5u then { n = ElfDetails.hash(r); }
        else if s.kind == 0x6FFFFFF6u then { n = ElfDetails.gnu_hash(file, r); }
        else if s.kind == 0x6FFFFFFFu then { n = ElfDetails.words(r, 2u); }
        else if s.kind == 0x6FFFFFFDu or s.kind == 0x6FFFFFFEu then { n = ElfDetails.versions(r, s.kind == 0x6FFFFFFDu); }
        else {
            n = BinaryNode.bytes(r, s.name, r.remaining());
            n.known = s.kind == 1u or s.kind == 3u;
            if s.kind == 3u and n.length > 0u then {
                if file.bytes[s.offset] != 0ub or file.bytes[s.offset + n.length - 1u] != 0ub then { n.valid = false; } else { };
            } else { };
        };
        n.name = s.name; n.offset = s.offset; n.length = r.position() - s.offset; n
    }
    func table(r: ByteReader, name: StrView, stride: USize, minimum: USize): BinaryNode {
        if not r.valid() or stride < minimum or stride == 0u or r.remaining() % stride != 0u then {
            r.fail(); BinaryNode.bad(name, r.position())
        } else { BinaryNode.group(name, r.position(), r.remaining() / stride) }
    }
    func words(r: ByteReader, width: USize): BinaryNode {
        let n = ElfDetails.table(r, "words", width, width); let i = 0u;
        while i < n.children.len and r.valid() do {
            n.children[i] = BinaryNode.number(r, "value", width); i = i + 1u;
        }; n.finish(r)
    }
    func symbols(file: ElfFile, index: USize, r: ByteReader, stride: USize): BinaryNode {
        let n = ElfDetails.table(r, "symbols", stride, if file.elf_class == 1u then { 16u } else { 24u });
        let linked = file.sections[index].link; let i = 0u;
        while i < n.children.len and r.valid() do {
            let start = r.position(); let item = BinaryNode.group("symbol", start, 7u);
            item.children[0] = BinaryNode.number(r, "st_name", 4u);
            if file.elf_class == 1u then {
                item.children[1] = BinaryNode.number(r, "st_value", 4u);
                item.children[2] = BinaryNode.number(r, "st_size", 4u);
            } else { };
            item.children[3] = BinaryNode.number(r, "st_info", 1u);
            item.children[4] = BinaryNode.number(r, "st_other", 1u);
            item.children[5] = BinaryNode.number(r, "st_shndx", 2u);
            if file.elf_class == 2u then {
                item.children[1] = BinaryNode.number(r, "st_value", 8u);
                item.children[2] = BinaryNode.number(r, "st_size", 8u);
            } else { };
            let name = ElfDetails.string(file, linked, item.children[0].value); item.children[6] = name; item.text = name.text;
            let shndx = item.children[5].value;
            if shndx == 0xFFFFu then {
                let j = 0u; let found = false;
                while j < file.sections.len do {
                    if file.sections[j].kind == 18u and file.sections[j].link == index then {
                        let ext = ElfDetails.reader(file, j);
                        if i >= ext.remaining() / 4u then { r.fail(); }
                        else { ext.skip(i * 4u); shndx = ext.u4(); item.children[5].value = shndx; found = true; };
                    } else { }; j = j + 1u;
                };
                if not found or shndx >= file.sections.len then { r.fail(); } else { };
            } else if shndx != 0u and shndx < 0xFF00u and shndx >= file.sections.len then { r.fail(); } else { };
            r.seek(start + stride); n.children[i] = item.finish(r); i = i + 1u;
        }; n.finish(r)
    }
    func relocations(file: ElfFile, index: USize, r: ByteReader, stride: USize): BinaryNode {
        let s = file.sections[index]; let rela = s.kind == 4u; let width = file.elf_class * 4u;
        let n = ElfDetails.table(r, "relocations", stride, width * (if rela then { 3u } else { 2u }));
        if s.link >= file.sections.len or s.info >= file.sections.len then { r.fail(); }
        else if file.sections[s.link].kind != 2u and file.sections[s.link].kind != 11u then { r.fail(); } else { };
        let symbols = if r.valid() then { ElfDetails.reader(file, s.link) } else { r };
        let symbol_stride = if r.valid() then { symbols.index(file.sections[s.link].entry_size) } else { 0u };
        if symbol_stride == 0u then { r.fail(); } else { };
        let i = 0u;
        while i < n.children.len and r.valid() do {
            let start = r.position(); let item = BinaryNode.group("relocation", start, if rela then { 3u } else { 2u });
            item.children[0] = BinaryNode.number(r, "r_offset", width);
            item.children[1] = BinaryNode.number(r, "r_info", width);
            let info = item.children[1].wide;
            let symbol = if width == 8u then { info.hi } else { info.lo >> 8u };
            item.value = symbol;
            if symbol >= symbols.remaining() / symbol_stride then { r.fail(); } else { };
            if rela then { item.children[2] = BinaryNode.number(r, "r_addend", width); item.children[2].text = item.children[2].wide.signed_text(width * 8u); } else { };
            r.seek(start + stride); n.children[i] = item.finish(r); i = i + 1u;
        }; n.finish(r)
    }
    func dynamic(file: ElfFile, r: ByteReader, stride: USize, strings: USize): BinaryNode {
        let width = file.elf_class * 4u; let n = ElfDetails.table(r, "dynamic", stride, width * 2u);
        let i = 0u; let terminated = false;
        while i < n.children.len and r.valid() do {
            let start = r.position(); let e = BinaryNode.group("dynamic_entry", start, 2u);
            e.children[0] = BinaryNode.number(r, "d_tag", width);
            e.children[1] = BinaryNode.number(r, "d_value", width);
            let tag = e.children[0].wide;
            if not terminated and tag.equals(0u, 0u) then { terminated = true; }
            else if not terminated and tag.hi == 0u and (tag.lo == 1u or tag.lo == 14u or tag.lo == 15u or tag.lo == 29u) and strings < file.sections.len then {
                let value = r.index(e.children[1].wide);
                let name = ElfDetails.string(file, strings, value); e.text = name.text;
                if not name.valid then { r.fail(); } else { };
            } else { };
            r.seek(start + stride); n.children[i] = e.finish(r); i = i + 1u;
        };
        if not terminated then { r.fail(); } else { };
        # PT_DYNAMIC also works without section headers: find DT_STRTAB through
        # the PT_LOAD virtual-address mapping, never through a host pointer.
        if strings >= file.sections.len and r.valid() then {
            let address = Word64.zero(); let size = 0u; let have_address = false; i = 0u;
            while i < n.children.len do {
                let e = n.children[i]; let tag = e.children[0].wide;
                if tag.equals(0u, 0u) then { i = n.children.len; }
                else {
                    if tag.equals(0u, 5u) then { address = e.children[1].wide; have_address = true; }
                    else if tag.equals(0u, 10u) then { size = r.index(e.children[1].wide); } else { };
                    i = i + 1u;
                };
            }; i = 0u;
            while i < n.children.len and r.valid() do {
                let e = n.children[i]; let tag = e.children[0].wide;
                if tag.equals(0u, 0u) then { i = n.children.len; }
                else {
                    if tag.hi == 0u and (tag.lo == 1u or tag.lo == 14u or tag.lo == 15u or tag.lo == 29u) then {
                        let sr = ElfDetails.virtual_reader(file, address, size);
                        let at = sr.index(e.children[1].wide);
                        if not have_address or at >= sr.remaining() then { r.fail(); }
                        else {
                            sr.skip(at); e.text = sr.cstring();
                            if not sr.valid() then { r.fail(); } else { };
                        };
                    } else { }; i = i + 1u;
                };
            };
        } else { }; n.finish(r)
    }
    func virtual_reader(file: ElfFile, address: Word64, length: USize): ByteReader {
        let check = ByteReader.little(file.bytes); let i = 0u;
        while i < file.programs.len do {
            let p = file.programs[i];
            if p.kind == 1u and not address.less(p.virtual_address) then {
                let delta = address.minus(p.virtual_address);
                # Reject a high delta before converting it on 32-bit hosts.
                let conversion = ByteReader.little(file.bytes); let offset = conversion.index(delta);
                if conversion.valid() and offset <= p.file_size and length <= p.file_size - offset then {
                    return ByteReader.region(file.bytes, p.offset + offset, length, file.data_encoding == 1u);
                } else { };
            } else { }; i = i + 1u;
        }; check.fail(); check
    }
    func notes(r: ByteReader): BinaryNode {
        let scan = ByteReader.region(r.data, r.position(), r.remaining(), r.little_endian);
        let count = 0u;
        while scan.valid() and scan.remaining() > 0u do {
            let namesz = scan.u4(); let descsz = scan.u4(); scan.u4();
            scan.skip(namesz); scan.skip((4u - namesz % 4u) % 4u);
            scan.skip(descsz); scan.skip((4u - descsz % 4u) % 4u); count = count + 1u;
        };
        if not scan.valid() then { r.fail(); return BinaryNode.bad("notes", r.position()); } else { };
        let n = BinaryNode.group("notes", r.position(), count); let i = 0u;
        while i < count and r.valid() do {
            let e = BinaryNode.group("note", r.position(), 3u); let namesz = r.u4(); let descsz = r.u4();
            e.children[0] = BinaryNode.number(r, "type", 4u);
            e.children[1] = BinaryNode.bytes(r, "name", namesz);
            if namesz > 0u then {
                let text = ByteReader.region(r.data, e.children[1].offset, namesz, false);
                e.text = text.cstring();
            } else { };
            r.skip((4u - namesz % 4u) % 4u);
            e.children[2] = BinaryNode.bytes(r, "descriptor", descsz); r.skip((4u - descsz % 4u) % 4u);
            n.children[i] = e.finish(r); i = i + 1u;
        }; n.finish(r)
    }
    func compressed(file: ElfFile, r: ByteReader): BinaryNode {
        let n = BinaryNode.group("compressed", r.position(), 4u);
        n.children[0] = BinaryNode.number(r, "ch_type", 4u);
        if file.elf_class == 2u then { if r.u4() != 0u then { r.fail(); } else { }; } else { };
        n.children[1] = BinaryNode.number(r, "ch_size", file.elf_class * 4u);
        n.children[2] = BinaryNode.number(r, "ch_addralign", file.elf_class * 4u);
        n.children[3] = BinaryNode.bytes(r, "compressed_data", r.remaining());
        n.children[3].known = false; n.finish(r)
    }
    func hash(r: ByteReader): BinaryNode {
        let n = BinaryNode.group("hash", r.position(), 2u); let buckets = r.u4(); let chains = r.u4();
        if buckets > r.remaining() / 4u or chains > r.remaining() / 4u - buckets then {
            r.fail(); return n.finish(r);
        } else { };
        let b = ByteReader.region(r.data, r.position(), buckets * 4u, r.little_endian); r.skip(buckets * 4u);
        n.children[0] = ElfDetails.words(b, 4u);
        let c = ByteReader.region(r.data, r.position(), chains * 4u, r.little_endian); r.skip(chains * 4u);
        n.children[1] = ElfDetails.words(c, 4u);
        if r.remaining() != 0u then { r.fail(); } else { }; n.finish(r)
    }
    func gnu_hash(file: ElfFile, r: ByteReader): BinaryNode {
        let n = BinaryNode.group("gnu_hash", r.position(), 7u);
        n.children[0] = BinaryNode.number(r, "nbuckets", 4u);
        n.children[1] = BinaryNode.number(r, "symoffset", 4u);
        n.children[2] = BinaryNode.number(r, "bloom_size", 4u);
        n.children[3] = BinaryNode.number(r, "bloom_shift", 4u);
        let bloom = n.children[2].value; let buckets = n.children[0].value; let width = file.elf_class * 4u;
        if not r.valid() or bloom == 0u or (bloom & (bloom - 1u)) != 0u or bloom > r.remaining() / width then {
            r.fail(); return n.finish(r);
        } else { };
        let br = ByteReader.region(r.data, r.position(), bloom * width, r.little_endian); r.skip(bloom * width);
        n.children[4] = ElfDetails.words(br, width); n.children[4].name = Str("bloom");
        if buckets > r.remaining() / 4u then { r.fail(); return n.finish(r); } else { };
        let buckets_r = ByteReader.region(r.data, r.position(), buckets * 4u, r.little_endian); r.skip(buckets * 4u);
        n.children[5] = ElfDetails.words(buckets_r, 4u); n.children[5].name = Str("buckets");
        n.children[6] = ElfDetails.words(r, 4u); n.children[6].name = Str("chains");
        let i = 0u;
        while i < n.children[5].children.len and r.valid() do {
            let symbol = n.children[5].children[i].value;
            if symbol != 0u then {
                if symbol < n.children[1].value then { r.fail(); }
                else {
                    let chain = symbol - n.children[1].value; let ended = false;
                    while chain < n.children[6].children.len and not ended do {
                        ended = (n.children[6].children[chain].value & 1u) != 0u; chain = chain + 1u;
                    };
                    if not ended then { r.fail(); } else { };
                };
            } else { }; i = i + 1u;
        }; n.finish(r)
    }
    # Version records are linked by offsets, not by their fixed header size.
    func versions(r: ByteReader, definitions: Bool): BinaryNode {
        let start = r.position(); let end = r.limit; let scan = start; let count = 0u; let done = false;
        let header = if definitions then { 20u } else { 16u };
        while not done and r.valid() do {
            if scan > end or header > end - scan then { r.fail(); }
            else {
                let sr = ByteReader.region(r.data, scan, end - scan, r.little_endian);
                sr.skip(header - 4u); let next = sr.u4(); count = count + 1u;
                if next == 0u then { done = true; }
                else if next < header or next > end - scan then { r.fail(); }
                else { scan = scan + next; };
            };
        };
        if not r.valid() then { return BinaryNode.bad("versions", start); } else { };
        let n = BinaryNode.group("versions", start, count); let i = 0u; scan = start;
        while i < count and r.valid() do {
            r.seek(scan); let fields = if definitions then { 8u } else { 6u };
            let e = BinaryNode.group("version", scan, fields);
            e.children[0] = BinaryNode.number(r, "version", 2u);
            e.children[1] = BinaryNode.number(r, if definitions then { "flags" } else { "count" }, 2u);
            let k = 2u;
            if definitions then {
                e.children[2] = BinaryNode.number(r, "index", 2u);
                e.children[3] = BinaryNode.number(r, "count", 2u); k = 4u;
            } else { };
            e.children[k] = BinaryNode.number(r, if definitions then { "hash" } else { "file" }, 4u);
            e.children[k + 1u] = BinaryNode.number(r, "aux", 4u);
            e.children[k + 2u] = BinaryNode.number(r, "next", 4u);
            let aux_count = e.children[if definitions then { 3u } else { 1u }].value;
            let aux_offset = e.children[k + 1u].value;
            let aux_width = if definitions then { 8u } else { 16u };
            if aux_offset > end - scan or aux_count > (end - scan) / aux_width then { r.fail(); }
            else {
                let aux = BinaryNode.group("auxiliary", scan + aux_offset, aux_count); let j = 0u; let at = scan + aux_offset;
                while j < aux_count and r.valid() do {
                    let ar = ByteReader.region(r.data, at, if at <= end then { end - at } else { 0u }, r.little_endian);
                    let a = BinaryNode.group("aux", at, if definitions then { 2u } else { 5u });
                    let f = 0u;
                    while f < a.children.len do {
                        a.children[f] = BinaryNode.number(ar, "value", if not definitions and (f == 1u or f == 2u) then { 2u } else { 4u }); f = f + 1u;
                    };
                    let next = a.children[a.children.len - 1u].value;
                    if not ar.valid() or (j + 1u < aux_count and (next < aux_width or next > end - at))
                        or (j + 1u == aux_count and next != 0u) then { r.fail(); } else { };
                    aux.children[j] = a.finish(ar); j = j + 1u;
                    if j < aux_count and r.valid() then { at = at + next; } else { };
                }; e.children[fields - 1u] = aux;
            };
            let next = e.children[k + 2u].value; n.children[i] = e.finish(r); i = i + 1u;
            if i < count then { scan = scan + next; } else { };
        };
        r.seek(end); n.finish(r)
    }
};
