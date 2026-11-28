"""Rebuild xre ELF fixtures in memory and run the XS parser regressions."""
import os
from pathlib import Path
import struct
import subprocess
import zlib


def align(buffer: bytearray, alignment: int) -> None:
    while len(buffer) % alignment:
        buffer.append(0)


def build_elf64_le() -> bytes:
    ident = bytearray(b"\x7fELF" + bytes([2, 1, 1, 0, 0]) + bytes(7))
    ehsize, phentsize, shentsize = 64, 56, 64
    phoff = ehsize
    text_off = 128
    text = b"\x90\xC3"
    shstr = b"\0.text\0.shstrtab\0"
    shstr_off = 144
    shoff = 168
    file_size = shoff + 3 * shentsize
    header = struct.pack(
        "<HHIQQQIHHHHHH", 2, 62, 1, 0x400000 + text_off,
        phoff, shoff, 0, ehsize, phentsize, 1, shentsize, 3, 2,
    )
    program = struct.pack(
        "<IIQQQQQQ", 1, 5, 0, 0x400000, 0x400000,
        file_size, file_size, 0x1000,
    )
    out = ident + header + program
    out += bytes(text_off - len(out)) + text
    out += bytes(shstr_off - len(out)) + shstr
    out += bytes(shoff - len(out))
    out += bytes(shentsize)
    out += struct.pack("<IIQQQQIIQQ", 1, 1, 6, 0x400000 + text_off, text_off, len(text), 0, 0, 16, 0)
    out += struct.pack("<IIQQQQIIQQ", 7, 3, 0, 0, shstr_off, len(shstr), 0, 0, 1, 0)
    assert len(out) == file_size
    return bytes(out)


def build_elf32_be() -> bytes:
    ident = bytearray(b"\x7fELF" + bytes([1, 2, 1, 0, 0]) + bytes(7))
    ehsize, shentsize = 52, 40
    text = b"\x4E\x80\x00\x20"  # ppc blr
    text_off = ehsize
    shstr = b"\0.text\0.shstrtab\0"
    shstr_off = text_off + len(text)
    shoff = 76
    header = struct.pack(
        ">HHIIIIIHHHHHH", 1, 20, 1, 0, 0, shoff, 0,
        ehsize, 32, 0, shentsize, 3, 2,
    )
    out = ident + header + text + shstr
    out += bytes(shoff - len(out))
    out += bytes(shentsize)
    out += struct.pack(">IIIIIIIIII", 1, 1, 6, 0, text_off, len(text), 0, 0, 4, 0)
    out += struct.pack(">IIIIIIIIII", 7, 3, 0, 0, shstr_off, len(shstr), 0, 0, 1, 0)
    return bytes(out)


def elf(bits: int, endian: str) -> bytes:
    pack = lambda fmt, *v: struct.pack(endian + fmt, *v)
    wide = 'Q' if bits == 64 else 'I'
    eh, ph, sh = (64, 56, 64) if bits == 64 else (52, 32, 40)
    base = 0xFEDC00000000 if bits == 64 else 0x10000
    sections: list[dict] = [dict(name='', kind=0, data=b'', align=0)]
    def add(name, kind, data, link=0, info=0, entry=0, flags=0, alignment=4):
        sections.append(dict(name=name, kind=kind, data=data, link=link, info=info,
                             entry=entry, flags=flags, align=alignment))
    add('.shstrtab', 3, b'', alignment=1)                         # 1
    strings = b'\0foo\0libsample.so\0VER_1\0'
    add('.strtab', 3, strings, alignment=1)                      # 2
    sym = bytes(24 if bits == 64 else 16)
    sym += pack('IBBHQQ', 1, 0x12, 0, 0xFFFF, base + 128, 1) if bits == 64 else pack('IIIBBH', 1, base + 128, 1, 0x12, 0, 0xFFFF)
    add('.symtab', 2, sym, link=2, info=1, entry=24 if bits == 64 else 16)  # 3
    add('.text', 1, b'\xC3', flags=6, alignment=1)               # 4
    info = (1 << (32 if bits == 64 else 8)) | 1
    add('.rela.text', 4, pack(wide * 2 + ('q' if bits == 64 else 'i'), 0, info, -8), link=3, info=4, entry=3 * bits // 8)  # 5
    add('.rel.text', 9, pack(wide * 2, 0, info), link=3, info=4, entry=2 * bits // 8)  # 6
    add('.dynamic', 6, bytes(8 * bits // 8), link=2, entry=2 * bits // 8)  # 7
    add('.note.test', 7, pack('III', 4, 3, 1) + b'GNU\0' + b'abc\0')  # 8
    add('.group', 17, pack('III', 1, 4, 5), link=3, info=1, entry=4)  # 9
    add('.symtab_shndx', 18, pack('II', 0, 4), link=3, entry=4)  # 10
    add('.hash', 5, pack('IIIII', 1, 2, 1, 0, 0), link=3, entry=4)  # 11
    add('.init_array', 14, pack(wide, base + 128), entry=bits // 8)  # 12
    add('.gnu.version', 0x6FFFFFFF, pack('HH', 0, 2), link=3, entry=2)  # 13
    add('.gnu.version_d', 0x6FFFFFFD, pack('HHHHIII', 1, 0, 2, 1, 0, 20, 0) + pack('II', 18, 0), link=2, info=1)  # 14
    add('.gnu.version_r', 0x6FFFFFFE, pack('HHIII', 1, 1, 5, 16, 0) + pack('IHHII', 0, 0, 2, 18, 0), link=2, info=1)  # 15
    ch = pack('IIQQ', 1, 0, 16, 1) if bits == 64 else pack('III', 1, 16, 1)
    add('.debug_test', 1, ch + zlib.compress(b'0123456789abcdef'), flags=0x800)  # 16
    add('.private', 0x70000042, b'opaque', alignment=1)          # 17
    add('.gnu.hash', 0x6FFFFFF6, pack('IIII', 1, 1, 1, 5) + pack(wide, 0) + pack('II', 1, 0x12345679), link=3)  # 18
    add('.relr.dyn', 19, pack(wide * 2, base + 128, 3), entry=bits // 8)  # 19
    names = bytearray(b'\0')
    for section in sections[1:]:
        section['name_offset'] = len(names)
        names += section['name'].encode() + b'\0'
    sections[1]['data'] = bytes(names)
    out = bytearray(eh + 2 * ph)
    for section in sections[1:]:
        align(out, section['align'])
        section['offset'] = len(out)
        out += section['data']
    dyn = sections[7]
    entries = [(1, 5), (5, base + sections[2]['offset']), (10, len(strings)), (0, 0)]
    out[dyn['offset']:dyn['offset'] + len(dyn['data'])] = b''.join(pack(wide * 2, *entry) for entry in entries)
    align(out, 8 if bits == 64 else 4)
    shoff = len(out)
    # Extended numbering: section zero supplies all three counts/indexes.
    sections[0].update(offset=0, size=len(sections), link=1, info=2)
    for section in sections:
        values = (section.get('name_offset', 0), section['kind'], section.get('flags', 0), 0,
                  section['offset'], section.get('size', len(section['data'])), section.get('link', 0),
                  section.get('info', 0), section['align'], section.get('entry', 0))
        out += pack('IIQQQQIIQQ' if bits == 64 else 'IIIIIIIIII', *values)
    out[:16] = b'\x7fELF' + bytes([2 if bits == 64 else 1, 1 if endian == '<' else 2, 1, 0, 0]) + bytes(7)
    out[16:eh] = pack('HHIQQQIHHHHHH' if bits == 64 else 'HHIIIIIHHHHHH', 3, 62 if bits == 64 else 3, 1, base, eh, shoff, 0,
                      eh, ph, 0xFFFF, sh, 0, 0xFFFF)
    for i, (kind, offset, length) in enumerate([(1, 0, len(out)), (2, dyn['offset'], len(dyn['data']))]):
        body = pack('IIQQQQQQ', kind, 4, offset, base + offset, base + offset, length, length, 4) if bits == 64 else pack('IIIIIIII', kind, offset, base + offset, base + offset, length, length, 4, 4)
        out[eh + i * ph:eh + (i + 1) * ph] = body
    return bytes(out)


def main():
    directory = Path(__file__).resolve().parent
    root = directory.parents[2]
    xs = os.environ.get("XS_BIN", Path.home() / "projs/xs/target-xda/release/xs")
    fixtures = [("sample.elf", build_elf64_le()), ("sample32be.elf", build_elf32_be())]
    for bits in (32, 64):
        for suffix, endian in (("le", "<"), ("be", ">")):
            fixtures.append((f"full{bits}{suffix}.elf", elf(bits, endian)))
    for index, (name, expected) in enumerate(fixtures):
        data = (directory / name).read_bytes()
        if data != expected:
            raise ValueError(f"{name} differs from the generated ELF fixture")
        subprocess.run([xs, root / "xs/tests/elf.xs"], input=bytes([index]) + data, check=True)
        print(f"{name} passed", flush=True)


if __name__ == "__main__":
    main()
