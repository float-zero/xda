# format/reader — 带边界检查、可切换端序的二进制字节流读取器。
#
# xre 的格式解析全部留在 XS 层。读取失败不会越界访问，而是把 ok
# 置为 false 并返回零值；上层解析器据此构造 valid=false 的结果。

import word64_ns from "../../isa/common/word64";
import { Word64 } from "../../isa/common/word64";
import { NUM_BYTE_OF_SIZE } from "builtins";

class ByteReader {
    data: Dsa[UByte],
    pos: USize,
    lower: USize,
    limit: USize,
    little_endian: Bool,
    ok: Bool,
};

impl ByteReader {
    # 兼容 class 文件的默认大端读取入口。
    func wrap(bytes: Dsa[UByte]): ByteReader { ByteReader.big(bytes) }

    func big(bytes: Dsa[UByte]): ByteReader {
        ByteReader {
            data = bytes, pos = 0u, lower = 0u, limit = bytes.len,
            little_endian = false, ok = true,
        }
    }

    func little(bytes: Dsa[UByte]): ByteReader {
        ByteReader {
            data = bytes, pos = 0u, lower = 0u, limit = bytes.len,
            little_endian = true, ok = true,
        }
    }

    # 创建受限子读取器。非法区间返回 ok=false 的空区间读取器。
    func region(bytes: Dsa[UByte], start: USize, length: USize, little: Bool): ByteReader {
        let good = start <= bytes.len and length <= bytes.len - start;
        let lower = if good then { start } else { bytes.len };
        let end = if good then { start + length } else { lower };
        ByteReader {
            data = bytes, pos = lower, lower = lower, limit = end,
            little_endian = little, ok = good,
        }
    }

    func valid(self): Bool { self.ok }
    func fail(self) { self.ok = false; }
    func position(self): USize { self.pos }

    func remaining(self): USize {
        if self.can_read(0u) then { self.limit - self.pos } else { 0u }
    }

    func can_read(self, length: USize): Bool {
        self.ok and self.lower <= self.pos and self.pos <= self.limit and self.limit <= self.data.len and length <= self.limit - self.pos
    }

    func seek(self, position: USize) {
        if self.ok and self.lower <= position and position <= self.limit then { self.pos = position; }
        else { self.ok = false; };
    }

    func skip(self, length: USize) {
        if self.can_read(length) then { self.pos = self.pos + length; }
        else { self.ok = false; };
    }

    func u1(self): USize {
        if self.can_read(1u) then {
            let byte: USize = self.data[self.pos];
            self.pos = self.pos + 1u;
            byte
        } else {
            self.ok = false;
            0u
        }
    }

    func u2(self): USize {
        if not self.can_read(2u) then { self.fail(); return 0u; };
        let a = self.u1(); let b = self.u1();
        if self.little_endian then { a + (b << 8u) } else { (a << 8u) + b }
    }

    func u4(self): USize {
        if not self.can_read(4u) then { self.fail(); return 0u; };
        let a = self.u1(); let b = self.u1();
        let c = self.u1(); let d = self.u1();
        if self.little_endian then {
            a + (b << 8u) + (c << 16u) + (d << 24u)
        } else {
            (a << 24u) + (b << 16u) + (c << 8u) + d
        }
    }

    # 文件宽度固定，所有平台完整保留 64 位。
    func u8(self): Word64 {
        if not self.can_read(8u) then { self.fail(); return Word64.zero(); };
        let first = self.u4(); let second = self.u4();
        if self.little_endian then { Word64.make(second, first) }
        else { Word64.make(first, second) }
    }

    # 唯一的宿主字宽边界：只允许可表示的文件偏移转换成内存索引。
    func index(self, value: Word64): USize {
        if NUM_BYTE_OF_SIZE < 8u and value.hi != 0u then {
            self.fail(); 0u
        } else if NUM_BYTE_OF_SIZE >= 8u then {
            ((value.hi << 16u) << 16u) | value.lo
        } else { value.lo }
    }

    # 格式决定 LEB128 位宽。普通容器计数/索引固定 32 位，宽整数显式用 64 位入口。
    func leb(self, width: USize, signed: Bool): Word64 {
        if width == 0u or width > 64u then { self.fail(); return Word64.zero(); };
        let value = Word64.zero(); let shift = 0u; let done = false;
        while not done and self.ok do {
            let byte = self.u1();
            if not self.ok then { return Word64.zero(); } else { };
            let take = if width - shift < 7u then { width - shift } else { 7u };
            let mask = (1u << take) - 1u;
            let data = byte & 0x7Fu;
            let negative = (data & (1u << (take - 1u))) != 0u;
            if shift + take == width then {
                let extension = if signed and negative then { 0x7Fu ^ mask } else { 0u };
                if (byte & 0x80u) != 0u or (data & (0x7Fu ^ mask)) != extension then {
                    self.fail(); return Word64.zero();
                } else { };
            } else { };
            let bit = 0u;
            while bit < take do {
                if (data & (1u << bit)) != 0u then { value.set_bit(shift + bit); } else { };
                bit = bit + 1u;
            };
            shift = shift + take;
            done = (byte & 0x80u) == 0u;
            if done and signed and (byte & 0x40u) != 0u then {
                while shift < 64u do { value.set_bit(shift); shift = shift + 1u; };
            } else { };
        };
        value
    }
    func uleb64(self): Word64 { self.leb(64u, false) }
    func sleb64(self): Word64 { self.leb(64u, true) }
    func uleb128(self): USize { self.leb(32u, false).lo }
    func sleb128(self): ISize {
        signed32(self.leb(32u, true).lo)
    }

    func utf8(self, length: USize): Str {
        if self.can_read(length) then {
            let start = self.pos; self.pos = self.pos + length;
            Str(self.data[start..start + length])
        } else { self.ok = false; Str("") }
    }

    # 读取 NUL 结尾字符串，但不越过当前 region 的 limit。
    func cstring(self): Str {
        if not self.can_read(0u) then { self.fail(); return Str(""); };
        let start = self.pos; let end = start; let found = false;
        while end < self.limit and not found do {
            if self.data[end] == 0ub then { found = true; }
            else { end = end + 1u; };
        };
        if found then { self.pos = end + 1u; Str(self.data[start..end]) }
        else { self.ok = false; Str("") }
    }
};

# 检查 offset 开始的 count 个、每个 width 字节的表是否完整落在 size 内。
# 除法形式避免 count * width 的整数溢出。
func table_fits(size: USize, offset: USize, count: USize, width: USize): Bool {
    if width == 0u or offset > size then { false }
    else { count <= (size - offset) / width }
}

func signed32(bits: USize): ISize {
    let value = bits & 0xffffffffu;
    if value <= 0x7fffffffu then { value as ISize }
    else { 0i - ((value ^ 0xffffffffu) as ISize) - 1i }
}

# Add signed JVM/DEX/Panda line deltas modulo 32 bits on either host width.
func add_i32(a: ISize, b: ISize): ISize {
    let x = i32_bits(a); let y = i32_bits(b);
    let space = 0xffffffffu - x;
    signed32(if y > space then { y - space - 1u } else { x + y })
}

func i32_bits(value: ISize): USize {
    if value < 0i then { 0xffffffffu - ((0i - (value + 1i)) as USize) } else { value as USize }
}
