#!/usr/bin/env python3
"""Reproduce the migrated DEX 035 fixture without a source-tree dependency."""
import hashlib
import struct
import zlib
from pathlib import Path
import sys

def align(buffer: bytearray, alignment: int) -> None:
    while len(buffer) % alignment:
        buffer.append(0)


def uleb(value: int) -> bytes:
    out = bytearray()
    while True:
        byte = value & 0x7F
        value >>= 7
        out.append(byte | (0x80 if value else 0))
        if not value:
            return bytes(out)


def dex_string(text: str) -> bytes:
    """ASCII is valid MUTF-8 and is sufficient for the deterministic fixture."""
    raw = text.encode("ascii")
    return uleb(len(text)) + raw + b"\0"


def build_sample_dex() -> bytes:
    """Small, structurally complete DEX 035 with one executable method."""
    strings = ["Lsample/Main;", "Ljava/lang/Object;", "main", "I", "Main.java"]
    header_size = 0x70
    string_ids_off = header_size
    type_ids_off = string_ids_off + len(strings) * 4
    proto_ids_off = type_ids_off + 3 * 4
    method_ids_off = proto_ids_off + 12
    class_defs_off = method_ids_off + 8
    data_off = class_defs_off + 32

    out = bytearray(data_off)
    string_offsets: list[int] = []
    for text in strings:
        string_offsets.append(len(out))
        out += dex_string(text)

    class_data_off = len(out)
    # static fields, instance fields, direct methods, virtual methods.
    out += b"\0\0\1\0"
    # method_idx_diff=0, public|static, code_off=260 (ULEB128 0x84 0x02).
    out += b"\0\x09\x84\x02"
    align(out, 4)
    code_off = len(out)
    assert code_off == 260
    insns = (
        b"\x13\x00\x2a\x00"  # const/16 v0, #42
        b"\x12\x11"            # const/4 v1, #1
        b"\x90\x00\x00\x01"  # add-int v0, v0, v1
        b"\x0f\x00"            # return v0
    )
    out += struct.pack("<HHHHII", 2, 0, 0, 1, 0, len(insns) // 2) + insns
    # try_item covers code units [0, 5); its catch-all handler starts at return v0.
    # handler_off=1 skips the encoded_catch_handler_list size ULEB128.
    out += struct.pack("<IHH", 0, 5, 1) + b"\x01\x00\x05"
    align(out, 4)

    map_off = len(out)
    map_items = [
        (0x0000, 1, 0),
        (0x0001, len(strings), string_ids_off),
        (0x0002, 3, type_ids_off),
        (0x0003, 1, proto_ids_off),
        (0x0005, 1, method_ids_off),
        (0x0006, 1, class_defs_off),
        (0x2002, len(strings), string_offsets[0]),
        (0x2000, 1, class_data_off),
        (0x2001, 1, code_off),
        (0x1000, 1, map_off),
    ]
    out += struct.pack("<I", len(map_items))
    for kind, size, offset in map_items:
        out += struct.pack("<HHII", kind, 0, size, offset)

    file_size = len(out)
    data_size = file_size - data_off
    out[0:8] = b"dex\n035\0"
    struct.pack_into(
        "<20I", out, 32,
        file_size, header_size, 0x12345678,
        0, 0, map_off,
        len(strings), string_ids_off,
        3, type_ids_off,
        1, proto_ids_off,
        0, 0,
        1, method_ids_off,
        1, class_defs_off,
        data_size, data_off,
    )
    for index, offset in enumerate(string_offsets):
        struct.pack_into("<I", out, string_ids_off + index * 4, offset)
    struct.pack_into("<III", out, type_ids_off, 0, 1, 3)
    struct.pack_into("<III", out, proto_ids_off, 3, 2, 0)
    struct.pack_into("<HHI", out, method_ids_off, 0, 0, 2)
    struct.pack_into(
        "<8I", out, class_defs_off,
        0, 0x0001, 1, 0, 4, 0, class_data_off, 0,
    )
    out[12:32] = hashlib.sha1(out[32:]).digest()
    struct.pack_into("<I", out, 8, zlib.adler32(out[12:]) & 0xFFFFFFFF)
    assert len(out) == 424
    return bytes(out)



if __name__ == "__main__":
    Path(sys.argv[1]).write_bytes(build_sample_dex())
