# 固定 64 位文件位模式。两半各限制为 32 位，运算不需要 64 位寄存器。
# USize 仅用于承载分量；不会对它执行 >=32 位的移位。
import { NUM_BYTE_OF_SIZE } from "builtins";

class Word64 { hi: USize, lo: USize };

impl Word64 {
    func make(hi: USize, lo: USize): Word64 {
        Word64 { hi = hi & 0xFFFFFFFFu, lo = lo & 0xFFFFFFFFu }
    }
    func zero(): Word64 { Word64.make(0u, 0u) }
    func from_size(value: USize): Word64 {
        let result = Word64.make(0u, value);
        if NUM_BYTE_OF_SIZE > 4u then {
            result.hi = (value >> 16u) >> 16u;
        } else { };
        result
    }
    func equals(self, hi: USize, lo: USize): Bool { self.hi == hi and self.lo == lo }
    func less(self, other: Word64): Bool {
        self.hi < other.hi or (self.hi == other.hi and self.lo < other.lo)
    }
    # Callers check ordering before subtraction. No native-width wraparound.
    func minus(self, other: Word64): Word64 {
        if self.less(other) then { Word64.zero() }
        else if self.lo >= other.lo then { Word64.make(self.hi - other.hi, self.lo - other.lo) }
        else { Word64.make(self.hi - other.hi - 1u, (0xFFFFFFFFu - other.lo) + self.lo + 1u) }
    }
    func bit(self, index: USize): USize {
        if index < 32u then { (self.lo >> index) & 1u }
        else if index < 64u then { (self.hi >> (index - 32u)) & 1u }
        else { 0u }
    }
    func set_bit(self, index: USize) {
        if index < 32u then { self.lo = self.lo | (1u << index); }
        else if index < 64u then { self.hi = self.hi | (1u << (index - 32u)); }
        else { };
    }
    func negated(self): Word64 {
        if self.lo == 0u then {
            if self.hi == 0u then { Word64.zero() }
            else { Word64.make((self.hi ^ 0xFFFFFFFFu) + 1u, 0u) }
        } else { Word64.make(self.hi ^ 0xFFFFFFFFu, (self.lo ^ 0xFFFFFFFFu) + 1u) }
    }
    # 四个 16 位 limb 做十进制长除法，中间值最多 655359。
    func unsigned_text(self): Str {
        let limbs = Dsa[USize; 4];
        limbs[0] = self.hi >> 16u; limbs[1] = self.hi & 0xFFFFu;
        limbs[2] = self.lo >> 16u; limbs[3] = self.lo & 0xFFFFu;
        let out = Dsa[UByte; 20]; let pos = 20u; let more = true;
        while more do {
            let carry = 0u; let i = 0u; more = false;
            while i < 4u do {
                let current = carry * 65536u + limbs[i];
                limbs[i] = current / 10u; carry = current % 10u;
                if limbs[i] != 0u then { more = true; } else { };
                i = i + 1u;
            };
            pos = pos - 1u; out[pos] = (48u + carry) as UByte;
        };
        Str(out[pos..20u])
    }
    func signed_text(self, width: USize): Str {
        let extended = Word64.make(self.hi, self.lo);
        if width > 0u and width <= 64u and self.bit(width - 1u) != 0u then {
            let i = width;
            while i < 64u do { extended.set_bit(i); i = i + 1u; };
            Str("-") + extended.negated().unsigned_text()
        } else { self.unsigned_text() }
    }
};
