// Bind compiler-only and decoder-oriented X86 records to observed public operations.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, join } from 'node:path';
import { pathToFileURL } from 'node:url';

const [stage, proofPath, directPath, extendedPath, rejectionPath, output] = process.argv.slice(2);
assert(output, 'usage: x86_lowering_acceptance.mjs STAGE PROOF LOWERING EXTENDED REJECTION OUT');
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
const direct = read(directPath);
const extended = read(extendedPath);
const rejection = read(rejectionPath);
for (const found of [
  proof.fingerprint,
  direct.fingerprint,
  extended.summary.fingerprint,
  rejection.fingerprint,
])
  assert.equal(found, fingerprint);
const artifact = 'audit/evidence/x86-proven-compiler-lowering-oracle.json';
const meta = { schema: 1, arch: 'x86', oracle: proof.oracle, fingerprint, artifact };
const before = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(proof));
const old = new Map(direct.records.map((row) => [row.key, row]));
const selected = new Map();
for (const row of extended.cases) {
  if (row.passed && !selected.has(row.key)) selected.set(row.key, row);
}
for (const row of extended.expansions ?? []) {
  assert.equal(row.kind, 'compiler-expansion');
  assert(row.passed && !selected.has(row.key));
  selected.set(row.key, row);
}

function stateStatus(status, consumed, records) {
  return { status, consumed, records };
}

function text(value) {
  return value
    .trim()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ');
}

const comparisons = [];
for (const record of inventory.instructions.filter((row) => row.scope === 'codegen-lowering')) {
  const key = 'instruction:' + record.id;
  const initial = old.get(key);
  if (!initial) continue;
  assert.equal(initial.name, record.name);
  const short = initial.witness;
  const tested = selected.get(key);
  const split = tested?.kind === 'folded-stream';
  const codegen = tested?.kind === 'compiler-expansion';
  if (!split && !codegen && !short) continue;
  if (!tested && !initial.status.startsWith('single')) continue;
  const sourceOperands = split
    ? initial.streams.find((row) => row.hex === tested.rawBytes)?.source_mc
    : codegen
      ? tested.sourceOperands
      : short.source_mc;
  assert(Array.isArray(sourceOperands));
  const input = split || codegen ? tested.rawBytes : short.hex;
  const mode = split || codegen ? tested.bits : short.bits;
  const syntax = split || codegen ? tested.variant : short.variant;
  const src = tested?.source ?? short.text;
  const asmExpected = tested?.expected.bytes ?? short.printed.bytes;
  const asmObserved = tested?.xda.bytes ?? short.xda.hex;
  const observed =
    split || codegen
      ? tested.xda
      : { status: +short.xda.status, consumed: short.xda.length, uid: short.xda.uid, text: short.xda.text };
  const indy = split || codegen ? tested.original.instructions : short.original.instructions;
  const finalUid = indy.at(-1).uid;
  const pieces = indy.map((item, index) => ({
    id: item.uid,
    consumed: index === indy.length - 1 ? input.length / 2 - (indy.length - 1) : 1,
  }));
  const independentText = split || codegen ? tested.original.text : [short.text];
  const observedPieces = [{ id: observed.uid, consumed: observed.consumed }];
  const rendered = [{ id: observed.uid, text: text(observed.text) }];
  if (split) {
    observedPieces.push({ id: tested.xdaFollowing.uid, consumed: tested.xdaFollowing.consumed });
    rendered.push({ id: tested.xdaFollowing.uid, text: text(tested.xdaFollowing.text) });
  }
  comparisons.push({
    key,
    lowering: {
      kind: split ? 'prefix-stream' : codegen ? 'compiler-expansion' : 'single-instruction',
      source: { id: record.id, name: record.name, operands: sourceOperands },
      canonical: finalUid,
      mode,
      syntax,
      input,
      assemblySource: src,
      assemblyMode: tested?.bits ?? mode,
      compilerTrace: codegen ? tested.compilerTrace : undefined,
      oracleRecords: indy,
    },
    checks: {
      decode: {
        method: 'llvm-lowered-stream',
        expected: stateStatus(0, input.length / 2, pieces),
        actual: stateStatus(
          observed.status,
          observedPieces.reduce((total, piece) => total + piece.consumed, 0),
          observedPieces
        ),
      },
      print: {
        method: 'llvm-lowered-stream',
        expected: pieces.map((piece, index) => ({ id: piece.id, text: text(independentText[index]) })),
        actual: rendered,
      },
      assemble: {
        method: 'llvm-lowered-stream',
        expected: asmExpected,
        actual: asmObserved,
        reason: 'canonical assembly status or bytes differ',
      },
    },
  });
}
for (const control of rejection.cases) {
  const declaration = inventory.instructions[control.id];
  assert.equal(declaration.name, control.name);
  assert.equal(declaration.scope, 'decoder-record');
  assert.equal(control.xda.status, 0);
  assert.equal(control.xda.uid, control.id);
  assert.equal(control.xda.consumed * 2, control.bytes.length);
  assert.equal(control.source, control.xda.text);
  const expected = { accepted: false, used: 0, bytes: '' };
  const actual = {
    accepted: control.xda.asmStatus === 0,
    used: control.xda.output.length / 2,
    bytes: control.xda.output,
  };
  comparisons.push({
    key: 'instruction:' + control.id,
    bits: control.mode,
    syntax: control.syntax,
    checks: {
      assemble: {
        method: 'llvm-rejection',
        source: control.source,
        llvmDiagnostic: control.llvmDiagnostic,
        expected,
        actual,
      },
    },
  });
}

const evidence = {
  ...proof,
  compilerLowering: {
    base: sha(proofPath),
    direct: sha(directPath),
    extended: sha(extendedPath),
    decoderRejection: sha(rejectionPath),
  },
  cases: [...proof.cases, ...comparisons],
};
const after = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(evidence));
writeFileSync(output, JSON.stringify(evidence) + '\n');
console.log(
  JSON.stringify({
    fingerprint,
    comparisons: comparisons.length,
    closed: before.summary.open - after.summary.open,
    remainingOpen: after.summary.open,
  })
);
