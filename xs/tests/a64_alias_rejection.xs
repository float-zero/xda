import a64_fixture from "./a64_context";
import target from "../xda/core/target";
import instruction from "../xda/core/instruction";
import generated from "../xda/gen/aarch64/writer";
import strbuf from "std/strbuf";
import words from "./a64_words";
func run():USize {
    let context = a64_fixture.create(true);
    let decoded = context.decode_one(words.Words.bytes(0xeb25089fu), 0u, 0u64);
    assert(decoded.status == target.OK, 980);
    let text = context.format(decoded.inst, 0u64);
    assert(text.len > 0u, 983);
    decoded.inst.used = 2u;
    let buffer = strbuf.StrBuf.create(64u);
    let raw = instruction.lower(decoded.inst, decoded.inst.opcode.aarch64() as USize);
    assert(not generated.print(context.printer, raw, 0u64, buffer), 981);
    assert(buffer.size() == 0u, 982);
    write_str("incomplete instruction rejected without partial output: OK\n");
    0u
};
func main():USize { run() };
