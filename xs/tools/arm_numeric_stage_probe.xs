# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import arm from "../xda/isa/arm/context";
import features from "../xda/gen/arm/features";
import matcher from "../xda/gen/arm/fixed_matcher";
import writer from "../xda/gen/arm/fixed_writer";
import op from "../xda/core/operand";
import catalog from "../xda/gen/arm/fixed_catalog";
import model from "../xda/core/mc";
import asm from "../xda/core/asm";
import target from "../xda/core/target";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func hex_digit(byte:UByte):USize {
    (if byte <= 57ub then { byte - 48ub } else { byte - 87ub }) as USize
};

func main():USize {
    let input = stream.read_all();
    let at = 0u;
    while at < input.used do {
        let fields = Dsa[Str; 7u];
        let field = 0u;
        while field < fields.len do {
            let start = at;
            while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do {
                at = at + 1u;
            };
            assert(at < input.used, 511);
            fields[field] = Str(input.data[start..at]);
            at = at + 1u;
            field = field + 1u;
        };
        let feature = features.by_name(fields[1u][..]);
        let selected = Dsa[features.Feature; if feature == features.Feature.Unknown then { 0u } else { 1u }];
        if selected.len != 0u then { selected[0u] = feature; };
        let active = features.initialize(selected, features.profile_by_name(fields[0u][..]), false);
        let thumb = fields[2u][..] == "thumb"[..];
        let context = arm.Arm.create(thumb, active);
        let address = asm.number(fields[5u][..]);
        assert(address.ok, 512);
        let matched = model.mc();
        matcher.match_public(context.data, matched, fields[3u][..], context.match_predicates, thumb, address.value);
        let encoded = context.assemble_one(fields[3u][..], address.value);
        if encoded.status != target.OK then {
            assert(encoded.used == 0u and encoded.data.len == 0u, 73);
        };
        let hex = fields[4u][..];
        let data = Dsa[UByte; hex.len / 2u];
        let i = 0u;
        while i < data.len do {
            data[i] = ((hex_digit(hex[2u*i]) << 4u) | hex_digit(hex[2u*i+1u])) as UByte;
            i = i + 1u;
        };
        let decoded = context.decode_one(data, 0u, address.value);
        let short_prefixes = true;
        let original = context.format(decoded.inst, address.value);
        let initial_opcode = decoded.inst.opcode;
        let initial_count = decoded.inst.used;
        let length = 0u;
        while length < data.len do {
            let prefix = Dsa[UByte; length];
            i = 0u;
            while i < length do { prefix[i] = data[i]; i = i + 1u; };
            let short = context.decode_one(prefix, 0u, address.value);
            short_prefixes = short_prefixes and short.status == target.TRUNCATED and
                short.consumed == 0u and short.inst.used == 0u;
            length = length + 1u;
        };
        let out = strbuf.StrBuf.create(96u);
        out.push_usize(encoded.status); out.push_str("|");
        i = 0u;
        while i < encoded.used do {
            if encoded.data[i] < 16ub then { out.push_str("0"); };
            out.push_hex(encoded.data[i] as USize);
            i = i + 1u;
        };
        out.push_str("|"); out.push_usize(matched.opcode);
        out.push_str("|"); out.push_usize(decoded.status);
        out.push_str("|"); out.push_usize(decoded.consumed);
        out.push_str("|"); out.push_usize(if decoded.status == target.OK then { decoded.inst.opcode.arm() as USize } else { 0u });
        let stable = decoded.inst.opcode.same(initial_opcode) and decoded.inst.used == initial_count and
            context.format(decoded.inst, address.value)[..] == original[..];
        out.push_str("|"); out.push_usize(if short_prefixes and stable then { 1u } else { 0u });
        out.push_str("|"); out.push_str(context.format(decoded.inst, address.value)[..]);
        out.push_str("|");
        if fields[6u].len != 0u then {
            if fields[6u][..] == "llvm-negative-zero"[..] then {
                matched.operands[1u] = op.immediate(0u64 - 0x80000000u64);
            };
            out.push_str(writer.format_canonical(context.data, matched, active, thumb)[..]);
        };
        out.push_str("\n"); write_str(out.to_str()[..]);
    };
    0u
};
