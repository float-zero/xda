// LLVM 17 checks for the A64 record matcher and its target preprocessing.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { oracleToolchain } from './oracle_toolchain.mjs';
import { physicalA64Attributes } from './a64_oracle_features.mjs';

const root = process.env.XDA_SOURCE_ROOT || path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const stage = fs.mkdtempSync(path.join(build, 'tests/a64-record-'));
const triple = 'aarch64-none-eabi';
const attributes = ['+tracev8.4', '+d128', '+mops', '+sme', '+pauth', '+predres', '+specres2'];

function invoke(tool, args, input) {
  return spawnSync(tool, args, { input, encoding: 'utf8', timeout: 1_200_000, maxBuffer: 16 * 1024 * 1024 });
}

function run(tool, args, input) {
  const result = invoke(tool, args, input);
  assert(!result.error && result.status === 0, result.error?.message || result.stderr);
  return result.stdout;
}

const oracle = oracleToolchain(run, { ...process.env, XDA_ORACLE_LLVM_MC: mc });
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');

const positives = [
  'dsb oshst',
  'dmb st',
  'isb sy',
  'hint #17',
  'bti c',
  'add x0,x1,#(1+2)',
  'mov x0,#1<<8',
  'mov x0,(1<<8)',
  'mov x0,#(-1 >> 63)',
  'mov x0,#(077+0b11)',
  'mov x0,#(2 + 3 * 4)',
  'mov x0,#(1 + 2 | 4)',
  'mov x0,#(10 - 3 - 2)',
  'mov x0,#(-7 / 3)',
  'mov x0,#(-7 % 3)',
  'mov x0,#(1 <> 0)',
  'mov x0,#(2 ! 1)',
  'mov x0,#(-(1+2))',
  'mov x0,#(~0 & 0xff)',
  'mov x0,#(2 == 2 && -1 < 0)',
  'ldr x0, =(3 << 16)',
  'ldr x0,[x1,#(4*2)]',
  'add x0,x1,x2,lsl #(1+2)',
  'movz x0,#1,lsl #(4*4)',
  'ld1 { v0.b }[(1+2)], [x0], #1',
  'mov v0.b[1+2], w1',
  'fmov d0,#010',
  'ic iallu',
  'ic ivau, x5',
  'dc cvau, x9',
  'at s1e1r, x2',
  'tlbi vmalle1is',
  'tlbi vae1is, x3',
  'tlbip vae1, x2, x3',
  'tlbip vae1nxs, xzr, xzr',
  'cfp rctx, x2',
  'cosp rctx, x4',
  'msr daifset, #15',
  'mrs x9, NZCV',
  'msr NZCV, x12',
  'mrs x9, FPCR',
  'msr FPCR, x12',
  'tsb csync',
  'rprfm pldkeep, x7, [x15]',
  'rprfm #63, xzr, [sp]',
  'tbl v0.16b, {v1.16b, v2.16b}, v2.16b',
  'tbx v3.16b, {v30.16b, v31.16b, v0.16b, v1.16b}, v6.16b',
  'ld1 {v0.b}[9], [x0], #0x1',
  'st2 {v31.h, v0.h}[7], [sp], #4',
  'cmeq v0.8b, v15.8b, #0x0',
  'fcmp d1, #0.0',
  'fcmeq v0.4s, v2.4s, #0.0',
  'fmov d0, #1e0',
  'fmov d1, #.5',
  'fmov d2, #0',
  'fmov d3, #1.328125e-1',
  'fmov s4, #-1.750e0',
  'fmov d4, #0x70',
  'add x20, sp, w19, uxth',
  'add x7, x11, w13, uxth #4',
  'sub x2, x4, w5, uxtb #2',
  'cmp x4, w5, uxtb #2',
  'add x10, x11, #-4096',
  'mov x3, #0xffffffffffffffff',
  'sxtb x4, w13',
  'cset x1, cs',
  'lsl w9, w10, #31',
  'sbfiz x2, x3, #63, #1',
  'bfxil x9, x10, #5, #59',
  'bfc xzr, #10, #11',
  'ubfx xzr, xzr, #10, #11',
  'ldr w3, =0xf0000',
  'ldr x4, =0xbeef000000000000',
  'ldp x0, x1, [x2, #16]!',
  'stxp w3, x1, x2, [sp]',
  'ldrsh w0, [x3, #2]',
  'ldrsh x0, [x3, #2]',
  'ldursh w0, [x3, #-256]',
  'ldursh x0, [x3, #255]',
  'ldtrsw x0, [x3, #-256]',
  'ldp x0, x1, [x2, #-512]',
  'ldp x0, x1, [x2, #504]',
  'stp w0, w1, [x2, #-256]',
  'ldp q0, q1, [x2, #1008]',
  'ldaxp w0, w1, [sp]',
  'stlxp w3, x0, x1, [sp]',
  'cpyfp [x0]!, [x1]!, x2!',
  'ldr za[w12, 3], [x1, #3, mul vl]',
];
const rejects = [
  'mov x0,#(1/0)',
  'mov x0,#(1+)',
  'mov x0,#(1+2',
  'mov x0,#(1+symbol)',
  'mov x0,#08',
  'fmov d0,#(1+1)',
  'fcmp d0,#(0)',
  'fmov d0,#0b10',
  'fmov d0,#0X70',
  'fmov d0,#+2',
  'tlbip vae1, x1, x2',
  'tlbip vae1, x2, x4',
  'ic iallu, x0',
  'dc cvau, w9',
  'tsb #2',
  'cset x0, al',
  'cinc x0, x1, nv',
  'add x0, x1, #1,',
  'add x0, x1, #18446744073709551616',
  'add x0, x1, w2, uxtx',
  'add x0, x1, w2, uxtw #5',
  'add x0, x1, x2, msl #0',
  'and w0, w1, w2, msl #0',
  'fcmp d0, #-0.0',
  'fcmp d0, #0e-10',
  'fmov d1, #+0.5',
  'fmov d0, #-0x70',
  'ld1 {v0.b}[9], [x0], #2',
  'cmeq v0.8b, v15.8b, #1',
  'lsl w0, w1, #32',
  'sbfiz w0, w1, #0, #0',
  'ubfx x0, x1, #63, #2',
  'ldp x0, x0, [x1]',
  'ldp x0, x1, [x0], #16',
  'stp x0, x1, [x0], #16',
  'ldp x0, x1, [x2, #7]',
  'stp w0, w1, [x2, #-3]',
  'ldp q0, q1, [x2, #15]',
  'stxr w3, x3, [x4]',
  'cpyfp [x0]!, [x0]!, x2!',
  'ldr za[w12, 2], [x1, #3, mul vl]',
];
const stricterInputs = [
  { assembly: 'ld1 {v0.b}[9.0], [x0], #1', bytes: '[0x00,0x00,0xdf,0x0d]' },
  { assembly: 'fmov d1, #1e', bytes: '[0x01,0x10,0x6e,0x1e]' },
];

const source = path.join(stage, 'cases.s');
const object = path.join(stage, 'cases.o');
fs.writeFileSync(source, '.text\n' + positives.join('\n') + '\n');
oracle.assemble(source, object, { triple, attributes: [...attributes, '+xs'] });
const physical = physicalA64Attributes(build);
const dump = oracle.disassemble(object, { attributes: physical, options: ['--print-imm-hex=false'] });
fs.writeFileSync(path.join(stage, 'cases.dump'), dump);
const words = [...dump.matchAll(/^\s*([0-9a-f]+):[ \t]+([0-9a-f]{8})[ \t]+([^\n]+)$/gm)];
assert.equal(words.length, positives.length);
const byteLines = words.map((word) =>
  word[2]
    .match(/../g)
    .reverse()
    .map((byte) => '0x' + byte)
    .join(' ')
);
const decodedRecords = run(
  mc,
  ['-triple=' + triple, '-mattr=' + physical.join(','), '-disassemble', '-show-inst'],
  byteLines.join('\n') + '\n'
);
const records = [...decodedRecords.matchAll(/<MCInst #(\d+) (\w+)/g)];
assert.equal(records.length, words.length, decodedRecords);
const options = ['-triple=' + triple, '-mattr=' + [...attributes, '+xs'].join(',')];
for (const assembly of rejects) {
  const result = invoke(
    mc,
    [...options, '-filetype=obj', '-o', path.join(stage, 'rejected.o')],
    assembly + '\n'
  );
  assert(!result.error && result.status !== 0, `LLVM accepted ${assembly}`);
}
// LLVM 17 silently uses lane zero for a float lane and accepts an
// incomplete exponent as an integer exponent of zero.
for (const { assembly, bytes } of stricterInputs) {
  assert(run(mc, [...options, '-show-encoding'], assembly + '\n').includes(bytes), assembly);
}

const negativeInputs = rejects.concat(stricterInputs.map(({ assembly }) => assembly));
const locations = fs.readFileSync(new URL(import.meta.url), 'utf8').split('\n');
const fields = (assembly, profile, address) => {
  const quoted = locations.findIndex(
    (line) => line.includes(JSON.stringify(assembly)) || line.includes("'" + assembly + "'")
  );
  assert(quoted >= 0, assembly);
  return {
    source: 'xda-llvm17',
    file: 'tools/tests/a64_record_oracle.mjs',
    line: quoted + 1,
    mode: 'AArch64-LE',
    features: profile,
    address,
    assembly,
  };
};
const manifest = positives.map((assembly, i) => ({
  ...fields(assembly, { assemble: [...attributes, '+xs'], disassemble: physical }, parseInt(words[i][1], 16)),
  expected: {
    bytes: words[i][2].match(/../g).reverse().join(''),
    text: words[i][3].trim(),
    opcode: Number(records[i][1]),
    record: records[i][2],
    status: 'ok',
  },
}));
for (const assembly of rejects) {
  manifest.push({
    ...fields(assembly, { assemble: [...attributes, '+xs'] }, 0),
    expected: { status: 'reject' },
  });
}
for (const { assembly, bytes } of stricterInputs) {
  manifest.push({
    ...fields(assembly, { assemble: [...attributes, '+xs'] }, 0),
    expected: { status: 'reject' },
    llvm17: { status: 'ok', bytes },
  });
}
fs.writeFileSync(path.join(stage, 'cases.json'), JSON.stringify(manifest, null, 2) + '\n');

const input = positives
  .map((assembly, i) => `${i}\t${words[i][1]}\t${words[i][2]}\t${assembly}\n`)
  .concat(negativeInputs.map((assembly, i) => `${positives.length + i}\t0\td503201f\t${assembly}\n`))
  .join('');
fs.writeFileSync(path.join(stage, 'input.tsv'), input);
const result = run(xs, [path.join(root, 'xs/tests/upstream_a64.xs')], input);
fs.writeFileSync(path.join(stage, 'actual.tsv'), result);
const rows = result
  .trimEnd()
  .split('\n')
  .filter((row) => !row.startsWith('#case\t'));
assert.equal(rows.length, positives.length + negativeInputs.length);

function normalize(text) {
  return text
    .replaceAll('\\t', '\t')
    .replace(/\s*\/\/.*$/, '')
    .trim()
    .replace(/\s+/g, ' ');
}

for (const [i, row] of rows.entries()) {
  const [id, phase, , encoded, decode, roundtripPhase, roundtrip, text, opcode] = row.split('\t');
  assert.equal(Number(id), i);
  if (i >= positives.length) {
    assert.notEqual(Number(phase), 0, negativeInputs[i - positives.length]);
    continue;
  }
  const expected = parseInt(words[i][2], 16);
  const assembly = positives[i];
  assert.equal(Number(phase), 0, assembly);
  assert.equal(Number(encoded), expected, assembly);
  assert.equal(Number(decode), 2, assembly);
  assert.equal(Number(opcode), manifest[i].expected.opcode, assembly);
  assert.equal(normalize(text), normalize(words[i][3]), assembly);
  assert.equal(Number(roundtripPhase), 0, assembly);
  assert.equal(Number(roundtrip), expected, assembly);
}

console.log(
  `A64 record rules: ${positives.length} positives and ${rejects.length} rejects against ${oracle.assemblerVersion}, ${stricterInputs.length} stricter input cases: ${stage}`
);
