// LLVM 17.0.6 comparison for Zicond, Zbkb, Zbkx and Zmmul.
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {oracleToolchain} from './oracle_toolchain.mjs';

const root = process.env.XDA_SOURCE || path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
fs.mkdirSync(path.join(build, 'tests'), {recursive: true});
const dir = fs.mkdtempSync(path.join(build, 'tests/riscv-scalar-oracle-'));

function invoke(exe, args, input) {
  const result = spawnSync(exe, args, {input, encoding: 'utf8', timeout: 1_200_000, maxBuffer: 64 * 1024 * 1024});
  assert.ifError(result.error);
  assert.notEqual(result.status, null, result.signal);
  return result;
}
function run(exe, args, input) {
  const result = invoke(exe, args, input);
  assert.equal(result.status, 0, result.stderr);
  return result.stdout;
}

const oracle = oracleToolchain(run, {
  ...process.env,
  XDA_ORACLE_LLVM_MC: process.env.XDA_ORACLE_LLVM_MC || process.env.XDA_ORACLE_MC
    || path.join(build, 'oracle-llvm17-build/bin/llvm-mc'),
});
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');

function generatedHashes() {
  return Object.fromEntries(['decode.xs', 'native.xs', 'features.xs'].map(file => [
    file, createHash('sha256').update(fs.readFileSync(path.join(root, 'xs/xda/gen/riscv', file))).digest('hex'),
  ]));
}
const generated = generatedHashes();
const triples = {32: 'riscv32-none-elf', 64: 'riscv64-none-elf'};
const cases = [];

function mcArgs(bits, features, extra) {
  return ['-triple=' + triples[bits], '-mattr=' + features.map(name => '+' + name).join(','), ...extra];
}
function mcRecord(output) {
  const matches = [...output.matchAll(/<MCInst #(\d+) (\w+)/g)];
  assert.equal(matches.length, 1, output);
  return {id: Number(matches[0][1]), record: matches[0][2]};
}
function assembleTrial(bits, features, asm) {
  return invoke(oracle.assembler, mcArgs(bits, features, ['-show-inst', '-show-encoding']), asm + '\n');
}
function accepted(bits, features, asm, expectedRecord, category, decodedRecord = expectedRecord) {
  const note = `RV${bits} ${features}: ${asm}`;
  const assembled = assembleTrial(bits, features, asm);
  assert.equal(assembled.status, 0, assembled.stderr);
  assert.equal(mcRecord(assembled.stdout).record, expectedRecord, note);
  const raw = assembled.stdout.match(/encoding: \[([^\]]+)\]/)?.[1];
  assert.match(raw || '', /^0x[0-9a-f]{2},0x[0-9a-f]{2}(,0x[0-9a-f]{2},0x[0-9a-f]{2})?$/, note);
  const hex = raw.replaceAll('0x', '').replaceAll(',', '');
  const source = path.join(dir, cases.length + '.s');
  const object = source + '.o';
  fs.writeFileSync(source, asm + '\n');
  const attributes = features.map(name => '+' + name);
  oracle.assemble(source, object, {triple: triples[bits], attributes});
  const dump = oracle.disassemble(object, {options: ['-M', 'no-aliases,numeric'], attributes});
  fs.writeFileSync(source + '.dump', dump);
  const line = dump.match(/^\s*0:[ \t]+((?:[a-f0-9]{2} ){1,3}[a-f0-9]{2})[ \t]+([^\n]+)$/m);
  assert(line, dump);
  assert.equal(line[1].replaceAll(' ', ''), hex, note);
  const decoded = run(oracle.assembler, mcArgs(bits, features, ['-disassemble', '-show-inst']), raw + '\n');
  const {id, record} = mcRecord(decoded);
  assert.equal(record, decodedRecord, note);
  const row = {bits, features, asm, hex, text: line[2].trim(), id, record, category, decode: 0, encode: 0};
  cases.push(row);
  return row;
}
function rejected(row, bits, features, asm, decode, encode, category, hex = row.hex) {
  const attempt = assembleTrial(bits, features, asm);
  assert.notEqual(attempt.status, 0, `LLVM accepted RV${bits} ${features}: ${asm}`);
  if (decode !== 2) {
    const raw = '0x' + hex.match(/../g).join(',0x');
    const decoded = invoke(oracle.assembler, mcArgs(bits, features, ['-disassemble', '-show-inst']), raw + '\n');
    assert.doesNotMatch(decoded.stdout, /<MCInst #/, `LLVM decoded RV${bits} ${features} ${hex}: ${decoded.stdout}`);
  }
  const rejectedCase = {bits, features, asm, hex, category, record: row.record, decode, encode};
  cases.push(rejectedCase);
  return rejectedCase;
}

const forms = [
  ['experimental-zicond', 'CZERO_EQZ', 'czero.eqz', 3],
  ['experimental-zicond', 'CZERO_NEZ', 'czero.nez', 3],
  ['zbkx', 'XPERM4', 'xperm4', 3],
  ['zbkx', 'XPERM8', 'xperm8', 3],
  ['zbkb', 'BREV8', 'brev8', 2],
  ['zbkb', 'PACK', 'pack', 3],
  ['zbkb', 'PACKH', 'packh', 3],
  ['zbkb', 'PACKW', 'packw', 3, 64],
  ['zbkb', 'UNZIP_RV32', 'unzip', 2, 32],
  ['zbkb', 'ZIP_RV32', 'zip', 2, 32],
  ['zmmul', 'MUL', 'mul', 3],
  ['zmmul', 'MULH', 'mulh', 3],
  ['zmmul', 'MULHSU', 'mulhsu', 3],
  ['zmmul', 'MULHU', 'mulhu', 3],
  ['zmmul', 'MULW', 'mulw', 3, 64],
];
for (const [feature, record, mnemonic, count, mode] of forms) {
  const operands = count === 3 ? 'x31, x0, x1' : 'x31, x0';
  const asm = mnemonic + ' ' + operands;
  for (const bits of mode ? [mode] : [32, 64]) {
    const row = accepted(bits, [feature], asm, record, 'extension');
    rejected(row, bits, [], asm, 1, 1, 'disabled');
    const badRegister = asm.replace('x31', 'x32');
    rejected(row, bits, [feature], badRegister, 2, 4, 'invalid-register', row.hex.slice(0, 6));
    rejected(row, bits, [], badRegister, 1, 4, 'invalid-register-disabled');
    for (const length of [0, 1, 2, 3]) {
      cases.push({...row, hex: row.hex.slice(0, length * 2), text: '', id: 0, encodeHex: row.hex,
        category: 'truncated', decode: 2});
    }
    if (mode) rejected(row, mode === 32 ? 64 : 32, [feature], asm, 3, 4, 'wrong-xlen');
  }
}

for (const bits of [32, 64]) {
  // Existing intersecting masks must keep the LLVM record and canonical
  // spelling, including general encodings away from the overlap.
  const compressed = [
    ['c.add x1, x2', 'C_ADD'], ['c.ebreak', 'C_EBREAK'],
    ['c.jalr x1', 'C_JALR'], ['c.addi x1, 1', 'C_ADDI'], ['c.nop', 'C_NOP'],
    ['c.addi4spn x8, x2, 4', 'C_ADDI4SPN'], ['c.unimp', 'C_UNIMP'],
    ['c.addi16sp x2, 16', 'C_ADDI16SP'], ['c.lui x3, 1', 'C_LUI'],
    ['c.jr x1', 'C_JR'], ['c.mv x1, x2', 'C_MV'],
  ];
  for (const [asm, record] of compressed) accepted(bits, ['c'], asm, record, 'prior-overlap');
  const unimp = accepted(bits, [], 'unimp', 'UNIMP', 'prior-overlap');
  const csr = accepted(bits, [], 'csrrw x0, 3072, x0', 'CSRRW', 'prior-overlap', 'UNIMP');
  assert.equal(unimp.hex, csr.hex);

  const word = bits === 64 ? 'w' : '';
  const packRecord = bits === 64 ? 'PACKW' : 'PACK';
  const zextRecord = 'ZEXT_H_RV' + bits;
  const pack = `pack${word} x31, x1, x0`;
  const zext = 'zext.h x31, x1';
  const fallback = accepted(bits, ['zbkb'], pack, packRecord, 'overlap-fallback');
  const specific = accepted(bits, ['zbkb', 'zbb'], pack, packRecord, 'overlap-specific', zextRecord);
  const canonical = accepted(bits, ['zbb'], zext, zextRecord, 'overlap-canonical');
  assert.equal(fallback.hex, specific.hex);
  assert.equal(specific.hex, canonical.hex);
  rejected(fallback, bits, [], pack, 1, 1, 'overlap-disabled');

  const divAsm = `div${word} x31, x0, x1`;
  const div = accepted(bits, ['m'], divAsm, 'DIV' + word.toUpperCase(), 'm-division');
  rejected(div, bits, ['zmmul'], divAsm, 1, 1, 'zmmul-no-division');
  const rev8Asm = 'rev8 x31, x0';
  const rev8Record = 'REV8_RV' + bits;
  const zbb = accepted(bits, ['zbb'], rev8Asm, rev8Record, 'shared-predicate');
  const zbkb = accepted(bits, ['zbkb'], rev8Asm, rev8Record, 'shared-predicate');
  assert.equal(zbb.hex, zbkb.hex);
  const shared = [
    ['ANDN', 'andn'], ['ORN', 'orn'], ['XNOR', 'xnor'], ['ROL', 'rol'], ['ROR', 'ror'],
    ...(bits === 64 ? [['ROLW', 'rolw'], ['RORW', 'rorw']] : []),
  ];
  for (const [record, mnemonic] of shared) {
    accepted(bits, ['zbkb'], `${mnemonic} x31, x0, x1`, record, 'shared-predicate');
  }
  if (bits === 64) accepted(bits, ['zbkb'], 'roriw x31, x0, 31', 'RORIW', 'shared-predicate');
  const shift = bits - 1;
  const rori = accepted(bits, ['zbkb'], `rori x31, x0, ${shift}`, 'RORI', 'shared-predicate');
  rejected(rori, bits, ['zbkb'], `rori x31, x0, ${shift + 1}`, 2, 5, 'immediate-range', rori.hex.slice(0, 6));
}

// "no-rvc-hints" is a decoder policy. Automatic ISA enablement leaves
// hints on; explicitly selecting the policy overrides that default.
const hints = [
  ['c.addi x5, 0', 'C_ADDI_HINT_IMM_ZERO'],
  ['c.li x0, -1', 'C_LI_HINT'],
  ['c.lui x0, 1048575', 'C_LUI_HINT'],
  ['c.mv x0, x1', 'C_MV_HINT'],
  ['c.add x0, x1', 'C_ADD_HINT'],
  ['c.slli x0, 1', 'C_SLLI_HINT'],
];
for (const bits of [32, 64]) {
  for (const [asm, record] of hints) {
    const enabled = accepted(bits, ['c'], asm, record, 'hint-default');
    const disabled = rejected(enabled, bits, ['c', 'no-rvc-hints'], asm, 1, 1, 'hint-disabled');
    cases.push({...enabled, profile: 'all', features: [], category: 'hint-all-isa'});
    cases.push({...disabled, profile: 'all', features: ['no-rvc-hints'], category: 'hint-all-isa-disabled'});
  }
}

const input = cases.map(row => `riscv${row.profile ? ':' + row.profile : ''}\t${row.bits}\t${row.features.join(',')}\t0\t${row.hex}\t${row.asm}\n`).join('');
fs.writeFileSync(path.join(dir, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/extensions_batch.xs')], input);
fs.writeFileSync(path.join(dir, 'actual.tsv'), output);
assert.deepEqual(generatedHashes(), generated, 'RISC-V generated modules changed during evaluation');
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, cases.length);
const normalize = text => text.replace(/\s+/g, '');
const failures = [];
const counts = {};
for (let i = 0; i < cases.length; ++i) {
  const row = cases[i];
  const [decode, length, text, encode, hex, id] = rows[i].split('\t');
  const actual = [+decode, +length, normalize(text), +encode, hex, +id];
  const expected = [row.decode, row.decode === 0 ? row.hex.length / 2 : 0, normalize(row.text || ''), row.encode,
    row.encode === 0 ? (row.encodeHex ?? row.hex) : '', row.id || 0];
  if (actual.some((value, index) => value !== expected[index])) failures.push({row, expected, actual});
  else counts[row.category] = (counts[row.category] || 0) + 1;
}
const results = {llvm: oracle.assemblerVersion, generated, counts, cases, failures};
fs.writeFileSync(path.join(dir, 'results.json'), JSON.stringify(results, null, 2) + '\n');
console.log(dir, JSON.stringify(counts));
assert.equal(failures.length, 0, JSON.stringify(failures, null, 2));
