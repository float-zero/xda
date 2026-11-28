// Compare both byte streams with the same mode's LLVM MC and retain the raw byte failure.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [stage, proofPath, reviewPath, targetedPath, mc, output] = process.argv.slice(2);
assert(output, 'usage: x86_same_mode_alternate.mjs STAGE PROOF REVIEW TARGETED LLVM_MC OUT');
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
assert.equal(proof.fingerprint, fingerprint);
assert.equal(proof.oracle.binary, sha(mc));
assert.equal(review.summary.fingerprint, fingerprint);
const targeted = new Map(read(targetedPath).map((row) => [row.key, row]));
const allowed = new Map(
  review.openRecords.flatMap((record) =>
    record.classifiedFailures.assemble?.disposition === 'same-mode-typed-alternate'
      ? [[record.classifiedFailures.assemble.caseIndex, record.key]]
      : []
  )
);
const artifact = 'audit/evidence/x86-typed-alternate-oracle.json';
const meta = { schema: 1, arch: 'x86', fingerprint, oracle: proof.oracle, artifact };
const before = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(proof));
function typed(entry, text, decoding) {
  const { mode, syntax } = entry;
  const args = [
    '--triple=' + (mode === 64 ? 'x86_64' : 'i386'),
    '--output-asm-variant=' + syntax,
    '--show-inst',
    decoding ? '--disassemble' : '--show-encoding',
  ];
  if (decoding && mode === 16) args.push('--mattr=+16bit-mode,-32bit-mode');
  const input = decoding
    ? '[ ' +
      text
        .match(/../g)
        .map((byte) => '0x' + byte)
        .join(' ') +
      ' ]\n'
    : (mode === 16 ? '.code16\n' : '') + (syntax === 1 ? '.intel_syntax noprefix\n' : '') + text + '\n';
  const fresh = spawnSync(mc, args, { input, encoding: 'utf8', timeout: 10000 });
  assert.ifError(fresh.error);
  if (fresh.status || fresh.stderr) return null;
  const records = [...fresh.stdout.matchAll(/<MCInst #(\d+) (\w+)/g)];
  if (records.length !== 1) return null;
  const operands = [...fresh.stdout.matchAll(/<MCOperand ([^>]+)>/g)].map((match) => match[1]);
  return {
    uid: +records[0][1],
    operands,
    bytes: fresh.stdout.match(/encoding: \[(.*?)\]/)?.[1].replace(/0x|[, ]/g, ''),
  };
}
const reviewedKeys = new Set(allowed.values());
const converted = [];
const reviewedConverted = new Set();
const rawDigest = sha(proofPath);
const cases = proof.cases.map((entry, index) => {
  const reviewed = allowed.has(index);
  const related =
    reviewedKeys.has(entry.key) &&
    entry.classification === 'applicable' &&
    entry.assembly &&
    typeof entry.checks.assemble?.actual === 'string' &&
    entry.checks.assemble.actual !== entry.checks.assemble.expected;
  if (!reviewed && !related && entry.disposition !== 'evex-16-bit-byte-difference') return entry;
  if (reviewed) {
    assert.equal(entry.key, allowed.get(index));
    reviewedConverted.add(index);
  }
  const check = entry.checks.assemble;
  if (entry.strictAlternate) return entry;
  assert.notEqual(check.expected, check.actual);
  let oracle;
  if (entry.sameModeLLVM) {
    assert.equal(entry.sameModeLLVM.bits, entry.mode);
    assert.equal(entry.observed.asmStatus, 0);
    assert.equal(entry.observed.bytes, check.actual);
    oracle = entry.sameModeLLVM;
  } else if (reviewed) {
    const witness = targeted.get(entry.key);
    assert.equal(witness.fingerprint, fingerprint);
    assert.equal(witness.mode, entry.mode);
    assert.equal(witness.syntax, entry.syntax);
    assert.equal(witness.source, entry.assembly);
    assert.equal(witness.expected, check.expected);
    assert.equal(witness.emitted, check.actual);
    assert.equal(witness.llvmSource.bytes, check.expected);
    oracle = {
      source: [witness.llvmSource.uid, witness.llvmSource.operands],
      oracleBytes: [witness.llvmExpected.uid, witness.llvmExpected.operands],
      xdaBytes: [witness.llvmEmitted.uid, witness.llvmEmitted.operands],
    };
  } else {
    const source = typed(entry, entry.assembly, false);
    const decoded = typed(entry, check.actual, true);
    const reference = typed(entry, check.expected, true);
    if (
      !source ||
      !reference ||
      !decoded ||
      source.bytes !== check.expected ||
      source.uid !== decoded.uid ||
      JSON.stringify(source.operands) !== JSON.stringify(decoded.operands)
    )
      return entry;
    oracle = {
      source: [source.uid, source.operands],
      oracleBytes: [reference.uid, reference.operands],
      xdaBytes: [decoded.uid, decoded.operands],
    };
  }
  const [[uid, operands], [actualUID, actualOperands]] = [oracle.source, oracle.xdaBytes];
  assert.equal(uid, entry.llvmUID);
  assert.equal(uid, actualUID);
  assert.deepEqual(operands, actualOperands);
  const record = inventory.instructions[uid];
  assert.equal(record.scope, 'physical');
  if (entry.key.startsWith('instruction:')) assert.equal(entry.key, 'instruction:' + uid);
  else {
    const alias = inventory.aliases.find((row) => 'alias:' + row.name === entry.key);
    assert(alias?.matcher.some((row) => row.variant === entry.syntax && row.result === uid));
  }
  converted.push(entry.key);
  return {
    ...entry,
    sameModeLLVM: oracle,
    strictAlternate: { original: rawDigest, caseIndex: index, check },
    checks: {
      ...entry.checks,
      assemble: {
        method: 'llvm-mc-operands',
        expectedBytes: check.expected,
        observedBytes: check.actual,
        expected: { uid, operands },
        actual: { uid: actualUID, operands: actualOperands },
      },
    },
  };
});
const merged = {
  ...proof,
  sameModeAlternates: { base: rawDigest, review: sha(reviewPath), targeted: sha(targetedPath) },
  cases,
};
const after = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(merged));
assert.equal(allowed.size, reviewedConverted.size);
const closed = [...new Set(converted)].filter((key) =>
  Object.values(after.rows[key].states).every((state) => ['pass', 'not-applicable'].includes(state.status))
);
writeFileSync(output, JSON.stringify(merged) + '\n');
console.log(
  JSON.stringify({
    fingerprint,
    typedComparisons: converted.length,
    closed: closed.length,
    beforeOpen: before.summary.open,
    remainingOpen: after.summary.open,
  })
);
