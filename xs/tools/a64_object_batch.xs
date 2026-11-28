# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import api from "../xda/api";
import asm from "../xda/core/asm";
import obj from "../xda/obj/elf/object";
import target from "../xda/core/target";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func hex_byte(out:strbuf.StrBuf, value:UByte) {
    let hex = "0123456789abcdef";
    out.push_byte(hex[(value as USize) >> 4u]);
    out.push_byte(hex[(value as USize) & 15u]);
};

func main():USize {
    let context = api.Context.create(target.a64());
    let input = stream.read_all();
    let at = 0u;
    while at < input.used do {
        let end = at;
        let count = 0u;
        while end < input.used and input.data[end] != 10ub do {
            if input.data[end] == 9ub then { count = count + 1u; };
            end = end + 1u;
        };
        let start = at;
        while at < end and input.data[at] != 9ub do { at = at + 1u; };
        let address = asm.number(input.data[start..at]);
        assert(address.ok, 61);
        let statements = Dsa[Str; count];
        let i = 0u;
        while i < count do {
            at = at + 1u;
            let begin = at;
            while at < end and input.data[at] != 9ub do { at = at + 1u; };
            statements[i] = Str(input.data[begin..at]);
            i = i + 1u;
        };
        let assembled = context.assemble_object(statements, address.value);
        let out = strbuf.StrBuf.create(96u);
        out.push_usize(assembled.status);
        out.push_str("|");
        out.push_usize(assembled.statement_index);
        out.push_str("|");
        i = 0u;
        while i < assembled.data.len do {
            hex_byte(out, assembled.data[i]);
            i = i + 1u;
        };
        out.push_str("|");
        i = 0u;
        while i < assembled.relocations.len do {
            let relocation = assembled.relocations[i];
            out.push_usize(relocation.offset);
            out.push_str(",");
            out.push_usize(relocation.kind as USize);
            out.push_str(",");
            match relocation.symbol do {
                obj.Symbol.External(name) => {
                    out.push_str("external,");
                    let n = 0u;
                    while n < name.len do {
                        hex_byte(out, name[n]);
                        n = n + 1u;
                    };
                },
                obj.Symbol.Anchor(offset) => {
                    out.push_str("anchor,");
                    out.push_usize(offset);
                },
            };
            out.push_str(",");
            let byte = 8u;
            while byte > 0u do {
                byte = byte - 1u;
                hex_byte(out, (relocation.addend >> ((byte * 8u) as U64)) as UByte);
            };
            out.push_str(";");
            i = i + 1u;
        };
        out.push_str("|");
        i = 0u;
        while i < statements.len do {
            let numeric = context.assemble_one(statements[i][..], address.value);
            if numeric.status != target.OK then {
                assert(numeric.used == 0u and numeric.data.len == 0u, 62);
            };
            out.push_usize(numeric.status);
            out.push_str(",");
            i = i + 1u;
        };
        out.push_str("\n");
        write_str(out.to_str()[..]);
        at = end + 1u;
    };
    0u
};
