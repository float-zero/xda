// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent LLVM oracle for ordinary Thumb writeback and stack aliases.
const fs = require('node:fs'),
  assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const { join, resolve } = require('node:path');
const [graph, output] = process.argv.slice(2);
assert(graph && output, 'Pass a staged XS graph and an external result directory');
const { XDA_ORACLE_LLVM_MC: mc, XS_BIN: xs, XS_LIB_ROOT: libs } = process.env;
assert(mc && xs && libs, 'Set XDA_ORACLE_LLVM_MC, XS_BIN and XS_LIB_ROOT');
const out = resolve(output);
fs.mkdirSync(out, { recursive: true });
function run(bin, args, input) {
  const result = spawnSync(bin, args, {
    input,
    encoding: 'utf8',
    timeout: 480_000,
    maxBuffer: 8 * 1024 * 1024,
  });
  if (result.error) throw result.error;
  return result;
}
const version = run(mc, ['--version']);
assert.equal(version.status, 0, version.stderr);
assert.match(version.stdout, /LLVM version 17\.0\.6\b/);
const matrix = [];
for (const [profile, triple] of [
  ['armv7-a', 'thumbv7a'],
  ['armv7e-m', 'thumbv7em'],
]) {
  const statements = [
    ['pop {sp, pc}', profile === 'armv7-a'],
    ['pop.w {sp, pc}', false],
    ['pop {lr, pc}', false],
    ['pop.w {lr, pc}', false],
    ['pop {r0,pc}', true],
    ['pop.w {r0,pc}', true],
    ['pop.w {r8,lr}', true],
    ['ldm.w r3, {sp, pc}', false],
    ['ldm.w r3, {lr, pc}', false],
    ['ldm.w pc, {lr, pc}', false],
    ['ldm.w r3!, {r1, lr, pc}', false],
    ['ldm.w r3!, {r3,pc}', false],
    ['ldmdb r3, {r1, pc}', true],
    ['ldmdb r3, {r1, lr, pc}', false],
    ['ldmdb r3!, {r1, sp}', false],
    ['ldm.w r3, {pc}', true],
    ['ldm.w pc, {r1, pc}', true],
    ['stm.w r3, {sp, r0}', false],
    ['stm.w r3, {lr, r0}', true],
    ['stmdb r3!, {pc, r0}', false],
    ['push.w {sp, lr}', false],
    ['push.w {r8, lr}', true],
    ['ldmia r3!, {r0,r1}', true],
    ['ldmia r3!, {r0,pc}', true],
  ];
  for (const [text, accepted] of statements) {
    const args = ['-triple=' + triple + '-none-eabi', '-show-encoding', '-show-inst'];
    const result = run(mc, args, text + '\n');
    assert.equal(result.status === 0, accepted, text + ' ' + result.stderr);
    const hex =
      result.stdout
        .match(/encoding: \[([^\]]+)\]/)?.[1]
        .split(',')
        .map((byte) => byte.trim().slice(2))
        .join('') || '';
    const instructionID = Number(result.stdout.match(/<MCInst #(\d+)/)?.[1] || 0);
    const assemblyStatus = accepted ? 0 : 4;
    matrix.push({
      profile,
      triple,
      text,
      accepted,
      hex,
      instructionID,
      assemblyStatus,
      diag: result.stderr,
      stdout: result.stdout,
    });
  }
}
const input =
  matrix.map((row) => [row.profile, '', 'thumb', row.text, row.hex, 0, ''].join('\t')).join('\n') + '\n';
const actual = run(xs, [join(resolve(graph), 'xs/tools/arm_numeric_stage_probe.xs')], input);
assert.equal(actual.status, 0, actual.stderr);
const rows = actual.stdout
  .trimEnd()
  .split('\n')
  .map((line) => line.split('|'));
assert.equal(rows.length, matrix.length);
fs.writeFileSync(join(out, 'thumb-list-oracle.json'), JSON.stringify({ matrix, rows }, null, 2) + '\n');
for (const [i, row] of matrix.entries()) {
  const [status, bytes, id] = rows[i];
  assert.equal(Number(status), row.assemblyStatus, row.text + ' ' + row.profile);
  assert.equal(bytes, row.hex, row.text + ' ' + row.profile);
  if (row.accepted) assert.equal(Number(id), row.instructionID, row.text + ' ' + row.profile);
}
console.log('ARM ordinary Thumb register-list controls', matrix.length);
