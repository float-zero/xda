import { U64, USIZE_MAX } from "builtins";
# All 16,384 width/bit-field combinations against LLVM's independent oracle.
import logical from "../xda/isa/aarch64/logical_imm";
import stream from "../xda/stream";
class Input { bytes:Dsa[UByte], at:USize, end:USize, };
func number(i:Input):U64 {
    let value = 0u64; let start = i.at;
    while i.at < i.end and i.bytes[i.at] >= 48ub and i.bytes[i.at] <= 57ub do {
        value = value * 10u64 + (i.bytes[i.at] as U64 - 48u64); i.at = i.at + 1u;
    };
    assert(i.at > start and i.at < i.end, 900);
    assert(i.bytes[i.at] == 32ub or i.bytes[i.at] == 10ub, 901);
    i.at = i.at + 1u; value
};
func main():USize {
    let data = stream.read_all(); let input = Input { bytes = data.data, at = 0u, end = data.used }; let count = 0u;
    while input.at < input.end do {
        let width = number(input) as USize; let bits = number(input) as USize; let valid = number(input);
        let value = number(input); let canonical = number(input) as USize;
        assert(logical.valid(bits, width) == (valid == 1u64), 902);
        assert(logical.decode(bits, width) == value, 903);
        if valid == 1u64 then { assert(logical.encode((value) as U64, width) == canonical, 904); };
        count = count + 1u;
    };
    assert(count == 16384u, 905);
    assert(logical.encode(0u64, 32u) == USIZE_MAX, 906);
    assert(logical.encode(0xffffffffu64, 32u) == USIZE_MAX, 907);
    assert(logical.encode(0xffffffffffffffffu64, 64u) == USIZE_MAX, 908);
    assert(logical.encode(0x100000000u64, 32u) == USIZE_MAX, 909);
    assert(logical.encode(0x12345678u64, 32u) == USIZE_MAX, 910);
    write_str("LLVM logical-immediate oracle: 16384 combinations OK\n"); 0u
};
