// Independent LLVM integrated assembler goldens. Not used to generate runtime tables.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { oracleToolchain } from './oracle_toolchain.mjs';
const root = path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
assert(!path.resolve(build).startsWith(root + path.sep) && path.resolve(build) !== root);
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
fs.mkdirSync(path.join(build, 'tests'), { recursive: true });
const dir = fs.mkdtempSync(path.join(build, 'tests/multiarch-'));
function run(exe, args, extra = {}) {
  let r = spawnSync(exe, args, {
    encoding: 'utf8',
    maxBuffer: 16 * 1024 * 1024,
    timeout: Number(process.env.XDA_ORACLE_TIMEOUT_MS || 600000),
    ...extra,
  });
  assert(!r.error && r.status === 0, `${path.basename(exe)} failed: ${r.error || r.stderr}`);
  return r.stdout;
}
const oracle = oracleToolchain(run);
const cases = [];
for (const bits of [32, 64]) {
  const asm = [];
  const regs =
    bits === 64 ? ['rax', 'rcx', 'rsp', 'rbp', 'r8', 'r15'] : ['eax', 'ecx', 'esp', 'ebp', 'esi', 'edi'];
  for (const op of ['mov', 'add', 'sub', 'and', 'or', 'xor', 'cmp', 'test'])
    for (let i = 0; i < regs.length; i++) asm.push(`${op} ${regs[i]}, ${regs[(i + 1) % regs.length]}`);
  for (const op of ['add', 'sub', 'and', 'or', 'xor', 'cmp'])
    for (const imm of [-128, -1, 1, 127, 128, 32767]) asm.push(`${op} ${regs[1]}, ${imm}`);
  for (const reg of regs) {
    asm.push(`mov ${reg}, 123456`);
    asm.push(`mov ${reg}, ${bits === 64 ? 'qword' : 'dword'} ptr [${regs[1]} + ${regs[4]}*4 + 16]`);
  }
  for (const op of ['push', 'pop', 'inc', 'dec', 'neg', 'not'])
    for (const reg of regs) asm.push(`${op} ${reg}`);
  asm.push('nop', 'ret', 'int3');
  for (const cc of ['o', 'no', 'b', 'ae', 'e', 'ne', 'be', 'a', 's', 'ns', 'p', 'np', 'l', 'ge', 'le', 'g']) {
    asm.push(`set${cc} al`, `j${cc} .+8`, `j${cc} .+256`);
  }
  const source = path.join(dir, `x86-${bits}.s`),
    object = source + '.o';
  fs.writeFileSync(
    source,
    '.intel_syntax noprefix\n.text\n' +
      asm.map((s, i) => `case_${i}:\n${s.replace('.+', `case_${i}+`)}`).join('\n') +
      '\n'
  );
  oracle.assemble(source, object, { triple: `${bits === 64 ? 'x86_64' : 'i386'}-unknown-linux-gnu` });
  const dump = oracle.disassemble(object, { options: ['--x86-asm-syntax=intel', '--print-imm-hex=false'] });
  fs.writeFileSync(source + '.dump', dump);
  const rows = [...dump.matchAll(/^\s*([0-9a-f]+):[ \t]+((?:[0-9a-f]{2} )*[0-9a-f]{2})[ \t]+([^\n]+)$/gm)];
  assert.equal(rows.length, asm.length, 'oracle instruction count');
  for (const [, address, bytes, text] of rows) {
    cases.push({
      arch: 'x86',
      bits,
      address,
      hex: bytes.replaceAll(' ', ''),
      expected: text.trim().replace(/\s+<[^>]+>$/, ''),
      source: 'LLVM object disassembly',
    });
  }
}
for (const bits of [32, 64]) {
  const asm = [];
  for (const op of [
    'add',
    'sub',
    'sll',
    'slt',
    'sltu',
    'xor',
    'srl',
    'sra',
    'or',
    'and',
    ...(bits === 64 ? ['addw', 'subw', 'sllw', 'srlw', 'sraw'] : []),
  ])
    for (const r of [0, 1, 15, 31]) asm.push(`${op} x${r}, x${(r + 1) % 32}, x${(r + 2) % 32}`);
  for (const op of ['addi', 'slti', 'sltiu', 'xori', 'ori', 'andi', ...(bits === 64 ? ['addiw'] : [])])
    for (const imm of [-2048, -1, 0, 2047]) asm.push(`${op} x15, x31, ${imm}`);
  for (const op of ['slli', 'srli', 'srai'])
    for (const n of [0, 1, 31, ...(bits === 64 ? [32, 63] : [])]) asm.push(`${op} x1, x31, ${n}`);
  for (const op of ['lb', 'lh', 'lw', 'lbu', 'lhu', ...(bits === 64 ? ['ld', 'lwu'] : [])])
    for (const n of [-2048, 0, 2047]) asm.push(`${op} x15, ${n}(x31)`);
  for (const op of ['sb', 'sh', 'sw', ...(bits === 64 ? ['sd'] : [])])
    for (const n of [-2048, 0, 2047]) asm.push(`${op} x15, ${n}(x31)`);
  for (const op of ['lui', 'auipc']) for (const n of [0, 1, 524288, 1048575]) asm.push(`${op} x1, ${n}`);
  asm.push('ecall', 'ebreak', 'fence iorw, iorw', 'fence rw, rw', 'fence 0, 0');
  for (const op of ['beq', 'bne', 'blt', 'bge', 'bltu', 'bgeu'])
    for (const n of [-4096, -2, 0, 4094]) asm.push(`${op} x1, x31, ${n}`);
  for (const n of [-1048576, -2, 0, 1048574]) asm.push(`jal x1, ${n}`);
  for (const op of ['jalr']) for (const n of [-2048, 0, 2047]) asm.push(`${op} x1, ${n}(x31)`);
  const source = path.join(dir, `riscv-${bits}.s`),
    object = source + '.o';
  fs.writeFileSync(
    source,
    '.option norvc\n.text\n' + asm.map((s, i) => `case_${i}:\n${s}`).join('\n') + '\n'
  );
  oracle.assemble(source, object, { triple: `riscv${bits}-unknown-elf`, march: `rv${bits}i` });
  const dump = oracle.disassemble(object);
  fs.writeFileSync(source + '.dump', dump);
  const rows = [...dump.matchAll(/^\s*[0-9a-f]+:\s+((?:[0-9a-f]{2} ){3}[0-9a-f]{2})\s+[^\n]+$/gm)];
  assert.equal(rows.length, asm.length, 'oracle instruction count');
  rows.forEach((m, i) =>
    cases.push({
      arch: 'riscv',
      bits,
      hex: m[1].replaceAll(' ', ''),
      expected: asm[i],
      source: 'LLVM integrated assembler',
    })
  );
}
const input = cases.map((c) => `${c.arch}\t${c.bits}\t${c.address ?? '0'}\t${c.hex}\n`).join('');
fs.writeFileSync(path.join(dir, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/multiarch_batch.xs')], { input });
fs.writeFileSync(path.join(dir, 'actual.tsv'), output);
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, cases.length, 'XS result count');
const normalize = (s) =>
  s
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .replace(/\s*([,+*()\[\]])\s*/g, '$1')
    .trim();
const results = cases.map((c, i) => {
  const [status, consumed, text] = rows[i].split('\t');
  return {
    ...c,
    status: Number(status),
    consumed: Number(consumed),
    actual: text,
    pass:
      status === '0' && Number(consumed) === c.hex.length / 2 && normalize(text) === normalize(c.expected),
  };
});
const summary = {
  oracle: oracle.assemblerVersion,
  disassembler: oracle.disassemblerVersion,
  total: results.length,
  passed: results.filter((c) => c.pass).length,
  groups: Object.fromEntries(
    ['x86-32', 'x86-64', 'riscv-32', 'riscv-64'].map((key) => {
      const selected = results.filter((c) => `${c.arch}-${c.bits}` === key);
      return [key, { total: selected.length, passed: selected.filter((c) => c.pass).length }];
    })
  ),
};
fs.writeFileSync(path.join(dir, 'results.json'), JSON.stringify(results, null, 2) + '\n');
fs.writeFileSync(path.join(dir, 'summary.json'), JSON.stringify(summary, null, 2) + '\n');
console.log(JSON.stringify(summary, null, 2));
for (const c of results.filter((c) => !c.pass).slice(0, 20))
  console.log(`${c.arch}-${c.bits} ${c.hex} ${c.expected}: status=${c.status} actual=${c.actual}`);
console.log('Report: ' + path.relative(build, dir));
assert.equal(summary.passed, summary.total, 'decoder goldens failed');
