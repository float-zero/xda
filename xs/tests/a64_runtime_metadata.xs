import a64_fixture from "./a64_context";
import aarch64 from "../xda/isa/aarch64/context";
import words from "./a64_words";
import target from "../xda/core/target";
import dec from "../xda/isa/aarch64/decode";
import helpers from "../xda/gen/aarch64/helpers";
import model from "../xda/core/mc";
func check(a:aarch64.AArch64, word:USize) {
    let decoded = a.decode_one(words.Words.bytes(word), 0u, 0u64);
    assert(decoded.status == target.OK, 1);
    let encoded = a.encode_matched(decoded.inst);
    assert(encoded.status == target.OK and encoded.used == 4u, 2);
    let i = 0u;
    while i < 4u do {
        assert(encoded.data[i] == ((word >> (i * 8u)) & 255u) as UByte, 2);
        i = i + 1u;
    };
};
func run():USize {
    let a = a64_fixture.create(true);
    assert(a.regs.names.get(0u)[..] == "NoRegister"[..], 8);
    check(a, 0x8b020020u); check(a, 0xf9400420u); check(a, 0xd28000a0u);
    check(a, 0x52800020u); check(a, 0xd65f03c0u); check(a, 0xd503201fu);
    # SME tile indices are class members, not dynamically constructed names.
    let mi = model.mc();
    assert(dec.matrix_tile(a.ctx, 0u, 0u, mi) == dec.ST_SUCCESS, 3);
    assert(mi.reg(0u) == a.regs.class_reg(helpers.register_class(helpers.RegisterClass.MPR8), 0u), 4);
    mi.clear(); assert(dec.matrix_tile(a.ctx, 1u, 1u, mi) == dec.ST_SUCCESS, 5);
    assert(mi.reg(0u) == a.regs.class_reg(helpers.register_class(helpers.RegisterClass.MPR16), 1u), 6);
    mi.clear(); assert(dec.matrix_tile(a.ctx, 1u, 2u, mi) == dec.ST_FAIL, 7);
    write_str("A64 direct decoder/encoder and register classes: OK\n"); 0u
};

func main():USize { run() };
