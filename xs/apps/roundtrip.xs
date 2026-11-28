# Hex-word test input -> current byte API -> text -> bytes.
import stream from "../xda/stream";
import api from "../xda/api";
import target from "../xda/core/target";
import words from "../tests/a64_words";
import itoa from "std/itoa";
func hex32(text:StrView):USize {
    let value = 0u; let i = 0u;
    while i < text.len do {
        let b = text[i] as USize;
        let digit = if b <= 57u then { b - 48u } else { if b >= 97u then { b - 87u } else { b - 55u } };
        assert(digit < 16u, 1001);
        value = (value << 4u) | digit; i = i + 1u;
    };
    value
};
func main():USize {
    let config = target.a64();
    config.all_features = true;
    let context = api.Context.create(config);
    let input = stream.read_all(); let at = 0u;
    let passed = 0u; let failed = 0u; let skipped = 0u;
    while at < input.used do {
        while at < input.used and input.data[at] <= 32ub do { at = at + 1u; };
        let start = at;
        while at < input.used and input.data[at] > 32ub do { at = at + 1u; };
        if at == start then { break; };
        let word = hex32(input.data[start..at]);
        let decoded = context.decode_one(words.Words.bytes(word), 0u, 0u64);
        if decoded.status != target.OK then { skipped = skipped + 1u; continue; };
        let text = context.format(decoded.inst, 0u64);
        let encoded = context.assemble_one(text[..], 0u64);
        if encoded.status == target.OK and encoded.used == 4u and words.Words.word(encoded.data) == word then {
            passed = passed + 1u;
        } else {
            failed = failed + 1u; write_str("FAIL "); write_str(text[..]); write_str("\n");
        };
    };
    write_str("pass="); write_str(itoa.utoa(passed)[..]);
    write_str(" failed="); write_str(itoa.utoa(failed)[..]);
    write_str(" skipped="); write_str(itoa.utoa(skipped)[..]); write_str("\n");
    assert(failed == 0u, 1000); 0u
};
