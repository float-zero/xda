# Assembly-only batch driver for the external fixed RV staging graph.
import matcher from "../xda/gen/riscv/fixed_matcher";
import pseudo from "../xda/gen/riscv/fixed_pseudo";
import compression from "../xda/gen/riscv/fixed_compression";
import encoder from "../xda/gen/riscv/fixed_encoder";
import local_features from "../xda/gen/riscv/features";
import defaults from "../xda/gen/riscv/fixed_catalog";
import model from "../xda/core/mc";
import tables from "../xda/core/exec";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func encode(mi:model.Mc, active:local_features.Active, out:strbuf.StrBuf):Bool {
    let candidate = match compression.compress(mi,active) do {
        compression.Transform.Changed(value) => { value },
        compression.Transform.NoMatch => { mi },
    };
    match encoder.encode(candidate,false) do {
        encoder.Word.Invalid => { false },
        encoder.Word.Encoded(word) => { out.push_hex(word); out.push_str(","); true },
    }
};

func selected(text:StrView):Dsa[local_features.Feature] {
    let count = if text.len == 0u then { 0u } else { 1u };
    let i = 0u;
    while i < text.len do {
        if text[i] == 44ub then { count = count + 1u; };
        i = i + 1u;
    };
    let result = Dsa[local_features.Feature;count];
    let start = 0u;
    i = 0u;
    while i < count do {
        let end = start;
        while end < text.len and text[end] != 44ub do { end = end + 1u; };
        let feature = local_features.by_name(text[start..end]);
        assert(feature != local_features.Feature.Unknown, 70);
        result[i] = feature;
        start = end + 1u;
        i = i + 1u;
    };
    result
};

func probe(t:tables.Tables, active:local_features.Active, text:StrView, id:StrView) {
    let mi = model.mc();
    let out = strbuf.StrBuf.create(32u);
    out.push_str(id); out.push_str("|");
    let status = matcher.match_text(t,mi,text,active,0u);
    let result = match status do {
        matcher.MatchStatus.Matched => {
            if pseudo.applies(mi.opcode) then {
                let plan = pseudo.expand(mi,active);
                let i = 0u;
                while i < plan.len do {
                    if not encode(plan[i],active,out) then { break; };
                    i = i + 1u;
                };
                if i == plan.len and i != 0u then { "Encoded" } else { "EncoderMissing" }
            } else { if encode(mi,active,out) then { "Encoded" } else { "EncoderMissing" } }
        },
        matcher.MatchStatus.OperandMismatch => { "OperandMismatch" },
        matcher.MatchStatus.Unsupported => { "Unsupported" },
        matcher.MatchStatus.Unimplemented => { "Unimplemented" },
        matcher.MatchStatus.RelocationRequired => { "RelocationRequired" },
    };
    out.push_str("|"); out.push_str(result[..]); out.push_str("\n"); write_str(out.to_str()[..]);
};

func main():USize {
    let t = defaults.build();
    let input = stream.read_all();
    let at = 0u;
    while at < input.used do {
        let fields = Dsa[Str;4u];
        let field = 0u;
        while field < fields.len do {
            let start = at;
            while at < input.used and input.data[at] != 9ub and input.data[at] != 10ub do { at = at + 1u; };
            assert(at < input.used, 71);
            fields[field] = Str(input.data[start..at]);
            at = at + 1u;
            field = field + 1u;
        };
        let profile = local_features.profile_by_name(fields[0u][..]);
        let active = local_features.initialize(selected(fields[1u][..]),profile,false);
        probe(t,active,fields[3u][..],fields[2u][..]);
    };
    0u
};
