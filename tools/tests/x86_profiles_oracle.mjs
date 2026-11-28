// Check the LLVM x86-64 ISA levels against the public Context.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';

const root = resolve(process.env.XDA_SOURCE_ROOT || join(import.meta.dirname, '../..'));
const build = process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda');
const llvm = process.env.XDA_ORACLE_LLVM_MC || join(build, 'oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || join(homedir(), 'projs/xs/target-xda/release/xs');
mkdirSync(join(build, 'tests'), { recursive: true });
const report = mkdtempSync(join(build, 'tests/x86-profiles-'));

function run(tool, args, input) {
  const result = spawnSync(tool, args, { input, encoding: 'utf8', timeout: 1200000 });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  assert.equal(result.stderr, '');
  return result.stdout;
}

assert.match(run(llvm, ['--version']), /LLVM version 17\.0\.6\b/);
const profiles = ['baseline64', 'x86-64-v2', 'x86-64-v3', 'x86-64-v4'];
const flags = ['--triple=x86_64-none-eabi', '--output-asm-variant=1'];
const instructions = [
  [0, 'nop'],
  [1, 'fld1'],
  [1, 'paddb mm0, mm1'],
  [1, 'xorpd xmm0, xmm1'],
  [1, 'sahf'],
  [1, 'cmpxchg16b xmmword ptr [rax]'],
  [1, 'popcnt eax, ecx'],
  [1, 'crc32 eax, cl'],
  [1, 'pabsb xmm0, xmm1'],
  [1, 'pcmpgtq xmm0, xmm1'],
  [2, 'vpaddd ymm0, ymm1, ymm2'],
  [2, 'andn eax, ecx, edx'],
  [2, 'bzhi eax, ecx, edx'],
  [2, 'vcvtph2ps xmm0, xmm1'],
  [2, 'vfmadd132ps xmm0, xmm1, xmm2'],
  [2, 'lzcnt eax, ecx'],
  [2, 'movbe eax, dword ptr [rax]'],
  [2, 'xsave [rax]'],
  [3, 'vpaddb zmm0, zmm1, zmm2'],
  [3, 'vpconflictd zmm0, zmm1'],
  [3, 'vpmullq zmm0, zmm1, zmm2'],
  [3, 'vpaddd xmm0{k1}, xmm1, xmm2'],
  [4, 'aesenc xmm0, xmm1', 'aes'],
  [4, 'vaddph zmm0, zmm1, zmm2', 'avx512fp16'],
];
const normalize = (text) => text.toLowerCase().replace(/\s+/g, '');

function reference(level, source, extension) {
  const cpu = '--mcpu=' + (level === 0 ? 'x86-64' : profiles[Math.min(level, 3)]);
  const args = [...flags, cpu, ...(extension ? ['--mattr=+' + extension] : [])];
  const encoded = run(llvm, [...args, '--show-encoding'], '.intel_syntax noprefix\n' + source + '\n');
  const matches = Array.from(encoded.matchAll(/encoding: \[([^\]]+)\]/g));
  assert.equal(matches.length, 1, encoded);
  const bytes = matches[0][1].replace(/0x|[, ]/g, '');
  const input =
    bytes
      .match(/../g)
      .map((byte) => '0x' + byte)
      .join(' ') + '\n';
  const printed = run(llvm, [...args, '--disassemble'], input)
    .trim()
    .split('\n')
    .map((line) => line.replace(/\s+#.*$/, '').trim())
    .filter((line) => line !== '.text');
  assert.equal(printed.length, 1);
  return { bytes, text: printed[0] };
}

const cases = [];
for (const [level, source, extension] of instructions) {
  const { bytes, text } = reference(level, source, extension);
  profiles.forEach((profile, index) =>
    cases.push({
      profile,
      mode: 64,
      features: '',
      source,
      bytes,
      text,
      enabled: index >= level,
    })
  );
  if (extension)
    cases.push({ profile: profiles[3], mode: 64, features: extension, source, bytes, text, enabled: true });
}
for (const profile of profiles.slice(1)) {
  for (const mode of [16, 32])
    cases.push({ profile, mode, features: '', source: 'nop', bytes: '90', enabled: false });
}
cases.push({ profile: 'x86-64-v5', mode: 64, features: '', source: 'nop', bytes: '90', enabled: false });

const input =
  cases
    .map(({ profile, mode, features, bytes, source }) =>
      [`x86:${profile}`, mode, features, 0, bytes, source].join('\t')
    )
    .join('\n') + '\n';
writeFileSync(join(report, 'input.tsv'), input);
const output = run(xs, [join(root, 'xs/tests/extensions_batch.xs')], input);
writeFileSync(join(report, 'actual.tsv'), output);
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, cases.length);
const results = cases.map((fixture, index) => {
  const [status, length, text, assembly, bytes] = rows[index].split('\t');
  const pass = fixture.enabled
    ? status === '0' &&
      Number(length) * 2 === fixture.bytes.length &&
      normalize(text) === normalize(fixture.text) &&
      assembly === '0' &&
      bytes === fixture.bytes
    : status === '1' && length === '0' && text === '' && assembly === '1' && bytes === '';
  return { ...fixture, pass, actual: { status, length, text, assembly, bytes } };
});
writeFileSync(join(report, 'results.json'), JSON.stringify(results, null, 2) + '\n');
assert.deepEqual(
  results.filter((row) => !row.pass),
  [],
  report
);
console.log(`X86 LLVM 17 ISA profiles: ${cases.length} controls passed: ${report}`);
