import api from "../xda/api";
import target from "../xda/core/target";

func check_encoding(ctx:api.Context, text:StrView, first:UByte, second:UByte) {
    let r = ctx.assemble_one(text, 0u64);
    assert(r.status == target.OK and r.used == 4u, 971);
    assert(r.data[0u] == first and r.data[1u] == second and r.data[2u] == 6ub and r.data[3u] == 14ub, 972);
};

func check_invalid(ctx:api.Context, text:StrView) {
    let r = ctx.assemble_one(text, 0u64);
    assert(r.status == target.OPERAND_ERROR and r.used == 0u and r.data.len == 0u, 973);
};

func main():USize {
    let config = target.a64();
    config.all_features = true;
    let ctx = api.Context.create(config);
    # LLVM 17.0.6 llvm-mc -triple=aarch64 -show-encoding
    check_encoding(ctx, "tbl.8b v0,{v3,v4},v6"[..], 96ub, 32ub);
    check_encoding(ctx, "tbl.8b v0,{v3-v4},v6"[..], 96ub, 32ub);
    check_encoding(ctx, "tbl.8b v0,{v31,v0},v6"[..], 224ub, 35ub);
    check_encoding(ctx, "tbl v0.8b,{v3.16b,v4.16b},v6.8b"[..], 96ub, 32ub);
    check_invalid(ctx, "tbl.8b v0,{v3,v4.16b},v6"[..]);
    check_invalid(ctx, "tbl v0.8b,{v3.16b,v4},v6.8b"[..]);
    check_invalid(ctx, "tbl.8b v0,{v3,v32},v6"[..]);
    check_encoding(ctx, "tbl.8b v0,{v3,v4},v6"[..], 96ub, 32ub);
    write_str("A64 vector list alias: OK\n");
    0u
};
