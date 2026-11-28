import { U64, USIZE_MAX as BAD } from "builtins";
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# AArch64 logical-immediate codec, ported from LLVM 17.0.6
# AArch64AddressingModes.h processLogicalImmediate/decodeLogicalImmediate.
# Pure bit arithmetic; no instruction/opcode data. All loops are width bounded.
const FULL:U64 = 0xffffffffffffffffu64;
func mask(size:USize):U64 { if size == 64u then { FULL } else { (1u64 << (size as U64)) - 1u64 } };
func trailing_zeros(v:U64):USize {
    let n = 0u; while n < 64u and (v & 1u64) == 0u64 do { n = n + 1u; v = v >> 1u64; }; n
};
func trailing_ones(v:U64):USize {
    let n = 0u; while n < 64u and (v & 1u64) == 1u64 do { n = n + 1u; v = v >> 1u64; }; n
};
func leading_ones(v:U64):USize {
    let n = 0u; while n < 64u do {
        if ((v >> ((63u - n) as U64)) & 1u64) == 0u64 then { break; }; n = n + 1u;
    }; n
};
func shifted_mask(v:U64):Bool {
    if v == 0u64 then { return false; };
    let m = v >> (trailing_zeros(v) as U64); (m & (m + 1u64)) == 0u64
};
func encode(imm:U64, width:USize):USize {
    if width != 32u and width != 64u then { return BAD; };
    if imm == 0u64 or imm == FULL then { return BAD; };
    if width == 32u and ((imm >> 32u64) != 0u64 or imm == 0xffffffffu64) then { return BAD; };
    let size = width;
    while size > 2u do {
        let half = size / 2u; let m = mask(half);
        if (imm & m) != ((imm >> (half as U64)) & m) then { break; }; size = half;
    };
    let m = mask(size); let value = imm & m;
    let rotation = 0u; let ones = 0u;
    if shifted_mask(value) then {
        rotation = trailing_zeros(value); ones = trailing_ones(value >> (rotation as U64));
    } else {
        value = value | (m ^ FULL);
        if not shifted_mask(value ^ FULL) then { return BAD; };
        let leading = leading_ones(value); rotation = 64u - leading;
        ones = leading + trailing_ones(value) - (64u - size);
    };
    let immr = (size - rotation) & (size - 1u);
    let nimms = ((0u - size) << 1u) | (ones - 1u);
    let n = ((nimms >> 6u) & 1u) ^ 1u;
    (n << 12u) | (immr << 6u) | (nimms & 63u)
};
func element_size(value:USize):USize {
    let n = (value >> 12u) & 1u;
    let bits = (n << 6u) | ((value & 63u) ^ 63u);
    if bits < 2u then { return 0u; };
    let len = 0u; while bits > 1u do { bits = bits >> 1u; len = len + 1u; }; 1u << len
};
func valid(value:USize, width:USize):Bool {
    if value > 8191u or (width != 32u and width != 64u) then { return false; };
    let size = element_size(value);
    size >= 2u and size <= width and (value & (size - 1u)) != size - 1u
};
func decode(value:USize, width:USize):U64 {
    if not valid(value, width) then { return 0u64; };
    let size = element_size(value); let r = (value >> 6u) & (size - 1u);
    let s = value & (size - 1u); let pattern = (1u64 << ((s + 1u) as U64)) - 1u64;
    if r > 0u then { pattern = ((pattern >> (r as U64)) | (pattern << ((size - r) as U64))) & mask(size); };
    while size < width do { pattern = pattern | (pattern << (size as U64)); size = size * 2u; };
    pattern
};
