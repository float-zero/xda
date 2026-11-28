// Independent LLVM assembler bytes, generated-feature gates, and text/encoding checks.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { oracleToolchain } from './oracle_toolchain.mjs';
const root = path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const dir = fs.mkdtempSync(path.join(build, 'tests/feature-families-'));
function run(exe, args, extra = {}) {
  const r = spawnSync(exe, args, {
    encoding: 'utf8',
    maxBuffer: 32 * 1024 * 1024,
    timeout: 600000,
    ...extra,
  });
  assert(!r.error && r.status === 0, `${exe}: ${r.error || r.stderr}`);
  return r.stdout;
}
const oracle = oracleToolchain(run);
const instructionBytes = (dump) =>
  [...dump.matchAll(/^\s*[0-9a-f]+:\s+((?:[0-9a-f]{2} )*[0-9a-f]{2})\s+[^\n]+$/gm)].map((match) =>
    match[1].replaceAll(' ', '')
  );
const cases = [];
for (const bits of [32, 64])
  for (const arch of ['x86', 'riscv']) {
    const forms = [];
    function add(feature, asm, basePseudo = false) {
      forms.push({ features: feature, asm, basePseudo });
    }
    if (arch === 'riscv') {
      for (const op of ['sh1add', 'sh2add', 'sh3add']) add('zba', `${op} x5, x6, x7`);
      if (bits === 64) {
        for (const op of ['add.uw', 'sh1add.uw', 'sh2add.uw', 'sh3add.uw']) add('zba', `${op} x5, x6, x7`);
        add('zba', 'slli.uw x5, x6, 45');
      }
      for (const op of ['andn', 'orn', 'xnor', 'min', 'minu', 'max', 'maxu', 'rol', 'ror'])
        add('zbb', `${op} x5, x6, x7`);
      for (const op of ['clz', 'ctz', 'cpop', 'orc.b', 'rev8']) add('zbb', `${op} x5, x6`);
      for (const op of ['sext.b', 'sext.h', 'zext.h']) add('zbb', `${op} x5, x6`, true);
      add('zbb', `rori x5, x6, ${bits - 1}`);
      if (bits === 64) {
        for (const op of ['clzw', 'ctzw', 'cpopw']) add('zbb', `${op} x5, x6`);
        for (const op of ['rolw', 'rorw']) add('zbb', `${op} x5, x6, x7`);
        add('zbb', 'roriw x5, x6, 31');
      }
      for (const op of ['clmul', 'clmulh', 'clmulr']) add('zbc', `${op} x5, x6, x7`);
      for (const op of ['bclr', 'bext', 'binv', 'bset']) {
        add('zbs', `${op} x5, x6, x7`);
        add('zbs', `${op}i x5, x6, ${bits - 1}`);
      }
    } else {
      for (const op of [
        'haddps',
        'haddpd',
        'hsubps',
        'hsubpd',
        'addsubps',
        'addsubpd',
        'movddup',
        'movshdup',
        'movsldup',
      ])
        add('sse3', `${op} xmm1, xmm2`);
      add('sse3', 'lddqu xmm1, xmmword ptr [eax + 16]');
      for (const op of [
        'pabsb',
        'pabsw',
        'pabsd',
        'pshufb',
        'phaddw',
        'phaddd',
        'phaddsw',
        'phsubw',
        'phsubd',
        'phsubsw',
        'pmaddubsw',
        'pmulhrsw',
        'psignb',
        'psignw',
        'psignd',
      ])
        add('ssse3', `${op} xmm1, xmm2`);
      add('ssse3', 'palignr xmm1, xmm2, 7');
      for (const op of [
        'pblendw',
        'blendps',
        'blendpd',
        'roundps',
        'roundpd',
        'roundss',
        'roundsd',
        'insertps',
        'dpps',
        'dppd',
      ])
        add('sse4.1', `${op} xmm1, xmm2, 7`);
      for (const op of [
        'pmuldq',
        'pmulld',
        'pminsb',
        'pminsd',
        'pminuw',
        'pminud',
        'pmaxsb',
        'pmaxsd',
        'pmaxuw',
        'pmaxud',
        'ptest',
        'packusdw',
        'pmovsxbw',
        'pmovsxbd',
        'pmovsxbq',
        'pmovsxwd',
        'pmovsxwq',
        'pmovsxdq',
        'pmovzxbw',
        'pmovzxbd',
        'pmovzxbq',
        'pmovzxwd',
        'pmovzxwq',
        'pmovzxdq',
      ])
        add('sse4.1', `${op} xmm1, xmm2`);
      add('sse4.1', 'extractps eax, xmm2, 3');
      add('sse4.1', 'pextrb eax, xmm2, 3');
      add('sse4.1', 'pextrd eax, xmm2, 3');
      add('sse4.1', 'pinsrb xmm1, eax, 3');
      add('sse4.1', 'pinsrd xmm1, eax, 3');
      if (bits === 64) {
        add('sse4.1', 'pextrq rax, xmm2, 1');
        add('sse4.1', 'pinsrq xmm1, rax, 1');
      }
      add('sse4.1', 'movntdqa xmm1, xmmword ptr [eax + 16]');
      add('sse4.2', 'pcmpgtq xmm1, xmm2');
      for (const op of ['pcmpestri', 'pcmpestrm', 'pcmpistri', 'pcmpistrm'])
        add('sse4.2', `${op} xmm1, xmm2, 7`);
      for (const [feat, op] of [
        ['ssse3', 'pshufb'],
        ['sse4.1', 'pmulld'],
        ['sse4.2', 'pcmpgtq'],
      ])
        add(feat, `${op} xmm1, xmmword ptr [eax + 16]`);
    }
    const source = path.join(dir, `${arch}-${bits}.s`),
      object = source + '.o';
    fs.writeFileSync(
      source,
      (arch === 'x86' ? '.intel_syntax noprefix\n' : '.option norelax\n.option norvc\n') +
        '.text\n' +
        forms.map((x) => x.asm).join('\n') +
        '\n'
    );
    const triple =
      arch === 'x86' ? (bits === 64 ? 'x86_64' : 'i386') + '-unknown-linux-gnu' : `riscv${bits}-unknown-elf`;
    const attributes =
      arch === 'riscv' ? ['+m', '+a', '+f', '+d', '+c', '+zba', '+zbb', '+zbc', '+zbs'] : ['+sse4.2'];
    const march = arch === 'riscv' ? `rv${bits}imafdc_zba_zbb_zbc_zbs` : undefined;
    oracle.assemble(source, object, { triple, march, attributes });
    const dump = oracle.disassemble(object, {
      options: arch === 'x86' ? ['--x86-asm-syntax=intel'] : [],
      attributes,
    });
    fs.writeFileSync(source + '.dump', dump);
    const rows = instructionBytes(dump);
    assert.equal(rows.length, forms.length);
    for (const [i, form] of forms.entries()) {
      let baseHex;
      if (form.basePseudo) {
        const baseSource = path.join(dir, `rv${bits}i-pseudo-${i}.s`);
        const baseObject = baseSource + '.o';
        fs.writeFileSync(baseSource, '.option norelax\n.option norvc\n.text\n' + form.asm + '\n');
        oracle.assemble(baseSource, baseObject, { triple, march: `rv${bits}i` });
        const baseDump = oracle.disassemble(baseObject);
        fs.writeFileSync(baseSource + '.dump', baseDump);
        const expansion = instructionBytes(baseDump);
        assert.equal(expansion.length, 2, form.asm);
        baseHex = expansion.join('');
      }
      cases.push({ ...form, arch, bits, hex: rows[i], baseHex });
    }
  }
const all = cases.flatMap((c) => [c, { ...c, features: '', disabled: true }]);
const input = all.map((c) => `${c.arch}\t${c.bits}\t${c.features}\t0\t${c.hex}\t${c.asm}\n`).join('');
fs.writeFileSync(path.join(dir, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/extensions_batch.xs')], { input });
fs.writeFileSync(path.join(dir, 'actual.tsv'), output);
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, all.length);
const norm = (s) => s.toLowerCase().replace(/\s+/g, '');
const results = all.map((c, i) => {
  const [status, length, text, encoded, hex] = rows[i].split('\t');
  const pass = c.disabled
    ? status === '1' && length === '0' && (c.baseHex ? encoded === '0' && hex === c.baseHex : encoded === '1')
    : status === '0' &&
      +length === c.hex.length / 2 &&
      norm(text) === norm(c.asm) &&
      encoded === '0' &&
      hex === c.hex;
  return { ...c, status, length, text, encoded, actualHex: hex, pass };
});
fs.writeFileSync(path.join(dir, 'results.json'), JSON.stringify(results, null, 2) + '\n');
const summary = {
  oracle: oracle.assemblerVersion,
  disassembler: oracle.disassemblerVersion,
  total: results.length,
  passed: results.filter((x) => x.pass).length,
};
console.log(summary);
for (const r of results.filter((c) => !c.pass).slice(0, 35)) console.log(r);
console.log('Report: ' + dir);
assert.equal(summary.passed, summary.total);
