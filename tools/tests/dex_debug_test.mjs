// Exercise events that release builds commonly strip and reject truncated operands.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const repo = fileURLToPath(new URL('../../', import.meta.url));
const xs = process.env.XS_BIN || path.join(homedir(), 'projs/xs/target-xda/release/xs');
const sample = readFileSync(path.join(repo, 'tools/tests/fixtures/dex/sample.dex'));
function decode(program) {
    const file = Buffer.concat([sample, Buffer.from(program)]);
    file.writeUInt32LE(file.length, 32);
    file.writeUInt32LE(file.length - file.readUInt32LE(108), 104);
    // The checked-in fixture generator places the code item at 260.
    file.writeUInt32LE(sample.length, 260 + 8);
    createHash('sha1').update(file.subarray(32)).digest().copy(file, 12);
    let a = 1, b = 0;
    for (const value of file.subarray(12)) { a = (a + value) % 65521; b = (b + a) % 65521; }
    file.writeUInt32LE((b * 65536 + a) >>> 0, 8);
    const run = spawnSync(xs, [path.join(repo, 'xs/tests/dex_debug_rows.xs')], { input: file, encoding: 'utf8' });
    if (run.error) throw run.error;
    return run;
}
const original = decode([10, 0, 7, 14, 3, 0, 1, 1, 1, 1, 2, 0x7f, 14, 5, 0, 6, 0, 8, 9, 0, 0]);
assert.equal(original.status, 0, original.stderr);
assert.equal(original.stdout, 'P+ 0 0\nL 0 0 10\nS 0 0 0 0 0 4294967295\nL 0 1 9\nE 0 1 0\nR 0 1 0\nE+ 0 1\nF 0 1 4294967295\n');
for (const bad of [[1, 0], [1, 1, 127, 0], [1, 0, 1, 127, 0], [1, 0, 3, 127, 0, 0, 0], [1, 0, 4, 0, 0, 0, 128]]) {
    const run = decode(bad);
    assert.notEqual(run.status, 0, JSON.stringify(bad));
}
console.log('DEX debug event and malformed stream tests passed');
