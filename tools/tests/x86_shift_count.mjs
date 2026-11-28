// Independent LLVM17 controls for the normalized legacy group-2 shift pairs.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { existsSync, mkdtempSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';

const [stageArg] = process.argv.slice(2);
assert(stageArg, 'usage: x86_shift_count.mjs STAGE_DIRECTORY');
const stage = resolve(stageArg);
const build = process.env.XS_OHOS_BUILD ?? join(homedir(), 'projs/xda');
const reports = join(build, 'tests');
mkdirSync(reports, { recursive: true });
const work = mkdtempSync(join(reports, 'x86-shift-count-'));
const xs = process.env.XS_BIN ?? join(homedir(), 'projs/xs/target-xda/release/xs');
const mc = process.env.XDA_ORACLE_LLVM_MC ?? join(build, 'oracle-llvm17-build/bin/llvm-mc');
const audit = join(stage, 'audit/x86');
const flat = existsSync(join(stage,'target.pack'));
const pack = readFileSync(join(flat ? stage : audit, 'target.pack'));
const model = JSON.parse(readFileSync(join(flat ? stage : audit, 'match-audit.json'), 'utf8'));
assert.equal(pack.readUInt32LE(12), 3, 'expected execution schema 2.3');

function section(id) {
  const slot = 56 + 20 * (id - 1);
  assert.equal(pack.readUInt32LE(slot), id);
  const cursor = { at: 48 + pack.readUInt32LE(slot + 8) };
  return { count: pack.readUInt32LE(slot + 4), cursor };
}
function number(cursor) {
  let n = 0;
  let bits = 0;
  while (bits <= 28 && cursor.at < pack.length) {
    const byte = pack[cursor.at++];
    n += (byte & 127) * 2 ** bits;
    if (!(byte & 128)) return n;
    bits += 7;
  }
  assert.fail('unbounded bundle field');
}
function text(cursor) {
  const len = number(cursor);
  const value = pack.toString('utf8', cursor.at, cursor.at + len);
  cursor.at += len;
  return value;
}
const instructions = section(6);
const byId = new Map();
for (let i = 0; i < instructions.count; ++i) {
  const { cursor } = instructions;
  const id = number(cursor);
  const name = text(cursor);
  const role = number(cursor);
  number(cursor);
  const fields = Array.from({ length: 20 }, () => number(cursor));
  for (let count = number(cursor) * 2; count > 0; --count) number(cursor);
  for (let count = number(cursor) * 2; count > 0; --count) number(cursor);
  byId.set(id, { name, role, opcode: fields[2], form: fields[3] });
}
const relations = section(12);
const pairs = [];
for (let i = 0; i < relations.count; ++i) {
  const { cursor } = relations;
  const id = number(cursor);
  const peer = number(cursor);
  const literal = number(cursor);
  if (literal !== 1) continue;
  const source = byId.get(id);
  const dest = byId.get(peer);
  assert(source && dest);
  if ((source.opcode & 254) !== 0xc0) continue;
  assert.equal(dest.opcode, source.opcode + 16);
  pairs.push({ id, peer, opcode: source.opcode });
}
assert(pairs.length, 'no implicit shifts in reviewed X86 pack');

function run(tool, args, input) {
  const result = spawnSync(tool, args, { input, encoding: 'utf8', timeout: 1200000, maxBuffer: 16 * 1024 * 1024 });
  assert.equal(result.status, 0, result.stderr || String(result.error));
  return result.stdout;
}
assert.match(run(mc, ['--version']), /LLVM version 17\.0\.6\b/);
const registers = { 8: 'al', 16: 'ax', 32: 'eax', 64: 'rax' };
const sizes = { 8: 'byte', 16: 'word', 32: 'dword', 64: 'qword' };
const bases = { 16: 'si', 32: 'esi', 64: 'rsi' };
const cases = [];
for (const { id, peer, opcode } of pairs) {
  for (const variant of [0, 1]) {
    const row = model.rows.find(r => r.opcode === id && r.variant === variant);
    assert(row, byId.get(id).name);
    const operand = row.classes.map(k => model.classes[k].class).find(c => /^(GR|Mem)\d+$/.test(c));
    const width = Number(/\d+$/.exec(operand)[0]);
    for (const mode of width === 64 ? [64] : [16, 32, 64]) {
      for (const count of [1, 2]) {
        const value = operand.startsWith('GR') ? (variant ? '' : '%') + registers[width] :
          variant ? sizes[width] + ' ptr [' + bases[mode] + ']' : '(%' + bases[mode] + ')';
        const source = row.mnemonic + ' ' + (variant ? value + ', ' + count : '$' + count + ', ' + value);
        const asm = '.code' + mode + '\n' + (variant ? '.intel_syntax noprefix' : '.att_syntax') + '\n' + source + '\n';
        const triple = mode === 64 ? 'x86_64' : 'i386';
        const independent = run(mc, ['--triple=' + triple, '--show-encoding'], asm);
        const bytes = /# encoding: \[([^\]]+)\]/.exec(independent)[1].replaceAll('0x','').replaceAll(',','');
        cases.push({ mode, variant, source, bytes, asmBytes: bytes, explicit: false });
        if (count !== 1) continue;
        const parts = bytes.match(/../g);
        const index = parts.indexOf((opcode + 16).toString(16));
        assert(index >= 0);
        parts[index] = opcode.toString(16);
        parts.push('01');
        const explicit = parts.join('');
        const raw = parts.map(p => '0x' + p).join(' ') + '\n';
        const flags = mode === 16 ? ['-mattr=+16bit-mode,-32bit-mode'] : [];
        const decoded = run(mc, ['--triple=' + triple, '--disassemble', '--show-inst', ...flags], raw);
        assert(decoded.includes('<MCInst #' + id + ' '), decoded + ' expected ' + id);
        cases.push({ mode, variant, source, bytes: explicit, asmBytes: bytes, explicit: true, expectedID: id });
      }
    }
  }
}
const input = cases.map(r => [r.mode,r.variant,r.bytes,r.source].join('\t')).join('\n') + '\n';
writeFileSync(join(work,'inputs.tsv'),input);
const actual = run(xs,[join(stage,'xs/tools/x86_candidate_batch.xs')],input);
writeFileSync(join(work,'actual.tsv'),actual);
const observed = actual.trimEnd().split('\n');
assert.equal(observed.length,cases.length);
for (const [i, row] of cases.entries()) {
  const [status, used, uid, , asmStatus, hex, directStatus, directHex] = observed[i].split('\t');
  assert.deepEqual([status, +used, asmStatus, hex, directStatus, directHex],
    ['0', row.bytes.length / 2, '0', row.asmBytes, '0', row.bytes], JSON.stringify(row));
  if (row.explicit) assert.equal(+uid,row.expectedID,JSON.stringify(row));
}
writeFileSync(join(work,'cases.json'),JSON.stringify(cases,null,2)+'\n');
console.log('X86 implicit shift count: ' + cases.length + ' independent controls over ' + pairs.length + ' record pairs ' + work);
