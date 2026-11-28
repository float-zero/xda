# Run in the staged fixed-target XS graph after generating fixed_native.xs.
# Golden MC operands are from LLVM 17.0.6 llvm-mc -disassemble -show-inst.
# Thumbv7-A inputs: ITE EQ, MOVeq, MOVne, MOVS and ITT NE.
# Thumbv8.1-M mainline +mve inputs: VPSTE, VADDT, VSUBE and VADD.
import arm from "../xda/gen/arm/fixed_native";
import features from "../xda/gen/arm/features";
import stream from "../xda/isa/arm/thumb_stream";
import model from "../xda/core/mc";
func main():USize {
    let v7a=features.initialize(Dsa[features.Feature;0u],features.Profile.V7A,false);
    let mi=model.mc();
    let state=stream.create();
    assert(arm.decode_stream(mi,0xbf0cu,2u,v7a,state)==arm.Outcome.Success,1);
    assert(mi.opcode==4034u and mi.used==2u and mi.val(0u)==0u and mi.val(1u)==12u,2);
    assert(state.scalar_left==2u and state.vector_left==0u,3);
    assert(arm.decode_stream(mi,0xbf18u,2u,v7a,state)==arm.Outcome.SoftFail,4);
    assert(mi.opcode==4034u and mi.val(1u)==12u and state.scalar_left==2u,5);
    assert(arm.decode_stream(mi,0x2001u,1u,v7a,state)==arm.Outcome.Failure,6);
    assert(mi.opcode==4034u and mi.val(1u)==12u and state.scalar_left==2u,7);
    assert(arm.decode_stream(mi,0x2001u,2u,v7a,state)==arm.Outcome.Success,8);
    assert(mi.opcode==4414u and mi.used==5u and mi.val(1u)==0u and mi.val(3u)==0u and mi.val(4u)==3u,9);
    assert(arm.decode_stream(mi,0x2102u,2u,v7a,state)==arm.Outcome.Success,10);
    assert(mi.opcode==4414u and mi.used==5u and mi.val(1u)==0u and mi.val(3u)==1u and mi.val(4u)==3u,11);
    assert(arm.decode_stream(mi,0x2203u,2u,v7a,state)==arm.Outcome.Success,12);
    assert(mi.opcode==4414u and mi.used==5u and mi.val(1u)==3u and mi.val(3u)==14u and mi.val(4u)==0u,13);
    assert(arm.decode(mi,0xbf1cu,2u,true,v7a)==arm.Outcome.Success,14);
    assert(mi.opcode==4034u and mi.used==2u and mi.val(0u)==1u and mi.val(1u)==4u,15);
    assert(arm.decode(mi,0x3001u,2u,true,v7a)==arm.Outcome.Success,16);
    assert(mi.opcode==4365u and mi.val(1u)==3u and mi.val(4u)==14u and mi.val(5u)==0u,17);
    assert(state.scalar_left==0u and state.vector_left==0u,18);
    let selected=Dsa[features.Feature;1u]; selected[0u]=features.Feature.MVE;
    let mve=features.initialize(selected,features.Profile.V81MMAINLINE,false);
    assert(arm.decode_stream(mi,0xfe718f4du,4u,mve,state)==arm.Outcome.Success,19);
    assert(mi.opcode==1410u and mi.used==1u and mi.val(0u)==12u and state.vector_left==2u,20);
    assert(arm.decode_stream(mi,0x2001u,2u,mve,state)==arm.Outcome.SoftFail,21);
    assert(mi.opcode==1410u and state.vector_left==2u,22);
    assert(arm.decode_stream(mi,0xef220844u,4u,mve,state)==arm.Outcome.Success,23);
    assert(mi.opcode==1010u and mi.used==7u and mi.val(3u)==1u and mi.val(4u)==56u and mi.val(6u)==57u,24);
    assert(arm.decode_stream(mi,0xff220844u,4u,mve,state)==arm.Outcome.Success,25);
    assert(mi.opcode==1777u and mi.used==7u and mi.val(3u)==2u and mi.val(4u)==56u and mi.val(6u)==57u,26);
    assert(arm.decode_stream(mi,0xef220844u,4u,mve,state)==arm.Outcome.Success,27);
    assert(mi.opcode==1010u and mi.used==7u and mi.val(3u)==0u and mi.val(4u)==0u and mi.val(6u)==57u,28);
    write_str("Thumb explicit IT/VPT state and rollback: OK\n");
    0u
};
