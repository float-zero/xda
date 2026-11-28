// Audit source records that the original X86 corpus did not select exactly.
import assert from 'node:assert/strict';
import { readFileSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';

const [baselinePath, replayPath, output] = process.argv.slice(2);
assert(output, 'usage: x86_source_coverage.mjs BASELINE REASSEMBLY_REPORT OUTPUT');
const load = path => {
  const bytes = readFileSync(path);
  return { sha256: createHash('sha256').update(bytes).digest('hex'), data: JSON.parse(bytes) };
};
const baseline = load(baselinePath);
const replay = load(replayPath);
const wanted = new Set(baseline.data.unresolved.assemble);
const evidence = new Map([...wanted].map(uid => [uid, []]));
const fixtures = new Map([...wanted].map(uid => [uid, new Set()]));
const references = new Map(baseline.data.cases.map(row => [row.id, row]));
const names = new Map();
const replayed = new Set();

const spelling = expected => expected.text.replace(/^\{vex\}\s+/, '');
const exactOperands = (left, right) =>
  Array.isArray(left) && Array.isArray(right) && JSON.stringify(left) === JSON.stringify(right);
const matchesLLVM = row => row.result?.assemble || row.result?.alternate?.exactMCOperands;

for (const row of baseline.data.cases) {
  if (!wanted.has(row.requestedUID)) continue;
  names.set(row.requestedUID, row.record);
  const alternatives = evidence.get(row.requestedUID);
  if (row.assembledUID === row.requestedUID && matchesLLVM(row))
    alternatives.push({ kind: 'exact-initial-source', case: row.id });
  if (row.skipped) fixtures.get(row.requestedUID).add(row.skipped);
}
for (const row of replay.data.cases) {
  const previous = references.get(row.reference?.case);
  assert(previous && wanted.has(row.requestedUID), 'replay row has no frozen reference');
  assert.equal(previous.expected.uid, row.requestedUID);
  assert.equal(previous.bits, row.bits);
  assert.equal(previous.variant, row.variant);
  assert.deepEqual({ ...previous.expected, hex: previous.hex }, Object.fromEntries(
    Object.entries(row.reference).filter(([key]) => key !== 'case')));
  if (row.skipped) fixtures.get(row.requestedUID).add(row.skipped);
  if (row.expected) replayed.add(row.requestedUID);
  if (!matchesLLVM(row) || !row.expected) continue;
  const original = row.reference;
  if (row.assembledUID === row.requestedUID && row.expected.uid === row.requestedUID &&
      exactOperands(original.operands, row.expected.operands)) {
    evidence.get(row.requestedUID).push({ kind: 'exact-reassembled-record', case: row.id, reference: previous.id });
  } else if (spelling(original) === spelling(row.expected) &&
      exactOperands(original.operands, row.expected.operands)) {
    evidence.get(row.requestedUID).push({ kind: 'equivalent-source-selection', case: row.id,
      reference: previous.id, selected: row.expected.uid });
  }
}

const records = [...wanted].map(uid => {
  const proven = evidence.get(uid);
  const name = names.get(uid);
  const exact = proven.filter(row => row.kind.startsWith('exact-'));
  const equivalent = proven.filter(row => row.kind === 'equivalent-source-selection');
  const status = exact.length ? 'exact' : equivalent.length ? 'equivalent' :
    replayed.has(uid) ? 'unproven-selection' : 'fixture-gap';
  return { uid, name, status, evidence: proven, fixtureDiagnostics: [...fixtures.get(uid)].sort() };
});
const counts = Object.fromEntries(Object.entries(Object.groupBy(records, row => row.status))
  .map(([key, rows]) => [key, rows.length]));
writeFileSync(output, JSON.stringify({ baseline: baseline.sha256, replay: replay.sha256, counts, records }, null, 2) + '\n');
console.log(JSON.stringify(counts));
