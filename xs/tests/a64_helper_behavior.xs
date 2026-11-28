import a64_fixture from "./a64_context";
import target from "../xda/core/target";
import words from "./a64_words";
func run():USize {
    let a = a64_fixture.create(true);
    let good = a.assemble_one("fmov x3, v12.d[1]"[..], 0u64);
    assert(good.status == target.OK and words.Words.word(good.data) == 0x9eae0183u, 1);
    assert(a.assemble_one("fmov x3, v12.d[0]"[..], 0u64).status != target.OK, 2);
    write_str("A64 helper parameter behavior: OK\n"); 0u
};

func main():USize { run() };
