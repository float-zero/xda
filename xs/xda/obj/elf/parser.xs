import word64_ns from "../../isa/common/word64";
import { Word64 } from "../../isa/common/word64";
import reader_ns from "../common/reader";
import { ByteReader, table_fits } from "../common/reader";

# format/elf — Linux ELF32/ELF64、大小端、程序头、节头与节名表解析器。

class ElfProgramHeader {
    kind: USize,
    flags: USize,
    offset: USize,
    virtual_address: Word64,
    physical_address: Word64,
    file_size: USize,
    memory_size: Word64,
    align: Word64,
};

class ElfSectionHeader {
    name_offset: USize,
    name: Str,
    kind: USize,
    flags: Word64,
    address: Word64,
    offset: USize,
    size: Word64,
    link: USize,
    info: USize,
    address_align: Word64,
    entry_size: Word64,
};

class ElfFile {
    valid: Bool,
    elf_class: USize,       # 1 = ELF32, 2 = ELF64
    data_encoding: USize,   # 1 = little, 2 = big
    os_abi: USize,
    abi_version: USize,
    file_type: USize,
    machine: USize,
    version: USize,
    entry: Word64,
    program_header_offset: USize,
    section_header_offset: USize,
    flags: USize,
    header_size: USize,
    program_header_entry_size: USize,
    program_header_count: USize,
    section_header_entry_size: USize,
    section_header_count: USize,
    section_name_index: USize,
    programs: Dsa[ElfProgramHeader],
    sections: Dsa[ElfSectionHeader],
    bytes: Dsa[UByte],
};

impl ElfFile {
    func invalid(bytes: Dsa[UByte]): ElfFile {
        ElfFile {
            valid = false, elf_class = 0u, data_encoding = 0u,
            os_abi = 0u, abi_version = 0u, file_type = 0u, machine = 0u,
            version = 0u, entry = Word64.zero(), program_header_offset = 0u,
            section_header_offset = 0u, flags = 0u, header_size = 0u,
            program_header_entry_size = 0u, program_header_count = 0u,
            section_header_entry_size = 0u, section_header_count = 0u,
            section_name_index = 0u,
            programs = Dsa[ElfProgramHeader; 0],
            sections = Dsa[ElfSectionHeader; 0], bytes = bytes,
        }
    }

    func parse(bytes: Dsa[UByte]): ElfFile {
        if bytes.len < 16u or bytes[0] != 0x7Fub or bytes[1] != c"E"
            or bytes[2] != c"L" or bytes[3] != c"F" then {
            return ElfFile.invalid(bytes);
        } else { };

        let elf_class: USize = bytes[4];
        let encoding: USize = bytes[5];
        if (elf_class != 1u and elf_class != 2u)
            or (encoding != 1u and encoding != 2u) or bytes[6] != 1ub then {
            return ElfFile.invalid(bytes);
        } else { };

        let little = encoding == 1u;
        let reader = ByteReader.region(bytes, 16u, bytes.len - 16u, little);
        let file_type = reader.u2();
        let machine = reader.u2();
        let version = reader.u4();
        let entry = elf_address(reader, elf_class);
        let phoff = reader.index(elf_address(reader, elf_class));
        let shoff = reader.index(elf_address(reader, elf_class));
        let flags = reader.u4();
        let ehsize = reader.u2();
        let phentsize = reader.u2();
        let phnum = reader.u2();
        let shentsize = reader.u2();
        let shnum = reader.u2();
        let shstrndx = reader.u2();
        let minimum_header = if elf_class == 1u then { 52u } else { 64u };
        let minimum_ph = if elf_class == 1u then { 32u } else { 56u };
        let minimum_sh = if elf_class == 1u then { 40u } else { 64u };

        if not reader.valid() or version != 1u or ehsize < minimum_header or ehsize > bytes.len then {
            return ElfFile.invalid(bytes);
        } else { };
        if (shnum == 0u and shoff != 0u) or phnum == 0xFFFFu or shstrndx == 0xFFFFu then {
            if shoff == 0u or shentsize < minimum_sh or not table_fits(bytes.len, shoff, 1u, shentsize) then {
                return ElfFile.invalid(bytes);
            } else { };
            let ext = ElfFile.parse_section(bytes, shoff, shentsize, elf_class, little);
            if not ext.valid() or ext.section().kind != 0u then { return ElfFile.invalid(bytes); } else { };
            if shnum == 0u then { shnum = reader.index(ext.section().size); } else { };
            if phnum == 0xFFFFu then { phnum = ext.section().info; } else { };
            if shstrndx == 0xFFFFu then { shstrndx = ext.section().link; } else { };
        } else { };
        if not reader.valid() or (shnum == 0u and shstrndx != 0u)
            or (shnum > 0u and shoff == 0u) or (phnum > 0u and phoff == 0u) then {
            return ElfFile.invalid(bytes);
        } else { };
        let result = ElfFile {
            valid = true,
            elf_class = elf_class, data_encoding = encoding,
            os_abi = bytes[7] as USize, abi_version = bytes[8] as USize,
            file_type = file_type, machine = machine, version = version,
            entry = entry, program_header_offset = phoff,
            section_header_offset = shoff, flags = flags, header_size = ehsize,
            program_header_entry_size = phentsize, program_header_count = phnum,
            section_header_entry_size = shentsize, section_header_count = shnum,
            section_name_index = shstrndx,
            programs = Dsa[ElfProgramHeader; 0],
            sections = Dsa[ElfSectionHeader; 0], bytes = bytes,
        };

        if phnum > 0u and (phentsize < minimum_ph
            or not table_fits(bytes.len, phoff, phnum, phentsize)) then {
            result.valid = false;
        } else {
            let programs = Dsa[ElfProgramHeader; phnum];
            let program_i = 0u;
            while program_i < phnum do {
                let program_parse = ElfFile.parse_program(bytes, phoff + program_i * phentsize,
                    phentsize, elf_class, little);
                let program_header = program_parse.header();
                if not program_parse.valid()
                    or not table_fits(bytes.len, program_header.offset,
                        program_header.file_size, 1u) then {
                    result.valid = false;
                } else { };
                programs[program_i] = program_header;
                program_i = program_i + 1u;
            };
            result.programs = programs;
        };

        if shnum > 0u and (shentsize < minimum_sh
            or not table_fits(bytes.len, shoff, shnum, shentsize)) then {
            result.valid = false;
        } else {
            let sections = Dsa[ElfSectionHeader; shnum];
            let section_i = 0u;
            while section_i < shnum do {
                let section_parse = ElfFile.parse_section(bytes, shoff + section_i * shentsize,
                    shentsize, elf_class, little);
                let section_header = section_parse.section();
                if not section_parse.valid() or (section_header.kind != 8u and section_header.kind != 0u
                    and not elf_range_fits(bytes, section_header.offset, section_header.size)) then {
                    result.valid = false;
                } else { };
                sections[section_i] = section_header;
                section_i = section_i + 1u;
            };
            result.sections = sections;
        };

        # 解析节名字符串表。
        if shnum > 0u then {
            if result.sections.len != shnum then {
                result.valid = false;
            } else if shstrndx == 0u then {
                # SHN_UNDEF：文件没有 section-name string table。
            } else if shstrndx >= shnum then {
                result.valid = false;
            } else {
                let names = result.sections[shstrndx];
                if names.kind != 3u or not elf_range_fits(bytes, names.offset, names.size) then {
                    result.valid = false;
                } else {
                    let names_size = reader.index(names.size);
                    let name_i = 0u;
                    while name_i < result.sections.len do {
                        let section = result.sections[name_i];
                        if section.name_offset >= names_size then {
                            result.valid = false;
                        } else {
                            let text = ByteReader.region(bytes,
                                names.offset + section.name_offset,
                                names_size - section.name_offset, false);
                            section.name = text.cstring();
                            if not text.valid() then { result.valid = false; } else { };
                        };
                        name_i = name_i + 1u;
                    };
                };
            };
        } else { };
        result
    }

    func parse_program(bytes: Dsa[UByte], offset: USize, size: USize,
        elf_class: USize, little: Bool): ElfProgramParse {
        let r = ByteReader.region(bytes, offset, size, little);
        let kind = r.u4();
        let flags = if elf_class == 2u then { r.u4() } else { 0u };
        let file_offset = r.index(elf_address(r, elf_class));
        let vaddr = elf_address(r, elf_class);
        let paddr = elf_address(r, elf_class);
        let filesz = r.index(elf_address(r, elf_class));
        let memsz = elf_address(r, elf_class);
        if elf_class == 1u then { flags = r.u4(); } else { };
        let align = elf_address(r, elf_class);
        ElfProgramParse {
            ok = r.valid(), value = ElfProgramHeader {
                kind = kind, flags = flags, offset = file_offset,
                virtual_address = vaddr, physical_address = paddr,
                file_size = filesz, memory_size = memsz, align = align,
            },
        }
    }

    func parse_section(bytes: Dsa[UByte], offset: USize, size: USize,
        elf_class: USize, little: Bool): ElfSectionParse {
        let r = ByteReader.region(bytes, offset, size, little);
        let name_offset = r.u4(); let kind = r.u4();
        let flags = elf_address(r, elf_class);
        let address = elf_address(r, elf_class);
        let file_offset = r.index(elf_address(r, elf_class));
        let data_size = elf_address(r, elf_class);
        let link = r.u4(); let info = r.u4();
        let address_align = elf_address(r, elf_class);
        let entry_size = elf_address(r, elf_class);
        ElfSectionParse {
            ok = r.valid(), value = ElfSectionHeader {
                name_offset = name_offset, name = Str(""), kind = kind,
                flags = flags, address = address, offset = file_offset,
                size = data_size, link = link, info = info,
                address_align = address_align, entry_size = entry_size,
            },
        }
    }
};

# XS 暂无通用 Result[T]，用两个很小的传输类携带解析状态。
class ElfProgramParse { ok: Bool, value: ElfProgramHeader };
impl ElfProgramParse {
    func valid(self): Bool { self.ok }
    func header(self): ElfProgramHeader { self.value }
};

class ElfSectionParse { ok: Bool, value: ElfSectionHeader };
impl ElfSectionParse {
    func valid(self): Bool { self.ok }
    func section(self): ElfSectionHeader { self.value }
};

# NOBITS 的 size 是虚拟内存长度，不能在读取时强制收窄为宿主索引。
func elf_range_fits(bytes: Dsa[UByte], offset: USize, length: Word64): Bool {
    let conversion = ByteReader.little(bytes);
    let size = conversion.index(length);
    conversion.valid() and table_fits(bytes.len, offset, size, 1u)
}

func elf_address(reader: ByteReader, elf_class: USize): Word64 {
    if elf_class == 1u then { Word64.make(0u, reader.u4()) }
    else if elf_class == 2u then { reader.u8() }
    else { reader.fail(); Word64.zero() }
}
