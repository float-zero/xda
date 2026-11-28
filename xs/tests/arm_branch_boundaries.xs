import { U64 } from "builtins";
import api from "../xda/api";
import target from "../xda/core/target";

func check(context:api.Context, asm:StrView, address:U64, word:USize, code:ISize) {
    let bytes = Dsa[UByte; 4u];
    let i = 0u;
    while i < bytes.len do {
        bytes[i] = ((word >> (8u * i)) & 255u) as UByte;
        i = i + 1u;
    };
    let decoded = context.decode_one(bytes, 0u, address);
    assert(decoded.status == target.OK and decoded.consumed == bytes.len, code);
    assert(context.format(decoded.inst, address)[..] == asm, code + 1);
    let encoded = context.assemble_one(asm, address);
    assert(encoded.status == target.OK and encoded.used == bytes.len, code + 2);
    i = 0u;
    while i < bytes.len do {
        assert(encoded.data[i] == bytes[i], code + 3);
        i = i + 1u;
    };
};

func run():USize {
    let a32 = api.Context.create(target.armv7());
    let thumb = api.Context.create(target.thumbv7());
    # SDK LLVM 15.0.4 - armv7-none-eabi assembled each branch from a numeric displacement.
    check(a32, "b 0x1008"[..], 0x1000u64, 0xea000000u, 990);
    check(a32, "b 0x2000008"[..], 4u64, 0xea7fffffu, 994);
    check(a32, "b 0xfe000010"[..], 8u64, 0xea800000u, 998);
    check(thumb, "blx 0x1c"[..], 14u64, 0xe806f000u, 1002);
    check(thumb, "b.w 0x1000014"[..], 18u64, 0x97fff3ffu, 1006);
    check(thumb, "b.w 0xff00001a"[..], 22u64, 0x9000f400u, 1010);
    # A32 PC advances by eight bytes and wraps at 32 bits.
    check(a32, "b 0x4"[..], 0xfffffffcu64, 0xea000000u, 1082);
    let unaligned = a32.assemble_one("b 0x100a"[..], 0x1000u64);
    assert(unaligned.status == target.RANGE_ERROR and unaligned.used == 0u, 1014);
    let unaligned_exchange = thumb.assemble_one("blx 0x1e"[..], 14u64);
    assert(unaligned_exchange.status == target.RANGE_ERROR and unaligned_exchange.used == 0u, 1015);
    let outside_range = a32.assemble_one("b 0x200000c"[..], 4u64);
    assert(outside_range.status == target.RANGE_ERROR and outside_range.used == 0u, 1016);
    let outside_thumb_range = thumb.assemble_one("b.w 0x1000016"[..], 18u64);
    assert(outside_thumb_range.status == target.RANGE_ERROR and outside_thumb_range.used == 0u, 1017);
    let unknown_symbol = a32.assemble_one("b label"[..], 0x1000u64);
    assert(unknown_symbol.status == target.OPERAND_ERROR and unknown_symbol.used == 0u, 1018);
    let oversized = a32.assemble_one("b 0x100001008"[..], 0x1000u64);
    assert(oversized.status == target.RANGE_ERROR and oversized.used == 0u, 1019);
    let negative_absolute = a32.assemble_one("b -0"[..], 0x1000u64);
    assert(negative_absolute.status == target.OPERAND_ERROR and negative_absolute.used == 0u, 1030);
    let branch_bytes = a32.assemble_one("b 0x1008"[..], 0x1000u64);
    assert(branch_bytes.status == target.OK, 1031);
    let decoded = a32.decode_one(branch_bytes.data, 0u, 0x1000u64);
    assert(decoded.status == target.OK, 1032);
    assert(thumb.format(decoded.inst, 0x1000u64).len == 0u, 1040);
    let invalid_pc = a32.decode_one(branch_bytes.data, 0u, 0x100001000u64);
    assert(invalid_pc.status == target.RANGE_ERROR and invalid_pc.consumed == 0u, 1033);
    assert(a32.format(decoded.inst, 0x100001000u64).len == 0u, 1034);
    let invalid_assembly_pc = a32.assemble_one("b 0x1008"[..], 0x100001000u64);
    assert(invalid_assembly_pc.status == target.RANGE_ERROR and invalid_assembly_pc.used == 0u, 1035);
    let older_config = target.thumbv7();
    older_config.profile = target.Profile.Arm(target.ArmProfile.V6);
    let older = api.Context.create(older_config);
    # LLVM 17.0.6 encodes the classic link branch in Thumbv6 and Thumbv7.
    check(older, "bl 0x1008"[..], 0x1000u64, 0xf802f000u, 1070);
    check(thumb, "bl 0x1008"[..], 0x1000u64, 0xf802f000u, 1074);
    let wide_move = thumb.assemble_one("movw r0, #1"[..], 0u64);
    assert(wide_move.status == target.OK and wide_move.used == 4u, 1036);
    let blocked_move = older.assemble_one("movw r0, #1"[..], 0u64);
    assert(blocked_move.status == target.UNSUPPORTED and blocked_move.used == 0u and
        blocked_move.data.len == 0u, 1037);
    let blocked_decode = older.decode_one(wide_move.data, 0u, 0u64);
    assert(blocked_decode.status == target.UNSUPPORTED and blocked_decode.consumed == 0u, 1038);
    let forbidden_pc = thumb.assemble_one("movw r15, #65535"[..], 0u64);
    assert(forbidden_pc.status == target.OPERAND_ERROR and forbidden_pc.used == 0u, 1039);
    let misaligned_pc = a32.assemble_one("b 0x1008"[..], 0x1002u64);
    assert(misaligned_pc.status == target.RANGE_ERROR and misaligned_pc.used == 0u, 1041);
    write_str("ARM branch address and displacement contracts: OK\n");
    0u
};

func main():USize { run() };
