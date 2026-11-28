import api from "../xda/api";
import target from "../xda/core/target";

func check_encoding(ctx:api.Context) {
    # LLVM 17.0.6 llvm-mc -triple=aarch64 -mattr=+sme2 -show-encoding
    let r = ctx.assemble_one("mov za0h.b[w15, 0:1], {z18.b, z19.b}"[..], 0u64);
    assert(r.status == target.OK and r.used == 4u and r.data.len == 4u, 974);
    assert(r.data[0u] == 0x40ub and r.data[1u] == 0x62ub and
        r.data[2u] == 0x04ub and r.data[3u] == 0xc0ub, 975);
};

func main():USize {
    let config = target.a64();
    config.all_features = true;
    let ctx = api.Context.create(config);
    check_encoding(ctx);
    let invalid = ctx.assemble_one("mov za0h.b[w11, 0:1], {z18.b, z19.b}"[..], 0u64);
    assert(invalid.status == target.OPERAND_ERROR and invalid.used == 0u and invalid.data.len == 0u, 976);
    check_encoding(ctx);
    write_str("A64 SME mov alias: OK\n");
    0u
};
