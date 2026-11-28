import { ClassFile } from "../xda/obj/class/parser";
import { DexFile } from "../xda/obj/dex/parser";
import { AbcFile } from "../xda/obj/abc/parser";
import { ClassAssembler } from "../xda/xasm/jvm";
import { DexAssembler } from "../xda/xasm/dalvik";
import { AbcInstructionAssembler } from "../xda/xasm/ark";
import { AbcVersion } from "../xda/isa/ark/isa";
import { AssemblyStatus } from "../xda/isa/common/instruction";

func main(): USize {
    let empty = Dsa[UByte; 0u];
    assert(not ClassFile.parse(empty).valid, 1i);
    assert(not DexFile.parse(empty).valid, 2i);
    assert(not AbcFile.parse(empty).valid, 3i);
    let jvm = ClassAssembler.assemble_one("bipush -1"[..], 0u, 2u);
    assert(jvm.status == AssemblyStatus.Ok, 4i);
    assert(jvm.bytes.len == 2u and jvm.bytes[0u] == 0x10ub and jvm.bytes[1u] == 0xffub, 5i);
    let dex = DexAssembler.assemble_one("const/4 v3, #-1"[..], 0u, 1u, 40u);
    assert(dex.status == AssemblyStatus.Ok, 6i);
    assert(dex.bytes.len == 2u and dex.bytes[0u] == 0x12ub and dex.bytes[1u] == 0xf3ub, 7i);
    let bad = DexAssembler.assemble_one("not-an-instruction"[..], 0u, 1u, 40u);
    assert(bad.status != AssemblyStatus.Ok and bad.bytes.len == 0u, 8i);
    assert(jvm.bytes[0u] == 0x10ub and dex.bytes[0u] == 0x12ub, 9i);
    let version = AbcVersion { major = 24u, minor = 0u, patch = 0u, build = 0u };
    let abc = AbcInstructionAssembler.assemble_one(version, "nop"[..], 0u);
    assert(abc.status == AssemblyStatus.Ok and abc.bytes.len == 1u and abc.bytes[0u] == 0xd5ub, 10i);
    0u
}
