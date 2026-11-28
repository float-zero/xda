# Machine-readable test projection of XDA's decoded methods.
import input from "../xda/stream";
import { AbcFile, AbcMethodInfo } from "../xda/obj/abc/parser";
import { AbcDetails } from "../xda/obj/abc/details";
import { AbcInstructionDecoder, AbcDisassembler } from "../xda/xdis/ark";
import { abc_opcode_info } from "../xda/isa/ark/isa";
import { Operand, ReferenceKind, ReferenceResult } from "../xda/isa/common/operand";
import { OperandDecodeResult, MethodDecodeResult, DecodeDiagnostic } from "../xda/isa/common/diagnostic";
import { dis_u2s } from "../xda/isa/common/instruction";

func number(value:USize) { write_str(dis_u2s(value)[..]); }
func column(value:USize) { write_str("\t"); number(value); }
func hex(text:Str) {
    let digits = "0123456789abcdef";
    let out = Dsa[UByte; text.len * 2u];
    let i = 0u;
    while i < text.len do {
        let octet = text[..][i] as USize;
        out[2u*i] = digits[octet >> 4u]; out[2u*i+1u] = digits[octet & 15u]; i = i+1u;
    };
    write_str(Str(out[..])[..]);
}

func reference(file:AbcFile, region:USize, kind:ReferenceKind, index:USize) {
    match AbcDisassembler.reference(file, region, index, kind) do {
        ReferenceResult.Failed(_) => { assert(false, 501); },
        ReferenceResult.Resolved(symbol) => {
            match kind do {
                ReferenceKind.String => { write_str("s:"); hex(AbcDetails.string(file,symbol.offset).text); },
                ReferenceKind.Method => { write_str("m:"); hex(symbol.text); },
                ReferenceKind.Type => { write_str("t:"); hex(symbol.text); },
                ReferenceKind.Field => { write_str("f:"); hex(symbol.text); },
                ReferenceKind.LiteralArray => { write_str("l:"); number(symbol.offset); },
                _ => { assert(false, 502); },
            };
        },
    };
}

func method(file:AbcFile, owner:Str, member:AbcMethodInfo) {
    assert(member.valid, 503);
    if member.code_offset == 0u then { return; };
    let code = file.parse_code(member.code_offset);
    assert(code.valid, 504);
    let inspected = AbcInstructionDecoder.inspect_method(file, member);
    match inspected do {
        MethodDecodeResult.Failed(error) => {
            write_str(DecodeDiagnostic.text(error)[..]); write_str("\n"); assert(false, 505);
        },
        MethodDecodeResult.NoCode => { assert(false, 505); },
        MethodDecodeResult.Decoded(_) => { },
    };
    let decoded = DecodeDiagnostic.stream(inspected);
    let region = file.region_index_for(member.offset);
    write_str("M\t"); hex(owner); write_str("\t"); hex(member.name);
    column(code.num_vregs); column(code.num_args); column(code.code_size); write_str("\n");
    let i = 0u;
    while i < decoded.instructions.len do {
        let ins = decoded.instructions[i];
        write_str("I"); column(ins.offset); column(ins.length); write_str("\t"); write_str(ins.mnemonic[..]);
        let info = abc_opcode_info(ins.opcode >> 8u, ins.opcode & 255u);
        match AbcInstructionDecoder.operand_values(file.bytes,code.instructions_offset,code.code_size,ins.offset) do {
            OperandDecodeResult.Invalid => { assert(false, 506); },
            OperandDecodeResult.Decoded(values) => {
                let k = 0u;
                while k < values.len do {
                    write_str("\t");
                    if k == info.branch_slot then {
                        write_str("b:"); number(AbcInstructionDecoder.target(ins.offset, AbcInstructionDecoder.branch_delta(values[k])));
                    } else {
                        match values[k] do {
                            Operand.Register(reg) => { write_str("r:"); number(reg); },
                            Operand.Immediate(bits,signed,width) => {
                                write_str("i:"); number(bits.hi); write_str(":"); number(bits.lo);
                                write_str(if signed then { ":1:" } else { ":0:" }); number(width);
                            },
                            Operand.Reference(kind,index) => {
                                reference(file,region,kind,index); write_str(":"); number(index);
                            },
                            Operand.Invalid => { assert(false, 507); },
                        };
                    };
                    k = k+1u;
                };
            },
        };
        write_str("\n"); i = i+1u;
    };
    i = 0u;
    while i < code.tries.len do {
        let block = code.tries[i]; let k = 0u;
        while k < block.catches.len do {
            let handler = block.catches[k];
            write_str("E"); column(block.start_pc); column(block.start_pc + block.length);
            column(handler.handler_pc); column(handler.handler_pc + handler.code_size);
            write_str("\t");
            if handler.type_index == 0u then { write_str("0"); } else { reference(file, region, ReferenceKind.Type, handler.type_index - 1u); }; write_str("\n"); k = k+1u;
        }; i = i+1u;
    };
    write_str("Z\n");
}

func main():USize {
    let raw = input.read_all(); let file = AbcFile.parse(Str(raw.data[..raw.used]));
    assert(file.valid and AbcInstructionDecoder.supports(file), 508);
    let i = 0u;
    while i < file.classes.len do {
        let cls = file.class_info(file.classes[i]); assert(cls.valid, 509);
        if not cls.foreign then {
            let body = file.class_body(cls.offset); assert(body.valid, 510);
            let k = 0u;
            while k < body.methods.len do { method(file,cls.name,body.methods[k]); k = k+1u; };
        };
        i = i+1u;
    };
    0u
}
