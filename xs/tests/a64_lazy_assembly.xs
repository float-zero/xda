import a64 from "../xda/isa/aarch64/context";
import fixture from "./a64_context";
import target from "../xda/core/target";

func pending(context:a64.AArch64):Bool {
    match context.assembler do {
        a64.Assembler.Pending => { true },
        a64.Assembler.Ready(_) => { false },
    }
};

class Shared { stage:USize, crc:Dsa[UByte] };

func baseline(shared:Shared) {
    let base = fixture.create(false);
    assert(pending(base), 730);
    assert(base.decode_one(shared.crc, 0u, 0u64).status == target.UNSUPPORTED, 731);
    assert(pending(base), 732);
    shared.stage = 1u;
    while shared.stage < 2u do { sleep(0u); };

    let blocked = base.assemble_one("crc32b w0, w1, w2"[..], 0u64);
    assert(blocked.status == target.UNSUPPORTED and blocked.used == 0u, 733);
    assert(not pending(base), 734);
    shared.stage = 3u;
    while shared.stage < 4u do { sleep(0u); };

    let recovered = base.assemble_one("add x0, x1, x2"[..], 0u64);
    assert(recovered.status == target.OK and recovered.used == 4u and recovered.data[3u] == 0x8bub, 735);
    assert(blocked.used == 0u and blocked.status == target.UNSUPPORTED, 736);
    shared.stage = 5u;
};

func with_features(shared:Shared) {
    while shared.stage < 1u do { sleep(0u); };
    let all = fixture.create(true);
    let decoded = all.decode_one(shared.crc, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, 737);
    let formatted = all.format(decoded.inst, 0u64);
    assert(formatted.len > 0u and pending(all), 738);
    shared.stage = 2u;
    while shared.stage < 3u do { sleep(0u); };

    assert(pending(all), 739);
    let encoded = all.assemble_one("crc32b w0, w1, w2"[..], 0u64);
    assert(encoded.status == target.OK and encoded.used == 4u, 740);
    let i = 0u;
    while i < shared.crc.len do {
        assert(encoded.data[i] == shared.crc[i], 741);
        i = i + 1u;
    };
    assert(not pending(all), 742);
    shared.stage = 4u;
    while shared.stage < 5u do { sleep(0u); };
    assert(all.format(decoded.inst, 0u64)[..] == formatted[..], 743);
    shared.stage = 6u;
};

func main():USize {
    let crc = Dsa[UByte; 4u];
    crc[0u] = 0x20ub;
    crc[1u] = 0x40ub;
    crc[2u] = 0xc2ub;
    crc[3u] = 0x1aub;
    let shared = Shared { stage = 0u, crc = crc };
    spawn($() { baseline(shared); });
    spawn($() { with_features(shared); });
    while shared.stage < 6u do { sleep(0u); };
    write_str("AArch64 lazy assembler and task-local contexts: OK\n");
    0u
};
