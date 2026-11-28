import { spawnSync } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import assert from 'node:assert/strict';
const [stageArg, reportArg] = process.argv.slice(2);
assert(stageArg && reportArg, 'usage: a64_movwide_absolute_oracle.mjs STAGE REPORT.json');
const stage = resolve(stageArg);
const report = resolve(reportArg);
const work = mkdtempSync(join(dirname(report), 'a64-movwide-absolute-'));
const llvm = process.env.HOME + '/projs/xda/oracle-llvm17-build/bin/';
const mc = process.env.XDA_ORACLE_LLVM_MC ?? llvm + 'llvm-mc';
const objdump = process.env.XDA_ORACLE_LLVM_OBJDUMP ?? llvm + 'llvm-objdump';
for (const tool of [mc, objdump])
  assert.match(spawnSync(tool, ['--version'], { encoding: 'utf8' }).stdout, /LLVM version 17\.0\.6\b/);
const cases = [];
for (const m of ['movk', 'movn', 'movz'])
  for (const r of ['w', 'x'])
    for (let g = 0; g < (r === 'w' ? 2 : 4); g++) {
      const shift = BigInt(g * 16);
      for (const [modifier, value] of [
        ['abs_g' + g, '0x' + (0x1234n << shift).toString(16)],
        ['abs_g' + g, '65536<<' + shift],
        ...(g < 3
          ? [
              ['abs_g' + g + '_nc', '-1'],
              ['abs_g' + g + '_s', '-(5<<' + shift + ')'],
              ['abs_g' + g + '_s', '-(65536<<' + shift + ')'],
            ]
          : []),
      ])
        cases.push(m + ' ' + r + '0, #:' + modifier + ':' + value);
    }
cases.push(
  'movz xzr, :ABS_G0:(2+3)*5',
  'movz x0, #:abs_g0:(1<<15)-1 // tail',
  'movz x0, #:prel_g0:1',
  'movz x0, #:tprel_g0:123',
  'movz w0, #:abs_g2:1',
  'movz x0, #:abs_g0:1, lsl #0',
  'movz x0, #:abs_g0_s:-65535',
  'movn x0, #:abs_g1_s:-65536',
  'movz x0, #:abs_g3:-1',
  'movz x0, #:abs_g0:0xffffffffffffffff'
);
const rows = cases.map((text) => {
  const r = spawnSync(mc, ['-triple', 'aarch64', '-filetype=obj', '-o', work + '/test.o'], {
    input: text + '\n',
    encoding: 'utf8',
  });
  assert.ifError(r.error);
  if (r.status !== 0)
    return { text, status: r.stderr.includes('fixup value out of range') ? 5 : 4, error: r.stderr };
  const d = spawnSync(objdump, ['-s', '-r', work + '/test.o'], { encoding: 'utf8' });
  assert.equal(d.status, 0);
  assert(!d.stdout.includes('RELOCATION RECORDS'));
  const bytes = /Contents of section \.text:\n\s*0000\s+([0-9a-f]{8})\b/.exec(d.stdout)?.[1];
  assert(bytes, d.stdout);
  return { text, status: 0, bytes };
});
const input = rows.map((row) => row.text).join('\n') + '\n';
const xs = process.env.XS_BIN ?? join(process.env.HOME, 'projs/xs/target-xda/release/xs');
const root = join(stage, 'xs');
const result = spawnSync(xs, ['-l', 'off', join(root, 'tools/a64_movwide_absolute_batch.xs')], {
  input,
  encoding: 'utf8',
  cwd: root,
  timeout: 1200000,
});
assert.ifError(result.error);
assert.equal(result.status, 0, result.stderr);
const output = result.stdout.trimEnd().split('\n');
assert.equal(output.length, rows.length);
for (const [i, ref] of rows.entries()) {
  const parts = output[i].split('|');
  const [id, status, used, storage, recovery] = parts.map(Number);
  const bytes = parts.at(-1);
  assert.equal(id, i);
  assert.equal(status, ref.status, ref.text);
  assert.equal(used, ref.status === 0 ? 4 : 0, ref.text);
  assert.equal(storage, used);
  assert.equal(recovery, 0, ref.text);
  assert.equal(bytes, ref.bytes ?? '', ref.text);
  const diagnosed = parts.length === 9;
  if (ref.status === 5) assert(diagnosed && +parts[6] > 0, ref.text);
  ref.xda = {
    status,
    used,
    storage,
    recovery,
    bytes,
    offset: diagnosed ? +parts[5] : null,
    length: diagnosed ? +parts[6] : null,
  };
}
writeFileSync(report, JSON.stringify(rows, null, 2) + '\n');
console.log(rows.length, 'LLVM 17 MOVW absolute fixup controls passed');
