# Staged matcher. Positive assembly from LLVM 17.0.6 llvm-mc.
import matcher from "../xda/gen/arm/fixed_matcher";
import encoder from "../xda/gen/arm/fixed_encoder";
import feature from "../xda/gen/arm/features";
import table_data from "../xda/gen/arm/fixed_catalog";
import tables from "../xda/core/exec";
import model from "../xda/core/mc";

func exact(t:tables.Tables, mi:model.Mc, config:feature.Active, text:StrView, thumb:Bool, raw:USize, id:ISize) {
    let status = matcher.match_text(t,mi,text,config,thumb,0u);
    if status != matcher.MatchStatus.Matched then { write_str(text); write_str("\n"); };
    assert(status == matcher.MatchStatus.Matched, id);
    let word = match encoder.encode(mi,false,thumb) do {
        encoder.Word.Encoded(value) => { value }, encoder.Word.Invalid => { 0u }
    };
    assert(word == raw, id + 100);
};

func main():USize {
    let t = table_data.build();
    let mi = model.mc();
    let selected = Dsa[feature.Feature;1u];
    selected[0u] = feature.Feature.VFP3;
    let active = feature.initialize(selected,feature.Profile.V7A,false);
    exact(t,mi,active,"ldr r0, [r1, #-0]"[..],false,0xe5110000u,1);
    exact(t,mi,active,"str r0, [r1, #4]!"[..],false,0xe5a10004u,2);
    exact(t,mi,active,"ldr r0, [r1, r2, lsl #3]"[..],false,0xe7910182u,3);
    exact(t,mi,active,"ldrh r0, [r1, -r2]"[..],false,0xe11100b2u,4);
    exact(t,mi,active,"vldr d0, [r1, #-16]"[..],false,0xed110b04u,5);
    exact(t,mi,active,"ldr r0, [r1, #124]"[..],true,0x6fc8u,6);
    exact(t,mi,active,"ldr r0, [sp, #1020]"[..],true,0x98ffu,7);
    exact(t,mi,active,"ldr.w r0, [r1, #4095]"[..],true,0xf8d10fffu,8);
    exact(t,mi,active,"ldr.w r0, [r1, r2, lsl #3]"[..],true,0xf8510032u,9);
    exact(t,mi,active,"ldrd r0, r1, [sp, #-1020]"[..],true,0xe95d01ffu,10);
    exact(t,mi,active,"tbh [pc, r2, lsl #1]"[..],true,0xe8dff012u,11);
    assert(matcher.match_text(t,mi,"ldr.w r0, [r1, #4096]"[..],active,true,0u) == matcher.MatchStatus.OperandMismatch, 12);
    assert(mi.used == 0u and mi.opcode == 0u, 13);
    assert(matcher.match_text(t,mi,"ldr.w r0, [r1, r2, lsl #4]"[..],active,true,0u) == matcher.MatchStatus.OperandMismatch, 14);
    assert(mi.used == 0u and mi.opcode == 0u, 15);
    write_str("ARM generated address token rules: OK\n");
    0u
};
