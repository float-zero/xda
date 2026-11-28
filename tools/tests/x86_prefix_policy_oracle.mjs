// Verify PS versus operand-size selection against the independent LLVM disassembler.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { oracleToolchain } from './oracle_toolchain.mjs';

const root = process.env.XDA_SOURCE_ROOT
  ? path.resolve(process.env.XDA_SOURCE_ROOT)
  : path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const mc =
  process.env.XDA_ORACLE_LLVM_MC ||
  process.env.XDA_ORACLE_MC ||
  path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const oracle = oracleToolchain(run, { ...process.env, XDA_ORACLE_LLVM_MC: mc });
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');
fs.mkdirSync(path.join(build, 'tests'), { recursive: true });
const stage = fs.mkdtempSync(path.join(build, 'tests/x86-prefix-policy-'));

function run(exe, args, options = {}) {
  const r = spawnSync(exe, args, {
    encoding: 'utf8',
    timeout: 1200000,
    maxBuffer: 16 * 1024 * 1024,
    ...options,
  });
  assert(!r.error && r.status === 0, String(r.error || r.stderr));
  return r.stdout;
}

const cases = [];
for (const [opcode, mnemonic] of [
  ['bc', 'bsf'],
  ['bd', 'bsr'],
]) {
  for (const modrm of ['c1', '01']) {
    for (const bits of [32, 64]) cases.push({ bits, hex: '660f' + opcode + modrm, mnemonic, pass: true });
    cases.push({
      bits: 64,
      hex: '66480f' + opcode + modrm,
      mnemonic,
      pass: true,
      redundantMemorySize: modrm === '01',
    });
  }
}
cases.push(
  { bits: 64, hex: '660f01c8', mnemonic: 'monitor', features: 'sse3', pass: true },
  { bits: 64, hex: '660f01c9', mnemonic: 'mwait', features: 'sse3', pass: true },
  { bits: 64, hex: '660f57c1', mnemonic: 'xorpd', features: 'sse2', pass: true },
  { bits: 64, hex: '660f57c1', mnemonic: 'xorpd', features: 'sse', pass: false },
  { bits: 64, hex: '660f01ee', mnemonic: '', pass: false },
  { bits: 64, hex: '660f01ca', mnemonic: '', pass: false },
  { bits: 64, hex: '660fae10', mnemonic: '', features: 'sse', pass: false },
  { bits: 64, hex: '66480f38f608', mnemonic: 'adcx', features: 'adx', pass: true },
  { bits: 64, hex: '66480f38f608', mnemonic: 'adcx', pass: false }
);

const normalize = (text) => text.toLowerCase().replace(/\s+/g, '');
for (const fixture of cases) {
  const triple = fixture.bits === 64 ? 'x86_64' : 'i386';
  const bytes =
    fixture.hex
      .match(/../g)
      .map((byte) => '0x' + byte)
      .join(' ') + '\n';
  const output = run(
    mc,
    ['--disassemble', '--triple=' + triple + '-unknown-linux-gnu', '--output-asm-variant=1'],
    { input: bytes }
  );
  fixture.expected = output
    .split('\n')
    .map((line) => line.trim())
    .filter((line) => line && line !== '.text')
    .join(' ');
  assert.equal(fixture.expected.split(/\s+/)[0], fixture.mnemonic, fixture.hex);
  if (!fixture.redundantMemorySize) continue;

  // With redundant 66 before REX.W, LLVM 17 chooses the 16-bit memory
  // record but supplies the 64-bit destination. The printer text is invalid.
  const rawRecord = run(
    mc,
    ['--disassemble', '--triple=x86_64-none-eabi', '--output-asm-variant=1', '--show-inst'],
    { input: bytes }
  );
  assert(rawRecord.includes(fixture.mnemonic.toUpperCase() + '16rm'));
  assert.equal(normalize(fixture.expected), fixture.mnemonic + 'rax,wordptr[rcx]');
  const rejected = spawnSync(mc, ['--triple=x86_64-none-eabi', '--x86-asm-syntax=intel'], {
    input: fixture.expected + '\n',
    encoding: 'utf8',
  });
  assert.notEqual(rejected.status, 0);
  assert.match(rejected.stderr, /invalid operand/);

  fixture.canonicalHex = fixture.hex.slice(2);
  const canonicalBytes =
    fixture.canonicalHex
      .match(/../g)
      .map((byte) => '0x' + byte)
      .join(' ') + '\n';
  const canonicalDump = run(mc, ['--disassemble', '--triple=x86_64-none-eabi', '--output-asm-variant=1'], {
    input: canonicalBytes,
  });
  fixture.expectedCanonical = canonicalDump
    .split('\n')
    .map((line) => line.trim())
    .filter((line) => line && line !== '.text')
    .join(' ')
    .replace(/\s+/g, ' ');
  const canonicalEncoding = run(
    mc,
    ['--triple=x86_64-none-eabi', '--x86-asm-syntax=intel', '--show-inst', '--show-encoding'],
    { input: fixture.expectedCanonical + '\n' }
  );
  const canonicalRecord = canonicalEncoding.match(/MCInst #(\d+) (\w+)/);
  assert.equal(canonicalRecord[2], fixture.mnemonic.toUpperCase() + '64rm');
  fixture.canonicalOpcode = canonicalRecord[1];
  const encoded = canonicalEncoding.match(/encoding:\s*\[([^\]]+)\]/)[1].replace(/0x|,|\s/g, '');
  assert.equal(encoded, fixture.canonicalHex);
}

const input = cases
  .map((c) => `x86\t${c.bits}\t${c.features || ''}\t0\t${c.hex}\t${c.expectedCanonical || 'nop'}\n`)
  .join('');
fs.writeFileSync(path.join(stage, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/extensions_batch.xs')], { input });
fs.writeFileSync(path.join(stage, 'actual.tsv'), output);
const lines = output.trimEnd().split('\n');
assert.equal(lines.length, cases.length);
const failures = [];
for (const [i, fixture] of cases.entries()) {
  const [status, consumed, text, assembled, actualBytes, opcode] = lines[i].split('\t');
  const pass = fixture.pass
    ? status === '0' &&
      Number(consumed) === fixture.hex.length / 2 &&
      normalize(text) === normalize(fixture.expectedCanonical || fixture.expected) &&
      (!fixture.redundantMemorySize ||
        (assembled === '0' && actualBytes === fixture.canonicalHex && opcode === fixture.canonicalOpcode))
    : status !== '0' && consumed === '0';
  if (!pass) failures.push({ ...fixture, status, consumed, text, assembled, actualBytes, opcode });
}
fs.writeFileSync(path.join(stage, 'failures.json'), JSON.stringify(failures, null, 2) + '\n');
const divergences = cases.filter((c) => c.redundantMemorySize).length;
console.log(
  `Prefix policy: ${cases.length - divergences} LLVM-reference cases, ${divergences} explicit LLVM 17 memory-print divergences, ${failures.length} failures: ${stage}`
);
assert.deepEqual(failures, []);
