// Independent LLVM controls for AArch64 operand ranges and feature isolation.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';

const root = path.resolve(process.env.XDA_SOURCE_ROOT || path.resolve(import.meta.dirname, '../..'));
const build = path.resolve(process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda'));
const llvm = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const configs = [
  ['default', []],
  ['sve', ['+sve']],
  ['sve2', ['+sve2']],
  ['sve2p1', ['+sve2p1']],
  ['sme', ['+sme']],
  ['sme2', ['+sme2']],
  ['all', ['+sve2p1', '+sme2']],
];
const source = [
  ['ptrue p0.b, #31', 'ok'],
  ['ld1sw z0.d, p3/z, [x6, z9.d, uxtw', 'operand'],
  ['mov sp, 0:1], {z18.b, z19.b}', 'operand'],
  ['ptrue p0.b, #32', 'range'],
  ['ptrue p0.q, #32', 'operand'],
  ['ptrue p16.b, #32', 'operand'],
  ['ld1w {z0.q}, p0/z, [x0, #7, mul vl]', 'ok'],
  ['ld1w {z0.q}, p0/z, [x0, #8, mul vl]', 'range'],
  ['ld1w {z0.q}, p8/z, [x0, #8, mul vl]', 'operand'],
  ['ld1w {z0.q}, p0/m, [x0, #8, mul vl]', 'operand'],
  ['ld1d {z31.q}, p7/z, [sp, #-8, mul vl]', 'ok'],
  ['ld1d {z31.q}, p7/z, [sp, #-9, mul vl]', 'range'],
  ['add z0.b, z0.b, #255', 'ok'],
  ['add z0.b, z0.b, #256', 'range'],
  ['add z0.h, z0.h, #65280', 'ok'],
  ['add z0.h, z0.h, #65536', 'range'],
  ['add z0.b, z1.b, #256', 'operand'],
  ['add z0.b, z1.b, #3', 'operand'],
  ['sqrdmlah z0.s, z1.s, z2.s', 'ok'],
  ['fadd h0, h1, h2', 'ok'],
  ['bfmmla v0.4s, v1.8h, v2.8h', 'ok'],
  ['mov za0h.b[w15, 0:1], {z18.b, z19.b}', 'ok'],
  ['mov za0h.b[w15, 16:17], {z18.b, z19.b}', 'range'],
  ['mov za0h.b[w11, 0:1], {z18.b, z19.b}', 'operand'],
  ['mov za0h.b[w15, 1:2], {z18.b, z19.b}', 'range'],
  ['mov za0h.b[w15, 0:1], {z18.b, z20.b}', 'operand'],
  ['mova za0h.s[w12, 3], p0/m, z0.s', 'ok'],
  ['mova za0h.s[w12, 4], p0/m, z0.s', 'range'],
  ['mova za0h.s[w12, 4], p8/m, z0.s', 'operand'],
  ['mova za0h.s[w12, 4], p0/m, z0.d', 'operand'],
];
const statuses = new Map([
  ['ok', 0],
  ['unsupported', 1],
  ['operand', 4],
  ['range', 5],
]);
const relative = path.relative(root, build);
assert(
  relative.startsWith('..' + path.sep) || path.isAbsolute(relative),
  'Build directory must be outside the source tree'
);
fs.mkdirSync(path.join(build, 'tests'), { recursive: true });
const stage = fs.mkdtempSync(path.join(build, 'tests/a64-sve-sme-'));
function invoke(exe, args, input, timeout = 120_000) {
  const result = spawnSync(exe, args, { input, encoding: 'utf8', timeout, maxBuffer: 16 * 1024 * 1024 });
  assert.ifError(result.error);
  return result;
}
assert.match(invoke(llvm, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
const rows = [];
for (const [config, attributes] of configs) {
  const flags = [
    '--triple=aarch64-none-eabi',
    ...(attributes.length ? ['--mattr=' + attributes.join(',')] : []),
  ];
  for (const [text, reason] of source) {
    const ref = invoke(llvm, [...flags, '--show-encoding'], text + '\n');
    const [, encoded] = /encoding: \[([^\]]+)\]/.exec(ref.stdout) || [];
    let expected = reason;
    let word = 0;
    if (ref.status === 0) {
      assert.equal(reason, 'ok', `LLVM accepted ${config}: ${text}`);
      assert(encoded, ref.stdout);
      word = Buffer.from(encoded.split(',').map(Number)).readUInt32LE();
    } else if (reason === 'ok') {
      assert.match(ref.stderr, /instruction requires:/, `${config}: ${text}\n${ref.stderr}`);
      expected = 'unsupported';
    }
    if (config === 'all') assert.equal(expected === 'ok', reason === 'ok');
    rows.push({ config, text, expected, word, llvm: ref.stderr.trim() });
  }
}
const file = path.join(stage, 'oracle.json');
fs.writeFileSync(file, JSON.stringify(rows, null, 2) + '\n');

const specs = [
  ['default', []],
  ['sve', ['sve']],
  ['sve2', ['sve2', 'sve']],
  ['sve2p1', ['sve2p1', 'sve2', 'sve']],
  ['sme', ['sme']],
  ['sme2', ['sme2', 'sme']],
  ['all', ['sve', 'sve2', 'sve2p1', 'sme', 'sme2']],
];
function program(importBase) {
  const fixture = `import a64 from "${importBase}/isa/aarch64/context";
import features from "${importBase}/gen/aarch64/features";
import target from "${importBase}/core/target";
import diagnostic from "${importBase}/core/diagnostic";

func check(context:a64.AArch64, text:StrView, status:USize, word:USize, id:ISize) {
    let result = context.assemble_one(text, 0u64);
    assert(result.status == status, id);
    if status != target.OK then {
        assert(result.used == 0u and result.data.len == 0u, id);
        return;
    };
    assert(result.used == 4u and result.data.len == 4u, id);
    let i = 0u;
    while i < 4u do {
        assert(result.data[i] == ((word >> (8u * i)) & 255u) as UByte, id);
        i = i + 1u;
    };
    let decoded = context.decode_one(result.data, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == 4u, id);
    assert(context.format(decoded.inst, 0u64).len > 0u, id);
};

func check_operand(context:a64.AArch64, text:StrView, at:USize, width:USize, id:ISize) {
    let result = context.assemble_one(text, 0u64);
    assert(result.status == target.OPERAND_ERROR and result.used == 0u, id);
    match result.diagnostic do {
        diagnostic.Diagnostic.Failure(detail) => {
            assert(detail.cause == diagnostic.Cause.Operand and detail.site == diagnostic.Site.InputText, id);
            assert(detail.offset == at and detail.length == width, id);
        },
        diagnostic.Diagnostic.None => { assert(false, id); },
    };
};

func main():USize {
`;
  let body = '';
  specs.forEach(([config, closure], index) => {
    const named = config !== 'default' && config !== 'all';
    const local = `selected${index}`;
    body += `    let ${local} = Dsa[features.Feature; ${Number(named)}u];\n`;
    if (named) {
      body += `    ${local}[0u] = features.by_name("${config}"[..]);\n`;
      body += `    assert(${local}[0u] != features.Feature.Unknown, ${1600 + index});\n`;
    }
    body += `    let active${index} = features.initialize(${local}, features.Profile.Baseline, ${config === 'all'});\n`;
    ['sve', 'sve2', 'sve2p1', 'sme', 'sme2'].forEach((feature) => {
      body += `    assert(active${index}.has(features.by_name("${feature}"[..])) == ${closure.includes(feature)}, ${1610 + index});\n`;
    });
    body += `    let ctx${index} = a64.AArch64.create(active${index}, ${config === 'all'});\n`;
    rows.forEach((row, id) => {
      if (row.config !== config) return;
      body += `    check(ctx${index}, ${JSON.stringify(row.text)}[..], ${statuses.get(row.expected)}u, ${row.word}u, ${2000 + id});\n`;
    });
    const locations = [
      ['  ptrue p16.b, #32', 'p16.b'],
      ['add z0.b, z1.b, #3', 'z1.b'],
      ['mov za0h.b[w11, 0:1], {z18.b, z19.b}', 'w11'],
    ];
    for (const [text, operand] of locations) {
      const oracle = rows.find((row) => row.config === 'all' && row.text === text.trim());
      const column = Number(/<stdin>:1:(\d+): error:/.exec(oracle.llvm)?.[1]);
      assert.equal(column, text.trim().indexOf(operand) + 1, text);
      body += `    check_operand(ctx${index}, ${JSON.stringify(text)}[..], ${text.indexOf(operand)}u, ${operand.length}u, ${2300 + index});\n`;
    }
    for (const [source, delimiter] of [
      ['ld1sw z0.d, p3/z, [x6, z9.d, uxtw', '['],
      ['mov sp, 0:1], {z18.b, z19.b}', ']'],
    ]) {
      body += `    check_operand(ctx${index}, ${JSON.stringify(source)}[..], ${source.indexOf(delimiter)}u, 1u, ${2400 + index});\n`;
    }
    body += `    check(ctx${index}, "nop"[..], 0u, 0xd503201fu, ${1600 + index});\n`;
  });
  return (
    fixture + body + '    write_str("AArch64 SVE/SME diagnostics and feature closure: OK\\n");\n    0u\n};\n'
  );
}
const project = path.join(stage, 'xs');
const tests = path.join(project, 'tests');
fs.mkdirSync(tests, { recursive: true });
fs.cpSync(path.join(root, 'xs/xda'), path.join(project, 'xda'), { recursive: true });
const entry = path.join(tests, 'probe.xs');
fs.writeFileSync(entry, program('../xda'));
const libraries = path.resolve(process.env.XS_LIB_ROOT || path.join(root, '../xs/libs'));
fs.writeFileSync(
  path.join(project, 'xs.toml'),
  '[dependencies]\ncore = { path = ' +
    JSON.stringify(path.join(libraries, 'xs_core')) +
    ' }\nstd = { path = ' +
    JSON.stringify(path.join(libraries, 'xs_std')) +
    ' }\n'
);
const result = invoke(xs, ['-l', 'off', entry], undefined, 1_200_000);
fs.writeFileSync(path.join(stage, 'candidate.log'), result.stdout + result.stderr);
assert.equal(result.status, 0, `${stage}\n${result.stdout}\n${result.stderr}`);
console.log(`${result.stdout.trim()} (${rows.length} LLVM controls, ${stage})`);
