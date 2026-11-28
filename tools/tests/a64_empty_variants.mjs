import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const [stageArg, physicalArg, reportArg] = process.argv.slice(2);
assert(stageArg && physicalArg && reportArg, 'usage: a64_empty_variants.mjs STAGE PHYSICAL.json REPORT.json');
const stage = resolve(stageArg);
const physical = JSON.parse(readFileSync(physicalArg, 'utf8'));
const model = JSON.parse(readFileSync(join(stage, 'audit/aarch64/matcher-forms.json'), 'utf8'));
const empty = model.forms.filter((r) => r.empty_alternative);
assert.equal(empty.length, 27);
const controls = [...new Set(empty.map((r) => r.mnemonic))].map((text) => ({
  text,
  accepted: false,
  forms: empty.filter((row) => row.mnemonic === text),
}));
for (const row of empty) {
  assert.equal(row.classes.length, 0);
  const witness = physical.cases.find((r) => r.llvmUID === row.opcode);
  assert(witness, row.source);
  controls.push({ text: witness.assembly, accepted: true, opcode: row.opcode, expected: witness.input });
}
const xs = process.env.XS_BIN ?? join(process.env.HOME, 'projs/xs/target-xda/release/xs');
const probe = join(stage, 'xs/tools/a64_empty_form_batch.xs');
const actual = spawnSync(xs, ['-l', 'off', probe], {
  input: controls.map((row) => row.text).join('\n') + '\n',
  cwd: join(stage, 'xs'),
  encoding: 'utf8',
  timeout: 1200000,
});
assert.ifError(actual.error);
assert.equal(actual.status, 0, actual.stderr);
const outputs = actual.stdout.trim().split('\n');
assert.equal(outputs.length, controls.length);
for (const [i, control] of controls.entries()) {
  const parts = outputs[i].split('|');
  const [row, status, used, storage, restored] = parts;
  const [bytes, encoded] = parts.slice(-2);
  assert.equal(+row, i);
  assert.equal(+status, control.accepted ? 0 : 4, control.text);
  assert.equal(+used, control.accepted ? 4 : 0, control.text);
  assert.equal(+storage, +used);
  assert.equal(+restored, 0);
  assert.equal(bytes, '1f2003d5');
  assert.equal(encoded, control.expected ?? '', control.text);
  control.actual = { status: +status, used: +used, storage: +storage, recovery: bytes, encoded };
}
writeFileSync(reportArg, JSON.stringify(controls, null, 2) + '\n');
console.log(controls.length, 'A64 omitted-operand rejection and enabled physical controls passed');
