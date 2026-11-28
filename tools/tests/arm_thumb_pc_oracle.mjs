// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent LLVM 17 oracle for PC-relative forms in early Thumb profiles.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';

const [graph, output] = process.argv.slice(2);
assert(graph && output, 'Pass a staged XS graph and external result directory');
const build = process.env.XS_OHOS_BUILD ?? path.join(process.env.HOME, 'projs/xda');
const mc = process.env.XDA_ORACLE_LLVM_MC ?? path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN ?? path.join(process.env.HOME, 'projs/xs/target-xda/release/xs');
const stage = fs.realpathSync(graph);
fs.mkdirSync(output, { recursive: true });

function invoke(tool, args, input) {
  const result = spawnSync(tool, args, { input, encoding: 'utf8', timeout: 480_000 });
  assert.ifError(result.error);
  return result;
}

assert.match(invoke(mc, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
const address = 0x1000;
const thumbPC = address + 4;
const profiles = [
  ['armv4t', 'thumbv4t'],
  ['armv6-m', 'thumbv6m'],
  ['armv8-m.base', 'thumbv8m.base'],
];
const addressForms = [
  'ldr r0, [pc, #0]',
  'ldr r7, [pc, #1020]',
  'ldr r7, [pc, #1024]',
  'ldr r0, [pc, #2]',
  'ldr r8, [pc, #0]',
  'adr r0, #0',
  'adr r7, #1020',
  'adr r7, #1024',
  'adr r0, #2',
  'adr r8, #0',
];
const branches = [
  ['b', -2048],
  ['b', 2046],
  ['b', -2050],
  ['b', 2048],
  ['b', 1],
  ['beq', -256],
  ['beq', 254],
  ['beq', -258],
  ['beq', 256],
  ['beq', 1],
];
const forms = [
  ...addressForms.map((source) => ({ source, reference: source })),
  ...branches.map(([mnemonic, displacement]) => ({
    source: mnemonic + ' #' + (thumbPC + displacement),
    reference: mnemonic + ' #' + displacement,
    displacement,
  })),
];
const cases = [];
for (const [profile, triple] of profiles) {
  const options = ['-triple=' + triple + '-none-eabi', '-show-inst'];
  for (const form of forms) {
    const asm = invoke(mc, [...options, '-show-encoding'], form.reference + '\n');
    const encoding = asm.stdout.match(/encoding: \[([^\]]+)\]/)?.[1];
    const octets = encoding?.split(',').map((x) => x.trim()) ?? [];
    let hex =
      octets.length && octets.every((x) => /^0x[\da-f]{2}$/i.test(x))
        ? Buffer.from(octets.map(Number)).toString('hex')
        : '';
    assert.equal(Boolean(hex), asm.status === 0, form.reference + asm.stdout + asm.stderr);
    const asmID = Number(asm.stdout.match(/<MCInst #(\d+)/)?.[1] ?? 0);
    let decoderError = '',
      text = '',
      decID = 0;
    if (hex) {
      const decoded = invoke(
        mc,
        [...options, '-disassemble'],
        hex
          .match(/../g)
          .map((b) => '0x' + b)
          .join(' ') + '\n'
      );
      assert.equal(decoded.status, 0, decoded.stderr);
      decoderError = decoded.stderr.trim();
      if (decoderError) {
        assert.match(decoderError, /invalid instruction encoding/);
        hex = '';
      } else {
        const row = decoded.stdout.match(/^\s*(\S[^\n]*?)\s+@ <MCInst #(\d+)/m);
        assert(row, form.reference);
        text = row[1];
        decID = Number(row[2]);
      }
    }
    cases.push({ profile, ...form, hex, asmID, decID, text, diagnostic: asm.stderr, decoderError });
  }
}
const input =
  cases.map((row) => [row.profile, '', 'thumb', row.source, row.hex, address, ''].join('\t')).join('\n') +
  '\n';
fs.writeFileSync(path.join(output, 'input.tsv'), input);
const result = invoke(xs, [path.join(stage, 'xs/tools/arm_numeric_stage_probe.xs')], input);
assert.equal(result.status, 0, result.stderr);
const lines = result.stdout
  .trimEnd()
  .split('\n')
  .map((line) => line.split('|'));
assert.equal(lines.length, cases.length);
fs.writeFileSync(path.join(output, 'result.json'), JSON.stringify({ cases, lines }, null, 2) + '\n');

for (const [i, row] of cases.entries()) {
  const [status, bytes, asmID, decode, consumed, decID, truncated, text] = lines[i];
  const label = row.profile + ' ' + row.source;
  if (!row.hex) {
    assert.notEqual(Number(status), 0, label);
    assert.equal(bytes, '', label);
    if (row.displacement === 1) assert.equal(Number(status), 5, label);
    continue;
  }
  assert.deepEqual([Number(status), bytes, Number(asmID)], [0, row.hex, row.asmID], label);
  assert.deepEqual(
    [Number(decode), Number(consumed), Number(decID), Number(truncated)],
    [0, row.hex.length / 2, row.decID, 1],
    label
  );
  if (row.displacement === undefined) {
    assert.equal(text.replace(/\s+/g, ' '), row.text.replace(/\s+/g, ' '), label);
  } else {
    const printed = text.match(/^(\S+)\s+(0x[\da-f]+|\d+)$/i);
    const relative = row.text.match(/^(\S+)\s+#(-?\d+)$/);
    assert(printed && relative, label);
    assert.equal(printed[1], relative[1], label);
    assert.equal(Number(printed[2]), thumbPC + Number(relative[2]), label);
  }
}
console.log('Early Thumb PC-relative oracle', {
  total: cases.length,
  accepted: cases.filter((row) => row.hex).length,
  llvmAssemblerDecoderDisagreements: cases.filter((row) => row.decoderError).length,
});
