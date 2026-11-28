// Replace a disproved reference comparator with a valid observation for the same record.
// Preserve strict decode and print observations alongside the independent mode witnesses.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [stage, proofPath, replayPath, reviewPath, legacyPath, evexPath, output] = process.argv.slice(2);
assert(output, 'usage: x86_reference_mode_acceptance.mjs STAGE PROOF REPLAY REVIEW LEGACY_66 EVEX_W OUT');
const read = (path) => JSON.parse(readFileSync(path));
const sha = (path) => createHash('sha256').update(readFileSync(path)).digest('hex');
const { acceptanceFingerprint, evaluateAcceptance, readAcceptanceManifest } = await import(
  pathToFileURL(resolve(stage, 'tools/acceptance_gate.mjs'))
);
const manifest = readAcceptanceManifest(stage);
const inventoryPath = join(stage, 'audit/x86/acceptance-inventory.json');
assert.equal(sha(inventoryPath), manifest.get('audit/x86/acceptance-inventory.json'));
const inventory = read(inventoryPath);
const fingerprint = acceptanceFingerprint(stage, manifest);
const proof = read(proofPath);
const review = read(reviewPath);
const replay = read(replayPath);
assert.equal(proof.fingerprint, fingerprint);
assert.equal(review.summary.fingerprint, fingerprint);
assert.equal(sha(replayPath), proof.origins.currentReplay);
const controls = new Map(
  [
    ['legacy-66', legacyPath],
    ['evex-w', evexPath],
  ].map(([kind, path]) => [kind, new Map(read(path).projected.map((row) => [row.index, row]))])
);
const planned = new Map();
for (const row of review.openRecords) {
  for (const operation of ['decode', 'print']) {
    const operationReview = row.classifiedFailures[operation];
    if (!operationReview || !controls.has(operationReview.disposition)) continue;
    const witness = planned.get(operationReview.caseIndex) ?? { key: row.key, checks: [] };
    assert.equal(witness.key, row.key);
    witness.checks.push([operation, operationReview.disposition]);
    planned.set(operationReview.caseIndex, witness);
  }
}
const positives = new Map();
for (const row of replay.rows) {
  const { expected, actual } = row;
  if (
    !row.record ||
    !row.formatted ||
    actual.status !== 0 ||
    actual.uid !== expected.uid ||
    actual.size * 2 !== row.bytes.length
  )
    continue;
  if (!positives.has(expected.uid)) positives.set(expected.uid, new Map());
  const mode = row.mode + ':' + row.syntax;
  if (!positives.get(expected.uid).has(mode)) positives.get(expected.uid).set(mode, row);
}

const checkText = (text) =>
  text
    .trim()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ');
const artifact = 'audit/evidence/x86-reference-mode-oracle.json';
const meta = { schema: 1, arch: 'x86', fingerprint, oracle: proof.oracle, artifact };
const rawDigest = sha(proofPath);
const before = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(proof));
const corrected = new Set();
const replacements = [];
const cases = proof.cases.map((entry, caseIndex) => {
  const witness = planned.get(caseIndex);
  if (!witness) return entry;
  assert.equal(witness.key, entry.key);
  const index = +entry.key.split(':')[1];
  const raw = replay.rows[entry.origin];
  assert.equal(raw.index, entry.origin);
  assert.equal(raw.expected.uid, index);
  assert.notEqual(raw.actual.uid, raw.expected.uid);
  assert.equal(raw.actual.status, 0);
  assert.equal(raw.actual.size * 2, raw.bytes.length);
  const modes = positives.get(index);
  const positive =
    modes?.get(raw.mode + ':' + raw.syntax) ??
    [...(modes?.values() ?? [])].find((row) => row.syntax === raw.syntax) ??
    modes?.values().next().value;
  if (!positive) return entry;
  assert.equal(inventory.instructions[index].name, positive.expected.name);
  const checks = { ...entry.checks };
  const independent = {};
  for (const [operation, kind] of witness.checks) {
    const control = controls.get(kind).get(raw.index);
    assert(control?.passed);
    assert.equal(control.mode, raw.mode);
    assert.equal(control.source, raw.source);
    assert.equal(control.sourceRecord, raw.sourceRecord);
    assert.equal(control.originalBytes, raw.bytes);
    assert.equal(control.xdaUID, raw.actual.uid);
    assert.equal(control.xdaBytes, raw.actual.hex);
    assert.equal(control.assembled.uid, raw.actual.uid);
    assert.equal(control.decoded.uid, raw.actual.uid);
    assert.deepEqual(control.assembled.operands, control.decoded.operands);
    assert.equal(control.assembled.bytes, raw.actual.hex);
    assert.notDeepEqual(checks[operation].expected, checks[operation].actual);
    independent[operation] = { kind, projectedControl: control, strictComparison: checks[operation] };
    checks[operation] =
      operation === 'decode'
        ? {
            expected: { status: 0, id: positive.expected.uid, consumed: positive.bytes.length / 2 },
            actual: {
              status: positive.actual.status,
              id: positive.actual.uid,
              consumed: positive.actual.size,
            },
          }
        : {
            expected: positive.expected.addressText ?? positive.expected.text,
            actual: checkText(positive.actual.text),
          };
    assert.deepEqual(checks[operation].expected, checks[operation].actual);
  }
  corrected.add(entry.key);
  replacements.push({ key: entry.key, caseIndex, strictOrigin: raw.index, positiveOrigin: positive.index });
  return {
    ...entry,
    proofReferenceMode: { rawDigest, caseIndex, raw: entry, independent },
    bits: positive.mode,
    syntax: positive.syntax,
    source: positive.source,
    origin: positive.index,
    bytes: positive.bytes,
    operands: positive.expected.operands,
    checks,
  };
});
const evidence = {
  ...proof,
  referenceMode: { base: rawDigest, legacy: sha(legacyPath), evex: sha(evexPath), replacements },
  cases,
};
const after = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(evidence));
writeFileSync(output, JSON.stringify(evidence) + '\n');
console.log(
  JSON.stringify({
    fingerprint,
    records: corrected.size,
    replaced: replacements.length,
    closed: before.summary.open - after.summary.open,
    remainingOpen: after.summary.open,
  })
);
