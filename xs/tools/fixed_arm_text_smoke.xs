# Smoke in an external staged XS graph. Positive words from LLVM 17.0.6 llvm-mc.
import matcher from "../xda/gen/arm/fixed_matcher";
import encoder from "../xda/gen/arm/fixed_encoder";
import feature from "../xda/gen/arm/features";
import tables from "../xda/gen/arm/fixed_catalog";
import model from "../xda/core/mc";
func encoded(word:encoder.Word):USize {
    match word do { encoder.Word.Encoded(value) => { value }, encoder.Word.Invalid => { 0u } }
};
func main():USize {
    let t = tables.build();
    let mi = model.mc();
    let active = feature.initialize(Dsa[feature.Feature;0u],feature.Profile.V7A,false);
    assert(matcher.match_text(t,mi,"addeq r0, r1, r2"[..],active,false,0u) == matcher.MatchStatus.Matched, 1);
    assert(encoded(encoder.encode(mi,false,false)) == 0x00810002u, 2);
    assert(matcher.match_text(t,mi,"addseq r0, r1, r2"[..],active,false,0u) == matcher.MatchStatus.Matched, 3);
    assert(encoded(encoder.encode(mi,false,false)) == 0x00910002u, 4);
    assert(matcher.match_text(t,mi,"movw r2, #65535"[..],active,false,0u) == matcher.MatchStatus.Matched, 5);
    assert(encoded(encoder.encode(mi,false,false)) == 0xe30f2fffu, 6);
    assert(matcher.match_text(t,mi,"movw r2, #65535"[..],active,true,0u) == matcher.MatchStatus.Matched, 7);
    assert(encoded(encoder.encode(mi,false,true)) == 0xf64f72ffu, 8);
    assert(matcher.match_text(t,mi,"add.w r0, r1, r2"[..],active,true,0u) == matcher.MatchStatus.Matched, 9);
    assert(encoded(encoder.encode(mi,false,true)) == 0xeb010002u, 10);
    assert(matcher.match_text(t,mi,"movw r2, #65536"[..],active,true,0u) == matcher.MatchStatus.OperandMismatch, 11);
    assert(mi.used == 0u and mi.opcode == 0u, 12);
    assert(matcher.match_text(t,mi,"add.w r0,,r2"[..],active,true,0u) == matcher.MatchStatus.OperandMismatch, 13);
    write_str("ARM generated text views: OK\n");
    0u
};
