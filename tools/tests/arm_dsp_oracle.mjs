// LLVM 17.0.6 record IDs and assembly forms for the 60 Thumb-2 DSP additions.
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
const dir = fs.mkdtempSync(path.join(build, 'tests/arm-dsp-oracle-'));

function invoke(exe, args, input) {
  return spawnSync(exe, args, {input, encoding: 'utf8', timeout: 1_200_000, maxBuffer: 64 * 1024 * 1024});
}

function run(exe, args, input) {
  const result = invoke(exe, args, input);
  assert(!result.error && result.status === 0, `${exe}: ${result.error || result.stderr}`);
  return result.stdout;
}

const oracle = oracleToolchain(run, {
  ...process.env,
  XDA_ORACLE_LLVM_MC: process.env.XDA_ORACLE_LLVM_MC || process.env.XDA_ORACLE_MC
    || path.join(build, 'oracle-llvm17-build/bin/llvm-mc'),
});
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');

const forms = fs.readFileSync(path.join(import.meta.dirname, 'arm_dsp_cases.tsv'), 'utf8')
  .trimEnd().split('\n').map(line => {
    const [id, record, asm] = line.split('\t');
    assert(/^\d+$/.test(id) && record && asm, line);
    return {id: Number(id), record, asm};
  });
assert.equal(forms.length, 60);
assert.equal(new Set(forms.map(form => form.id)).size, 60);

function generatedHashes() {
  return Object.fromEntries(['decode.xs', 'native.xs', 'features.xs'].map(file => [
    file, createHash('sha256').update(fs.readFileSync(path.join(root, 'xs/xda/gen/arm', file))).digest('hex'),
  ]));
}
const generated = generatedHashes();

const llvmProfiles = ['armv7-a', 'armv6t2', 'armv5te', 'armv7-m'];
const assembled = new Map();
const llvmRejections = {};
for (const profile of llvmProfiles) {
  const source = path.join(dir, `${profile}.s`);
  const object = source + '.o';
  fs.writeFileSync(source, [
    '.syntax unified', `.arch ${profile}`, '.text', '.thumb', ...forms.map(row => row.asm), '',
  ].join('\n'));
  const result = invoke(oracle.assembler, oracle.assembleArgs(source, object, {triple: 'armv7-none-eabi'}));
  fs.writeFileSync(source + '.stderr', result.stderr);
  if (profile === 'armv5te' || profile === 'armv7-m') {
    assert(!result.error && result.status > 0, `expected LLVM rejection of ${profile}`);
    const lines = new Set([...result.stderr.matchAll(/:(\d+):\d+: error:/g)].map(match => Number(match[1])));
    forms.forEach((form, i) => assert(lines.has(i + 5), `${profile} accepted ${form.record}`));
    llvmRejections[profile] = forms.length;
    continue;
  }

  assert(!result.error && result.status === 0, result.error || result.stderr);
  const instructions = run(oracle.assembler, ['-triple=armv7-none-eabi', '-show-inst', source]);
  fs.writeFileSync(source + '.mcinst', instructions);
  const records = [...instructions.matchAll(/<MCInst #(\d+) (\w+)/g)];
  assert.deepEqual(records.map(([, id, name]) => [Number(id), name]),
    forms.map(row => [row.id, row.record]), `LLVM record identities for ${profile}`);
  const dump = oracle.disassemble(object, {options: ['-r', '--print-imm-hex=false']});
  fs.writeFileSync(source + '.dump', dump);
  assert(!/\bR_ARM_/.test(dump), `unresolved relocations in ${profile}`);
  const rows = [...dump.matchAll(/^\s*([0-9a-f]+):[ \t]+([0-9a-f]{4} [0-9a-f]{4})[ \t]+([^\n]+)$/gm)];
  assert.equal(rows.length, forms.length, dump);
  assembled.set(profile, rows.map(([_, address, raw, text], i) => ({
    ...forms[i],
    address: Number.parseInt(address, 16),
    hex: raw.split(' ').flatMap(word => word.match(/../g).reverse()).join(''),
    text: text.trim().replace(/\s+/g, ' '),
  })));
}

const v7 = assembled.get('armv7-a');
const a32Source = path.join(dir, 'a32-isolation.s');
const a32Object = a32Source + '.o';
fs.writeFileSync(a32Source, [
  '.syntax unified', '.arch armv7-a', '.text', '.arm',
  ...v7.map(row => '.inst 0x' + Buffer.from(row.hex, 'hex').readUInt32LE().toString(16)), '',
].join('\n'));
oracle.assemble(a32Source, a32Object, {triple: 'armv7-none-eabi'});
const a32Dump = oracle.disassemble(a32Object, {options: ['--print-imm-hex=false']});
fs.writeFileSync(a32Source + '.dump', a32Dump);
const a32Rows = [...a32Dump.matchAll(/^\s*([0-9a-f]+):[ \t]+([0-9a-f]{8})[ \t]+([^\n]+)$/gm)];
assert.equal(a32Rows.length, v7.length, a32Dump);

const cases = [
  ...[...assembled].flatMap(([profile, rows]) => rows.map(row => ({...row, profile, bits: 16, expectation: 'accept'}))),
  ...['armv5te', 'armv7-m'].flatMap(profile => v7.map(row => ({...row, profile, bits: 16, expectation: 'reject'}))),
  ...v7.map((row, i) => ({
    ...row, profile: 'armv7-a', bits: 32, expectation: 'decode-isolation',
    a32Text: a32Rows[i][3].trim().replace(/\s+<[^>]*>/, '').replace(/\s+@.*$/, ''),
  })),
];
const input = cases.map(row => `arm:${row.profile}\t${row.bits}\t\t${row.address}\t${row.hex}\t${row.asm}\n`).join('');
fs.writeFileSync(path.join(dir, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/extensions_batch.xs')], input);
fs.writeFileSync(path.join(dir, 'actual.tsv'), output);
assert.deepEqual(generatedHashes(), generated, 'ARM generated modules changed during evaluation');
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, cases.length);

const normalize = text => text.toLowerCase().replace(/\s+/g, '');
const thumbIds = new Set(forms.map(form => form.id));
const results = cases.map((row, i) => {
  const [status, length, text, assembleStatus, hex, id] = rows[i].split('\t');
  const decodePass = row.expectation === 'accept'
    ? status === '0' && length === '4' && Number(id) === row.id && normalize(text) === normalize(row.text)
    : row.expectation === 'reject'
      ? status === '1' && length === '0' && text === '' && id === '0'
      : !thumbIds.has(Number(id)) && (status === '0'
        ? length === '4' && row.a32Text !== '<unknown>' && normalize(text) === normalize(row.a32Text)
        : length === '0' && id === '0');
  const assemblePass = row.expectation === 'accept'
    ? assembleStatus === '0' && hex === row.hex
    : row.expectation === 'reject'
      ? assembleStatus === '1' && hex === ''
      : null;
  return {
    ...row, actual: {status, length, text, assembleStatus, hex, id: Number(id)},
    decodePass, assemblePass, pass: decodePass && (assemblePass ?? true),
  };
});
const groups = Object.fromEntries([...new Set(cases.map(row => `${row.profile}/${row.bits}`))].map(key => {
  const group = results.filter(row => `${row.profile}/${row.bits}` === key);
  return [key, {passed: group.filter(row => row.pass).length, total: group.length}];
}));
fs.writeFileSync(path.join(dir, 'results.json'), JSON.stringify({generated, llvmRejections, groups, results}, null, 2) + '\n');
const failed = results.filter(row => !row.pass);
console.log({assembler: oracle.assemblerVersion, disassembler: oracle.disassemblerVersion, groups, llvmRejections});
console.log('Report: ' + dir);
for (const row of failed) console.log(row);
assert.equal(failed.length, 0);
