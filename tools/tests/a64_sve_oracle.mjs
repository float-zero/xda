// LLVM 17 differential checks for SVE predicate patterns, loads and logical immediates.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { oracleToolchain } from './oracle_toolchain.mjs';

const root = process.env.XDA_SOURCE_ROOT || path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const mc =
  process.env.XDA_ORACLE_LLVM_MC ||
  process.env.XDA_ORACLE_MC ||
  path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const stage = fs.mkdtempSync(path.join(build, 'tests/a64-sve-'));
const attributes = ['+sve', '+sve2p1'];
const triple = 'aarch64-none-eabi';

function invoke(exe, args, input) {
  return spawnSync(exe, args, { input, encoding: 'utf8', timeout: 1_200_000, maxBuffer: 16 * 1024 * 1024 });
}
function run(exe, args, input) {
  const r = invoke(exe, args, input);
  assert(!r.error && r.status === 0, `${exe}: ${r.error || r.stderr}`);
  return r.stdout;
}
const oracle = oracleToolchain(run, { ...process.env, XDA_ORACLE_LLVM_MC: mc });
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');

const positives = [
  'ptrue p0.b',
  'ptrue p15.h, all',
  'ptrue p1.d, vl1',
  'ptrues p10.s, vl2',
  'ptrue p6.h, vl16',
  'ptrue p4.s, mul3',
  'ptrue p3.b, #14',
  'ptrue p2.d, #28',
  'ptrue p5.b, #31',
  'ld1w { z0.q }, p0/z, [x0]',
  'ld1w { z2.q }, p1/z, [x3, #-1, mul vl]',
  'ld1w { z5.q }, p2/z, [x4, #0, mul vl]',
  'ld1d { z31.q }, p7/z, [sp, #-8, mul vl]',
  'ld1w { z23.q }, p6/z, [x20, #7, mul vl]',
  'and z0.b, z0.b, #0x55',
  'orr z1.h, z1.h, #0xff',
  'eor z2.s, z2.s, #0xaaaaaaaa',
  'dupm z3.d, #0xff00ff00ff00ff00',
  'and z4.d, z4.d, #0x8000000000000000',
  'cpy z0.b, p3/m, #-129',
  'cpy z0.b, p3/z, #-255',
  'cpy z0.h, p3/m, #-65535',
  'cpy z0.h, p3/m, #-129, lsl #8',
  'mov z0.h, #-32769',
];
const rejects = [
  'ptrue p0.q',
  'ptrue p0',
  'ptrue p16.b',
  'ptrue p0.b/z',
  'ptrue p0.b, #32',
  'ptrue p0.b, undefined_pattern',
  'ld1w { z0.q }, p8/z, [x0]',
  'ld1w { z0.q }, p0/m, [x0]',
  'ld1w { z0.q }, p0.h/z, [x0]',
  'ld1w { z0.q }, p0/z, [x0, #8, mul vl]',
  'and z0.b, z1.b, #0x55',
  'and z0.b, z0.b, #0x12',
  'and z0.b, z0.b, #0',
  'cpy z0.b, p3/m, #-256',
  'cpy z0.h, p3/m, #-65536',
];
const file = path.join(stage, 'cases.s'),
  object = path.join(stage, 'cases.o');
fs.writeFileSync(file, '.text\n' + positives.join('\n') + '\n');
oracle.assemble(file, object, { triple, attributes });
const disassembly = oracle.disassemble(object, { attributes, options: ['--print-imm-hex=false'] });
fs.writeFileSync(path.join(stage, 'cases.dump'), disassembly);
const words = [...disassembly.matchAll(/^\s*([0-9a-f]+):[ \t]+([0-9a-f]{8})[ \t]+([^\n]+)$/gm)];
assert.equal(words.length, positives.length, disassembly);

const oracleArgs = ['-triple=' + triple, '-mattr=' + attributes.join(',')];
const cases = [];
for (const [i, assembly] of positives.entries()) {
  if (i < rejects.length) {
    const bad = rejects[i];
    const test = invoke(mc, oracleArgs, bad + '\n');
    assert(!test.error && test.status !== 0, `LLVM accepted ${bad}`);
    cases.push({ assembly: bad, address: words[i][1], word: words[i][2], format: words[i][3], reject: true });
  }
  cases.push({ assembly, address: words[i][1], word: words[i][2], format: words[i][3], reject: false });
}

const input = cases.map((c, i) => `${i}\t${c.address}\t${c.word}\t${c.assembly}\n`).join('');
fs.writeFileSync(path.join(stage, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/upstream_a64.xs')], input);
fs.writeFileSync(path.join(stage, 'actual.tsv'), output);
const rows = output
  .trimEnd()
  .split('\n')
  .filter((row) => !row.startsWith('#case\t'));
assert.equal(rows.length, cases.length, output);
const normalize = (text) =>
  text
    .replaceAll('\\t', '\t')
    .replace(/\s+\/\/.*$/, '')
    .trim()
    .replace(/[ \t]+/g, ' ');
const failures = [];
for (const [i, row] of rows.entries()) {
  const [id, phase, diagnostic, word, decode, roundtrip, reencoded, text] = row.split('\t');
  assert.equal(Number(id), i);
  const c = cases[i];
  const expected = Number.parseInt(c.word, 16);
  const decoded = decode === '2' && normalize(text) === normalize(c.format);
  const assembled = c.reject ? phase !== '0' : phase === '0' && Number(word) === expected;
  if (!decoded || !assembled || roundtrip !== '0' || Number(reencoded) !== expected)
    failures.push({ ...c, phase, diagnostic, word, decode, roundtrip, reencoded, text });
}
fs.writeFileSync(path.join(stage, 'failures.json'), JSON.stringify(failures, null, 2) + '\n');
console.log(
  `A64 SVE: ${cases.length - failures.length}/${cases.length} against ${oracle.assemblerVersion}: ${stage}`
);
assert.equal(failures.length, 0, JSON.stringify(failures.slice(0, 6)));
