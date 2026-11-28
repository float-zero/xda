// Rebind the EVEX displacement checks whose LLVM 17 reference changes in 16-bit mode.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [stage, proofPath, reviewPath, replayPath, mc, output] = process.argv.slice(2);
assert(output, 'usage: x86_projected_address_acceptance.mjs STAGE PROOF REVIEW REPLAY LLVM_MC OUT');
const read = (path) => JSON.parse(readFileSync(path));
const sha = (path) => createHash('sha256').update(readFileSync(path)).digest('hex');
const { acceptanceFingerprint, evaluateAcceptance, readAcceptanceManifest } = await import(
  pathToFileURL(resolve(stage, 'tools/acceptance_gate.mjs'))
);
const manifest = readAcceptanceManifest(stage);
const fingerprint = acceptanceFingerprint(stage, manifest);
const inventoryPath = join(stage, 'audit/x86/acceptance-inventory.json');
assert.equal(sha(inventoryPath), manifest.get('audit/x86/acceptance-inventory.json'));
const inventory = read(inventoryPath);
const proof = read(proofPath);
const review = read(reviewPath);
const replay = read(replayPath);
assert.equal(proof.fingerprint, fingerprint);
assert.equal(review.summary.fingerprint, fingerprint);
assert.equal(sha(replayPath), proof.origins.currentReplay);
assert.equal(sha(mc), proof.oracle.binary);
const original = sha(proofPath);
const artifact = 'audit/evidence/x86-projected-address-oracle.json';
const meta = { schema: 1, arch: 'x86', fingerprint, oracle: proof.oracle, artifact };
const before = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(proof));

function memoryTuple(triple, prefix, text) {
  const args = ['--triple=' + triple, '--show-inst', '--show-encoding', '--output-asm-variant=1'];
  const r = spawnSync(mc, args, {
    input: prefix + '.intel_syntax noprefix\n' + text + '\n',
    encoding: 'utf8',
    timeout: 5000,
  });
  assert.ifError(r.error);
  assert.equal(r.status, 0, r.stderr);
  const operands = [...r.stdout.matchAll(/<MCOperand ([^>]+)>/g)].map((m) => m[1]).slice(1);
  assert.equal(operands.length, 5);
  return operands;
}
const originalTuple = memoryTuple('i386', '.code16\n', 'lea ax, [bx + si + 64]');
const projectedTuple = memoryTuple('x86_64', '', 'lea rax, [rax + 64]');
const checkedFields = originalTuple.map((source, i) => ({ source, projected: projectedTuple[i] }));
assert.equal(checkedFields.filter((field) => field.source !== field.projected).length, 2);
const alternatives = new Map(
  review.alternates
    .filter((row) => row.disposition === 'projected-address-typed-match')
    .map((row) => [row.index, row])
);
const required = new Map();
for (const row of review.openRecords) {
  const check = row.classifiedFailures.assemble;
  if (check?.disposition === 'projected-address-typed-match') required.set(check.caseIndex, row.key);
}

const converted = new Set();
const cases = proof.cases.map((entry, caseIndex) => {
  if (!required.has(caseIndex)) return entry;
  assert.equal(entry.key, required.get(caseIndex));
  const row = replay.rows[entry.origin];
  const old = alternatives.get(row.index);
  const control = old.oracle;
  assert.deepEqual(old.actual, row.actual);
  assert.equal(old.source, row.source);
  assert.equal(row.mode, 16);
  assert.equal(control.mode, row.mode);
  assert.equal(control.sourceRecord, row.sourceRecord);
  assert.equal(row.mode, entry.bits);
  assert.equal(row.syntax, entry.syntax);
  assert.equal(control.originalBytes, row.bytes);
  assert.equal(control.xdaBytes, row.actual.hex);
  assert.equal(row.actual.assembled, 0);
  assert.equal(control.assembled.bytes, row.actual.hex);
  assert.equal(control.assembled.uid, row.assembledUID);
  assert.equal(control.originalUID, row.assembledUID);
  assert.equal(control.decoded.uid, row.assembledUID);
  const physical = inventory.instructions[row.assembledUID];
  assert.equal(physical.name, control.assembled.name);
  const sourceProjection =
    row.syntax === 1
      ? row.source.replace('[bx + si + 64]', '[rax + 64]')
      : row.source.replace('64(%bx,%si)', '64(%rax)');
  assert.notEqual(sourceProjection, row.source);
  assert.equal(sourceProjection, control.input);
  assert.match(row.actual.hex, /^62/);
  assert.equal(Number.parseInt(row.actual.hex.slice(10, 12), 16) & 0xc7, 0x40);
  const check = entry.checks.assemble;
  assert.equal(check.expected, control.originalBytes);
  assert.equal(check.actual, row.actual.hex);
  const normalize = [...control.originalOperands];
  let addressAt = -1;
  for (let i = 0; i <= normalize.length - originalTuple.length; i++) {
    const current = normalize.slice(i, i + originalTuple.length);
    if (JSON.stringify(current) !== JSON.stringify(originalTuple)) continue;
    assert.equal(addressAt, -1);
    addressAt = i;
  }
  assert.notEqual(addressAt, -1);
  normalize.splice(addressAt, originalTuple.length, ...projectedTuple);
  assert.deepEqual(normalize, control.assembled.operands);
  assert.deepEqual(normalize, control.decoded.operands);
  const expected = { uid: row.assembledUID, operands: normalize };
  const actual = { uid: control.decoded.uid, operands: control.decoded.operands };
  converted.add(entry.key);
  return {
    ...entry,
    strictProjection: {
      original,
      caseIndex,
      raw: check,
      originalMode: 16,
      oracleMode: 64,
      addressAt,
      originalTuple,
      projectedTuple,
      oracle: control,
    },
    checks: {
      ...entry.checks,
      assemble: {
        method: 'llvm-mc-operands',
        expectedBytes: check.expected,
        observedBytes: check.actual,
        expected,
        actual,
      },
    },
  };
});
const evidence = {
  ...proof,
  projectedAddresses: { base: original, review: sha(reviewPath), replay: sha(replayPath) },
  cases,
};
const after = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(evidence));
writeFileSync(output, JSON.stringify(evidence) + '\n');
console.log(
  JSON.stringify({
    fingerprint,
    bound: converted.size,
    closed: before.summary.open - after.summary.open,
    remainingOpen: after.summary.open,
  })
);
