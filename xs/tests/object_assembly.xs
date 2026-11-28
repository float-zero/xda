import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";

func bytes(value:api.ObjectAssembly, expected:StrView, id:ISize) {
    let alphabet = "0123456789abcdef"[..];
    assert(value.status == target.OK and value.data.len * 2u == expected.len, id);
    let i = 0u;
    while i < value.data.len do {
        let byte = value.data[i] as USize;
        assert(alphabet[byte >> 4u] == expected[i * 2u] and alphabet[byte & 15u] == expected[i * 2u + 1u], id);
        i = i + 1u;
    };
};

func external(rel:api.Relocation, offset:USize, kind:api.RelocationKind, name:StrView, addend:U64, id:ISize) {
    assert(rel.offset == offset and rel.kind == kind and rel.addend == addend, id);
    match rel.symbol do {
        api.RelocationSymbol.External(actual) => { assert(actual[..] == name, id); },
        _ => { assert(false, id); },
    };
};

func anchor(rel:api.Relocation, offset:USize, base:USize, id:ISize) {
    assert(rel.kind == api.RelocationKind.R_RISCV_PCREL_LO12_I and rel.offset == offset and rel.addend == 0u64, id);
    match rel.symbol do {
        api.RelocationSymbol.Anchor(value) => { assert(value == base, id); },
        _ => { assert(false, id); },
    };
};

func run():USize {
    # LLVM 17.0.6 llvm-mc -filetype=obj, llvm-objdump -s -r -t.
    let arm = api.Context.create(target.a64());
    let lines = Dsa[Str; 5u];
    lines[0u] = Str("nop");
    lines[1u] = Str(".tlsdesccall first");
    lines[2u] = Str("blr x1");
    lines[3u] = Str(".tlsdesccall second");
    lines[4u] = Str("blr x2");
    let section = arm.assemble_object(lines, 0x100000000u64);
    bytes(section, "1f2003d520003fd640003fd6"[..], 4101);
    assert(section.statement_index == 5u and section.relocations.len == 2u, 4102);
    external(section.relocations[0u], 4u, api.RelocationKind.R_AARCH64_TLSDESC_CALL, "first"[..], 0u64, 4103);
    external(section.relocations[1u], 8u, api.RelocationKind.R_AARCH64_TLSDESC_CALL, "second"[..], 0u64, 4104);
    assert(arm.assemble_one(lines[1u][..], 0u64).status == target.RELOCATION_REQUIRED, 4105);

    let cfg = target.a64();
    cfg.arch = target.RISCV;
    let rv = api.Context.create(cfg);
    let program = Dsa[Str; 4u];
    program[0u] = Str("addi x0,x0,0");
    program[1u] = Str("lla a0, first+8");
    program[2u] = Str("lla a1, second-4");
    program[3u] = Str("call first");
    let answer = rv.assemble_object(program, 0x1000u64);
    bytes(answer, "130000001705000013050500970500009385050097000000e7800000"[..], 4106);
    assert(answer.statement_index == 4u and answer.relocations.len == 5u, 4107);
    external(answer.relocations[0u], 4u, api.RelocationKind.R_RISCV_PCREL_HI20, "first"[..], 8u64, 4108);
    anchor(answer.relocations[1u], 8u, 4u, 4109);
    external(answer.relocations[2u], 12u, api.RelocationKind.R_RISCV_PCREL_HI20, "second"[..], 0xfffffffffffffffcu64, 4110);
    anchor(answer.relocations[3u], 16u, 12u, 4111);
    external(answer.relocations[4u], 20u, api.RelocationKind.R_RISCV_CALL_PLT, "first"[..], 0u64, 4112);

    program[3u] = Str("add x1");
    let failure = rv.assemble_object(program, 0x1000u64);
    assert(failure.status != target.OK and failure.statement_index == 3u, 4113);
    assert(failure.data.len == 0u and failure.relocations.len == 0u, 4114);
    external(answer.relocations[4u], 20u, api.RelocationKind.R_RISCV_CALL_PLT, "first"[..], 0u64, 4115);
    program[3u] = Str("call first");
    bytes(rv.assemble_object(program, 0u64), "130000001705000013050500970500009385050097000000e7800000"[..], 4116);
    cfg.bits = 32u;
    let rv32 = api.Context.create(cfg);
    let overflow = rv32.assemble_object(program, 0xfffffffcu64);
    assert(overflow.status == target.RANGE_ERROR and overflow.statement_index == 1u and overflow.relocations.len == 0u, 4117);
    let empty = rv32.assemble_object(Dsa[Str; 0u], 0u64);
    assert(empty.status == target.OK and empty.data.len == 0u and empty.relocations.len == 0u, 4118);
    write_str("Object sections: LLVM bytes, relocation offsets, anchors, addends and rollback passed\n");
    0u
};

func main():USize { run() };
