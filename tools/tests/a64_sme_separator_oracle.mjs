import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const [stageArg, reportArg] = process.argv.slice(2);
assert(stageArg && reportArg, 'usage: a64_sme_separator_oracle.mjs STAGE REPORT.json');
const stage = resolve(stageArg);
const llvm =
  process.env.XDA_ORACLE_LLVM_MC ?? join(process.env.HOME, 'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN ?? join(process.env.HOME, 'projs/xs/target-xda/release/xs');
assert.match(spawnSync(llvm, ['--version'], { encoding: 'utf8' }).stdout, /LLVM version 17\.0\.6\b/);
const shapes = [
  'fmla za.h[w11, 5%s], {z15.h, z16.h}, z2.h',
  'fmls za.h[w11, 5%s], {z15.h, z16.h}, z2.h',
  'add za.s[w11, 5%s], {z4.s, z5.s}',
  'bfdot za.s[w11, 5%s], {z15.h, z16.h}, z2.h',
  'bfmlal za.s[w11, 0:1%s], {z15.h, z16.h}, z2.h',
  'fmlal za.s[w11, 0:1%s], {z15.h, z16.h}, z2.h',
  'fsub za.h[w11, 5%s], {z4.h, z5.h}',
];
const controls = shapes
  .flatMap((form) => [
    { text: form.replace('%s', ''), accepted: true },
    { text: form.replace('%s', ', vgx2'), accepted: true },
    { text: form.replace('%s', ', '), accepted: false },
    { text: form.replace('%s', ', , vgx2'), accepted: false },
    { text: form.replace('%s', ', vgx3'), accepted: false },
  ])
  .concat([
    { text: 'add x0, x1, x2', accepted: true },
    { text: 'add x0, x1,', accepted: false },
    { text: 'ldr x0, [x1, ]', accepted: false },
    { text: 'mov.8b v0, v1', accepted: true },
    { text: 'beq #4', accepted: true },
    { text: '  nop.', accepted: false, offset: 5 },
    { text: 'b..eq #4', accepted: false, offset: 1 },
    { text: 'nop..', accepted: false, offset: 3 },
    { text: 'add.. x0, x1, x2', accepted: false, offset: 3 },
    { text: 'b.eq. #4', accepted: false, offset: 4 },
  ]);
for (const control of controls) {
  const result = spawnSync(llvm, ['-triple', 'aarch64', '-mattr=+all', '-show-encoding'], {
    input: control.text + '\n',
    encoding: 'utf8',
  });
  assert.ifError(result.error);
  assert.equal(result.status === 0, control.accepted, control.text + '\n' + result.stderr);
  if (control.accepted) {
    const bytes = /encoding: \[([^\]]+)\]/.exec(result.stdout)?.[1];
    assert(bytes, control.text);
    control.bytes = Buffer.from(bytes.split(',').map(Number)).toString('hex');
  } else control.llvm = result.stderr.trimEnd();
}
const probe = join(stage, 'xs/tools/a64_empty_form_batch.xs');
const run = spawnSync(xs, ['-l', 'off', probe], {
  input: controls.map((row) => row.text).join('\n') + '\n',
  cwd: join(stage, 'xs'),
  encoding: 'utf8',
  timeout: 1200000,
});
assert.ifError(run.error);
assert.equal(run.status, 0, run.stderr);
const output = run.stdout.trimEnd().split('\n');
assert.equal(output.length, controls.length);
for (const [i, ref] of controls.entries()) {
  const parts = output[i].split('|');
  const [index, status, size, storage, recovered] = parts;
  const [nop, bytes] = parts.slice(-2);
  assert.equal(+index, i);
  assert.equal(+status, ref.accepted ? 0 : 4, ref.text);
  assert.equal(+size, ref.accepted ? 4 : 0, ref.text);
  assert.equal(+storage, +size);
  assert.equal(+recovered, 0);
  if (ref.offset !== undefined) {
    assert.equal(+parts[5], ref.offset, ref.text);
    assert.equal(+parts[6], 1, ref.text);
  }
  assert.equal(nop, '1f2003d5');
  assert.equal(bytes, ref.bytes ?? '', ref.text);
  ref.xda = { status: +status, size: +size, bytes, recovery: nop };
}
writeFileSync(reportArg, JSON.stringify(controls, null, 2) + '\n');
console.log(controls.length, 'SME/generic explicit-separator controls agree with LLVM 17');
