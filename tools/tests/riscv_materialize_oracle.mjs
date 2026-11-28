// Exact LLVM 17.0.6 comparison for staged RISC-V numeric pseudo expansion.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { oracleToolchain } from './oracle_toolchain.mjs';

const stage = process.argv[2];
assert(stage, 'Pass the staged XS graph root');
const modules = path.join(stage, 'xs/xda');
for (const module of ['fixed_matcher', 'fixed_pseudo', 'fixed_compression', 'fixed_encoder']) {
  assert(fs.existsSync(path.join(modules, 'gen/riscv', module + '.xs')), 'Missing staged ' + module);
}
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const libs = path.resolve(process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname, '../../../xs/libs'));
function run(executable, args, input) {
  const result = spawnSync(executable, args, {
    env: { ...process.env, XS_LIB_ROOT: libs },
    input,
    encoding: 'utf8',
    timeout: 1_200_000,
    maxBuffer: 64 * 1024 * 1024,
  });
  assert.ifError(result.error);
  assert.equal(result.status, 0, (result.signal || '') + ' ' + result.stderr);
  return result.stdout;
}
const oracle = oracleToolchain(run, {
  ...process.env,
  XDA_ORACLE_LLVM_MC:
    process.env.XDA_ORACLE_LLVM_MC ||
    process.env.XDA_ORACLE_MC ||
    path.join(build, 'oracle-llvm17-build/bin/llvm-mc'),
});
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');

const boundaries = [
  0n,
  1n,
  -1n,
  2047n,
  2048n,
  -2049n,
  0x80000000n,
  0xffffffffn,
  0x123456789abn,
  0x8000000000000000n,
  0xffffffffffffffffn,
  0x9fedc0161a824e8bn,
  0x1234567812345678n,
  0xffffffff70000000n,
  0x0000000170000000n,
  0x00000100ffffffffn,
  0x10000000000000n,
  0x7fffeffffffffffen,
  0xfffff0ffffffffffn,
  0x7000000000000001n,
];
let seed = 0x1234631976518941n;
function randomWord() {
  seed = BigInt.asUintN(64, seed ^ (seed << 13n));
  seed = BigInt.asUintN(64, seed ^ (seed >> 7n));
  seed = BigInt.asUintN(64, seed ^ (seed << 17n));
  return seed;
}
function words(output) {
  return [...output.matchAll(/encoding: \[(.*?)\]/g)].map((entry) => {
    const bytes = Buffer.from(entry[1].split(',').map(Number));
    assert([2, 4].includes(bytes.length), entry[0]);
    return [bytes.length, bytes.length === 2 ? bytes.readUInt16LE() : bytes.readUInt32LE()];
  });
}
const modes = [
  { bits: 32, extensions: [] },
  { bits: 64, extensions: [] },
  { bits: 64, extensions: ['ZBA', 'ZBB', 'ZBKB', 'ZBS'] },
];
const batches = [];
const cases = [];
for (const { bits, extensions } of modes) {
  const values = boundaries.concat(Array.from({ length: 32 }, randomWord));
  for (const compressed of [false, true]) {
    const selected = compressed ? [...extensions, 'C'] : extensions;
    const args = ['-triple=riscv' + bits, '-show-encoding'];
    if (selected.length) args.push('-mattr=' + selected.map((name) => '+' + name.toLowerCase()).join(','));
    const rows = values.map((input, index) => {
      const mnemonic = ['li', 'la', 'lla'][index % 3];
      const value = '0x' + BigInt.asUintN(bits, input).toString(16);
      const expected = words(run(oracle.assembler, args, mnemonic + ' x5, ' + value + '\n'));
      assert(expected.length > 0, mnemonic + ' ' + value);
      return { id: cases.length + index + 1, bits, selected, mnemonic, value, expected };
    });
    batches.push(rows);
    cases.push(...rows);
  }
}

const template = `import encoder from "../xda/gen/riscv/fixed_encoder";
import pseudo from "../xda/gen/riscv/fixed_pseudo";
import compression from "../xda/gen/riscv/fixed_compression";
import matcher from "../xda/gen/riscv/fixed_matcher";
import features from "../xda/gen/riscv/features";
import defaults from "../xda/gen/riscv/fixed_catalog";
import tables from "../xda/core/exec";
import model from "../xda/core/mc";

func check(t:tables.Tables, active:features.Active, mnemonic:Str, value:Str,
           expected:Dsa[USize], lengths:Dsa[USize], id:ISize) {
    let mi = model.mc();
    let args = Dsa[Str;2u]; args[0u] = Str("x5"); args[1u] = value;
    assert(matcher.match_tokens(t, mi, mnemonic[..], args, active, false, 0u)
           == matcher.MatchStatus.Matched, id);
    let expanded = if pseudo.applies(mi.opcode) then { pseudo.expand(mi, active) } else {
        let inst = Dsa[model.Mc;1u]; inst[0u] = mi; inst
    };
    assert(expanded.len == expected.len, id);
    let index = 0u;
    while index < expanded.len do {
        let inst = match compression.compress(expanded[index], active) do {
            compression.Transform.Changed(value) => { value },
            compression.Transform.NoMatch => { expanded[index] },
        };
        match encoder.encode(inst, false) do {
            encoder.Word.Encoded(word) => {
                assert(word == expected[index], id);
                assert((if (word & 3u) == 3u then { 4u } else { 2u }) == lengths[index], id);
            },
            encoder.Word.Invalid => { assert(false, id); },
        };
        index = index + 1u;
    };
};
`;

const pages = [];
for (const batch of batches) {
  for (let start = 0; start < batch.length; start += 26) {
    const rows = batch.slice(start, start + 26);
    const { bits, selected } = rows[0];
    const entries = rows.map(({ id, mnemonic, value, expected }) => {
      const length = expected.length;
      const assignments = expected
        .map(
          ([bytes, word], index) =>
            'expect[' + index + 'u] = ' + word + 'u; width[' + index + 'u] = ' + bytes + 'u;'
        )
        .join(' ');
      return (
        '    if true then { let expect = Dsa[USize;' +
        length +
        'u]; let width = Dsa[USize;' +
        length +
        'u]; ' +
        assignments +
        '\n        check(t, active, Str("' +
        mnemonic +
        '"), Str("' +
        value +
        '"), expect, width, ' +
        id +
        ');\n    };'
      );
    });
    const setup = selected
      .map((name, index) => '    selected[' + index + 'u] = features.Feature.' + name + ';')
      .join('\n');
    pages.push(
      'func page' +
        pages.length +
        '(t:tables.Tables) {\n    let selected = Dsa[features.Feature;' +
        selected.length +
        'u];\n' +
        setup +
        '\n    let active = features.initialize(selected, features.Profile.RV' +
        bits +
        'I, false);\n' +
        entries.join('\n') +
        '\n};\n'
    );
  }
}
const main =
  '\nfunc main():USize {\n    let t = defaults.build();\n' +
  pages.map((_, index) => '    page' + index + '(t);').join('\n') +
  '\n    write_str("RISC-V numeric materialization and compression: ' +
  cases.length +
  ' LLVM cases OK\\n");\n    0u\n};\n';
fs.mkdirSync(path.join(build, 'tests'), { recursive: true });
const scratch = fs.mkdtempSync(path.join(build, 'tests/riscv-materialize-oracle-'));
fs.mkdirSync(path.join(scratch, 'xs/tests'), { recursive: true });
fs.cpSync(modules, path.join(scratch, 'xs/xda'), { recursive: true });
fs.writeFileSync(
  path.join(scratch, 'xs/xs.toml'),
  [
    '[dependencies]',
    'core = { path = ' + JSON.stringify(path.join(libs, 'xs_core')) + ' }',
    'std = { path = ' + JSON.stringify(path.join(libs, 'xs_std')) + ' }',
    '',
  ].join('\n')
);
const entry = path.join(scratch, 'xs/tests/riscv_materialize_oracle.xs');
fs.writeFileSync(entry, template + pages.join('\n') + main);
fs.writeFileSync(path.join(scratch, 'cases.json'), JSON.stringify(cases, null, 2));
process.stdout.write(run(xs, [entry]));
process.stdout.write(scratch + '\n');
