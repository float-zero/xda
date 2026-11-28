import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';

const [stage, captured] = process.argv.slice(2);
assert(stage, 'usage: node tools/tests/x86_repeat_policy.mjs <stage> [captured-output.tsv]');
const fixture = new URL('../../tests/x86/repeat-policy.tsv', import.meta.url);
const input =
  readFileSync(fixture, 'utf8')
    .trimEnd()
    .split('\n')
    .map((line) => (line.split('\t').length === 3 ? line + '\t' : line))
    .join('\n') + '\n';
const tool = process.env.XS_BIN ?? join(homedir(), 'projs/xs/target-xda/release/xs');
const result = captured
  ? null
  : spawnSync(tool, [join(stage, 'xs/tools/x86_candidate_batch.xs')], {
      input,
      encoding: 'utf8',
      timeout: 1200000,
    });
if (result) assert.equal(result.status, 0, result.stderr || String(result.error));

const actual = captured ? readFileSync(captured, 'utf8') : result.stdout;
const [cases, outputs] = [input, actual].map((text) =>
  text
    .trimEnd()
    .split('\n')
    .map((line) => line.split('\t'))
);
assert.equal(cases.length, outputs.length);
const valid = new Map([
  ['f30fa7c0', ['rep xstorerng', 'f30fa7c0']],
  ['0fa7c0', ['xstorerng', '0fa7c0']],
  ['f30fa7c8', ['xcryptecb', 'f30fa7c8']],
  ['f30fa6c8', ['xsha1', 'f30fa6c8']],
  ['f30fa6d0', ['xsha256', 'f30fa6d0']],
  ['f390', ['pause', 'f390']],
  ['f30f10c1', ['movss xmm0, xmm1', 'f30f10c1']],
  ['c5f858c1', ['vaddps xmm0, xmm0, xmm1', 'c5f858c1']],
  ['f3c3', ['rep ret', 'f3c3']],
  ['f3a4', ['rep movsb byte ptr es:[rdi], byte ptr [rsi]', 'f3a4']],
  ['f2ae', ['repne scasb al, byte ptr es:[rdi]', 'f2ae']],
  ['f2a6', ['repne cmpsb byte ptr [rsi], byte ptr es:[rdi]', 'f2a6']],
  ['f3aa', ['rep stosb byte ptr es:[rdi], al', 'f3aa']],
]);
const invalid = new Set([
  'f20fa7c0',
  '0fa7c8',
  'f20fa7c8',
  '0fa6c8',
  'f20fa4c801',
  'f30fa4c801',
  'f389c8',
  'f287c8',
  '6648f3d1c0',
  'f3c5f858c1',
  'f2a4',
  'f2aa',
  'f2f090',
  'f2f001c8',
  'f2f08b08',
  'f34889c8',
  'f24887c8',
  '64f2f090',
  '64f3f2c60000',
  '64f2f3c60000',
]);
const badText =
  /^(?:repne (?:xstore|xcrypt|shld|movss|movsb|stosb)|rep (?:xcrypt|xsha|shld|movss|vaddps)|xrelease mov (?:eax|rax)|xacquire xchg (?:eax|rax)|xacquire lock (?:nop|add eax|mov ecx))/;
const hle = new Map([
  ['xrelease mov dword ptr [rax], ecx', 'f38908'],
  ['xacquire xchg dword ptr [rax], ecx', 'f28708'],
  ['xacquire lock add dword ptr [rax], ecx', 'f2f00108'],
  ['xacquire lock adc dword ptr [rax], ecx', 'f2f01108'],
  ['xrelease lock neg dword ptr [rax]', 'f3f0f718'],
  ['xrelease lock not dword ptr [rax]', 'f3f0f710'],
  ['xrelease lock add dword ptr [rax], ecx', 'f3f00108'],
  ['xacquire lock cmpxchg dword ptr [rax], ecx', 'f2f00fb108'],
  ['xrelease mov qword ptr [rax], rcx', 'f3488908'],
  ['xrelease mov word ptr [rax], cx', 'f3668908'],
  ['xacquire xchg qword ptr [rax], rcx', 'f2488708'],
]);
const decoratedHle = new Map([
  ['64f38908', '64f38908'],
  ['66f2f00108', 'f266f00108'],
  ['66f38908', 'f3668908'],
  ['64f2f08708', '64f2f08708'],
  ['67f38908', 'f3678908'],
]);
let checks = 0;
for (let index = 0; index < cases.length; ++index) {
  const [mode, , raw, source = ''] = cases[index];
  const [status, used, , formatted, asmStatus, asmBytes, directStatus, directBytes] = outputs[index];
  const label = [mode, raw, source].join(' ');
  if (valid.has(raw)) {
    const [text, bytes] = valid.get(raw);
    assert.deepEqual(
      [status, Number(used), formatted, directStatus, directBytes],
      ['0', bytes.length / 2, text, '0', bytes],
      label
    );
    if (source && !badText.test(source)) assert.deepEqual([asmStatus, asmBytes], ['0', bytes], label);
    ++checks;
  }
  if (raw === 'f2c3') {
    // A valid BND return is unavailable in this default-policy replay.
    assert.deepEqual([status, used, formatted], ['1', '0', ''], label);
    ++checks;
  }
  if (invalid.has(raw)) {
    assert.deepEqual([status, used, formatted], ['3', '0', ''], label);
    ++checks;
  }
  if (['f30fa7', 'f2f0', 'f3f0', 'f2f001', 'f3c700', 'f34889', 'f348c700', '66f2f001'].includes(raw)) {
    assert.deepEqual([status, used, formatted], ['2', '0', ''], label);
    ++checks;
  }
  if (raw === '66d1c0' || raw === '6648d1c0') {
    const reg = raw === '6648d1c0' ? 'rax' : mode === '16' ? 'eax' : 'ax';
    assert.deepEqual(
      [status, Number(used), formatted, directStatus, directBytes],
      ['0', raw.length / 2, 'rol ' + reg, '0', raw === '6648d1c0' ? '48d1c0' : raw],
      label
    );
    ++checks;
  }
  if (['f38908', 'f28708'].includes(raw) && !source) {
    const name = raw === 'f38908' ? 'xrelease' : 'xacquire';
    assert.deepEqual([status, used, formatted], ['0', '1', name], label);
    ++checks;
  }
  if (badText.test(source)) {
    assert.deepEqual([asmStatus, asmBytes], ['4', ''], label);
    ++checks;
  }
  if (decoratedHle.has(raw)) {
    const bytes = decoratedHle.get(raw);
    assert.deepEqual(
      [status, Number(used), formatted, asmStatus, asmBytes, directStatus, directBytes],
      ['0', raw.length / 2, source, '0', bytes, '0', bytes],
      label
    );
    ++checks;
  }
  if (hle.has(source) && !decoratedHle.has(raw)) {
    assert.deepEqual(
      [status, used, formatted, asmStatus, asmBytes],
      ['0', '1', source.split(' ')[0], '0', hle.get(source)],
      label
    );
    ++checks;
  }
}
console.log(`${checks} vendor repeat checks over ${cases.length} probes`);
