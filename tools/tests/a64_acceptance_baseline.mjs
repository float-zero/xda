// Recheck independently assembled AArch64 witnesses against a candidate public target Context.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { mkdirSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve, sep } from 'node:path';
import { assembleA64Reference, decodeA64Reference, replayA64 } from './a64_acceptance_probe.mjs';
import { acceptanceFingerprint, readAcceptanceManifest } from '../acceptance_gate.mjs';

const [stageArg, witnessFile, attributeFile] = process.argv.slice(2);
assert(
  stageArg && witnessFile && attributeFile,
  'usage: a64_acceptance_baseline.mjs STAGE WITNESSES.json ATTRIBUTES.json'
);
const stage = realpathSync(stageArg);
const root = resolve(import.meta.dirname, '../..');
assert(stage !== root && !stage.startsWith(root + sep), 'acceptance baseline requires an external stage');
const manifest = readAcceptanceManifest(stage);
const fingerprint = acceptanceFingerprint(stage, manifest);
const build = process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda');
const xs = realpathSync(process.env.XS_BIN || join(homedir(), 'projs/xs/target-xda/release/xs'));
const llvm = realpathSync(process.env.XDA_ORACLE_LLVM_MC || join(build, 'oracle-llvm17-build/bin/llvm-mc'));
const digest = (bytes) => createHash('sha256').update(bytes).digest('hex');
assert(
  readFileSync(join(stage, 'TOOLS.sha256'), 'utf8')
    .split('\n')
    .some((line) => line.startsWith(digest(readFileSync(xs)) + '  ')),
  'XS compiler is absent from the candidate tool identity'
);

const oracle = { tool: 'llvm-mc', version: '17.0.6', binary: digest(readFileSync(llvm)) };
const evidenceDir = join(stage, 'audit/evidence');
mkdirSync(evidenceDir, { recursive: true });
const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'));
const witnesses = readJson(witnessFile);
const attributes = readJson(attributeFile);
assert(Array.isArray(witnesses) && witnesses.length > 0 && Array.isArray(attributes));
const inputBytes = (row) => row.raw?.raw ?? row.hex;
const args = ['--triple=aarch64-none-eabi', '--mattr=' + attributes.join(',')];
function run(tool, extra, input) {
  const output = spawnSync(tool, extra, {
    input,
    encoding: 'utf8',
    timeout: 1200000,
    maxBuffer: 32 * 1024 * 1024,
  });
  assert.ifError(output.error);
  assert.equal(output.status, 0, output.stderr);
  return output.stdout;
}
assert.match(run(llvm, ['--version']), /LLVM version 17\.0\.6\b/);

const records = decodeA64Reference(llvm, args, witnesses.map(inputBytes), run);
const assemble = (statements) => assembleA64Reference(llvm, args, statements, run);

const referenceBytes = assemble(witnesses.map((row) => row.preferred));
const actual = replayA64(
  stage,
  xs,
  witnesses.map((witness) => {
    const input = inputBytes(witness);
    assert.match(input, /^[0-9a-f]{8}$/);
    assert.equal(Buffer.from(input, 'hex').readUInt32LE(), witness.word);
    return { input, text: witness.preferred };
  }),
  run
);

function normalize(text) {
  return text.trim().replace(/\s+/g, ' ');
}
const cases = actual.map((got, index) => {
  const reference = records[index];
  const witness = witnesses[index];
  const expectedBytes = referenceBytes[index];
  assert.equal(reference.uid, witness.uid, 'LLVM decoded a different witness identity');
  assert.equal(reference.name, witness.name);
  assert.equal(expectedBytes, witness.hex);
  const expectedText = normalize(reference.text);
  const actualText = normalize(got.text);
  let print = {
    method: 'canonical-text',
    expected: expectedText,
    actual: actualText,
    reason: 'canonical printer text differs from LLVM',
  };
  if (expectedText !== actualText && actualText) {
    // Preserve each differing spelling and its independently checked encoding in the artifact.
    try {
      const [reassembled] = assemble([got.text]);
      print = {
        method: 'llvm-reassembly',
        expected: witness.hex,
        actual: reassembled,
        llvmText: reference.text,
        xsText: got.text,
        reason: 'printed syntax reassembles to a different LLVM encoding',
      };
    } catch {
      print.reason = 'LLVM rejected the printed spelling';
    }
  }
  return {
    key: 'instruction:' + reference.uid,
    input: inputBytes(witness),
    llvmCanonicalEncoding: expectedBytes,
    llvmUID: reference.uid,
    assembly: witness.preferred,
    record: reference.name,
    checks: {
      decode: {
        expected: { status: 0, id: reference.uid, consumed: 4 },
        actual: { status: got.status, id: got.id, consumed: got.consumed },
        reason: 'decode status, UID or length differs',
      },
      print,
      assemble: { expected: expectedBytes, actual: got.bytes, reason: 'assembled bytes differ from LLVM' },
    },
  };
});

assert.equal(acceptanceFingerprint(stage, manifest), fingerprint, 'candidate changed during oracle replay');
const artifact = 'audit/evidence/aarch64-physical.json';
const files = new Map([
  [
    artifact,
    JSON.stringify(
      { schema: 1, arch: 'aarch64', oracle, fingerprint, mode: 'AArch64-LE', address: 0, attributes, cases },
      null,
      2
    ) + '\n',
  ],
  [
    'audit/acceptance-aarch64.json',
    JSON.stringify({ schema: 1, arch: 'aarch64', oracle, fingerprint, artifact }, null, 2) + '\n',
  ],
]);
for (const [path, contents] of files) {
  assert(!manifest.has(path), 'candidate already has acceptance evidence: ' + path);
  writeFileSync(join(stage, path), contents, { flag: 'wx' });
  manifest.set(path, digest(contents));
}
writeFileSync(
  join(stage, 'SHA256SUMS'),
  [...manifest].map(([path, sha]) => sha + '  ' + path).join('\n') + '\n'
);
console.log('AArch64 recorded ' + cases.length + ' independent physical witnesses');
