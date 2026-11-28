// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
const assert = require('node:assert/strict');
const fs = require('node:fs');
const { join, resolve } = require('node:path');
const { spawnSync } = require('node:child_process');

const [graph, output] = process.argv.slice(2);
assert(graph && output, 'Pass a staged XS graph and an external result directory');
const { XDA_ORACLE_LLVM_MC: mc, XS_BIN: xs, XS_LIB_ROOT: libs } = process.env;
assert(mc && xs && libs, 'Set XDA_ORACLE_LLVM_MC, XS_BIN and XS_LIB_ROOT');
const out = resolve(output);
fs.mkdirSync(out, { recursive: true });

function run(bin, args, input) {
  const result = spawnSync(bin, args, { input, encoding: 'utf8', timeout: 480_000 });
  if (result.error) throw result.error;
  return result;
}
const version = run(mc, ['--version']);
assert.equal(version.status, 0, version.stderr);
assert.match(version.stdout, /LLVM version 17\.0\.6\b/);

const forms = [];
for (const direction of ['ia', 'ib', 'da', 'db']) {
  forms.push(
    ['stm' + direction + ' r0!, {r1,r2}^', /system STM cannot have writeback/],
    ['stm' + direction + ' r0, {r1,r2}^'],
    ['ldm' + direction + ' r0!, {r1,r2}^', /writeback register only allowed on system LDM/],
    ['ldm' + direction + ' r0!, {r1,pc}^'],
    ['ldm' + direction + ' r0!, {r0,r1,pc}^'],
    ['ldm' + direction + ' r0, {r1,r2}^'],
    ['stm' + direction + ' r0!, {r1,r2}'],
    ['ldm' + direction + ' r0!, {r1,r2}']
  );
}
forms.push(
  ['ldmia r0!, {sp, pc}^'],
  ['ldmia sp!, {r1, pc}^'],
  ['ldmia pc!, {r1, pc}^'],
  ['ldmia r0!, {pc}^'],
  ['ldmia r0!, {}^', /register expected/],
  ['ldmia r0!, {pc,pc}^'],
  ['ldmia r0!, {r1,r1,pc}^'],
  ['stmia r0, {sp}^']
);
// Raw words have valid LLVM decoder/formatter entries but reserved source forms.
forms.push(
  ['stmdalo r9!, {r0, r1, r5, r6, r11, r12, lr} ^', /system STM cannot have writeback/, '63586938'],
  ['stmdblo r9!, {r0, r1, r5, r6, r11, r12, lr} ^', /system STM cannot have writeback/, '63586939'],
  ['stmlo r9!, {r0, r1, r5, r6, r11, r12, lr} ^', /system STM cannot have writeback/, '6358e938'],
  ['stmiblo r9!, {r0, r1, r5, r6, r11, r12, lr} ^', /system STM cannot have writeback/, '6358e939']
);
const args = ['-triple=armv7a-none-eabi', '-show-inst'];
const cases = forms.map(([source, diagnostic, reservedBytes]) => {
  const asm = run(mc, [...args, '-show-encoding'], source + '\n');
  const encoding = asm.stdout.match(/encoding: \[([^\]]+)\]/)?.[1];
  const bytes =
    encoding
      ?.match(/0x([0-9a-f]{2})/gi)
      .map((part) => part.slice(2))
      .join('') ||
    reservedBytes ||
    '';
  const asmID = Number(asm.stdout.match(/<MCInst #(\d+)/)?.[1] || 0);
  if (diagnostic) {
    assert.notEqual(asm.status, 0, source);
    assert.match(asm.stderr, diagnostic);
    assert(!encoding, source);
  } else {
    assert.equal(asm.status, 0, asm.stderr);
    assert.equal(bytes.length, 8, source);
  }
  let text = '',
    decID = 0;
  if (bytes) {
    const decoded = run(
      mc,
      [...args, '-disassemble'],
      bytes
        .match(/../g)
        .map((byte) => '0x' + byte)
        .join(' ') + '\n'
    );
    assert.equal(decoded.status, 0, decoded.stderr);
    assert.equal(decoded.stderr.trim(), '', source);
    const record = decoded.stdout.match(/^\s*(\S[^\n]*?)\s+@ <MCInst #(\d+)/m);
    assert(record, source);
    text = record[1];
    decID = Number(record[2]);
    if (!diagnostic) assert.equal(asmID, decID, source);
  }
  return { source, diagnostic: asm.stderr, accepted: !diagnostic, bytes, asmID, text, decID };
});
const input =
  cases.map((row) => ['armv7-a', '', 'a32', row.source, row.bytes, '0', ''].join('\t')).join('\n') + '\n';
fs.writeFileSync(join(out, 'oracle-input.tsv'), input);
const actual = run(xs, [join(resolve(graph), 'xs/tools/arm_numeric_stage_probe.xs')], input);
assert.equal(actual.status, 0, actual.stderr);
const rows = actual.stdout
  .trimEnd()
  .split('\n')
  .map((line) => line.split('|'));
assert.equal(rows.length, cases.length);
fs.writeFileSync(join(out, 'system-list-oracle.json'), JSON.stringify({ cases, rows }, null, 2) + '\n');
const normalize = (text) => text.trim().toLowerCase().replace(/\s+/g, ' ');
for (const [i, row] of cases.entries()) {
  const [status, bytes, asmID, decode, consumed, decID, truncated, text] = rows[i];
  assert.equal(Number(status), row.accepted ? 0 : 4, row.source);
  assert.equal(bytes, row.accepted ? row.bytes : '', row.source);
  if (row.accepted) assert.equal(Number(asmID), row.asmID, row.source);
  if (row.bytes) {
    assert.equal(Number(decode), 0, row.source);
    assert.equal(Number(consumed), 4, row.source);
    assert.equal(Number(decID), row.decID, row.source);
    assert.equal(normalize(text), normalize(row.text), row.source);
    assert.equal(truncated, '1', row.source);
  }
}
console.log('ARM user register-list exact assembler and decoder cases', cases.length);
