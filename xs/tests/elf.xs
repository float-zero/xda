import input from "../xda/stream";
import { ElfFile } from "../xda/obj/elf/parser";
import { ElfDetails } from "../xda/obj/elf/details";

func check(condition: Bool, code: USize) { assert(condition, code as ISize); }

func put_u4_le(bytes: Dsa[UByte], offset: USize, value: USize) {
    bytes[offset] = (value & 0xFFu) as UByte;
    bytes[offset + 1u] = ((value >> 8u) & 0xFFu) as UByte;
    bytes[offset + 2u] = ((value >> 16u) & 0xFFu) as UByte;
    bytes[offset + 3u] = ((value >> 24u) & 0xFFu) as UByte;
}

func copy_bytes(bytes: Dsa[UByte]): Dsa[UByte] {
    let out = Dsa[UByte; bytes.len]; let i = 0u;
    while i < out.len do { out[i] = bytes[i]; i = i + 1u; }; out
}
func set_word(bytes: Dsa[UByte], at: USize, width: USize, value: USize, little: Bool) {
    let i = 0u;
    while i < width do {
        let b = if i < 4u then { ((value >> (i * 8u)) & 255u) as UByte } else { 0ub };
        bytes[at + (if little then { i } else { width - i - 1u })] = b; i = i + 1u;
    };
}
func check_elf_extended(bytes: Dsa[UByte], bits: USize, little: Bool) {
    let full = ElfDetails.parse(bytes);
    assert(full.valid, 220i);
    assert(full.file.sections.len == 20u and full.file.programs.len == 2u, 221i);
    let symbol = full.sections.child(".symtab").children[1];
    assert(symbol.text == Str("foo") and symbol.child("st_shndx").value == 4u, 222i);
    assert(symbol.child("st_value").wide.hi == (if bits == 64u then { 0xFEDCu } else { 0u }), 223i);
    assert(full.sections.child(".rela.text").children[0].child("r_addend").text == Str("-8"), 224i);
    assert(full.sections.child(".dynamic").children[0].text == Str("libsample.so"), 225i);
    assert(full.segments.children[1].children[0].text == Str("libsample.so"), 226i);
    assert(full.sections.child(".note.test").children[0].child("descriptor").length == 3u, 227i);
    assert(full.sections.child(".gnu.hash").child("chains").children.len == 1u, 228i);
    assert(not full.sections.child(".private").known and full.sections.child(".private").length == 6u, 229i);
    assert(not full.sections.child(".debug_test").child("compressed_data").known, 230i);
    let no_sections = copy_bytes(bytes);
    set_word(no_sections, if bits == 64u then { 40u } else { 32u }, bits / 8u, 0u, little);
    set_word(no_sections, if bits == 64u then { 56u } else { 44u }, 2u, 2u, little);
    set_word(no_sections, if bits == 64u then { 62u } else { 50u }, 2u, 0u, little);
    let stripped = ElfDetails.parse(no_sections);
    assert(stripped.valid and stripped.file.sections.len == 0u, 231i);
    assert(stripped.segments.children[1].children[0].text == Str("libsample.so"), 232i);
    let invalid = copy_bytes(bytes);
    let table = full.file.section_header_offset + 3u * full.file.section_header_entry_size;
    set_word(invalid, table + (if bits == 64u then { 56u } else { 36u }), bits / 8u, 0u, little);
    assert(not ElfDetails.parse(invalid).valid, 233i);
    invalid = copy_bytes(bytes);
    set_word(invalid, full.file.sections[8].offset, 4u, 0xFFFFFFFFu, little);
    assert(not ElfDetails.parse(invalid).valid, 234i);
    assert(not ElfDetails.parse(Str(bytes[..15u])).valid, 235i);
}
func test_elf64(bytes:Dsa[UByte]) {
    let elf = ElfFile.parse(bytes);
    check(elf.valid and elf.elf_class == 2u and elf.data_encoding == 1u, 72u);
    check(elf.file_type == 2u and elf.machine == 62u and elf.version == 1u, 73u);
    check(elf.header_size == 64u and elf.program_header_entry_size == 56u
        and elf.programs.len == 1u, 74u);
    check(elf.programs[0].kind == 1u and elf.programs[0].flags == 5u
        and elf.programs[0].offset == 0u and elf.programs[0].align.equals(0u, 0x1000u), 75u);
    check(elf.sections.len == 3u and elf.section_name_index == 2u, 76u);
    check(elf.sections[1].name == Str(".text") and elf.sections[1].kind == 1u
        and elf.sections[1].offset == 128u and elf.sections[1].size.equals(0u, 2u), 77u);
    check(elf.sections[2].name == Str(".shstrtab") and elf.sections[2].kind == 3u, 78u);
    let output = copy_bytes(bytes);
    check(not ElfFile.parse(Str(output[..63u])).valid, 79u);
    # 高地址不需要映射成宿主指针，应原样保存。
    put_u4_le(output, 28u, 0xFEDCBA98u);
    let high_address = ElfFile.parse(Str(output[..bytes.len]));
    check(high_address.valid and high_address.entry.hi == 0xFEDCBA98u, 180u);
    put_u4_le(output, 236u, 8u);
    put_u4_le(output, 268u, 1u);
    let nobits = ElfFile.parse(Str(output[..bytes.len]));
    check(nobits.valid and nobits.sections[1].size.equals(1u, 2u), 186u);
    put_u4_le(output, 236u, 1u);
    put_u4_le(output, 268u, 0u);
    # 高位文件偏移不能截断后误指向文件内的低地址。
    put_u4_le(output, 44u, 1u);
    check(not ElfFile.parse(Str(output[..bytes.len])).valid, 181u);
    output[0] = 0ub;
    check(not ElfFile.parse(Str(output[..bytes.len])).valid, 80u);
}

func test_elf32_big_endian(bytes:Dsa[UByte]) {
    let elf = ElfFile.parse(bytes);
    check(elf.valid and elf.elf_class == 1u and elf.data_encoding == 2u, 92u);
    check(elf.file_type == 1u and elf.machine == 20u, 93u);
    check(elf.programs.len == 0u and elf.sections.len == 3u, 94u);
    check(elf.sections[1].name == Str(".text") and elf.sections[1].offset == 52u
        and elf.sections[1].size.equals(0u, 4u), 95u);
    check(elf.sections[2].name == Str(".shstrtab"), 96u);
}

func main():USize {
    let fixture = input.read_all();
    assert(fixture.used > 16u, 1i);
    let bytes = Str(fixture.data[1u..fixture.used]);
    let id = fixture.data[0u];
    if id == 0ub or id == 1ub then {
        assert(ElfDetails.parse(bytes).valid, 202i);
        if id == 0ub then { test_elf64(bytes); } else { test_elf32_big_endian(bytes); };
    } else {
        assert(id <= 5ub, 2i);
        check_elf_extended(bytes, if id < 4ub then { 32u } else { 64u }, id == 2ub or id == 4ub);
    };
    0u
}
