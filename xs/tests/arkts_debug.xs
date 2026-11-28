import { AbcFile, abc_adler32 } from "../xda/obj/abc/parser";
import { AbcDebugInfo, AbcDebugString, AbcSourceEventKind } from "../xda/obj/abc/debug";

func u4(bytes: Dsa[UByte], at: USize, value: USize) {
    let i = 0u;
    while i < 4u do {
        bytes[at + i] = ((value >> (8u * i)) & 255u) as UByte;
        i = i + 1u;
    };
}

func copy(bytes: Dsa[UByte], at: USize, value: StrView) {
    let i = 0u;
    while i < value.len do { bytes[at + i] = value[i]; i = i + 1u; };
}

func ascii(bytes: Dsa[UByte], at: USize, value: StrView) {
    bytes[at] = (2u * value.len + 1u) as UByte;
    copy(bytes, at + 1u, value);
}

func fixture(): Dsa[UByte] {
    let bytes = Dsa[UByte; 213];
    copy(bytes, 0u, "PANDA"[..]); bytes[12u] = 24ub;
    u4(bytes, 28u, 1u); u4(bytes, 32u, 60u);
    u4(bytes, 36u, 1u); u4(bytes, 40u, 64u);
    u4(bytes, 60u, 130u); u4(bytes, 64u, 196u);
    ascii(bytes, 68u, "base.ts"[..]);
    ascii(bytes, 77u, "next.ts"[..]);
    ascii(bytes, 86u, "let x"[..]);
    ascii(bytes, 93u, "arg"[..]);
    ascii(bytes, 98u, "x"[..]);
    ascii(bytes, 101u, "LBox;"[..]);
    ascii(bytes, 108u, "LBox<TT;>;"[..]);

    # Code header: two vregs, two args, six one-byte returnundefined, no tries.
    bytes[120u] = 2ub; bytes[121u] = 2ub; bytes[122u] = 6ub;
    let i = 124u; while i < 130u do { bytes[i] = 0x65ub; i = i + 1u; };

    # Class and method tags associate the inherited source, code, and debug offsets.
    ascii(bytes, 130u, "LTest;"[..]);
    bytes[142u] = 1ub; bytes[144u] = 1ub;
    bytes[145u] = 7ub; u4(bytes, 146u, 68u);
    u4(bytes, 155u, 93u); bytes[159u] = 1ub;
    bytes[160u] = 1ub; u4(bytes, 161u, 120u);
    bytes[165u] = 5ub; u4(bytes, 166u, 171u);

    # Debug header: initial line -1 as uint32 ULEB, named/anonymous parameters,
    # fifteen constant-pool bytes, followed by line program index zero.
    bytes[171u] = 0xffub; bytes[172u] = 0xffub; bytes[173u] = 0xffub;
    bytes[174u] = 0xffub; bytes[175u] = 0x0fub;
    bytes[176u] = 2ub; bytes[177u] = 93ub; bytes[179u] = 15ub;
    bytes[180u] = 77ub; bytes[181u] = 86ub; bytes[182u] = 2ub;
    bytes[183u] = 98ub; bytes[184u] = 101ub; bytes[185u] = 108ub;
    bytes[186u] = 0x7dub; # ADVANCE_LINE by -3 as SLEB.
    bytes[187u] = 0xffub; bytes[188u] = 0xffub; bytes[189u] = 0xffub;
    bytes[190u] = 0xffub; bytes[191u] = 0x0fub; # First column -1 as uint32 ULEB.
    bytes[192u] = 2ub; # Final ADVANCE_PC.
    bytes[193u] = 8ub; bytes[194u] = 2ub; # Cross zero in line and column.

    # Prologue, source file, source text, advance pc, extended local v1,
    # advance line, special advance (pc +1, line -3), column,
    # advance pc, end local v1, advance line, emit the row, column, epilogue,
    # END_SEQUENCE.
    bytes[196u] = 7ub; bytes[197u] = 9ub; bytes[198u] = 10ub;
    bytes[199u] = 1ub; bytes[200u] = 4ub; bytes[201u] = 1ub;
    bytes[202u] = 2ub; bytes[203u] = 28ub; bytes[204u] = 11ub;
    bytes[205u] = 1ub; bytes[206u] = 5ub; bytes[207u] = 1ub;
    bytes[208u] = 2ub; bytes[209u] = 16ub; bytes[210u] = 11ub; bytes[211u] = 8ub;
    bytes
}

func parse(bytes: Dsa[UByte], size: USize): AbcFile {
    u4(bytes, 16u, size);
    let image = Str(bytes[..size]);
    u4(bytes, 8u, abc_adler32(image, 12u, size));
    AbcFile.parse(Str(bytes[..size]))
}

func debug_info(file: AbcFile): AbcDebugInfo {
    assert(file.valid and file.checksum_valid and file.classes.len == 1u, 1i);
    let body = file.class_body(file.classes[0]);
    assert(body.valid and body.methods.len == 1u and body.methods[0].valid, 2i);
    AbcDebugInfo.for_method(file, body, body.methods[0])
}

func text(ref: AbcDebugString, file: AbcFile, expected: StrView): Bool {
    let value = ref.resolve(file);
    value.valid and value.present and value.text == Str(expected)
}

func main() {
    let bytes = fixture();
    let file = parse(bytes, bytes.len);
    let debug = debug_info(file);
    assert(debug.valid and debug.present, 10i);
    assert(text(debug.source_file, file, "next.ts"[..])
        and text(debug.source_code, file, "let x"[..]), 11i);
    assert(debug.parameters.len == 2u and text(debug.parameters[0], file, "arg"[..]), 12i);
    let anonymous = debug.parameters[1].resolve(file);
    assert(anonymous.valid and not anonymous.present and anonymous.text.len == 0u, 13i);
    assert(debug.lines.len == 3u and debug.lines[0].pc == 0u
        and debug.lines[0].line == -1i and text(debug.lines[0].file, file, "base.ts"[..]), 14i);
    assert(debug.lines[1].pc == 3u and debug.lines[1].line == -7i
        and text(debug.lines[1].file, file, "next.ts"[..]), 15i);
    assert(debug.lines[2].pc == 5u and debug.lines[2].line == 1i
        and text(debug.lines[2].file, file, "next.ts"[..]), 16i);
    assert(debug.columns.len == 2u and debug.columns[0].pc == 3u
        and debug.columns[0].column == -1i and debug.columns[1].pc == 5u
        and debug.columns[1].column == 2i, 26i);
    assert(debug.locals.len == 1u, 17i);
    let local = debug.locals[0];
    assert(local.reg == 1i and local.start_pc == 2u and local.end_pc == 5u, 18i);
    assert(text(local.name, file, "x"[..]) and text(local.type_name, file, "LBox;"[..])
        and text(local.signature, file, "LBox<TT;>;"[..]), 19i);
    assert(debug.source_events.len == 4u, 20i);
    let events = debug.source_events;
    match events[0].kind do { AbcSourceEventKind.PrologueEnd => { }, _ => { assert(false, 21i); }, };
    match events[1].kind do { AbcSourceEventKind.File => { }, _ => { assert(false, 22i); }, };
    match events[2].kind do { AbcSourceEventKind.SourceCode => { }, _ => { assert(false, 23i); }, };
    match events[3].kind do { AbcSourceEventKind.EpilogueBegin => { }, _ => { assert(false, 24i); }, };
    assert(events[0].pc == 0u and events[1].pc == 0u and events[2].pc == 0u and events[3].pc == 5u
        and text(events[1].source, file, "next.ts"[..])
        and text(events[2].source, file, "let x"[..]), 25i);

    # Remove the optional method tag while preserving a valid class terminator.
    bytes[165u] = 0ub;
    let absent_file = parse(bytes, bytes.len);
    let absent = debug_info(absent_file);
    assert(absent.valid and not absent.present and absent.lines.len == 0u
        and absent.columns.len == 0u and absent.parameters.len == 0u
        and absent.locals.len == 0u and absent.source_events.len == 0u
        and text(absent.source_file, absent_file, "base.ts"[..]), 30i);
    bytes[165u] = 5ub;

    # All mutations carry a matching file size/checksum and keep the container valid.
    let unterminated = debug_info(parse(bytes, 212u));
    assert(not unterminated.valid and unterminated.present, 31i);
    bytes[179u] = 14ub; bytes[194u] = 0ub; # Earlier pool end/valid program index, missing column.
    assert(not debug_info(parse(bytes, bytes.len)).valid, 32i);
    bytes[179u] = 15ub; bytes[194u] = 2ub;
    bytes[195u] = 1ub; # No second line program.
    assert(not debug_info(parse(bytes, bytes.len)).valid, 33i);
    bytes[195u] = 0ub;
    bytes[180u] = 1ub; # Source file offset points into the file header.
    assert(not debug_info(parse(bytes, bytes.len)).valid, 34i);
    bytes[180u] = 77ub;
    bytes[177u] = 69ub; # In-range reference into the middle of a string.
    let corrupt_file = parse(bytes, bytes.len);
    let corrupt = debug_info(corrupt_file);
    assert(corrupt.valid and corrupt.present and corrupt.parameters.len == 2u, 38i);
    let invalid = corrupt.parameters[0].resolve(corrupt_file);
    assert(not invalid.valid and invalid.present, 35i);
    bytes[177u] = 93ub;
    bytes[192u] = 4ub; # End the local past the last code byte.
    assert(not debug_info(parse(bytes, bytes.len)).valid, 36i);
    bytes[192u] = 2ub;
    bytes[208u] = 6ub; bytes[209u] = 1ub; # RESTART_LOCAL after a closed local is unsupported by Ark.
    assert(not debug_info(parse(bytes, bytes.len)).valid, 39i);
    bytes[208u] = 2ub; bytes[209u] = 16ub;
    bytes[207u] = 0ub; # END_LOCAL references a register with no START_LOCAL.
    assert(not debug_info(parse(bytes, bytes.len)).valid, 37i);
}
