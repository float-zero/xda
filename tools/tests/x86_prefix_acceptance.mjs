import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { createHash } from 'node:crypto';

const [stage, proofPath, llvm, xs, runner, outputPath] = process.argv.slice(2);
assert(outputPath, 'usage: x86_prefix_acceptance.mjs STAGE PROOF LLVM_MC MSAM X86_BATCH_MA OUT');
const read = (path) => JSON.parse(readFileSync(path));
const sha = (path) => createHash('sha256').update(readFileSync(path)).digest('hex');
const { acceptanceFingerprint, evaluateAcceptance, readAcceptanceManifest } = await import(
  pathToFileURL(resolve(stage, 'tools/acceptance_gate.mjs'))
);
const manifest = readAcceptanceManifest(stage);
const inventoryPath = join(stage, 'audit/x86/acceptance-inventory.json');
assert.equal(sha(inventoryPath), manifest.get('audit/x86/acceptance-inventory.json'));
const inventory = read(inventoryPath);
const proof = read(proofPath);
const fingerprint = acceptanceFingerprint(stage, manifest);
assert.equal(proof.fingerprint, fingerprint);
assert.equal(proof.oracle.binary, sha(llvm));
const cases = [];
for (const instruction of inventory.instructions.filter(
  (r) => r.scope === 'public-prefix' || r.name === 'VMASKMOVDQU'
)) {
  for (const bits of [16, 32, 64]) {
    // LLVM's parser-only VMASKMOVDQU selects a mode-specific physical record.
    const source = instruction.scope === 'public-prefix' ? instruction.syntax : 'vmaskmovdqu xmm1, xmm2';
    const input = (bits === 16 ? '.code16\n' : '') + '.intel_syntax noprefix\n' + source + '\n';
    const r = spawnSync(
      llvm,
      [
        '--triple=' + (bits === 64 ? 'x86_64' : 'i386'),
        '--output-asm-variant=1',
        '--show-inst',
        '--show-encoding',
      ],
      { input, encoding: 'utf8', timeout: 5000 }
    );
    assert.ifError(r.error);
    if (r.status !== 0) continue;
    const match = r.stdout.match(/<MCInst #(\d+) (\w+)/);
    if (!match) continue;
    const [, uid, name] = match;
    if (instruction.scope === 'public-prefix' && +uid !== instruction.id) continue;
    if (instruction.scope === 'public-pseudo') {
      const physical = inventory.instructions[+uid];
      assert((physical?.scope === 'physical' || physical?.id === instruction.id) && physical.name === name);
    }
    const bytes = r.stdout.match(/encoding: \[(.*?)\]/)[1].replace(/0x|[, ]/g, '');
    const operands = [...r.stdout.matchAll(/<MCOperand ([^>]+)>/g)].map((x) => x[1]);
    cases.push({
      key: 'instruction:' + instruction.id,
      name: instruction.name,
      mode: bits,
      syntax: 1,
      source,
      llvm: { uid: +uid, name, operands, bytes, trace: r.stdout },
    });
  }
}
const rows = cases.map((c) => [c.mode, c.syntax, c.llvm.bytes, c.source].join('\t')).join('\n') + '\n';
const r = spawnSync(xs, [runner], { input: rows, encoding: 'utf8', timeout: 120000 });
assert.ifError(r.error);
assert.equal(r.status, 0, r.stderr);
const output = r.stdout.trimEnd().split('\n');
assert.equal(output.length, cases.length);
for (const [i, c] of cases.entries()) {
  const [status, consumed, uid, printed, assembled, bytes] = output[i].split('\t');
  c.xda = { status: +status, consumed: +consumed, uid: +uid, printed, assembled: +assembled, bytes };
  c.exact = +assembled === 0 && bytes === c.llvm.bytes;
}
const witnesses = cases.map((entry) => ({
  ...entry,
  checks: {
    assemble: {
      expected: entry.llvm.bytes,
      actual: entry.xda.assembled === 0 ? entry.xda.bytes : null,
      reason: 'prefix or parser-only assembly status or bytes differ',
    },
  },
}));
const artifact = 'audit/evidence/x86-prefix-assembly-oracle.json';
const evidence = {
  ...proof,
  prefixSource: sha(proofPath),
  prefixRunner: sha(runner),
  cases: [...proof.cases, ...witnesses],
};
const meta = { schema: 1, arch: 'x86', fingerprint, oracle: proof.oracle, artifact };
const receipt = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(evidence));
writeFileSync(outputPath, JSON.stringify(evidence) + '\n');
console.log(
  JSON.stringify({
    total: cases.length,
    exact: cases.filter((c) => c.exact).length,
    remainingOpen: receipt.summary.open,
    keys: new Set(cases.filter((c) => c.exact).map((c) => c.key)).size,
    failures: cases.filter((c) => !c.exact).map((c) => [c.name, c.mode, c.xda.assembled, c.xda.bytes]),
  })
);
