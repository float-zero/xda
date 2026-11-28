# Build-time, bounded XDA pack v1 validation. No inc/td imports.
import stream from "../../xda/stream";
class Field { kind:USize, start:USize, size:USize, count:USize, nums:Dsa[USize], texts:Dsa[Str], };
class File { input:stream.In, fields:Dsa[Field], arch:USize, source:USize, error:USize, };
class Cursor { input:stream.In, pos:USize, end:USize, error:Bool, };
const LIMIT:USize = 33554432u;
func u32(d:Dsa[UByte], at:USize):USize {
    d[at] as USize | (d[at + 1u] as USize << 8u) | (d[at + 2u] as USize << 16u) | (d[at + 3u] as USize << 24u)
};
func checksum(d:Dsa[UByte], at:USize, size:USize):USize {
    let h = 2166136261u; let i = 0u;
    while i < size do { h = ((h ^ d[at + i] as USize) * 16777619u) & 0xffffffffu; i = i + 1u; }; h
};
func varint(c:Cursor):USize {
    let value = 0u; let n = 0u;
    while n < 10u do {
        if c.pos >= c.end then { c.error = true; return 0u; };
        let b = c.input.data[c.pos] as USize; c.pos = c.pos + 1u;
        if n == 9u and b > 1u then { c.error = true; return 0u; };
        value = value | ((b & 127u) << (n * 7u));
        if b < 128u then {
            if n > 0u and b == 0u then { c.error = true; };
            return value;
        };
        n = n + 1u;
    };
    c.error = true; 0u
};
# Reject embedded NUL, invalid UTF-8 and overlong encodings.
func utf8(d:Dsa[UByte], start:USize, size:USize):Bool {
    let i = start; let end = start + size;
    while i < end do {
        let b = d[i] as USize; i = i + 1u;
        if b == 0u then { return false; };
        if b >= 128u then {
            let n = 0u; let v = 0u; let min = 0u;
            if b >= 194u and b <= 223u then { n = 1u; v = b & 31u; min = 128u; } else {
                if b >= 224u and b <= 239u then { n = 2u; v = b & 15u; min = 2048u; } else {
                    if b >= 240u and b <= 244u then { n = 3u; v = b & 7u; min = 65536u; } else { return false; };
                };
            };
            if n > end - i then { return false; };
            while n > 0u do {
                let c = d[i] as USize; i = i + 1u;
                if c < 128u or c > 191u then { return false; };
                v = (v << 6u) | (c & 63u); n = n - 1u;
            };
            if v < min or v > 1114111u or (v >= 55296u and v <= 57343u) then { return false; };
        };
    }; true
};
func string_kind(id:USize):Bool { id <= 4u or id == 8u or (id >= 14u and id <= 17u) or id == 22u };
func bounds(a:Dsa[USize], limit:USize, terminal:Bool):Bool {
    if a.len == 0u then { return false; };
    if a[0u] != 0u then { return false; };
    let i = 0u; let prev = 0u;
    while i < a.len do {
        if a[i] < prev or a[i] > limit then { return false; };
        prev = a[i]; i = i + 1u;
    };
    if terminal and prev != limit then { return false; }; true
};
func validate(input:stream.In):File {
    let f = File { input = input, fields = Dsa[Field; 23u], arch = 0u, source = 0u, error = 1u };
    if input.used < 600u or input.used > LIMIT then { return f; };
    if Str(input.data[0u..8u])[..] != "XDAPACK1"[..] then { return f; };
    f.error = 2u;
    if u32(input.data, 8u) != 1u or u32(input.data, 12u) != 0u or u32(input.data, 20u) != 1u then { return f; };
    if u32(input.data, 24u) != 0x110006u or u32(input.data, 28u) != 7u then { return f; };
    f.arch = u32(input.data, 16u); f.source = u32(input.data, 44u);
    if f.arch < 1u or f.arch > 4u then { return f; };
    f.error = 3u;
    if u32(input.data, 32u) != 23u or u32(input.data, 36u) != input.used then { return f; };
    if checksum(input.data, 600u, input.used - 600u) != u32(input.data, 40u) then { return f; };
    let offset = 600u; let i = 0u; let total = 0u;
    while i < 23u do {
        let dir = 48u + i * 24u;
        let id = u32(input.data, dir); let kind = u32(input.data, dir + 4u);
        let count = u32(input.data, dir + 8u); let at = u32(input.data, dir + 12u);
        let size = u32(input.data, dir + 16u);
        f.error = 4u;
        if id != i + 1u or at != offset or size > input.used - offset then { return f; };
        let expected = if string_kind(id) then { 3u } else { 2u };
        if kind != expected or count > 1048576u or count > size then { return f; };
        total = total + count; if total > 4194304u then { return f; };
        if checksum(input.data, at, size) != u32(input.data, dir + 20u) then { return f; };
        let field = Field { kind = kind, start = at, size = size, count = count,
            nums = Dsa[USize; if kind == 2u then { count } else { 0u }],
            texts = Dsa[Str; if kind == 3u then { count } else { 0u }] };
        let c = Cursor { input = input, pos = at, end = at + size, error = false };
        let j = 0u; f.error = 5u;
        while j < count do {
            let v = varint(c); if c.error then { return f; };
            if kind == 2u then { field.nums[j] = v; } else {
                if v > c.end - c.pos or not utf8(input.data, c.pos, v) then { return f; };
                field.texts[j] = Str(input.data[c.pos..c.pos + v]); c.pos = c.pos + v;
            };
            j = j + 1u;
        };
        if c.pos != c.end then { return f; };
        f.fields[i] = field; offset = offset + size; i = i + 1u;
    };
    f.error = 6u;
    if offset != input.used then { return f; };
    let n = f.fields[0u].count;
    if n < 2u or f.fields[1u].count == 0u or f.fields[2u].count < 2u then { return f; };
    let ins = n - 1u; let regs = f.fields[2u].count - 1u;
    if f.fields[0u].texts[ins][..] != "INSTRUCTION_LIST_END"[..] then { return f; };
    if f.fields[1u].texts[f.fields[1u].count - 1u][..] != "NumSubtargetFeatures"[..] then { return f; };
    if f.fields[2u].texts[regs][..] != "NUM_TARGET_REGS"[..] then { return f; };
    if f.fields[2u].texts[0u][..] != "NoRegister"[..] then { return f; };
    if f.fields[6u].count != regs or f.fields[4u].count != f.fields[3u].count then { return f; };
    if not bounds(f.fields[4u].nums, f.fields[5u].count, false) then { return f; };
    i = 0u;
    while i < f.fields[5u].count do { if f.fields[5u].nums[i] >= regs then { return f; }; i = i + 1u; };
    i = 7u;
    while i <= 11u do { if f.fields[i].count != ins then { return f; }; i = i + 1u; };
    i = 0u;
    while i < f.fields[6u].count do { if f.fields[6u].nums[i] > 0xffffffffu then { return f; }; i = i + 1u; };
    let ops = f.fields[13u].count;
    i = 14u;
    while i <= 18u do { if f.fields[i].count != ops then { return f; }; i = i + 1u; };
    if f.fields[12u].count != n or not bounds(f.fields[12u].nums, ops, true) then { return f; };
    i = 0u;
    while i < ops do {
        if f.fields[17u].nums[i] > 65535u or f.fields[18u].nums[i] > 65535u then { return f; };
        i = i + 1u;
    };
    let bits = f.fields[20u].count;
    if f.fields[21u].count != bits or f.fields[22u].count != bits then { return f; };
    if f.fields[19u].count != n or not bounds(f.fields[19u].nums, bits, true) then { return f; };
    i = 0u;
    while i < bits do {
        if f.fields[20u].nums[i] > 4u or f.fields[22u].nums[i] > 65535u then { return f; };
        if f.fields[20u].nums[i] == 3u and f.fields[21u].texts[i][..].len == 0u then { return f; };
        i = i + 1u;
    };
    i = 0u;
    while i < ins do {
        if f.fields[9u].nums[i] > 1u or f.fields[8u].nums[i] > 65535u then { return f; };
        let start = f.fields[19u].nums[i]; let end = f.fields[19u].nums[i + 1u];
        let mask = 0u; let value = 0u; let bit = 0u;
        while bit < end - start and bit < 64u do {
            let kind = f.fields[20u].nums[start + bit];
            if kind == 1u or kind == 2u then {
                mask = mask | (1u << bit);
                if kind == 2u then { value = value | (1u << bit); };
            }; bit = bit + 1u;
        };
        if mask != f.fields[10u].nums[i] or value != f.fields[11u].nums[i] then { return f; };
        i = i + 1u;
    };
    f.error = 0u; f
};

# Read at most LIMIT+1 bytes; invalid oversized inputs cannot grow memory indefinitely.
func read_input():stream.In {
    let out = stream.In { data = Dsa[UByte; 65536u], used = 0u };
    let buf = Dsa[UByte; 65536u];
    while out.used <= LIMIT do {
        let n = read(buf[..]); if n == 0u then { return out; };
        if n > LIMIT - out.used then { out.used = LIMIT + 1u; return out; };
        if out.used + n > out.data.len then {
            let size = out.data.len * 2u;
            let next = Dsa[UByte; size]; let j = 0u;
            while j < out.used do { next[j] = out.data[j]; j = j + 1u; };
            out.data = next;
        };
        let i = 0u; while i < n do { out.data[out.used + i] = buf[i]; i = i + 1u; };
        out.used = out.used + n;
    }; out
};
