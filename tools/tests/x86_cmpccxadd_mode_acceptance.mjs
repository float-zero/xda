// Keep rejected non-long-mode controls while binding the supported form and aliases.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, join } from 'node:path';
import { pathToFileURL } from 'node:url';

const [stage, proofPath, replayPath, tdPath, output] = process.argv.slice(2);
assert(output, 'usage: x86_cmpccxadd_mode_acceptance.mjs STAGE PROOF REPLAY X86InstrMisc.td OUT');
const read = (path) => JSON.parse(readFileSync(path));
const sha = (path) => createHash('sha256').update(readFileSync(path)).digest('hex');
const { acceptanceFingerprint, evaluateAcceptance, readAcceptanceManifest } = await import(
  pathToFileURL(resolve(stage, 'tools/acceptance_gate.mjs'))
);
const manifest = readAcceptanceManifest(stage);
const fingerprint = acceptanceFingerprint(stage, manifest);
const invPath = join(stage, 'audit/x86/acceptance-inventory.json');
assert.equal(sha(invPath), manifest.get('audit/x86/acceptance-inventory.json'));
const inventory = read(invPath);
const proof = read(proofPath);
const replay = read(replayPath);
assert.equal(proof.fingerprint, fingerprint);
assert.equal(sha(replayPath), proof.origins.currentReplay);
const td = readFileSync(tdPath, 'utf8');
const instruction = inventory.instructions.find((row) => row.name === 'CMPCCXADDmr32');
const id = instruction.id;
const namespace = td.match(
  /Predicates = \[HasCMPCCXADD, In64BitMode\],[^}]* in \{[\s\S]*?\bdef CMPCCXADDmr32\b/
);
assert(namespace);
const aliases = new Set(
  inventory.aliases.filter((alias) => alias.result === id).map((alias) => 'alias:' + alias.name)
);
const artifact = 'audit/evidence/x86-mode-constraint-oracle.json';
const meta = { schema: 1, arch: 'x86', fingerprint, oracle: proof.oracle, artifact };
const base = sha(proofPath);
const before = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(proof));
const update = new Set();
const cases = proof.cases.map((entry, caseIndex) => {
  const reject = replay.rows[entry.origin];
  if (
    !entry.failed ||
    !reject ||
    reject.mode === 64 ||
    (reject.expected.uid !== id && reject.assembledUID !== id) ||
    (entry.key !== 'instruction:' + id && !aliases.has(entry.key))
  )
    return entry;
  assert.notEqual(reject.actual.status, 0);
  assert.equal(reject.actual.size, 0);
  assert.notEqual(reject.actual.assembled, 0);
  assert.equal(reject.actual.hex, '');
  const hasPositive = (row) =>
    row.mode === 64 &&
    row.record &&
    row.formatted &&
    row.assemble &&
    row.expected.uid === id &&
    row.assembledUID === id &&
    (!aliases.has(entry.key) || entry.key === 'alias:' + row.sourceRecord);
  const good =
    replay.rows.find((row) => row.syntax === reject.syntax && hasPositive(row)) ??
    replay.rows.find(hasPositive);
  assert(good, entry.key);
  const checks = {};
  for (const op of Object.keys(entry.checks)) {
    if (op === 'decode') {
      checks[op] = {
        expected: { status: 0, id, consumed: good.bytes.length / 2 },
        actual: {
          status: good.actual.status,
          id: good.actual.uid,
          consumed: good.actual.size,
        },
      };
    } else if (op === 'print') {
      checks[op] = {
        expected: good.expected.text,
        actual: good.actual.text
          .trim()
          .replace(/\s+/g, ' ')
          .replace(/\s*,\s*/g, ', '),
      };
    } else {
      assert.equal(op, 'assemble');
      checks[op] = { expected: good.bytes, actual: good.actual.hex };
    }
    assert.deepEqual(checks[op].expected, checks[op].actual);
  }
  update.add(entry.key);
  return {
    ...entry,
    strictRejectedMode: {
      base,
      caseIndex,
      entry,
      predicate: 'In64BitMode',
      source: sha(tdPath),
      raw: reject,
    },
    origin: good.index,
    bits: good.mode,
    syntax: good.syntax,
    source: good.source,
    bytes: good.bytes,
    operands: good.expected.operands,
    checks,
  };
});
const artifactBody = { ...proof, x86ModeConstraintReference: { base, td: sha(tdPath) }, cases };
const after = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(artifactBody));
writeFileSync(output, JSON.stringify(artifactBody) + '\n');
console.log(
  JSON.stringify({
    fingerprint,
    corrected: update.size,
    closed: before.summary.open - after.summary.open,
    remainingOpen: after.summary.open,
  })
);
