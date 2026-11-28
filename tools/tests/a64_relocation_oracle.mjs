// Confirm directive-only ELF relocations and numeric Context recovery.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { copyFileSync, mkdtempSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { homedir } from 'node:os';
import { join } from 'node:path';

const [stageArg, reportArg, baseline] = process.argv.slice(2);
assert(
  stageArg && reportArg && [undefined, '--baseline'].includes(baseline),
  'usage: a64_relocation_oracle.mjs STAGE REPORT.json [--baseline]'
);
const stage = realpathSync(stageArg);
const home = homedir();
const mc = process.env.XDA_ORACLE_LLVM_MC ?? join(home, 'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const objdump =
  process.env.XDA_ORACLE_LLVM_OBJDUMP ?? join(home, 'projs/xda/oracle-llvm17-build/bin/llvm-objdump');
const xs = process.env.XS_BIN ?? join(home, 'projs/xs/target-xda/release/xs');
function run(tool, args, input) {
  const result = spawnSync(tool, args, { input, encoding: 'utf8', timeout: 1200000 });
  assert.ifError(result.error);
  assert(!result.signal, result.stderr);
  return result;
}
for (const executable of [mc, objdump])
  assert.match(run(executable, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
const scratch = mkdtempSync(join(stage, 'a64-elf-relocations.'));
const truth = [
  { text: '.tlsdesccall xda_tls', symbol: 'xda_tls' },
  { text: '  .tlsdesccall .external_tls', symbol: '.external_tls' },
  { text: '.tlsdesccall "external-tls"', symbol: 'external-tls' },
  { text: '.tlsdesccall xda_tls // comment', symbol: 'xda_tls' },
  { text: '.tlsdesccall', reject: true },
  { text: '.tlsdesccall 42', reject: true },
  { text: '.tlsdesccall xda_tls, extra', reject: true },
  { text: '.tlsdesccall xda_tls+4', reject: true },
  { text: '.tlsdesccallx xda_tls', reject: true },
];
const oracle = truth.map((item, index) => {
  const object = join(scratch, index + '.o');
  const generated = run(mc, ['--triple=aarch64-none-elf', '--filetype=obj', '-o', object], item.text + '\n');
  if (item.reject) {
    assert.notEqual(generated.status, 0, item.text);
    return { ...item, llvm: { status: generated.status, diagnostic: generated.stderr } };
  }
  assert.equal(generated.status, 0, generated.stderr);
  const dumped = run(objdump, ['-h', '-r', object]);
  assert.equal(dumped.status, 0, dumped.stderr);
  const textSection = /^\s*\d+\s+\.text\s+([0-9a-f]+)\s/m.exec(dumped.stdout);
  assert(textSection && Number.parseInt(textSection[1], 16) === 0, dumped.stdout);
  const relocation = /^0+\s+(R_AARCH64_TLSDESC_CALL)\s+(\S+)/m.exec(dumped.stdout);
  assert.equal(relocation?.[2], item.symbol, dumped.stdout);
  return { ...item, llvm: { status: 0, textBytes: 0, relocation: relocation[1], offset: 0 } };
});
const recovery = run(mc, ['--triple=aarch64-none-elf', '--show-encoding'], 'nop\n');
assert.equal(recovery.status, 0, recovery.stderr);
const recoveryBytes = /encoding:\s*\[([^\]]+)\]/.exec(recovery.stdout)?.[1].replaceAll(/0x|,|\s/g, '');
assert.match(recoveryBytes, /^[0-9a-f]{8}$/);
const entry = join(stage, 'xs/tools/a64_relocation_batch.xs');
copyFileSync(new URL('../../xs/tools/a64_relocation_batch.xs', import.meta.url), entry);
const result = run(xs, [entry], truth.map((row) => row.text).join('\n') + '\n');
assert.equal(result.status, 0, result.stderr);
const outputs = result.stdout
  .trimEnd()
  .split('\n')
  .map((line) => line.split('|'));
assert.equal(outputs.length, oracle.length);
const cases = oracle.map((item, index) => {
  const [id, status, used, storage, resumed, encoded] = outputs[index];
  assert.equal(Number(id), index);
  const expected = item.reject || baseline ? 4 : 6;
  const passed =
    Number(status) === expected &&
    used === '0' &&
    storage === '0' &&
    resumed === '0' &&
    encoded === recoveryBytes;
  return {
    ...item,
    candidate: { status: Number(status), used: Number(used), storage: Number(storage) },
    recovery: { status: Number(resumed), bytes: encoded, expectedBytes: recoveryBytes },
    passed,
  };
});
const sha = (source) => createHash('sha256').update(readFileSync(source)).digest('hex');
writeFileSync(
  reportArg,
  JSON.stringify({ llvm: sha(mc), objdump: sha(objdump), xs: sha(xs), cases }, null, 2) + '\n'
);
for (const result of cases.filter((row) => !row.passed)) console.error(result);
assert(cases.every((row) => row.passed));
console.log('AArch64 TLS directive', cases.length, 'positive/negative controls and Context recovery passed');
