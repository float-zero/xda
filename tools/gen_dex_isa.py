#!/usr/bin/env python3
# DEX opcode and format data transcribed from Android Dalvik bytecode and instruction formats.
from pathlib import Path
import argparse
DEX_FORMATS = {
    "10x": (1, 1), "12x": (2, 1), "11n": (3, 1), "11x": (4, 1),
    "10t": (5, 1), "20t": (6, 2), "22x": (7, 2), "21t": (8, 2),
    "21s": (9, 2), "21h": (10, 2), "21c": (11, 2), "23x": (12, 2),
    "22b": (13, 2), "22t": (14, 2), "22s": (15, 2), "22c": (16, 2),
    "30t": (17, 3), "32x": (18, 3), "31i": (19, 3), "31t": (20, 3),
    "31c": (21, 3), "35c": (22, 3), "3rc": (23, 3), "45cc": (24, 4),
    "4rcc": (25, 4), "51l": (26, 5),
}


def dex_opcode_entries() -> dict[int, tuple[str, str, int]]:
    """Standard DEX opcodes from the Android Dalvik bytecode reference."""
    values: dict[int, tuple[str, str, int]] = {}

    def add(opcode: int, name: str, fmt: str, ref: int = 0) -> None:
        assert opcode not in values
        values[opcode] = (name, fmt, ref)

    base = [
        (0x00, "nop", "10x"), (0x01, "move", "12x"),
        (0x02, "move/from16", "22x"), (0x03, "move/16", "32x"),
        (0x04, "move-wide", "12x"), (0x05, "move-wide/from16", "22x"),
        (0x06, "move-wide/16", "32x"), (0x07, "move-object", "12x"),
        (0x08, "move-object/from16", "22x"), (0x09, "move-object/16", "32x"),
        (0x0A, "move-result", "11x"), (0x0B, "move-result-wide", "11x"),
        (0x0C, "move-result-object", "11x"), (0x0D, "move-exception", "11x"),
        (0x0E, "return-void", "10x"), (0x0F, "return", "11x"),
        (0x10, "return-wide", "11x"), (0x11, "return-object", "11x"),
        (0x12, "const/4", "11n"), (0x13, "const/16", "21s"),
        (0x14, "const", "31i"), (0x15, "const/high16", "21h"),
        (0x16, "const-wide/16", "21s"), (0x17, "const-wide/32", "31i"),
        (0x18, "const-wide", "51l"), (0x19, "const-wide/high16", "21h"),
        (0x1A, "const-string", "21c", 1), (0x1B, "const-string/jumbo", "31c", 1),
        (0x1C, "const-class", "21c", 2), (0x1D, "monitor-enter", "11x"),
        (0x1E, "monitor-exit", "11x"), (0x1F, "check-cast", "21c", 2),
        (0x20, "instance-of", "22c", 2), (0x21, "array-length", "12x"),
        (0x22, "new-instance", "21c", 2), (0x23, "new-array", "22c", 2),
        (0x24, "filled-new-array", "35c", 2), (0x25, "filled-new-array/range", "3rc", 2),
        (0x26, "fill-array-data", "31t"), (0x27, "throw", "11x"),
        (0x28, "goto", "10t"), (0x29, "goto/16", "20t"),
        (0x2A, "goto/32", "30t"), (0x2B, "packed-switch", "31t"),
        (0x2C, "sparse-switch", "31t"),
    ]
    for entry in base:
        add(*entry)
    for opcode, name in enumerate(
        ["cmpl-float", "cmpg-float", "cmpl-double", "cmpg-double", "cmp-long"], 0x2D
    ):
        add(opcode, name, "23x")
    for opcode, name in enumerate(["if-eq", "if-ne", "if-lt", "if-ge", "if-gt", "if-le"], 0x32):
        add(opcode, name, "22t")
    for opcode, name in enumerate(["if-eqz", "if-nez", "if-ltz", "if-gez", "if-gtz", "if-lez"], 0x38):
        add(opcode, name, "21t")
    array_ops = [
        "aget", "aget-wide", "aget-object", "aget-boolean", "aget-byte", "aget-char", "aget-short",
        "aput", "aput-wide", "aput-object", "aput-boolean", "aput-byte", "aput-char", "aput-short",
    ]
    for opcode, name in enumerate(array_ops, 0x44): add(opcode, name, "23x")
    instance_ops = [
        "iget", "iget-wide", "iget-object", "iget-boolean", "iget-byte", "iget-char", "iget-short",
        "iput", "iput-wide", "iput-object", "iput-boolean", "iput-byte", "iput-char", "iput-short",
    ]
    for opcode, name in enumerate(instance_ops, 0x52): add(opcode, name, "22c", 3)
    static_ops = [
        "sget", "sget-wide", "sget-object", "sget-boolean", "sget-byte", "sget-char", "sget-short",
        "sput", "sput-wide", "sput-object", "sput-boolean", "sput-byte", "sput-char", "sput-short",
    ]
    for opcode, name in enumerate(static_ops, 0x60): add(opcode, name, "21c", 3)
    invokes = ["invoke-virtual", "invoke-super", "invoke-direct", "invoke-static", "invoke-interface"]
    for opcode, name in enumerate(invokes, 0x6E): add(opcode, name, "35c", 4)
    for opcode, name in enumerate(invokes, 0x74): add(opcode, name + "/range", "3rc", 4)
    unary = [
        "neg-int", "not-int", "neg-long", "not-long", "neg-float", "neg-double",
        "int-to-long", "int-to-float", "int-to-double", "long-to-int", "long-to-float",
        "long-to-double", "float-to-int", "float-to-long", "float-to-double", "double-to-int",
        "double-to-long", "double-to-float", "int-to-byte", "int-to-char", "int-to-short",
    ]
    for opcode, name in enumerate(unary, 0x7B): add(opcode, name, "12x")
    int_ops = ["add", "sub", "mul", "div", "rem", "and", "or", "xor", "shl", "shr", "ushr"]
    long_ops = int_ops
    float_ops = ["add", "sub", "mul", "div", "rem"]
    binary = ([name + "-int" for name in int_ops]
              + [name + "-long" for name in long_ops]
              + [name + "-float" for name in float_ops]
              + [name + "-double" for name in float_ops])
    for opcode, name in enumerate(binary, 0x90): add(opcode, name, "23x")
    for opcode, name in enumerate(binary, 0xB0): add(opcode, name + "/2addr", "12x")
    for opcode, name in enumerate(
        ["add-int/lit16", "rsub-int", "mul-int/lit16", "div-int/lit16", "rem-int/lit16",
         "and-int/lit16", "or-int/lit16", "xor-int/lit16"], 0xD0
    ):
        add(opcode, name, "22s")
    for opcode, name in enumerate(
        ["add-int/lit8", "rsub-int/lit8", "mul-int/lit8", "div-int/lit8", "rem-int/lit8",
         "and-int/lit8", "or-int/lit8", "xor-int/lit8", "shl-int/lit8", "shr-int/lit8",
         "ushr-int/lit8"], 0xD8
    ):
        add(opcode, name, "22b")
    add(0xFA, "invoke-polymorphic", "45cc", 4)
    add(0xFB, "invoke-polymorphic/range", "4rcc", 4)
    add(0xFC, "invoke-custom", "35c", 6)
    add(0xFD, "invoke-custom/range", "3rc", 6)
    add(0xFE, "const-method-handle", "21c", 7)
    add(0xFF, "const-method-type", "21c", 5)
    return values


def render_dex() -> str:
    entries = dex_opcode_entries()
    out = [
        "# Generated by tools/gen_dex_isa.py from the Android Dalvik bytecode reference.",
        "# Do not edit by hand.", "",
        "enum DexFormat { Invalid, " + ", ".join("F" + fmt for fmt in DEX_FORMATS) + " };", "",
        "enum DexBranch { None, NonZero, AllowZero, PackedSwitch, SparseSwitch, ArrayData };", "",
        "enum DexReference { None, StringId, TypeId, FieldId, MethodId, ProtoId, CallSiteId, MethodHandleId };", "",
        "class DexOpcodeInfo {",
        "    valid: Bool, mnemonic: Str, format: DexFormat, size: USize, ref_kind: DexReference, branch: DexBranch, literal_high: USize, raw_literal32: Bool,",
        "};", "",
        "func dex_opcode_invalid(): DexOpcodeInfo {",
        "    DexOpcodeInfo { valid = false, mnemonic = Str(\"invalid\"), format = DexFormat.Invalid,",
        "        size = 0u, ref_kind = DexReference.None, branch = DexBranch.None, literal_high = 0u, raw_literal32 = false }", "};", "",
        "func dex_opcode_info(opcode: USize): DexOpcodeInfo {",
    ]
    for high in sorted({opcode >> 4 for opcode in entries}):
        out.append(f"    if opcode >> 4u == 0x{high:X}u then {{ return dex_opcode_{high:X}(opcode); }} else {{ }};")
    out += ["    dex_opcode_invalid()", "};", ""]
    branch_formats = {"10t", "20t", "21t", "22t", "30t", "31t"}
    for high in sorted({opcode >> 4 for opcode in entries}):
        out.append(f"func dex_opcode_{high:X}(opcode: USize): DexOpcodeInfo {{")
        for opcode, (name, fmt, ref) in sorted(entries.items()):
            if opcode >> 4 != high:
                continue
            fmt_id, size = DEX_FORMATS[fmt]
            branch = {0x26: "ArrayData", 0x2A: "AllowZero", 0x2B: "PackedSwitch", 0x2C: "SparseSwitch"}.get(
                opcode, "NonZero" if fmt in branch_formats else "None")
            reference = ("None", "StringId", "TypeId", "FieldId", "MethodId", "ProtoId", "CallSiteId", "MethodHandleId")[ref]
            high_bits = {0x15: 16, 0x19: 48}.get(opcode, 0)
            raw32 = str(opcode in {0x14, 0x15}).lower()
            out.append(
                f'    if opcode == 0x{opcode:02X}u then {{ return DexOpcodeInfo '
                f'{{ valid = true, mnemonic = Str("{name}"), format = DexFormat.F{fmt}, size = {size}u, '
                f'ref_kind = DexReference.{reference}, branch = DexBranch.{branch}, literal_high = {high_bits}u, raw_literal32 = {raw32} }}; }} else {{ }};'
            )
        out += ["    dex_opcode_invalid()", "};", ""]
    assert len({name for name, _, _ in entries.values()}) == len(entries)
    buckets: dict[int, list[tuple[int, str]]] = {}
    for opcode, (name, _, _) in sorted(entries.items()):
        key = 0
        for byte in name.encode("ascii"):
            key = (key * 33 + byte) & 63
        buckets.setdefault(key, []).append((opcode, name))
    out += [
        "func dex_opcode_by_name(name: StrView): USize {",
        "    let key = 0u;",
        "    let i = 0u;",
        "    while i < name.len do {",
        "        key = (key * 33u + name[i] as USize) & 63u;",
        "        i = i + 1u;",
        "    };",
        "    match key do {",
    ]
    for key, rows in sorted(buckets.items()):
        out.append(f"        {key}u => {{")
        for opcode, name in rows:
            out.append(f'            if name == "{name}"[..] then {{ return 0x{opcode:02X}u; }};')
        out.extend(["            256u", "        },"])
    out += ["        _ => { 256u },", "    }", "};", ""]
    out += [
        "func dex_version_allows(opcode:USize, version:USize):Bool {",
        "    if version != 35u and version != 37u and version != 38u and version != 39u and version != 40u then { return false; };",
        "    if opcode >= 254u then { version >= 39u } else { opcode < 250u or version >= 38u }",
        "};", "",
    ]
    return "\n".join(out)


def write_or_check(path: Path, content: str, check: bool) -> bool:
    encoded = content.encode("utf-8")
    if path.exists() and path.read_bytes() == encoded:
        return False
    if check:
        print(f"stale: {path}")
    else:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(encoded)
    return True


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("output", nargs="?", type=Path, default=Path(__file__).resolve().parents[1]
                        / "xs/xda/isa/dalvik/isa.xs")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    raise SystemExit(int(write_or_check(args.output, render_dex(), args.check) and args.check))
