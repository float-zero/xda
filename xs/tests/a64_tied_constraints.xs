# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import a64 from "../xda/isa/aarch64/context";
import target from "../xda/core/target";
import fixture from "./a64_context";
import words from "./a64_words";

func expect(ctx:a64.AArch64, id:ISize, source:StrView, word:USize, opcode:USize) {
    let result = ctx.assemble_one(source, 0u64);
    assert(result.status == target.OK and result.used == 4u and result.data.len == 4u, id);
    assert(words.Words.word(result.data) == word, id);
    let decoded = ctx.decode_one(result.data, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, id);
    assert((decoded.inst.opcode.aarch64() as USize) == opcode, id);
};

func rejected(ctx:a64.AArch64, id:ISize, source:StrView) {
    let result = ctx.assemble_one(source, 0u64);
    assert(result.status == target.OPERAND_ERROR and result.used == 0u and result.data.len == 0u, id);
};

func run():USize {
    let ctx = fixture.create(true);
    expect(ctx, 1i, "abs z0.h, p0/m, z1.h"[..], 72785952u, 1363u);
    expect(ctx, 2i, "add z0.h, z0.h, #1"[..], 627097632u, 1459u);
    rejected(ctx, 3i, "add z0.h, z1.h, #1"[..]);
    expect(ctx, 4i, "add za.s[w8, 0], {z2.s, z3.s}"[..], 3248495696u, 1446u);
    expect(ctx, 5i, "and z1.h, z1.h, #0xff"[..], 92275937u, 1521u);
    rejected(ctx, 6i, "and z1.h, z2.h, #0xff"[..]);
    expect(ctx, 7i, "sqdecb x3, w3"[..], 69270499u, 5579u);
    rejected(ctx, 8i, "sqdecb x3, w4"[..]);
    write_str("LLVM 17 matcher tie cases: OK\n");
    0u
};

func main():USize { run() };

export { run };
