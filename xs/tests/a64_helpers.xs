import target from "../xda/core/target";
import a64_fixture from "./a64_context";
import words from "./a64_words";
import helpers from "../xda/gen/aarch64/helpers";
import sem from "../xda/isa/aarch64/semantics";
func run():USize {
    let a = a64_fixture.create(true);
    let pattern = helpers.parse_sve_pattern("vl64"[..]);
    assert(pattern != helpers.SVEPattern.Unknown and pattern.name()[..] == "vl64"[..], 1);
    assert(helpers.parse_sve_pattern("vl65"[..]) == helpers.SVEPattern.Unknown, 2);
    let good = a.assemble_one("ldr w3, =0xf0000"[..], 0u64);
    assert(good.status == target.OK and words.Words.word(good.data) == 0x52a001e3u, 3);
    assert(a.assemble_one("ldr x4, =0x11223344"[..], 0u64).status == target.UNSUPPORTED, 4);
    assert(a.assemble_one("ldr w4, =0x100000000"[..], 0u64).status == target.OPERAND_ERROR, 5);
    assert(a.assemble_one("nop"[..], 0u64).status == target.OK, 6);
    write_str("A64 generated operand identities and literal pseudos: OK\n");
    0u
};
func main():USize { run() };
