# Assembly-only batch driver for the external fixed ARM staging graph.
import matcher from "../xda/gen/arm/fixed_matcher";
import encoder from "../xda/gen/arm/fixed_encoder";
import local_features from "../xda/gen/arm/features";
import defaults from "../xda/gen/arm/fixed_catalog";
import model from "../xda/core/mc";
import tables from "../xda/core/exec";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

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

func probe(t:tables.Tables, active:local_features.Active, thumb:Bool, text:StrView, id:StrView) {
    let mi = model.mc();
    let out = strbuf.StrBuf.create(32u);
    out.push_str(id); out.push_str("|");
    let status = matcher.match_text(t,mi,text,active,thumb,0u);
    let result = match status do {
        matcher.MatchStatus.Matched => {
            match encoder.encode(mi,active.has(local_features.Feature.MVE),thumb) do {
                encoder.Word.Encoded(word) => { out.push_hex(word); "Encoded" },
                encoder.Word.Invalid => { "EncoderMissing" },
            }
        },
        matcher.MatchStatus.OperandMismatch => { "OperandMismatch" },
        matcher.MatchStatus.Unsupported => { "Unsupported" },
        matcher.MatchStatus.ModeMismatch => { "ModeMismatch" },
        matcher.MatchStatus.Unimplemented => { "Unimplemented" },
    };
    out.push_str("|"); out.push_str(result[..]); out.push_str("|"); out.push_usize(mi.opcode); out.push_str("\n"); write_str(out.to_str()[..]);
};

func main():USize {
    let t = defaults.build();
    let input = stream.read_all();
    let at = 0u;
    while at < input.used do {
        let fields = Dsa[Str;5u];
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
        probe(t,active,fields[2u][..] == "thumb"[..],fields[4u][..],fields[3u][..]);
    };
    0u
};
