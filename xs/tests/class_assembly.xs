# JVM operand goldens independently transcribed from JVMS §6 instruction layouts.
import common from "../xda/isa/common/instruction";
import jvm from "../xda/xasm/jvm";
import dis from "../xda/xdis/jvm";

func digit(c:UByte):USize {
    if c >= 97ub then { (c - 87ub) as USize } else { (c - 48ub) as USize }
};
func hex(text:StrView):Dsa[UByte] {
    let out = Dsa[UByte; text.len / 2u];
    let i = 0u;
    while i < out.len do {
        out[i] = (digit(text[i * 2u]) * 16u + digit(text[i * 2u + 1u])) as UByte;
        i = i + 1u;
    };
    out
};

func exact(text:StrView, pc:USize, length:USize, encoded:StrView, code:ISize) {
    let expected = hex(encoded);
    let result = jvm.ClassAssembler.assemble_one(text, pc, length);
    assert(result.status == common.AssemblyStatus.Ok and result.bytes.len == expected.len, code);
    let method = Dsa[UByte; length];
    let i = 0u;
    while i < expected.len do {
        assert(expected[i] == result.bytes[i], code);
        method[pc + i] = expected[i];
        i = i + 1u;
    };
    let decoded = dis.ClassInstructionDecoder.decode_one(method, 0u, length, pc);
    assert(decoded.valid and decoded.length == expected.len, code + 50);
    let line = decoded.mnemonic + Str(" ") + decoded.operands;
    let rebuilt = jvm.ClassAssembler.assemble_one(line[..], pc, length);
    assert(rebuilt.status == common.AssemblyStatus.Ok and rebuilt.bytes.len == expected.len, code + 100);
    i = 0u;
    while i < expected.len do { assert(rebuilt.bytes[i] == expected[i], code + 100); i = i + 1u; };
};
func failed(text:StrView, status:common.AssemblyStatus, code:ISize) {
    let result = jvm.ClassAssembler.assemble_one(text, 0u, 128u);
    assert(result.status == status and result.bytes.len == 0u, code);
};
func main():USize {
    exact("aconst_null"[..], 0u, 1u, "01"[..], 1);
    exact("bipush -128"[..], 0u, 2u, "1080"[..], 2);
    exact("sipush 32767"[..], 0u, 3u, "117fff"[..], 3);
    exact("ret 255"[..], 0u, 2u, "a9ff"[..], 4);
    exact("iinc 255, -3"[..], 0u, 3u, "84fffd"[..], 5);
    exact("wide.iload 256"[..], 0u, 4u, "c4150100"[..], 6);
    exact("wide.iinc 65535, -32768"[..], 0u, 6u, "c484ffff8000"[..], 7);
    exact("wide.ret 256"[..], 0u, 4u, "c4a90100"[..], 8);
    exact("goto target=0"[..], 12u, 32u, "a7fff4"[..], 9);
    exact("goto_w target=32769"[..], 1u, 32770u, "c800008000"[..], 10);
    exact("ldc #0xff // constant comment"[..], 0u, 2u, "12ff"[..], 11);
    exact("getfield #258"[..], 0u, 3u, "b40102"[..], 12);
    exact("invokeinterface #258, count=4"[..], 0u, 5u, "b901020400"[..], 13);
    exact("invokedynamic #258"[..], 0u, 5u, "ba01020000"[..], 14);
    exact("newarray atype=11"[..], 0u, 2u, "bc0b"[..], 15);
    exact("multianewarray #258, dimensions=3"[..], 0u, 4u, "c5010203"[..], 16);
    exact("tableswitch low=-1, high=0, default=32, -1:24, 0:27"[..],
        1u, 64u, "aa00000000001fffffffff00000000000000170000001a"[..], 17);
    exact("lookupswitch pairs=2, default=40, -2147483648:24, 2147483647:35"[..],
        3u, 64u, "ab000000250000000280000000000000157fffffff00000020"[..], 18);
    exact("lookupswitch pairs=0, default=0"[..], 0u, 12u, "ab0000000000000000000000"[..], 19);
    failed("bipush 128"[..], common.AssemblyStatus.Range, 21);
    failed("ldc #0"[..], common.AssemblyStatus.Range, 22);
    failed("invokedynamic #1, 0, 0"[..], common.AssemblyStatus.Operand, 23);
    failed("invokeinterface #1, 0"[..], common.AssemblyStatus.Range, 24);
    failed("multianewarray #1, 0"[..], common.AssemblyStatus.Range, 25);
    failed("wide.aload_0 1"[..], common.AssemblyStatus.Operand, 26);
    failed("goto 128"[..], common.AssemblyStatus.Range, 27);
    failed("lookupswitch pairs=2, default=0, 2:0, 1:0"[..], common.AssemblyStatus.Operand, 28);
    failed("tableswitch low=-1, high=0, default=0, 0:0, -1:0"[..], common.AssemblyStatus.Operand, 29);
    failed("tableswitch low=-2147483648, high=2147483647, default=0"[..], common.AssemblyStatus.Range, 30);
    failed("newarray 3"[..], common.AssemblyStatus.Range, 31);
    failed("breakpoint"[..], common.AssemblyStatus.Syntax, 32);
    failed("nop return"[..], common.AssemblyStatus.Operand, 33);
    let padded = hex("ab0100000000000000000000"[..]);
    assert(not dis.ClassInstructionDecoder.decode_one(padded, 0u, padded.len, 0u).valid, 34);
    assert(not dis.ClassInstructionDecoder.decode_one(padded, 4u, padded.len, 0u).valid, 35);
    failed("ldc#1"[..], common.AssemblyStatus.Syntax, 36);
    failed("nop // comment\nreturn"[..], common.AssemblyStatus.Syntax, 37);
    let bad_interface = hex("b900010101"[..]);
    let bad_dynamic = hex("ba00010001"[..]);
    assert(not dis.ClassInstructionDecoder.decode_one(bad_interface, 0u, bad_interface.len, 0u).valid, 38);
    assert(not dis.ClassInstructionDecoder.decode_one(bad_dynamic, 0u, bad_dynamic.len, 0u).valid, 39);
    write_str("Class assembly and decode operand goldens: OK\n"[..]);
    0u
};
