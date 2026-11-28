// Compare ARM ALU shifted-register forms against independent LLVM 17.0.6.
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {oracleToolchain} from './oracle_toolchain.mjs';

const root = path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const dir = fs.mkdtempSync(path.join(build, 'tests/arm-shift-oracle-'));
const env = {
  ...process.env,
  XDA_ORACLE_LLVM_MC: process.env.XDA_ORACLE_LLVM_MC || process.env.XDA_ORACLE_MC
    || path.join(build, 'oracle-llvm17-build/bin/llvm-mc'),
};

function invoke(exe, args, input) {
  return spawnSync(exe, args, {input, encoding: 'utf8', timeout: 1_200_000, maxBuffer: 64 * 1024 * 1024});
}
function run(exe, args, input) {
  const result = invoke(exe, args, input);
  assert(!result.error && result.status === 0, `${exe}: ${result.error || result.stderr}`);
  return result.stdout;
}
const oracle = oracleToolchain(run, env);
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');

function generatedHashes() {
  return Object.fromEntries(['decode.xs', 'native.xs', 'features.xs'].map(file => [
    file, createHash('sha256').update(fs.readFileSync(path.join(root, 'xs/xda/gen/arm', file))).digest('hex'),
  ]));
}
const generated = generatedHashes();
const forms = fs.readFileSync(path.join(import.meta.dirname, 'arm_shift_cases.tsv'), 'utf8')
  .trimEnd().split('\n').map(line => {
    const [bits, record, asm] = line.split('\t');
    assert((bits === '32' || bits === '16') && record && asm, line);
    return {bits: Number(bits), record, asm};
  });
assert.equal(new Set(forms.map(row => row.record)).size, 45);
assert.equal(forms.length, 45);

function sourceFile(tag, bits, profile, instructions) {
  const file = path.join(dir, tag + '.s');
  fs.writeFileSync(file, ['.syntax unified', `.arch ${profile}`, '.text',
    bits === 32 ? '.arm' : '.thumb', ...instructions, ''].join('\n'));
  return file;
}
function records(text) {
  return [...text.matchAll(/<MCInst #(\d+) (\w+)/g)].map(([, id, record]) => ({id: Number(id), record}));
}
const normalize = text => text.toLowerCase().replace(/\s+/g, '');

function assemble(tag, bits, profile, inputs) {
  const source = sourceFile(tag, bits, profile, inputs.map(row => row.asm));
  const object = source + '.o';
  const triple = 'armv7-none-eabi';
  oracle.assemble(source, object, {triple});
  const asmRecords = records(run(oracle.assembler, ['-triple=' + triple, '-show-inst', source]));
  const dump = oracle.disassemble(object, {options: ['-r', '--print-imm-hex=false']});
  fs.writeFileSync(source + '.dump', dump);
  assert(!/\bR_ARM_/.test(dump), dump);
  const rows = [...dump.matchAll(/^\s*[0-9a-f]+:[ \t]+([0-9a-f]{8}|[0-9a-f]{4} [0-9a-f]{4})[ \t]+([^\n]+)$/gm)];
  assert.equal(rows.length, inputs.length, dump);
  assert.equal(asmRecords.length, inputs.length, source);
  const raw = rows.map(row => row[1].split(' ').flatMap(word => word.match(/../g).reverse()).join(''));
  const byteInput = raw.map(row => row.match(/../g).map(byte => '0x' + byte).join(' ')).join('\n') + '\n';
  const decoderTriple = bits === 32 ? triple : 'thumbv7-none-eabi';
  const mcDecoded = run(oracle.assembler, ['-triple=' + decoderTriple, '--disassemble', '-show-inst'], byteInput);
  fs.writeFileSync(source + '.mcinst', mcDecoded);
  const decoded = records(mcDecoded);
  assert.equal(decoded.length, inputs.length, mcDecoded);
  return rows.map((row, i) => {
    const input = inputs[i];
    if (input.record) {
      assert.equal(asmRecords[i].record, input.record, input.asm);
      assert.equal(decoded[i].record, input.record, input.asm);
    }
    return {...input, bits, profile, expectedId: decoded[i].id, expectedRecord: decoded[i].record,
      text: row[2].trim().replace(/\s+/g, ' '), hex: raw[i], expectation: 'accept'};
  });
}

const a32 = assemble('a32', 32, 'armv7-a', forms.filter(row => row.bits === 32));
const thumb = assemble('thumb', 16, 'armv7-a', forms.filter(row => row.bits === 16));
const oldA32 = assemble('armv4t', 32, 'armv4t', forms.filter(row => row.bits === 32));
const cases = [...a32, ...thumb, ...oldA32];
for (const bits of [32, 16]) {
  const add = bits === 32 ? 'add' : 'add.w';
  const inputs = ['lsl #0', 'lsr #0', 'asr #0', 'ror #0', 'lsl #31', 'lsr #32',
    'asr #32', 'ror #31', 'rrx', 'ASL #5'].map(shift => ({asm: `${add} r0, r1, r2, ${shift}`}));
  if (bits === 32) {
    inputs.push(...['lsl', 'lsr', 'asr', 'ror'].map(shift => ({asm: `addsne r0, r1, r2, ${shift} r3`})));
    inputs.push({asm: 'add r0, r1, sp, ror sp'});
  }
  cases.push(...assemble(`limits-${bits}`, bits, 'armv7-a', inputs));
}
const oldThumb = sourceFile('armv5te-no-thumb2', 16, 'armv5te', thumb.map(row => row.asm));
const oldResult = invoke(oracle.assembler, oracle.assembleArgs(oldThumb, oldThumb + '.o', {triple: 'armv7-none-eabi'}));
assert(!oldResult.error && oldResult.status > 0, 'LLVM accepted Thumb-2 forms in ARMv5TE');
fs.writeFileSync(oldThumb + '.stderr', oldResult.stderr);
const rejected = new Set([...oldResult.stderr.matchAll(/:(\d+):\d+: error:/g)].map(row => Number(row[1])));
thumb.forEach((row, i) => assert(rejected.has(i + 5), row.asm));
cases.push(...thumb.map(row => ({...row, profile: 'armv5te', expectation: 'disabled'})));
cases.push(...thumb.map(row => ({...row, bits: 32, expectation: 'other-mode'})));

for (const bits of [32, 16]) {
  const mnemonic = bits === 32 ? 'add' : 'add.w';
  const invalid = [
    ['lsl #32', '5'], ['lsr #33', '5'], ['asr #33', '5'], ['ror #32', '5'],
    ['lsl #-1', '5'], ['rrx #1', '4'],
    ...(bits === 16 ? [['lsl r3', '4']] : []),
  ];
  const inputs = invalid.map(([shift]) => `${mnemonic} r0, r1, r2, ${shift}`);
  const source = sourceFile(`invalid-${bits}`, bits, 'armv7-a', inputs);
  const result = invoke(oracle.assembler, oracle.assembleArgs(source, source + '.o', {triple: 'armv7-none-eabi'}));
  assert(!result.error && result.status > 0, `LLVM accepted invalid shift on ${bits}`);
  fs.writeFileSync(source + '.stderr', result.stderr);
  const lines = new Set([...result.stderr.matchAll(/:(\d+):\d+: error:/g)].map(row => Number(row[1])));
  const seed = (bits === 32 ? a32 : thumb)[0];
  inputs.forEach((asm, i) => {
    assert(lines.has(i + 5), asm);
    cases.push({...seed, asm, expectedAsmStatus: invalid[i][1], expectation: 'invalid'});
  });
}

const softFail = assemble('soft-fail', 32, 'armv7-a', [
  {asm: 'add r0, r1, sp, lsl #7'},
  {asm: 'add r0, r1, pc, lsl #7'},
  {asm: 'add r0, r1, r2, ror pc'},
]);
const softInput = softFail.map(row => row.hex.match(/../g).map(byte => '0x' + byte).join(' ')).join('\n') + '\n';
const softDisassembly = invoke(oracle.assembler,
  ['-triple=armv7-none-eabi', '--disassemble', '-show-inst'], softInput);
assert(!softDisassembly.error && softDisassembly.status === 0, softDisassembly.stderr);
assert.equal([...softDisassembly.stderr.matchAll(/warning: potentially undefined instruction encoding/g)].length, softFail.length);
fs.writeFileSync(path.join(dir, 'soft-fail.decode.stderr'), softDisassembly.stderr);
cases.push(...softFail.map(row => ({...row, expectation: 'soft-fail'})));

const input = cases.map(row => `arm:${row.profile}\t${row.bits}\t\t0\t${row.hex}\t${row.asm}\n`).join('');
fs.writeFileSync(path.join(dir, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/extensions_batch.xs')], input);
fs.writeFileSync(path.join(dir, 'actual.tsv'), output);
assert.deepEqual(generatedHashes(), generated, 'ARM modules changed during evaluation');
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, cases.length);
const thumbIds = new Set(thumb.map(row => row.expectedId));
const results = cases.map((row, i) => {
  const [status, length, text, asmStatus, hex, id] = rows[i].split('\t');
  let pass;
  if (row.expectation === 'soft-fail') {
    pass = status === '3' && length === '0' && text === '' && id === '0'
      && asmStatus === '4' && hex === '';
  } else if (row.expectation === 'disabled') {
    pass = status === '1' && length === '0' && id === '0' && asmStatus === '1' && hex === '';
  } else if (row.expectation === 'other-mode') {
    pass = !thumbIds.has(Number(id)) && (status === '0' ? length === '4' : length === '0' && id === '0');
  } else {
    const decode = status === '0' && length === '4' && Number(id) === row.expectedId
      && normalize(text) === normalize(row.text);
    pass = decode && (row.expectation === 'invalid' ? asmStatus === row.expectedAsmStatus && hex === ''
      : asmStatus === '0' && hex === row.hex);
  }
  return {...row, actual: {status, length, text, asmStatus, hex, id: Number(id)}, pass};
});
const failures = results.filter(row => !row.pass);
const summary = Object.fromEntries([...new Set(results.map(row => row.expectation))].map(key => {
  const group = results.filter(row => row.expectation === key);
  return [key, {passed: group.filter(row => row.pass).length, total: group.length}];
}));
fs.writeFileSync(path.join(dir, 'results.json'), JSON.stringify({generated, summary, results}, null, 2) + '\n');
console.log(summary);
console.log('Report: ' + dir);
for (const failure of failures) console.log(failure);
assert.equal(failures.length, 0);
