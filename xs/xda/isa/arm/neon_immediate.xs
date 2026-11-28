# Numeric modified-immediate matching from LLVM ARMAsmParser and ARM_AM.
import { U64 } from "builtins";
import asm from "../../core/asm";

enum Shape { Byte, HalfWord, Word, Mask64, MoveWord, ReplicateByte, ReplicateHalf, ReplicateWord };

func reject():asm.Number { asm.Number { ok = false, value = 0u64 } };

func repeated(value:U64, width:U64, count:U64):Bool {
    let mask = (1u64 << width) - 1u64;
    let element = value & mask;
    let part = 1u64;
    while part < count do {
        if ((value >> (width * part)) & mask) != element then { return false; };
        part = part + 1u64;
    };
    true
};

func byte_mask(value:U64):asm.Number {
    let out = 0u64;
    let i = 0u64;
    while i < 8u64 do {
        let byte = (value >> (i * 8u64)) & 255u64;
        if byte != 0u64 and byte != 255u64 then { return reject(); };
        out = out | ((byte & 1u64) << i);
        i = i + 1u64;
    };
    asm.Number { ok = true, value = 7680u64 | out }
};

func word(value:U64, allow_trailing:Bool):asm.Number {
    let encoded = 0u64;
    if (value & ~255u64) == 0u64 then { encoded = value; }
    else if (value & ~65280u64) == 0u64 then { encoded = (value >> 8u64) | 512u64; }
    else if (value & ~16711680u64) == 0u64 then { encoded = (value >> 16u64) | 1024u64; }
    else if (value & ~4278190080u64) == 0u64 then { encoded = (value >> 24u64) | 1536u64; }
    else if allow_trailing and (value & ~65280u64) == 255u64 then { encoded = (value >> 8u64) | 3072u64; }
    else if allow_trailing and (value & ~16711680u64) == 65535u64 then { encoded = (value >> 16u64) | 3328u64; }
    else { return reject(); };
    asm.Number { ok = true, value = encoded }
};

func encode(value:U64, form:Shape, invert:Bool, total:USize):asm.Number {
    let bits = if invert then { ~value } else { value };
    match form do {
        Shape.Byte => { if bits <= 255u64 then { asm.Number { ok = true, value = bits | 3584u64 } } else { reject() } },
        Shape.Mask64 => { byte_mask(bits) },
        Shape.HalfWord => {
            if not invert and value != 0u64 and repeated(value,8u64,2u64) then { return reject(); };
            let half = if invert then { bits & 65535u64 } else { bits & 4294967295u64 };
            if half <= 255u64 then { return asm.Number { ok = true, value = half | 2048u64 }; };
            if (half & ~65280u64) == 0u64 then { return asm.Number { ok = true, value = (half >> 8u64) | 2560u64 }; };
            reject()
        },
        Shape.Word => {
            if not invert and value != 0u64 and repeated(value,8u64,4u64) then { return reject(); };
            word(bits & 4294967295u64,false)
        },
        Shape.MoveWord => {
            if not invert and value != 0u64 and repeated(value,8u64,4u64) then { return reject(); };
            word(bits,true)
        },
        Shape.ReplicateByte => {
            if value == 0u64 or not repeated(bits,8u64,(total as U64) / 8u64) then { return reject(); };
            if total == 64u and not invert and byte_mask(value).ok then { return reject(); };
            asm.Number { ok = true, value = (bits & 255u64) | 3584u64 }
        },
        Shape.ReplicateHalf => {
            if value == 0u64 or not repeated(bits,16u64,(total as U64) / 16u64) or (total == 64u and byte_mask(value).ok) then {
                return reject();
            };
            let half = bits & 65535u64;
            if half <= 255u64 then { return asm.Number { ok = true, value = half }; };
            if (half & 255u64) == 0u64 then { return asm.Number { ok = true, value = (half >> 8u64) | 512u64 }; };
            reject()
        },
        Shape.ReplicateWord => {
            if value == 0u64 or not repeated(bits,32u64,(total as U64) / 32u64) or byte_mask(value).ok then { return reject(); };
            word(bits & 4294967295u64,true)
        },
    }
};

export { Shape, encode };
