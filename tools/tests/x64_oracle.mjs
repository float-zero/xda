// Independent assembler bytes exercise generated decode and encode paths.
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
const dir = fs.mkdtempSync(path.join(build, 'tests/x64-'));
function run(exe, args, extra = {}) {
  const r = spawnSync(exe, args, {
    encoding: 'utf8',
    maxBuffer: 16 * 1024 * 1024,
    timeout: Number(process.env.XDA_ORACLE_TIMEOUT_MS || 600000),
    ...extra,
  });
  assert(!r.error && r.status === 0, `${path.basename(exe)}: ${r.error || r.stderr}`);
  return r.stdout;
}
const oracle = oracleToolchain(run);
const cases = [];
{
  const bits = 64,
    arch = 'x86';
  const asm = [];
  for (const r of ['rax', 'r8', 'r15']) {
    asm.push(`movabs ${r}, 1234605616436508552`, `lea ${r}, [rip + 16]`, `mov ${r}, qword ptr [rip - 16]`);
    asm.push(`mov ${r}, qword ptr [r12 + r13*8 - 128]`, `mov qword ptr [r13], ${r}`);
    asm.push(`push ${r}`, `pop ${r}`, `call ${r}`, `jmp ${r}`);
    asm.push(`movsx ${r}, al`, `movzx ${r}, ax`, `movsxd ${r}, ecx`);
    asm.push(`imul ${r}, r9`, `imul ${r}, r9, -128`);
  }
  asm.push(
    'call qword ptr [r12 + r13*8 - 128]',
    'call qword ptr [rip + 16]',
    'jmp qword ptr [r15]',
    'cdqe',
    'cqo',
    'syscall',
    'ret',
    'mov spl, r8b',
    'mov r15b, dil'
  );
  const source = path.join(dir, `${arch}-${bits}.s`),
    object = source + '.o';
  fs.writeFileSync(source, '.intel_syntax noprefix\n' + '.text\n' + asm.join('\n') + '\n');
  oracle.assemble(source, object, { triple: 'x86_64-unknown-linux-gnu' });
  const dump = oracle.disassemble(object, { options: ['--x86-asm-syntax=intel', '--print-imm-hex=false'] });
  fs.writeFileSync(source + '.dump', dump);
  const rows = [...dump.matchAll(/^\s*[0-9a-f]+:\s+((?:[0-9a-f]{2} )*[0-9a-f]{2})[ \t]+([^\n]+)$/gm)];
  assert.equal(rows.length, asm.length);
  rows.forEach((m, i) =>
    cases.push({
      arch,
      bits,
      features: '',
      asm: asm[i],
      expectedText: m[2].replace(/\s+#.*$/, '').trim(),
      hex: m[1].replaceAll(' ', ''),
    })
  );
}
const input = cases.map((c) => `${c.arch}\t${c.bits}\t${c.features}\t0\t${c.hex}\t${c.asm}\n`).join('');
fs.writeFileSync(path.join(dir, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/extensions_batch.xs')], { input });
fs.writeFileSync(path.join(dir, 'actual.tsv'), output);
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, cases.length);
const norm = (s) => s.toLowerCase().replace(/\s+/g, '');
const results = cases.map((c, i) => {
  const [status, length, text, encoded, hex] = rows[i].split('\t');
  return {
    ...c,
    status,
    length,
    text,
    encoded,
    actualHex: hex,
    pass:
      status === '0' &&
      +length === c.hex.length / 2 &&
      norm(text) === norm(c.expectedText) &&
      encoded === '0' &&
      hex === c.hex,
  };
});
const summary = {
  oracle: oracle.assemblerVersion,
  disassembler: oracle.disassemblerVersion,
  total: results.length,
  passed: results.filter((c) => c.pass).length,
};
fs.writeFileSync(path.join(dir, 'results.json'), JSON.stringify(results, null, 2) + '\n');
console.log(summary);
for (const r of results.filter((c) => !c.pass).slice(0, 30)) console.log(r);
console.log('Report: ' + path.relative(build, dir));
assert.equal(summary.passed, summary.total);
