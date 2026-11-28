// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Rebind LLVM physical witnesses and independently replay current alias rules.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { copyFileSync, mkdirSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve, sep } from 'node:path';
import { acceptanceFingerprint, evaluateAcceptance, readAcceptanceManifest } from '../acceptance_gate.mjs';
import { referenceAliases } from './riscv_alias_witnesses.mjs';

const [stageArg, physicalArg] = process.argv.slice(2);
assert(stageArg && physicalArg, 'usage: riscv_record_acceptance.mjs STAGE PHYSICAL-REFERENCE.json');
const root = resolve(import.meta.dirname, '../..');
const stage = realpathSync(stageArg);
assert(stage !== root && !stage.startsWith(root + sep), 'pass an external staged graph');
const build = join(homedir(), 'projs/xda');
const llvm = process.env.XDA_ORACLE_LLVM_MC ?? join(build, 'oracle-llvm17-build/bin/llvm-mc');
const objdump = process.env.XDA_ORACLE_LLVM_OBJDUMP ?? join(build, 'oracle-llvm17-build/bin/llvm-objdump');
const xs = process.env.XS_BIN ?? join(homedir(), 'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT ?? resolve(root, '../xs/libs');
const manifest = readAcceptanceManifest(stage);
const fingerprint = acceptanceFingerprint(stage, manifest);
const read = (file) => JSON.parse(readFileSync(file, 'utf8'));
const digest = (bytes) => createHash('sha256').update(bytes).digest('hex');
const normalize = (text) =>
  text
    .trim()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ')
    .replace(/(?<![\w])(-?)0x([a-f0-9]+)/gi, (_, sign, hex) => sign + BigInt('0x' + hex));
const executable = (binary) => digest(readFileSync(binary));
const oracle = {
  tool: 'llvm-mc+llvm-objdump',
  version: '17.0.6',
  binary: executable(llvm),
  objdump: executable(objdump),
};

function run(tool, args, input) {
  const result = spawnSync(tool, args, {
    input,
    encoding: 'utf8',
    timeout: 1_200_000,
    maxBuffer: 16 * 1024 * 1024,
    env: { ...process.env, XS_LIB_ROOT: libs },
  });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  return result.stdout;
}
assert.match(run(llvm, ['--version']), /LLVM version 17\.0\.6\b/);
assert.match(run(objdump, ['--version']), /LLVM version 17\.0\.6\b/);
assert(readFileSync(join(stage, 'TOOLS.sha256'), 'utf8').includes(executable(xs)));
const inventory = read(join(stage, 'audit/riscv/acceptance-inventory.json'));
const rules = 'audit/riscv/rules.json';
assert.equal(digest(readFileSync(join(stage, rules))), manifest.get(rules), 'RISC-V rule audit changed');
const historical = read(physicalArg);
assert.equal(historical.arch, 'riscv');
assert.equal(historical.oracle.version, oracle.version);
assert.equal(historical.oracle.binary, oracle.binary);
const physical = historical.cases
  .filter((row) => row.checks.decode)
  .map((row, index) => {
    const id = Number(row.key.split(':')[1]);
    const instruction = inventory.instructions[id];
    assert(['physical', 'codegen-encoding'].includes(instruction?.scope), row.key);
    if (row.record) assert.equal(row.record, instruction.name);
    const [mode, ...referenceFlags] = row.profile.toLowerCase().split(' ');
    const flags = (
      row.flags ?? referenceFlags.map((flag) => (flag === '+zfa' ? 'experimental-zfa' : flag.slice(1)))
    ).filter((flag) => flag !== 'e');
    const profile = mode;
    assert(/^rv(?:32|64)[ie]$/.test(profile), row.profile);
    assert(row.assembly && row.input && row.checks.print && row.checks.assemble, row.key);
    return { ...row, index: 'physical:' + index, extensions: flags, currentProfile: profile };
  });
assert(physical.length);
const aliases = new Map(inventory.aliases.map((row) => [row.name, row]));
const alias = referenceAliases(stage, llvm).map((row) => ({
  ...row,
  index: 'alias:' + row.name,
  currentProfile: 'rv' + row.bits + 'i',
  extensions: row.features,
  assembly: row.source,
  input: row.writer ? row.assembler.bytes : '',
}));
const input =
  [...physical, ...alias]
    .map((row) =>
      [
        row.index,
        row.currentProfile,
        row.extensions.join(','),
        row.assembly.trim().replace(/\s+/g, ' '),
        row.input,
      ].join('\t')
    )
    .join('\n') + '\n';
const entry = join(stage, 'xs/tools/riscv_form_acceptance_batch.xs');
copyFileSync(join(root, 'xs/tools/riscv_form_acceptance_batch.xs'), entry);
const outputs = new Map(
  run(xs, [entry], input)
    .trimEnd()
    .split('\n')
    .map((line) => {
      const [id, status, bytes, decodeStatus, consumed, uid, canonical, preferred] = line.split('|');
      return [
        id,
        {
          status: Number(status),
          bytes,
          decodeStatus: Number(decodeStatus),
          consumed: Number(consumed),
          uid: Number(uid),
          canonical,
          preferred,
        },
      ];
    })
);
assert.equal(outputs.size, physical.length + alias.length);
assert.equal(acceptanceFingerprint(stage, readAcceptanceManifest(stage)), fingerprint);

const numeric = (actual, expected) => ({
  expected,
  actual: actual.status === 0 ? actual.bytes : null,
  reason: 'public assembly status ' + actual.status + ' or encoding differed',
});
function reassemble(text, profile, extensions) {
  const bits = profile.slice(2, 4);
  const features = profile.endsWith('e') ? ['e', ...extensions] : extensions;
  const attrs = features.length ? ['--mattr=' + features.map((name) => '+' + name).join(',')] : [];
  const args = ['--triple=riscv' + bits, '--show-encoding', ...attrs];
  const result = spawnSync(llvm, args, { input: text + '\n', encoding: 'utf8', timeout: 10000 });
  assert.ifError(result.error);
  if (result.status !== 0) return null;
  const hex = /encoding: \[([^\]]+)\]/.exec(result.stdout)?.[1];
  return /^(?:0x[0-9a-f]{2},)*0x[0-9a-f]{2}$/.test(hex ?? '') ? hex.replaceAll(/0x|,/g, '') : null;
}

const comparisons = physical.map((row) => {
  const actual = outputs.get(row.index);
  assert(actual);
  const expected = row.checks.decode.expected;
  const decoded = { status: actual.decodeStatus, id: actual.uid, consumed: actual.consumed };
  const print = actual.decodeStatus === 0 ? normalize(actual.canonical) : null;
  const reassembly = row.checks.print.method === 'llvm-reassembly';
  const expectedPrint = reassembly ? row.checks.print.expected : normalize(row.checks.print.expected);
  const actualPrint = reassembly && print ? reassemble(print, row.currentProfile, row.extensions) : print;
  return {
    key: row.key,
    record: row.record,
    input: row.input,
    assembly: row.assembly,
    profile: row.currentProfile,
    features: row.extensions,
    checks: {
      decode: { expected, actual: decoded, reason: 'public decode status, UID or length differed' },
      print: {
        expected: expectedPrint,
        actual: actualPrint,
        ...(reassembly ? { method: 'llvm-reassembly', observedText: actual.canonical } : {}),
        reason: 'public numeric canonical printing or independent reassembly differed',
      },
      assemble: numeric(actual, row.checks.assemble.expected),
    },
  };
});
for (const row of alias) {
  const actual = outputs.get(row.index);
  const source = aliases.get(row.name);
  assert(actual && source);
  const checks = {};
  if (source.kind === 'mnemonic' || source.matcher.length)
    checks.assemble = numeric(actual, row.assembler.bytes);
  const preferred = row.disassembler?.records[0];
  const canonical = row.canonical?.records[0];
  let printerRole = 'not-applicable';
  if (source.writers?.length) {
    assert.equal(preferred?.uid, source.result, row.name);
    assert.equal(canonical?.uid, source.result, row.name);
    const comparable =
      actual.decodeStatus === 0 &&
      actual.uid === source.result &&
      actual.consumed * 2 === row.assembler.bytes.length &&
      normalize(actual.canonical) === normalize(canonical.text);
    checks.print = {
      expected: normalize(preferred.text),
      actual: comparable ? normalize(actual.preferred) : null,
      reason: 'public canonical decode/print or generated preferred alias text differed',
    };
    printerRole =
      normalize(row.source) === normalize(preferred.text) ? 'preferred-output' : 'suppressed-in-witness';
  }
  assert(Object.keys(checks).length, 'unclassified alias ' + row.name);
  comparisons.push({
    key: row.index,
    assembly: row.assembly,
    profile: row.currentProfile,
    features: row.features,
    classification: 'applicable',
    printerRole,
    preferred,
    canonical,
    checks,
  });
}

const priorPath = 'audit/acceptance-riscv.json';
let prior = [];
if (manifest.has(priorPath)) {
  const reference = read(join(stage, priorPath));
  assert.equal(reference.fingerprint, fingerprint);
  assert.deepEqual(reference.oracle, oracle);
  for (const path of [priorPath, reference.artifact]) {
    assert.equal(digest(readFileSync(join(stage, path))), manifest.get(path), path);
  }
  prior = read(join(stage, reference.artifact)).cases;
}
const artifact = 'audit/evidence/riscv-per-record.json';
const evidence = { schema: 1, arch: 'riscv', oracle, fingerprint, artifact };
const content = {
  schema: 1,
  arch: evidence.arch,
  oracle,
  fingerprint,
  cases: [...prior, ...comparisons],
  importedReference: { sha256: digest(readFileSync(physicalArg)), fingerprint: historical.fingerprint },
};
const serialized = JSON.stringify(content, null, 2) + '\n';
const ledger = evaluateAcceptance(inventory, 'riscv', evidence, fingerprint, (path) => {
  assert.equal(path, artifact);
  return serialized;
});
mkdirSync(join(stage, 'audit/evidence'), { recursive: true });
for (const [path, value] of [
  [artifact, serialized],
  [priorPath, JSON.stringify(evidence, null, 2) + '\n'],
]) {
  writeFileSync(join(stage, path), value);
  manifest.set(path, digest(value));
}
writeFileSync(
  join(stage, 'SHA256SUMS'),
  [...manifest].map(([path, sha]) => sha + '  ' + path).join('\n') + '\n'
);
console.log(
  JSON.stringify({
    inputs: comparisons.length,
    physical: physical.length,
    aliases: alias.length,
    summary: ledger.summary,
  })
);
