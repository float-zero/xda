// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';
import { acceptanceFingerprint, checkedFile, readAcceptanceManifest } from '../acceptance_gate.mjs';
import { readElfObject } from '../elf_acceptance.mjs';

const [stageArg, outArg] = process.argv.slice(2);
assert(stageArg && outArg, 'Usage: a64_object_oracle.mjs <sealed candidate> <external output>');
const stage = realpathSync(stageArg);
const out = resolve(outArg);
const manifest = readAcceptanceManifest(stage);
const candidateFingerprint = acceptanceFingerprint(stage, manifest);
const tools = checkedFile(stage, manifest, 'TOOLS.sha256').toString().split('\n');
const [, compilerSHA256, compiler] = /^([0-9a-f]{64})  (.*)$/.exec(tools[1]);
const mc = process.env.XDA_ORACLE_LLVM_MC ?? join(homedir(), 'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const sha = (file) => createHash('sha256').update(readFileSync(file)).digest('hex');
assert.equal(sha(compiler), compilerSHA256);
const probePath = 'xs/tools/a64_object_batch.xs';
checkedFile(stage, manifest, probePath);
const evidence = join(out, 'audit/evidence');
mkdirSync(evidence, { recursive: true });

function run(tool, args, input, timeout = 1200000) {
  const result = spawnSync(tool, args, { input, encoding: 'utf8', timeout, maxBuffer: 16 * 1024 * 1024 });
  assert.ifError(result.error);
  assert.equal(result.signal, null, result.stderr);
  return result;
}
assert.match(run(mc, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
const triple = 'aarch64-unknown-linux-gnu';
const features = [];
const record = 'TLSDESCCALL';
const fixtures = [
  { name: 'symbol', statements: ['.tlsdesccall xda_tls'] },
  { name: 'quoted', statements: ['  .tlsdesccall "external tls"'] },
  { name: 'escaped', statements: [String.raw`.tlsdesccall"esc\"aped"`] },
  { name: 'identifier', statements: ['.TLSDESCCALL @external$version;'] },
  { name: 'dot-digit-identifier', statements: ['.tlsdesccall .1a'] },
  { name: 'block-comments', statements: ['.tlsdesccall xda_tls /* comment *//* another comment */'] },
  { name: 'block-comment-before-symbol', statements: ['.tlsdesccall /* comment */ xda_tls'] },
  {
    name: 'block-comment-before-directive',
    statements: ['nop', ' /* first *//* ; */.tlsdesccall xda_tls', 'blr x1'],
    numericStatuses: [0, 6, 0],
  },
  {
    name: 'adjacent-block-comments',
    statements: ['.tlsdesccall/* first *//* second */xda_tls/* tail */;/* end */'],
  },
  { name: 'quoted-comment-delimiters', statements: ['.tlsdesccall/* before */"a/*b*/;c"'] },
  { name: 'prefixed', statements: ['nop', '.tlsdesccall .external_tls // comment', 'blr x1'] },
  {
    name: 'shared-offset',
    statements: ['nop', '.tlsdesccall first_tls', '.tlsdesccall second_tls', 'blr x1'],
  },
  {
    name: 'rebased',
    address: '4096',
    statements: ['nop', '.tlsdesccall external_tls', 'blr x1', '.tlsdesccall tail_tls'],
  },
  { name: 'empty', statements: ['.tlsdesccall'], invalid: 0 },
  { name: 'numeric', statements: ['.tlsdesccall 42'], invalid: 0 },
  { name: 'dot', statements: ['.tlsdesccall .'], invalid: 0 },
  { name: 'fraction', statements: ['.tlsdesccall .1'], invalid: 0 },
  { name: 'exponent', statements: ['.tlsdesccall .3e4'], invalid: 0 },
  { name: 'unterminated-comment', statements: ['.tlsdesccall xda_tls /* comment'], invalid: 0 },
  { name: 'unterminated-comment-before-symbol', statements: ['.tlsdesccall/* xda_tls'], invalid: 0 },
  { name: 'unterminated-comment-before-directive', statements: ['/* .tlsdesccall xda_tls'], invalid: 0 },
  {
    name: 'separator-before-directive',
    statements: ['/* comment */; .tlsdesccall xda_tls'],
    invalid: 0,
    llvmAccepts: true,
  },
  { name: 'separator-before-symbol', statements: ['.tlsdesccall/* comment */; xda_tls'], invalid: 0 },
  {
    name: 'separate-instruction',
    statements: ['.tlsdesccall/* comment */xda_tls; nop'],
    invalid: 0,
    llvmAccepts: true,
  },
  { name: 'text-after-comment', statements: ['.tlsdesccall xda_tls /* comment */ trailing'], invalid: 0 },
  { name: 'extra', statements: ['nop', '.tlsdesccall xda_tls, extra', 'blr x1'], invalid: 1 },
  { name: 'addend', statements: ['.tlsdesccall xda_tls+4'], invalid: 0 },
  { name: 'similar', statements: ['.tlsdesccallx xda_tls'], invalid: 0 },
];
const probeInput =
  fixtures.map(({ address = '0', statements }) => [address, ...statements].join('\t')).join('\n') + '\n';
const compiled = run(compiler, [join(stage, probePath)], probeInput);
assert.equal(compiled.status, 0, compiled.stderr);
writeFileSync(join(out, 'public-observations.tsv'), compiled.stdout);
const rows = compiled.stdout
  .trimEnd()
  .split('\n')
  .map((line) => line.split('|'));
assert.equal(rows.length, fixtures.length);

const witnesses = [];
const negatives = [];
const inventory = JSON.parse(checkedFile(stage, manifest, 'audit/aarch64/acceptance-inventory.json'));
for (const [index, fixture] of fixtures.entries()) {
  const { name, address = '0', statements, invalid, llvmAccepts = false } = fixture;
  const [rawStatus, rawIndex, bytes, entries, numeric] = rows[index];
  const status = Number(rawStatus);
  const statementIndex = Number(rawIndex);
  const relocations = entries
    .split(';')
    .filter(Boolean)
    .map((line) => {
      const [offset, kind, target, value, rawAddend] = line.split(',');
      return {
        offset: Number(offset),
        kind: Number(kind),
        target:
          target === 'external'
            ? { external: Buffer.from(value, 'hex').toString('utf8') }
            : { anchor: Number(value) },
        addend: BigInt.asIntN(64, BigInt('0x' + rawAddend)).toString(),
      };
    });
  const statuses = numeric.split(',').filter(Boolean).map(Number);
  const source = statements.join('\n') + '\n';
  const prefix = 'audit/evidence/a64-tlsdesc-' + name;
  const llvmObject = prefix + '.o';
  const llvmTrace = prefix + '.log';
  const sourcePath = prefix + '.s';
  const publicResult = prefix + '.json';
  const llvm = run(mc, ['-triple=' + triple, '-filetype=obj', '-o', join(out, llvmObject)], source);
  const actual = { bytes, relocations };
  const observation = {
    schema: 1,
    candidateFingerprint,
    compilerSHA256,
    record,
    triple,
    features,
    address,
    statements,
    status,
    statementIndex,
    ...actual,
  };
  if (invalid !== undefined) {
    assert.equal(llvm.status === 0, llvmAccepts, source);
    assert.equal(status, 4, source);
    assert.equal(statementIndex, invalid, source);
    assert.deepEqual(actual, { bytes: '', relocations: [] }, source);
    assert.equal(statuses[invalid], 4, source);
    negatives.push({ observation, llvmDiagnostic: llvm.stderr });
    continue;
  }
  assert.equal(llvm.status, 0, llvm.stderr);
  assert.equal(status, 0, source);
  assert.equal(statementIndex, statements.length, source);
  assert.deepEqual(
    statuses,
    fixture.numericStatuses ??
      statements.map((line) => (line.trimStart().toLowerCase().startsWith('.tlsdesccall') ? 6 : 0)),
    source
  );
  const trace = run(mc, ['-triple=' + triple, '-show-inst'], source);
  assert.equal(trace.status, 0, trace.stderr);
  const uid = Number(/<MCInst #(\d+) TLSDESCCALL\b/.exec(trace.stdout)?.[1]);
  assert(
    inventory.instructions.some((row) => row.id === uid && row.name === record),
    trace.stdout
  );
  const expected = readElfObject(readFileSync(join(out, llvmObject)), triple);
  assert.deepEqual(actual, expected, source);
  writeFileSync(join(out, sourcePath), source);
  writeFileSync(join(out, llvmTrace), trace.stdout);
  writeFileSync(join(out, publicResult), JSON.stringify(observation, null, 2) + '\n');
  witnesses.push({
    key: 'instruction:' + uid,
    name,
    checks: {
      assemble: {
        method: 'llvm-elf-object',
        expected,
        actual,
        reason: 'ELF object disagrees with LLVM',
        object: {
          record,
          triple,
          features,
          source: sourcePath,
          llvmObject,
          llvmTrace,
          publicResult,
          address,
        },
      },
    },
  });
}
assert.equal(acceptanceFingerprint(stage, readAcceptanceManifest(stage)), candidateFingerprint);
writeFileSync(
  join(out, 'a64-object-oracle.json'),
  JSON.stringify(
    {
      schema: 1,
      candidateFingerprint,
      compilerSHA256,
      llvmSHA256: sha(mc),
      cases: witnesses.filter((row) => row.name === 'prefixed'),
      positiveControls: witnesses.filter((row) => row.name !== 'prefixed'),
      negatives,
    },
    null,
    2
  ) + '\n'
);
console.log('AArch64 TLSDESC ELF object and numeric controls passed', witnesses.length, negatives.length);
