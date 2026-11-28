# Independent branch constraints from the AOSP Dalvik bytecode specification.
# https://source.android.com/docs/core/runtime/dalvik-bytecode
import dis from "../xda/xdis/dalvik";
import asm from "../xda/xasm/dalvik";
import common from "../xda/isa/common/instruction";

func main(): USize {
    let loop = Dsa[UByte; 6u];
    loop[0u] = 0x2aub;
    let i = 1u;
    while i < loop.len do { loop[i] = 0ub; i = i + 1u; };
    assert(dis.DexInstructionDecoder.decode(loop, 0u, 3u).valid, 1i);
    let args = asm.operands();
    let wide = asm.encode_one(0x2au, args, 0u, 3u, 40u);
    assert(wide.status == common.AssemblyStatus.Ok and wide.bytes.len == 6u, 2i);
    let narrow = asm.encode_one(0x28u, args, 0u, 1u, 40u);
    assert(narrow.status != common.AssemblyStatus.Ok and narrow.bytes.len == 0u, 3i);
    let medium = asm.encode_one(0x29u, args, 0u, 2u, 40u);
    assert(medium.status != common.AssemblyStatus.Ok and medium.bytes.len == 0u, 4i);

    let conditional = Dsa[UByte; 4u];
    conditional[0u] = 0x32ub;
    conditional[1u] = 0ub;
    conditional[2u] = 0ub;
    conditional[3u] = 0ub;
    assert(not dis.DexInstructionDecoder.decode(conditional, 0u, 2u).valid, 5i);
    args.registers = Dsa[USize; 2u];
    args.registers[0u] = 0u;
    args.registers[1u] = 0u;
    let invalid = asm.encode_one(0x32u, args, 0u, 2u, 40u);
    assert(invalid.status != common.AssemblyStatus.Ok and invalid.bytes.len == 0u, 6i);
    0u
}
