// Replay the locked Class fixtures without XNI or executing Java classes.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../../', import.meta.url));
const base = path.join(root, 'tests/obj/classfile');
const manifest = JSON.parse(fs.readFileSync(path.join(base, 'manifest.json'), 'utf8'));
const frames = [];
for (const {file, sha256} of manifest.files) {
    const data = fs.readFileSync(path.join(base, 'fixtures', file));
    assert.equal(crypto.createHash('sha256').update(data).digest('hex'), sha256, file);
    const width = Buffer.alloc(4);
    width.writeUInt32BE(data.length);
    frames.push(width, data);
}
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const test = spawnSync(xs, [path.join(root, 'xs/tests/class_fixtures.xs')],
    {input: Buffer.concat(frames), encoding:'utf8', timeout:120000, maxBuffer:4*1024*1024});
assert.equal(test.status, 0, test.error?.message || test.stderr || test.stdout);
console.log(`JVM fixtures ${manifest.files.length}: ${test.stdout.trim()}`);
