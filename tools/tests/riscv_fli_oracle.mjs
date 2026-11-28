// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Check the staged LLVM 17 RISC-V FLI parser, encoder and canonical printer.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';

const home = process.env.HOME;
assert(process.argv[2], 'Pass the staged XS graph root');
const stage = fs.realpathSync(process.argv[2]);
const root = fs.realpathSync(path.join(home, 'projs/xda/generated'));
assert(stage.startsWith(root + path.sep), 'Use a graph in the external generated directory');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(home, 'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(home, 'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname, '../../../xs/libs');
const args = ['-triple=riscv64', '-mattr=+f,+d,+zfh,+experimental-zfa'];
function run(executable, arguments_, input) {
  const result = spawnSync(executable, arguments_, {
    env: { ...process.env, XS_LIB_ROOT: libs },
    input,
    encoding: 'utf8',
    timeout: 1_200_000,
  });
  assert.ifError(result.error);
  return result;
}
assert.match(run(mc, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
const literals = [
  '1',
  '1.0',
  '+1.0',
  '1e0',
  '1.e+0',
  '1.e-0',
  '1.',
  '.5',
  '.25',
  '0x1p0',
  '0x1.0p0',
  '1e',
  '1e-',
  '0x1p+',
  '0X2P-1',
  '0x0001.80000000000000p0',
  '0x1.8',
  '  - 0.25',
  '\tInf',
  'NAN',
  'min',
  '-inf',
  '0.0',
  '-0.0',
  '0x0p0',
  '1.0000000000000002',
  '1.0000000000000003',
  '0.99999999999999999',
  '0.5000000000000001',
  '0.5000000000000002',
  '0x1.0000000000000fp0',
  '0x1.0000000000001p0',
  '0x1.0p-1022',
  '0x1.0p-126',
  '1e-999999999999999999999',
  '1e999999999999999999999',
  '1.0e+',
  '1.0.0',
  '1e0junk',
  '-0.3',
  '-0.5',
  '-1.0000000000000001',
  '-0x1.8p0',
  '0.0000152587890625',
  '0.000030517578125',
  '0.00390625',
  '0.0078125',
  '0.0625',
  '0.125',
  '0.3125',
  '0.375',
  '0.4375',
  '0.5',
  '0.625',
  '0.75',
  '0.875',
  '1.25',
  '1.5',
  '1.75',
  '2.0',
  '2.5',
  '3.0',
  '4.0',
  '8.0',
  '16.0',
  '128.0',
  '256.0',
  '32768.0',
  '65536.0',
];
const cases = [];
for (const [suffix, selected] of [
  ['s', true],
  ['h', true],
  ['d', true],
  ['s', false],
]) {
  const samples = selected
    ? suffix === 's'
      ? literals
      : literals.filter((_, index) => index % 4 === 0)
    : ['1.0', '-0.5', 'min', '0.3'];
  for (const literal of samples) {
    const mnemonic = 'fli.' + suffix;
    const oracle = run(mc, [...args, '-show-encoding'], mnemonic + ' fa0, ' + literal + '\n');
    const match = oracle.stdout.match(/encoding: \[(.*?)\]/);
    if (!match) {
      assert.notEqual(oracle.status, 0, oracle.stdout);
      cases.push({ mnemonic, literal, status: 'OperandMismatch', selected });
      continue;
    }
    const bytes = Buffer.from(match[1].split(',').map(Number));
    assert.equal(bytes.length, 4);
    if (!selected) {
      cases.push({ mnemonic, literal, status: 'Unsupported', selected });
      continue;
    }
    const result = run(
      mc,
      [...args, '-disassemble', '-show-inst'],
      [...bytes].map((value) => '0x' + value.toString(16)).join(' ') + '\n'
    );
    assert.equal(result.status, 0, result.stderr);
    const decoded = result.stdout.match(/([^\n]+?)\s*#\s*<MCInst #(\d+) (\w+)/);
    assert(decoded, result.stdout);
    cases.push({
      mnemonic,
      literal,
      status: 'Matched',
      selected,
      word: bytes.readUInt32LE(),
      opcode: Number(decoded[2]),
      text: decoded[1].trim().replace(/\s+/g, ' '),
    });
  }
}
const stem = path.join(stage, 'xs/tests/fixed_riscv_fli_oracle');
let source = `import matcher from "../xda/gen/riscv/fixed_matcher";
import encoder from "../xda/gen/riscv/fixed_encoder";
import writer from "../xda/gen/riscv/fixed_writer";
import decoder from "../xda/gen/riscv/fixed_native";
import features from "../xda/gen/riscv/features";
import tbl from "../xda/gen/riscv/fixed_catalog";
import model from "../xda/core/mc";
import tables from "../xda/core/exec";
func check(t:tables.Tables, mi:model.Mc, active:features.Active, mnemonic:StrView, literal:Str, result:matcher.MatchStatus, word:USize, opcode:USize, canonical:StrView, id:USize) {
    let args = Dsa[Str;2u];
    args[0u] = Str("fa0");
    args[1u] = literal;
    let status = matcher.match_tokens(t, mi, mnemonic, args, active, false, 0u);
    assert(status == result, (id) as ISize);
    if result == matcher.MatchStatus.Matched then {
        assert(mi.opcode == opcode, (id + 1000u) as ISize);
        let encoded = match encoder.encode(mi,false) do {
            encoder.Word.Encoded(raw) => { raw }, encoder.Word.Invalid => { 0u }
        };
        assert(encoded == word, (id + 2000u) as ISize);
        assert(decoder.decode(mi, word, 4u, false, active) == decoder.Outcome.Success, (id + 3000u) as ISize);
        assert(mi.opcode == opcode, (id + 4000u) as ISize);
        let printed = writer.format_canonical(t, mi, active, false);
        if printed[..] != canonical then {
            write_str("actual "[..]); write_str(printed[..]); write_str("\nexpected "[..]); write_str(canonical); write_str("\n"[..]);
        };
        assert(printed[..] == canonical, (id + 5000u) as ISize);
    } else {
        assert(mi.used == 0u and mi.opcode == 0u, (id + 6000u) as ISize);
    };
};
`;
for (let start = 0; start < cases.length; start += 24) {
  source += `func page${start}(t:tables.Tables, mi:model.Mc, yes:features.Active, no:features.Active) {\n`;
  for (const [index, row] of cases.slice(start, start + 24).entries()) {
    const quote = (text) => JSON.stringify(text.replaceAll('\t', ' '));
    source += `    check(t, mi, ${row.selected ? 'yes' : 'no'}, ${quote(row.mnemonic)}[..], Str(${quote(row.literal)}), matcher.MatchStatus.${row.status}, ${row.word ?? 0}u, ${row.opcode ?? 0}u, ${quote(row.text ?? '')}[..], ${start + index + 1}u);\n`;
  }
  source += '};\n';
}
source += `func main():USize {
    let t = tbl.build();
    let mi = model.mc();
    let selected = Dsa[features.Feature;4u];
    selected[0u] = features.Feature.F; selected[1u] = features.Feature.D;
    selected[2u] = features.Feature.ZFH;
    selected[3u] = features.by_name("experimental-zfa"[..]);
    assert(selected[3u] != features.Feature.Unknown, 7000);
    let yes = features.initialize(selected, features.Profile.RV64I, false);
    let no = features.initialize(Dsa[features.Feature;0u], features.Profile.RV64I, false);
`;
for (let start = 0; start < cases.length; start += 24) source += `    page${start}(t, mi, yes, no);\n`;
fs.writeFileSync(stem + '.xs', source + '    0u\n};\n');
fs.writeFileSync(stem + '.json', JSON.stringify(cases, null, 2));
const result = run(xs, [stem + '.xs']);
assert.equal(result.status, 0, result.stdout + result.stderr + ' ' + (result.signal || ''));
console.log(
  'LLVM17 RISC-V FLI exact matched, disabled, invalid:',
  ...['Matched', 'Unsupported', 'OperandMismatch'].map(
    (status) => cases.filter((row) => row.status === status).length
  )
);
