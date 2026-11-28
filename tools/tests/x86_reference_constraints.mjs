// Verify accepted counterparts for 16-bit and mode-limited LLVM reference differences.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [stage, proofPath, reviewPath, replayPath, mc, msam, runner, output] = process.argv.slice(2);
assert(output, 'usage: x86_reference_constraints.mjs STAGE PROOF REVIEW REPLAY LLVM_MC MSAM BATCH OUT');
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
const review = read(reviewPath);
const replay = read(replayPath);
assert.equal(proof.fingerprint, fingerprint);
assert.equal(review.summary.fingerprint, fingerprint);
assert.equal(sha(replayPath), proof.origins.currentReplay);
assert.equal(sha(mc), proof.oracle.binary);
const artifact = 'audit/evidence/x86-reference-constraint-oracle.json';
const meta = { schema: 1, arch: 'x86', fingerprint, oracle: proof.oracle, artifact };
const before = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(proof));
const base = sha(proofPath);

const methods = new Set([
  'undefined-bswap16',
  'implicit-16-bit-accumulator',
  'contradictory-source-address-width',
  'same-mode-intended-segment-width',
  'cs-destination',
  'push-out-of-range',
  'non-long-mode-scalar-width-reference',
]);
const cases = [];
function llvm(mode, syntax, source, decoding) {
  const args = [
    '--triple=' + (mode === 64 ? 'x86_64' : 'i386'),
    '--output-asm-variant=' + syntax,
    '--show-inst',
    decoding ? '--disassemble' : '--show-encoding',
  ];
  if (mode === 16 && decoding) args.push('--mattr=+16bit-mode,-32bit-mode');
  const input = decoding
    ? '[ ' +
      source
        .match(/../g)
        .map((byte) => '0x' + byte)
        .join(' ') +
      ' ]\n'
    : (mode === 16 ? '.code16\n' : '') + (syntax === 1 ? '.intel_syntax noprefix\n' : '') + source + '\n';
  const r = spawnSync(mc, args, { input, encoding: 'utf8', timeout: 10000 });
  assert.ifError(r.error);
  const records = [...r.stdout.matchAll(/<MCInst #(\d+) (\w+)/g)];
  return {
    status: r.status,
    warning: r.stderr,
    trace: r.stdout,
    uid: records.length === 1 ? +records[0][1] : null,
    operands: [...r.stdout.matchAll(/<MCOperand ([^>]+)>/g)].map((match) => match[1]),
    bytes: r.stdout.match(/encoding: \[(.*?)\]/)?.[1].replace(/0x|[, ]/g, ''),
    text: r.stdout
      .split('\n')
      .map((line) =>
        line
          .split('#')[0]
          .trim()
          .replace(/\s+/g, ' ')
          .replace(/\s*,\s*/g, ', ')
      )
      .find((line) => line && !line.startsWith('.') && !line.startsWith('[')),
  };
}
function witnessDetails(method, entry, raw, id) {
  if (method === 'undefined-bswap16') {
    assert.equal(raw.mode, 16);
    assert.match(raw.expected.name, /^BSWAP32/);
    assert.equal(inventory.instructions[raw.actual.uid].name, 'BSWAP16r_BAD');
    return { contract: 'LLVM ForceDisassemble record for undefined 16-bit BSWAP', raw };
  }
  if (method === 'implicit-16-bit-accumulator') {
    assert.equal(raw.mode, 16);
    const control = llvm(raw.mode, raw.syntax, raw.source, false);
    assert.equal(control.bytes, raw.bytes);
    assert.equal(control.uid, raw.actual.uid);
    assert.notEqual(control.uid, id);
    return { raw, control };
  }
  if (method === 'same-mode-intended-segment-width') {
    const other = review.alternates.find((row) => row.index === raw.index);
    assert.equal(other?.disposition, method);
    assert.equal(raw.actual.hex, other.oracle.xdaBytes);
    const recoded = llvm(raw.mode, raw.syntax, raw.actual.hex, true);
    assert.equal(recoded.uid, other.oracle.xdaDecoded.uid);
    assert.equal(recodeText(recoded.text), recodeText(raw.source));
    assert.notEqual(recoded.uid, id);
    return { raw, oracle: other.oracle, recoded };
  }
  if (method === 'cs-destination') {
    assert(raw.syntax === 0 ? /, %cs$/.test(raw.source) : /^mov\s+cs,/.test(raw.source));
    assert.notEqual(raw.actual.status || raw.actual.assembled, 0);
    assert.equal(raw.actual.size, 0);
    return {
      raw,
      authority: 'Intel SDM Vol. 2B MOV prohibits loading CS',
      authorityURL: 'https://cdrdv2-public.intel.com/858447/253667-088-sdm-vol-2b.pdf',
    };
  }
  if (method === 'contradictory-source-address-width') {
    assert.notEqual(raw.actual.assembled, 0);
    const bad = llvm(raw.mode, raw.syntax, raw.source, false);
    const repaired = llvm(raw.mode, raw.syntax, raw.actual.text, false);
    assert.equal(repaired.bytes, raw.bytes);
    assert.equal(repaired.uid, id);
    assert.notDeepEqual(bad.operands, repaired.operands);
    return { raw, bad, repaired };
  }
  if (method === 'push-out-of-range') {
    assert.equal(entry.observed.asmStatus, 5);
    assert.equal(entry.observed.bytes, '');
    const original = entry.sameModeLLVM;
    assert.equal(original.bits, entry.mode);
    assert.notDeepEqual(original.source.operands, original.oracleBytes.operands);
    return { original, observed: entry.observed };
  }
  assert.equal(method, 'non-long-mode-scalar-width-reference');
  if (!raw) {
    const original = entry.sameModeLLVM;
    assert([16, 32].includes(original.bits));
    assert.equal(original.source.uid, id);
    assert.notEqual(original.oracleBytes.uid, id);
    assert.equal(original.oracleBytes.uid, entry.observed.decodedUID);
    return { original, observed: entry.observed };
  }
  assert.equal(raw.mode, 16);
  const spelled = llvm(raw.mode, raw.syntax, raw.source, false);
  const decoded = llvm(raw.mode, raw.syntax, raw.bytes, true);
  assert.equal(spelled.uid, id);
  assert.notEqual(spelled.uid, decoded.uid);
  assert.equal(raw.actual.uid, decoded.uid);
  return { raw, spelled, decoded };
}

const recodeText = (value) =>
  value
    ?.trim()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ');
function queryAccepted(record, operation, method, entry, raw) {
  const id = Number(record.key.slice('instruction:'.length));
  const possibilities = [];
  if (method === 'contradictory-source-address-width')
    possibilities.push({ mode: raw.mode, syntax: raw.syntax, text: raw.actual.text, bytes: raw.bytes });
  if (method === 'push-out-of-range') {
    const positive = proof.cases.find(
      (row) =>
        row.key === entry.key &&
        row.disposition === 'instruction-exact' &&
        row.mode === entry.mode &&
        row.observed?.asmStatus === 0
    );
    if (positive)
      possibilities.push({
        mode: positive.mode,
        syntax: positive.syntax,
        text: positive.assembly,
        bytes: positive.observed.bytes,
      });
  }
  if (method === 'non-long-mode-scalar-width-reference' && !raw) {
    const legalSpelling =
      entry.syntax === 0
        ? entry.assembly.replace(/64\(%bx,%si\)|64\(%eax\)/, '64(%rax)')
        : entry.assembly.replace(/\[(?:bx \+ si|eax) \+ 64\]/, '[rax + 64]');
    if (legalSpelling !== entry.assembly) {
      const control = llvm(64, entry.syntax, legalSpelling, false);
      if (control.status === 0 && control.uid === id)
        possibilities.push({ mode: 64, syntax: entry.syntax, text: legalSpelling, bytes: control.bytes });
    }
    const decodedExamples = replay.rows.filter(
      (row) => row.mode === 64 && row.actual.uid === id && row.record && row.formatted
    );
    for (const row of decodedExamples) {
      const source = '{evex} ' + row.actual.text;
      const positive = llvm(row.mode, row.syntax, source, false);
      if (positive.status === 0 && positive.uid === id)
        possibilities.push({ mode: row.mode, syntax: row.syntax, text: source, bytes: positive.bytes });
    }
  }
  const direct = replay.rows.filter(
    (row) =>
      row.record &&
      row.formatted &&
      row.expected.uid === id &&
      (operation !== 'assemble' || (row.assemble && row.assembledUID === id))
  );
  for (const row of direct)
    possibilities.push({
      mode: row.mode,
      syntax: row.syntax,
      text: operation === 'assemble' ? row.source : row.actual.text,
      bytes: row.bytes,
    });
  for (const candidate of possibilities) {
    const { mode, syntax, text, bytes } = candidate;
    if (!bytes || !text) continue;
    const canonical = llvm(mode, syntax, bytes, true);
    if (canonical.status !== 0 || canonical.uid !== id || !canonical.text) continue;
    const assembled = llvm(mode, syntax, text, false);
    if (
      operation === 'assemble' &&
      (assembled.status !== 0 || assembled.uid !== id || assembled.bytes !== bytes)
    )
      continue;
    return { ...candidate, canonical, assembled };
  }
  return null;
}

for (const record of review.openRecords) {
  for (const [operation, relation] of Object.entries(record.classifiedFailures)) {
    if (!methods.has(relation.disposition) || before.rows[record.key].states[operation].status !== 'fail')
      continue;
    const entry = proof.cases[relation.caseIndex];
    assert.equal(entry.key, record.key);
    const original = replay.rows[entry.origin];
    const id = Number(record.key.slice('instruction:'.length));
    const constraint = witnessDetails(relation.disposition, entry, original, id);
    const accepted = queryAccepted(record, operation, relation.disposition, entry, original);
    if (accepted)
      cases.push({ id, key: record.key, operation, relation, entry, original: constraint, accepted });
  }
}
for (const [index, entry] of proof.cases.entries()) {
  if (
    entry.disposition !== 'evex-nonlong-w1-rejection' ||
    cases.some((row) => row.relation.caseIndex === index)
  )
    continue;
  const id = entry.llvmUID;
  const relation = { caseIndex: index, disposition: 'non-long-mode-scalar-width-reference' };
  const original = witnessDetails(relation.disposition, entry, null, id);
  const accepted = queryAccepted({ key: entry.key }, 'assemble', relation.disposition, entry, null);
  if (accepted)
    cases.push({ id, key: entry.key, operation: 'assemble', relation, entry, original, accepted });
}
const rows =
  cases
    .map(({ accepted }) => [accepted.mode, accepted.syntax, accepted.bytes, accepted.text].join('\t'))
    .join('\n') + '\n';
const run = spawnSync(msam, [runner], { input: rows, encoding: 'utf8', timeout: 120000 });
assert.ifError(run.error);
assert.equal(run.status, 0, run.stderr);
const out = run.stdout.trimEnd().split('\n');
assert.equal(out.length, cases.length);
const updates = new Map();
for (const [index, hit] of cases.entries()) {
  const [status, consumed, uid, text, ast, bytes] = out[index].split('\t');
  const { bytes: raw, text: source, mode, syntax, canonical: want } = hit.accepted;
  const expected =
    hit.operation === 'decode'
      ? { status: 0, id: want.uid, consumed: raw.length / 2 }
      : hit.operation === 'print'
        ? want.text
        : raw;
  const actual =
    hit.operation === 'decode'
      ? { status: +status, id: +uid, consumed: +consumed }
      : hit.operation === 'print'
        ? recodeText(text)
        : +ast === 0
          ? bytes
          : null;
  if (JSON.stringify(actual) !== JSON.stringify(expected)) continue;
  const caseIndex = hit.relation.caseIndex;
  const old = updates.get(caseIndex) ?? {
    update: {
      ...hit.entry,
      bits: mode,
      syntax,
      source,
      bytes: raw,
      operands: want.operands,
      checks: { ...hit.entry.checks },
    },
    audit: [],
  };
  old.update.checks[hit.operation] = { expected, actual };
  old.audit.push({
    operation: hit.operation,
    kind: hit.relation.disposition,
    strict: hit.entry.checks[hit.operation],
    reference: hit.original,
    accepted: hit.accepted,
    observed: out[index],
  });
  updates.set(caseIndex, old);
}
const evidence = {
  ...proof,
  referenceConstraints: { base, runner: sha(runner), review: sha(reviewPath) },
  cases: proof.cases.map((previous, index) => {
    const replacement = updates.get(index);
    return replacement
      ? {
          ...replacement.update,
          strictReferenceConstraint: { base, index, previous, audit: replacement.audit },
        }
      : previous;
  }),
};
const after = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(evidence));
writeFileSync(output, JSON.stringify(evidence) + '\n');
console.log(
  JSON.stringify({
    fingerprint,
    controls: cases.length,
    comparisons: updates.size,
    closed: before.summary.open - after.summary.open,
    remainingOpen: after.summary.open,
  })
);
