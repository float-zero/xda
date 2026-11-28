# Smoke in an external staged XS graph. Positive words from LLVM 17.0.6 llvm-mc.
import matcher from "../xda/gen/riscv/fixed_matcher";
import encoder from "../xda/gen/riscv/fixed_encoder";
import feature from "../xda/gen/riscv/features";
import tables from "../xda/gen/riscv/fixed_catalog";
import model from "../xda/core/mc";
func encoded(word:encoder.Word):USize {
    match word do { encoder.Word.Encoded(value) => { value }, encoder.Word.Invalid => { 0u } }
};
func main():USize {
    let t = tables.build();
    let mi = model.mc();
    let selected = Dsa[feature.Feature;3u];
    selected[0u] = feature.Feature.A; selected[1u] = feature.Feature.V; selected[2u] = feature.Feature.ZICSR;
    let active = feature.initialize(selected,feature.Profile.RV64I,false);
    let base = feature.initialize(Dsa[feature.Feature;0u],feature.Profile.RV64I,false);
    assert(matcher.match_text(t,mi," add x5, x6, x7 # tail"[..],active,0u) == matcher.MatchStatus.Matched, 1);
    assert(encoded(encoder.encode(mi,false)) == 0x007302b3u, 2);
    assert(matcher.match_text(t,mi,"lw x5, 12 ( x6 )"[..],active,0u) == matcher.MatchStatus.Matched, 3);
    assert(encoded(encoder.encode(mi,false)) == 0x00c32283u, 4);
    assert(matcher.match_text(t,mi,"lw x5, (x6)"[..],active,0u) == matcher.MatchStatus.Matched, 5);
    assert(encoded(encoder.encode(mi,false)) == 0x00032283u, 6);
    assert(matcher.match_text(t,mi,"lr.w x5, (x6)"[..],active,0u) == matcher.MatchStatus.Matched, 7);
    assert(encoded(encoder.encode(mi,false)) == 0x100322afu, 8);
    assert(matcher.match_text(t,mi,"vsetvli x5, x6, e32, m4, ta, ma"[..],active,0u) == matcher.MatchStatus.Matched, 9);
    assert(encoded(encoder.encode(mi,false)) == 0x0d2372d7u, 10);
    assert(matcher.match_text(t,mi,"vsetvli x5, x6, e32, m4, ta, ma"[..],base,0u) == matcher.MatchStatus.Unsupported, 11);
    assert(mi.used == 0u and mi.opcode == 0u, 12);
    assert(matcher.match_text(t,mi,"lw x5,, 12(x6)"[..],active,0u) == matcher.MatchStatus.OperandMismatch, 13);
    assert(matcher.match_text(t,mi,"lw x5, 12(x6]"[..],active,0u) == matcher.MatchStatus.OperandMismatch, 14);
    assert(matcher.match_text(t,mi,"lw x5, 12(x6), "[..],active,0u) == matcher.MatchStatus.OperandMismatch, 15);
    assert(mi.used == 0u and mi.opcode == 0u, 16);
    write_str("RISC-V generated text views: OK\n");
    0u
};
