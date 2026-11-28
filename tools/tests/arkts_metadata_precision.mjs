import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { decodeDisassembly } from './arkts_semantics.mjs';

assert.equal(process.argv.length, 3, 'usage: node tools/tests/arkts_metadata_precision.mjs <DevEco gate output directory>');
const artifacts = path.resolve(process.argv[2]);
const repo = fileURLToPath(new URL('../../', import.meta.url));
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release',
    process.platform === 'win32' ? 'xs.exe' : 'xs');

function readCase(name) {
    return {
        bytes: readFileSync(path.join(artifacts, name + '.abc')),
        assembly: decodeDisassembly(readFileSync(path.join(artifacts, name + '.pa'))),
    };
}

function run(projection, bytes) {
    const result = spawnSync(xs, [path.join(repo, 'xs/tests', projection + '.xs')], {
        cwd: repo, input: bytes, encoding: 'utf8', timeout: 120_000,
    });
    if (result.error) throw result.error;
    return result;
}

function accepted(projection, bytes) {
    const result = run(projection, bytes);
    assert.equal(result.status, 0, result.stderr + result.stdout);
    return result.stdout;
}

function rejected(projection, bytes, diagnostic) {
    const result = run(projection, bytes);
    assert.notEqual(result.status, 0, 'corrupted input was accepted');
    assert.match(result.stderr + result.stdout, diagnostic);
}

function changed(input, write) {
    const bytes = Buffer.from(input);
    write(bytes);
    // Preserve file-level Adler-32 when testing entity-level validation.
    let low = 1, high = 0;
    for (const byte of bytes.subarray(12)) {
        low = (low + byte) % 65521;
        high = (high + low) % 65521;
    }
    bytes.writeUInt32LE(high * 65536 + low, 8);
    return bytes;
}

function address(assembly, pattern) {
    const match = pattern.exec(assembly);
    assert(match, `missing SDK evidence for ${pattern}`);
    return Number(match[1]);
}

const modules = readCase('modules');
const moduleOffset = address(modules.assembly, /\.record cases\.modules\.entry \{[^}]*moduleRecordIdx = (0x[\da-f]+)/s);
const requests = modules.bytes.readUInt32LE(moduleOffset + 4);
assert(requests > 0 && requests < 0xffff);
const regularImports = moduleOffset + 8 + 4 * requests;
assert(modules.bytes.readUInt32LE(regularImports) > 0);
assert(accepted('arkts_modules', modules.bytes).includes('\tNAMESPACE_IMPORT\t'));
const malformedModules = [
    [moduleOffset, 4, 0],
    [moduleOffset + 4, 4, 0xffffffff],
    [moduleOffset + 8, 4, 2],
    [regularImports + 4 + 8, 2, 0xffff],
];
for (const [offset, width, value] of malformedModules) {
    rejected('arkts_modules', changed(modules.bytes, bytes => bytes.writeUIntLE(value, offset, width)), /\b531\b/);
}

const objects = readCase('objects');
const actual = accepted('arkts_metadata', objects.bytes);
const firstClass = actual.split('\n').find(line => line.startsWith('C\t'));
assert(firstClass, 'missing baseline class');
const literal = Number(firstClass.split('\t').at(-1));
assert.equal(objects.bytes.readUInt32LE(literal), 2);
assert.equal(objects.bytes[literal + 4], 2);
rejected('arkts_metadata', changed(objects.bytes, bytes => bytes.writeUInt32LE(1, literal + 5)), /\b707\b/);

function hasMember(output, role, name) {
    const encoded = Buffer.from(name).toString('hex');
    return output.split('\n').some(line => line.startsWith('B\t') && line.endsWith(`\t${role}\t${encoded}`));
}

assert(hasMember(actual, 'instance-getter', 'offset'));
assert(hasMember(actual, 'instance-setter', 'offset'));
assert(hasMember(actual, 'instance', 'score'));

const binding = address(objects.assembly, /\tdefinegettersetterbyvalue[^\n]*offset: (0x[\da-f]+)/);
const branch = changed(objects.bytes, bytes => {
    // Replace the getter register store with a jump to the binding instruction.
    assert.equal(bytes[binding - 3], 0x61);
    assert.equal(bytes[binding - 1], 0x03);
    bytes[binding - 3] = 0x4d;
    bytes[binding - 2] = 3;
});
const joined = accepted('arkts_metadata', branch);
assert(!hasMember(joined, 'instance-getter', 'offset'));
assert(!hasMember(joined, 'instance-setter', 'offset'));
assert(!hasMember(joined, 'instance', 'score'));

const key = address(objects.assembly, /\tlda\.str "offset"[^\n]*offset: (0x[\da-f]+)/);
const unresolved = changed(objects.bytes, bytes => {
    // Replace the first string load with a non-string accumulator write and a register copy.
    assert.equal(bytes[key], 0x3e);
    bytes.set([0x03, 0x44, 0x00], key);
});
const withoutKey = accepted('arkts_metadata', unresolved);
assert(!hasMember(withoutKey, 'instance-getter', 'offset'));
assert(hasMember(withoutKey, 'instance-setter', 'offset'));
assert(hasMember(withoutKey, 'instance', 'score'));

console.log('ArkTS metadata precision: four malformed module records, one malformed class literal, branch and dynamic-key evidence checks passed');
