# Word sequences and invalid operands checked with LLVM17 llvm-mc.
import matcher from "../xda/gen/riscv/fixed_matcher";
import encoder from "../xda/gen/riscv/fixed_encoder";
import pseudo from "../xda/gen/riscv/fixed_pseudo";
import feature from "../xda/gen/riscv/features";
import table_data from "../xda/gen/riscv/fixed_catalog";
import model from "../xda/core/mc";
import tables from "../xda/core/exec";

func encoded(word:encoder.Word):USize {
    match word do { encoder.Word.Encoded(value) => { value }, encoder.Word.Invalid => { 0u } }
};

func check(t:tables.Tables, mi:model.Mc, active:feature.Active, text:StrView, expected:Dsa[USize], id:ISize) {
    let status = matcher.match_text(t,mi,text,active,0u);
    if status != matcher.MatchStatus.Matched then { write_str(text); write_str("\n"); };
    assert(status == matcher.MatchStatus.Matched, id);
    assert(pseudo.applies(mi.opcode), id + 100);
    let expanded = pseudo.expand(mi,active);
    assert(expanded.len == expected.len, id + 200);
    let i = 0u;
    while i < expanded.len do {
        assert(encoded(encoder.encode(expanded[i],false)) == expected[i], id + 300);
        i = i + 1u;
    };
};

func words(count:USize, a:USize, b:USize, c:USize, d:USize):Dsa[USize] {
    let out = Dsa[USize;count];
    out[0u] = a;
    if count >= 2u then { out[1u] = b; };
    if count >= 3u then { out[2u] = c; };
    if count >= 4u then { out[3u] = d; };
    out
};

func main():USize {
    let t = table_data.build();
    let mi = model.mc();
    let vector = Dsa[feature.Feature;1u];
    vector[0u] = feature.Feature.V;
    let rv64 = feature.initialize(vector,feature.Profile.RV64I,false);
    let rv32 = feature.initialize(Dsa[feature.Feature;0u],feature.Profile.RV32I,false);
    let base = feature.initialize(Dsa[feature.Feature;0u],feature.Profile.RV64I,false);
    check(t,mi,rv64,"sext.b a0, a1"[..],words(2u,0x03859513u,0x43855513u,0u,0u),1);
    check(t,mi,rv32,"sext.b a0, a1"[..],words(2u,0x01859513u,0x41855513u,0u,0u),2);
    check(t,mi,rv64,"sext.h a0, a1"[..],words(2u,0x03059513u,0x43055513u,0u,0u),3);
    check(t,mi,rv64,"zext.h a0, a1"[..],words(2u,0x03059513u,0x03055513u,0u,0u),4);
    check(t,mi,rv64,"zext.w a0, a1"[..],words(2u,0x02059513u,0x02055513u,0u,0u),5);
    check(t,mi,rv64,"vmsge.vi v1,v2,2"[..],words(1u,0x7e20b0d7u,0u,0u,0u),6);
    check(t,mi,rv64,"vmsgeu.vi v1,v2,0"[..],words(1u,0x622100d7u,0u,0u,0u),7);
    check(t,mi,rv64,"vmsltu.vi v1,v2,0"[..],words(1u,0x662100d7u,0u,0u,0u),8);
    check(t,mi,rv64,"vmsge.vx v1,v2,a0"[..],words(2u,0x6e2540d7u,0x7610a0d7u,0u,0u),9);
    check(t,mi,rv64,"vmsgeu.vx v1,v2,a0,v0.t"[..],words(2u,0x682540d7u,0x6e1020d7u,0u,0u),10);
    check(t,mi,rv64,"vmsge.vx v0,v2,a0,v0.t,v3"[..],words(2u,0x6c2541d7u,0x6201a057u,0u,0u),11);
    check(t,mi,rv64,"vmsge.vx v1,v2,a0,v0.t,v3"[..],words(4u,0x6e2541d7u,0x6201a1d7u,0x621020d7u,0x6a30a0d7u),12);
    assert(matcher.match_text(t,mi,"vwaddu.vv v1,v2,v3,v0.t"[..],rv64,0u) == matcher.MatchStatus.Matched, 13);
    assert(encoded(encoder.encode(mi,false)) == 0xc021a0d7u, 14);
    assert(matcher.match_text(t,mi,"vwaddu.vv v2,v2,v3"[..],rv64,0u) == matcher.MatchStatus.OperandMismatch, 15);
    assert(matcher.match_text(t,mi,"vwaddu.vv v0,v2,v3,v0.t"[..],rv64,0u) == matcher.MatchStatus.OperandMismatch, 16);
    assert(matcher.match_text(t,mi,"vwaddu.vv v2,v2,v3"[..],base,0u) == matcher.MatchStatus.OperandMismatch, 17);
    assert(matcher.match_text(t,mi,"vwaddu.vv v1,v2,v3,v0.t"[..],base,0u) == matcher.MatchStatus.Unsupported, 18);
    assert(matcher.match_text(t,mi,"vmerge.vvm v0,v2,v3,v0"[..],rv64,0u) == matcher.MatchStatus.OperandMismatch, 19);
    assert(matcher.match_text(t,mi,"vmsge.vx v1,v2,a0,v0.t,v1"[..],rv64,0u) == matcher.MatchStatus.OperandMismatch, 20);
    assert(mi.used == 0u and mi.opcode == 0u, 21);
    let extensions = Dsa[feature.Feature;3u];
    extensions[0u] = feature.Feature.EXPERIMENTAL_x2D_ZACAS;
    extensions[1u] = feature.Feature.XTHEADMEMPAIR;
    extensions[2u] = feature.Feature.ZCMP;
    let special64 = feature.initialize(extensions,feature.Profile.RV64I,false);
    let special32 = feature.initialize(extensions,feature.Profile.RV32I,false);
    assert(matcher.match_text(t,mi,"amocas.q x1,x2,(x3)"[..],special64,0u) == matcher.MatchStatus.OperandMismatch, 22);
    assert(matcher.match_text(t,mi,"amocas.q x4,x2,(x3)"[..],special64,0u) == matcher.MatchStatus.Matched, 23);
    assert(encoded(encoder.encode(mi,false)) == 0x2821c22fu, 24);
    assert(matcher.match_text(t,mi,"amocas.d x1,x2,(x3)"[..],special32,0u) == matcher.MatchStatus.OperandMismatch, 25);
    assert(matcher.match_text(t,mi,"amocas.d x1,x2,(x3)"[..],special64,0u) == matcher.MatchStatus.Matched, 26);
    assert(matcher.match_text(t,mi,"cm.mvsa01 s0,s0"[..],special64,0u) == matcher.MatchStatus.OperandMismatch, 27);
    assert(matcher.match_text(t,mi,"cm.mvsa01 s0,s1"[..],special64,0u) == matcher.MatchStatus.Matched, 28);
    assert(encoded(encoder.encode(mi,false)) == 0xac26u, 29);
    assert(matcher.match_text(t,mi,"th.lwd x5,x6,(x7),2,3"[..],special64,0u) == matcher.MatchStatus.Matched, 30);
    assert(encoded(encoder.encode(mi,false)) == 0xe463c28bu, 31);
    assert(matcher.match_text(t,mi,"th.lwd x5,x6,(x7),2,4"[..],special64,0u) == matcher.MatchStatus.OperandMismatch, 32);
    assert(matcher.match_text(t,mi,"th.lwd x5,x5,(x5),2,3"[..],special64,0u) == matcher.MatchStatus.OperandMismatch, 33);
    assert(mi.used == 0u and mi.opcode == 0u, 34);
    write_str("RISC-V pseudo expansion and target validation: OK\n");
    0u
};
