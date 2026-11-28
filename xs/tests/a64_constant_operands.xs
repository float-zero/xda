import { U64 } from "builtins";
import c from "../xda/isa/aarch64/constant";
func check(t:StrView, expected:U64, code:ISize) {
    match c.fold(Str(t), 0u) do {
        c.Result.Invalid => { assert(false, code); },
        c.Result.Success(value) => { assert(value.used == t.len and value.value == expected, code); },
    };
};
func reject(input:StrView, code:ISize) {
    let invalid = match c.fold(Str(input), 0u) do {
        c.Result.Invalid => { true },
        c.Result.Success(_) => { false },
    };
    assert(invalid, code);
};
func main():USize {
    check("(1+2)"[..], 3u64, 1);
    check("1<<8"[..], 256u64, 2);
    check("-1 >> 63"[..], 1u64, 3);
    check("077+0b11"[..], 66u64, 4);
    check("2 + 3 * 4"[..], 14u64, 5);
    check("1+2|4"[..], 7u64, 6);
    check("10-3-2"[..], 5u64, 7);
    check("(-7%3)"[..], 0xffffffffffffffffu64, 8);
    check("-7/3"[..], 0xfffffffffffffffeu64, 9);
    check("1<>0"[..], 0xffffffffffffffffu64, 10);
    check("( 1 ) + 2"[..], 3u64, 11);
    check("2 ! 1"[..], 0xfffffffffffffffeu64, 12);
    reject("1/0"[..], 13);
    reject("1%0"[..], 14);
    reject("1<<64"[..], 15);
    reject("1>>-1"[..], 16);
    reject("(1+)"[..], 17);
    reject("1+symbol"[..], 18);
    reject("0x10000000000000000"[..], 19);
    reject("0x8000000000000000/-1"[..], 20);
    check("0xffffffffffffffff+1"[..], 0u64, 21);
    0u
};
