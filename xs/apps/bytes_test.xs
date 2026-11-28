import api from "../xda/api";
import target from "../xda/core/target";
func run():USize {
    let d = api.Context.create(target.a64());
    let full = target.a64();
    full.all_features = true;
    let e = api.Context.create(full).assemble_one("nop"[..], 0u64);
    assert(not (e.status != target.OK or e.used != 4u), 1);
    assert(not (e.data[0u] != 31ub or e.data[1u] != 32ub or e.data[2u] != 3ub or e.data[3u] != 213ub), 2);
    let r = d.decode_one(e.data, 0u, 0u64);
    assert(not (r.status != target.OK or r.consumed != 4u), 3);
    let t = d.decode_one(e.data, 1u, 0u64);
    assert(not (t.status != target.TRUNCATED or t.consumed != 0u), 4);
    let o = d.decode_one(e.data, 5u, 0u64);
    assert(not (o.status != target.TRUNCATED), 5);
    let c = target.a64();
    c.arch = target.ARM;
    let bad = api.Context.create(c).decode_one(e.data, 0u, 0u64);
    assert(not (bad.status != target.UNSUPPORTED or bad.consumed != 0u), 6);
    write_str("bytes: OK\n"); 0u
};

func main():USize { run() };
