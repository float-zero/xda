// Verify the generated A64 alias rule inventory against independent assembly and printing.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve, sep } from 'node:path';
import { acceptanceFingerprint, readAcceptanceManifest } from '../acceptance_gate.mjs';
import { assembleA64Reference, decodeA64Reference, replayA64 } from './a64_acceptance_probe.mjs';

const [stageArg, aliasCases, attributeFile] = process.argv.slice(2);
assert(
  stageArg && aliasCases && attributeFile,
  'usage: a64_alias_acceptance.mjs STAGE ALIASES.json ATTRIBUTES.json'
);
const stage = realpathSync(stageArg);
const repository = resolve(import.meta.dirname, '../..');
assert(
  stage !== repository && !stage.startsWith(repository + sep),
  'alias replay requires an external stage'
);
const build = process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda');
const llvm = realpathSync(process.env.XDA_ORACLE_LLVM_MC || join(build, 'oracle-llvm17-build/bin/llvm-mc'));
const xs = realpathSync(process.env.XS_BIN || join(homedir(), 'projs/xs/target-xda/release/xs'));
const read = (path) => JSON.parse(readFileSync(path, 'utf8'));
const sha = (data) => createHash('sha256').update(data).digest('hex');
const manifest = readAcceptanceManifest(stage);
const fingerprint = acceptanceFingerprint(stage, manifest);
const priorPath = 'audit/evidence/aarch64-physical.json';
assert.equal(
  sha(readFileSync(join(stage, priorPath))),
  manifest.get(priorPath),
  'AArch64 physical evidence differs from the stage manifest'
);
const prior = read(join(stage, priorPath));
assert.equal(prior.fingerprint, fingerprint);
assert.equal(prior.oracle.binary, sha(readFileSync(llvm)));
assert(readFileSync(join(stage, 'TOOLS.sha256'), 'utf8').includes(sha(readFileSync(xs))));
const aliases = read(join(stage, 'audit/aarch64/acceptance-inventory.json')).aliases;
const aliasByName = new Map(aliases.map((row) => [row.name, row]));
const rewritePath = 'audit/aarch64/rules.json';
assert.equal(
  sha(readFileSync(join(stage, rewritePath))),
  manifest.get(rewritePath),
  'AArch64 rewrite rule audit differs from the stage manifest'
);
const generation = read(join(stage, rewritePath));
const rewrites = generation.rules.filter((rule) => rule.category === 'alias.frontend-rewrite');
const witnesses = read(aliasCases).map((row) => ({ ...row, kind: 'ordinary', input: row.hex }));
const attrs = read(attributeFile);
const flags = ['--triple=aarch64-none-eabi', '--mattr=' + attrs.join(',')];
function invoke(binary, args, input) {
  const result = spawnSync(binary, args, {
    input,
    encoding: 'utf8',
    maxBuffer: 32 * 1024 * 1024,
    timeout: 1200000,
  });
  assert.ifError(result.error);
  return result;
}
function run(binary, args, input) {
  const result = invoke(binary, args, input);
  assert.equal(result.status, 0, result.stderr);
  return result.stdout;
}
assert.match(run(llvm, ['--version']), /LLVM version 17\.0\.6\b/);
const decode = (input) => decodeA64Reference(llvm, flags, input, run);
const encode = (source) => assembleA64Reference(llvm, flags, source, run);

for (const rule of rewrites) {
  const alias = aliasByName.get(rule.rule);
  const mnemonic = alias.syntax.split(/\s+/)[0];
  const text = mnemonic + ' x0, w1';
  const [hex] = encode([text]);
  const [narrowed] = decode([hex]);
  assert.notEqual(narrowed.uid, alias.result);
  const printed = run(llvm, ['--show-inst', '--show-encoding', ...flags], text + '\n');
  const immediates = [...printed.matchAll(/MCOperand Imm:(\d+)/g)].map((m) => m[1]);
  assert.equal(immediates.length, 2);
  const [wide] = encode(['ubfm x0, x1, #' + immediates[0] + ', #' + immediates[1]]);
  const [wideDecoded] = decode([wide]);
  assert.equal(wideDecoded.uid, alias.result);
  const invalid = mnemonic + ' x0, x1';
  const rejection = invoke(llvm, ['--show-encoding', ...flags], invalid + '\n');
  assert.notEqual(rejection.status, 0);
  assert.match(rejection.stderr, /invalid operand/);
  witnesses.push({
    name: alias.name,
    text,
    hex,
    input: wide,
    kind: 'rewritten',
    sourceRule: rule.rule,
    rewrittenUID: narrowed.uid,
    rewrittenRecord: narrowed.name,
    wideUID: wideDecoded.uid,
    sourceReason: rule.reason.join(' '),
    rejectionLLVM: rejection.stderr.trim(),
    invalid,
  });
}
const negative = witnesses
  .filter((row) => row.kind === 'rewritten')
  .map((row) => ({ ...row, kind: 'rejected', text: row.invalid }));
const inputs = [...witnesses, ...negative];
const expected = decode(witnesses.map((row) => row.input));
const bytes = encode(witnesses.map((row) => row.text));
witnesses.forEach((row, i) => assert.equal(bytes[i], row.hex, 'LLVM assembly drift: ' + row.name));
const actual = replayA64(stage, xs, inputs, run);
const normalize = (s) =>
  s
    .trim()
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ')
    .replace(/#(-?)0x([a-f0-9]+)/gi, (_, sign, hex) => '#' + sign + BigInt('0x' + hex).toString());
const details = witnesses.map((row, i) => {
  const alias = aliasByName.get(row.name),
    llvm = expected[i],
    xs = actual[i];
  const assembled = xs.bytes === bytes[i],
    decoded = xs.status === 0 && xs.consumed === 4 && xs.id === llvm.uid;
  const printExact = normalize(xs.text) === normalize(llvm.text);
  let print = {
    method: 'canonical-text',
    expected: normalize(llvm.text),
    actual: normalize(xs.text),
    reason: 'canonical text differs',
  };
  if (!printExact && xs.text) {
    try {
      print = {
        method: 'llvm-reassembly',
        expected: row.input,
        actual: encode([xs.text])[0],
        llvmText: llvm.text,
        xsText: xs.text,
        reason: 'printed source selects a different LLVM encoding',
      };
    } catch {}
  }
  const printAccepted = print.expected === print.actual;
  const printRole = !alias?.writers.length
    ? 'not-applicable'
    : normalize(row.text) === normalize(llvm.text)
      ? 'preferred-output'
      : 'suppressed-in-witness';
  const obligations = alias
    ? { assemble: { expected: bytes[i], actual: xs.bytes, reason: 'alias assembled a different encoding' } }
    : {};
  if (alias?.writers.length) obligations.print = print;
  return {
    name: row.name,
    classification:
      row.kind === 'rewritten' ? 'frontend-rewrite' : alias ? 'applicable' : 'additional-matcher-form',
    printer: printRole,
    input: row.input,
    source: row.text,
    llvm: { ...llvm, assignedBytes: bytes[i] },
    xs,
    assembled,
    decoded,
    printAccepted,
    ...(row.kind === 'rewritten' ? { rewrite: row } : {}),
    obligations,
  };
});
const rejections = negative.map((row, index) => {
  const candidate = actual[witnesses.length + index];
  return {
    name: row.name,
    classification: 'rejected',
    source: row.text,
    llvm: row.rejectionLLVM,
    xs: candidate,
    passed: candidate.assemblyStatus !== 0 && candidate.bytes === null,
  };
});
const failures = details
  .filter((row) => !row.assembled || !row.decoded || !row.printAccepted)
  .concat(rejections.filter((row) => !row.passed));
const counts = {
  witnesses: witnesses.length,
  ledgerAliases: details.filter((x) => Object.keys(x.obligations).length).length,
  rewrites: rewrites.length,
  rejections: rejections.length,
  printed: details.filter((x) => x.printer === 'preferred-output').length,
  suppressed: details.filter((x) => x.printer === 'suppressed-in-witness').length,
  failures: failures.length,
};
writeFileSync(
  join(stage, 'a64-alias-applicability.json'),
  JSON.stringify({ counts, details, rejections, failures }, null, 2) + '\n'
);
const manifestBefore = readAcceptanceManifest(stage);
assert.equal(acceptanceFingerprint(stage, manifestBefore), fingerprint);
const rejectedByName = new Map(rejections.map((row) => [row.name, row]));
const cases = details
  .filter((row) => Object.keys(row.obligations).length)
  .map((row) => ({
    key: 'alias:' + row.name,
    classification: row.classification,
    printerRole: row.printer,
    input: row.input,
    assembly: row.source,
    llvmUID: row.llvm.uid,
    checks: row.obligations,
    ...(rejectedByName.has(row.name) ? { rejection: rejectedByName.get(row.name) } : {}),
  }));
const artifact = 'audit/evidence/aarch64-physical-and-alias.json';
const manifestEntries = new Map([
  [artifact, { ...prior, cases: [...prior.cases, ...cases] }],
  [
    'audit/evidence/aarch64-alias-applicability.json',
    { schema: 1, fingerprint, counts, details, rejections, failures },
  ],
  [
    'audit/acceptance-aarch64.json',
    { schema: 1, arch: 'aarch64', oracle: prior.oracle, fingerprint, artifact },
  ],
]);
for (const [path, contents] of manifestEntries) {
  const json = JSON.stringify(contents, null, 2) + '\n';
  writeFileSync(join(stage, path), json);
  manifestBefore.set(path, sha(json));
}
writeFileSync(
  join(stage, 'SHA256SUMS'),
  [...manifestBefore].map(([name, digest]) => digest + '  ' + name).join('\n') + '\n'
);
console.log(counts);
