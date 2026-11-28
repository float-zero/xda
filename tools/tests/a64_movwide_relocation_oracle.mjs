// Compare generated MOVW relocation forms against LLVM and public numeric results.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { dirname, join, resolve } from 'node:path';

const [stageArg, reportArg] = process.argv.slice(2);
assert(stageArg && reportArg, 'usage: a64_movwide_relocation_oracle.mjs STAGE REPORT.json');
const stage = resolve(stageArg);
const output = resolve(reportArg);
const home = homedir();
const llvm = join(home, 'projs/xda/oracle-llvm17-build/bin');
const mc = process.env.XDA_ORACLE_LLVM_MC ?? join(llvm, 'llvm-mc');
const objdump = process.env.XDA_ORACLE_LLVM_OBJDUMP ?? join(llvm, 'llvm-objdump');
const xs = process.env.XS_BIN ?? join(home, 'projs/xs/target-xda/release/xs');
const inventory = join(stage, 'audit/aarch64/matcher-forms.json');
const matcher = join(stage, 'xs/xda/gen/aarch64/matcher.xs');
const model = JSON.parse(readFileSync(inventory, 'utf8'));
const digest = (file) => createHash('sha256').update(readFileSync(file)).digest('hex');
function run(tool, args, input, cwd) {
  const result = spawnSync(tool, args, { input, cwd, encoding: 'utf8', timeout: 1200000 });
  assert.ifError(result.error);
  assert(!result.signal, result.stderr);
  return result;
}
for (const tool of [mc, objdump]) assert.match(run(tool, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
mkdirSync(dirname(output), { recursive: true });
const scratch = mkdtempSync(join(dirname(output), 'a64-movwide-'));
const controls = [];
const prototypes = new Map();
for (const row of model.forms.filter((item) => item.move_wide_fixup)) {
  const reg = { GPR32: 'w', GPR64: 'x' }[model.classes[row.classes[0]].value];
  const predicate = model.classes[row.classes[1]].predicate;
  const group = /isMovWSymbolG([0-3])/.exec(predicate)?.[1];
  assert(group && reg, JSON.stringify(row));
  const operand = 'movw_symbol';
  const text = row.mnemonic + ' ' + reg + '0, #:abs_g' + group + ':' + operand;
  const item = prototypes.get(text) ?? { text, operand, opcode: row.opcode, variants: [], sources: [] };
  assert.equal(row.opcode, item.opcode);
  item.variants.push(row.variant);
  item.sources.push(row.source);
  prototypes.set(text, item);
}
assert.equal(prototypes.size, 18);
for (const item of prototypes.values()) {
  assert.deepEqual(item.variants.sort(), [0, 1]);
  controls.push(item, { text: item.text + ', lsl #0' }, { text: item.text.replace(item.operand, '') });
}
controls.push(
  { text: 'movz w0, #:abs_g2:foo' },
  { text: 'movn x0, #:not_a_modifier:foo' },
  { text: 'movk x0, :abs_g0:foo+bar' },
  { text: 'movz sp, :abs_g0:foo' },
  { text: 'MOVZ X0, :ABS_G0:.foo', operand: '.foo' },
  { text: 'movn w0, :abs_g0:"foo-bar"', operand: '"foo-bar"' },
  { text: 'movk x0, #:abs_g0:foo + 3 // tail', operand: 'foo + 3' },
  { text: 'movz x0, #:prel_g3:foo - 4', operand: 'foo - 4' }
);
const cases = controls.map((row, i) => {
  const input = row.text + '\n';
  const object = join(scratch, i + '.o');
  const build = run(mc, ['-triple', 'aarch64', '-filetype=obj', '-o', object], input);
  if (!row.operand) {
    assert.notEqual(build.status, 0, row.text);
    return { ...row, llvmError: build.stderr };
  }
  assert.equal(build.status, 0, build.stderr);
  const display = run(mc, ['-triple', 'aarch64', '-show-inst'], input);
  assert.equal(display.status, 0, display.stderr);
  const opcode = +/MCInst #(\d+)/.exec(display.stdout)?.[1];
  if (row.opcode) assert.equal(opcode, row.opcode, row.text);
  const bytes = run(objdump, ['-r', object]);
  assert.equal(bytes.status, 0, bytes.stderr);
  const relocation = /^0+\s+(R_AARCH64_MOVW_\S+)\s+(.+)$/m.exec(bytes.stdout);
  assert(relocation, bytes.stdout);
  return { ...row, llvmOpcode: opcode, relocation: relocation.slice(1) };
});
const xsRoot = join(stage, 'xs');
const result = run(
  xs,
  ['-l', 'off', join(xsRoot, 'tools/a64_movwide_relocation_batch.xs')],
  cases.map((row) => row.text).join('\n') + '\n',
  xsRoot
);
assert.equal(result.status, 0, result.stderr);
const lines = result.stdout.trimEnd().split('\n');
assert.equal(lines.length, cases.length, result.stdout);
for (const [id, item] of cases.entries()) {
  const [index, status, used, storage, recovered, offset, length, relocation, bytes] = lines[id].split('|');
  assert.equal(+index, id);
  assert.equal(+status, item.operand ? 6 : 4, item.text);
  assert.deepEqual([used, storage, recovered, bytes], ['0', '0', '0', '1f2003d5'], item.text);
  assert.equal(relocation, item.operand ? 'yes' : 'no', item.text);
  if (item.operand) assert.equal(item.text.slice(+offset, +offset + +length), item.operand, item.text);
  item.xda = { status: +status, offset: +offset, length: +length, recovery: bytes };
}
writeFileSync(
  output,
  JSON.stringify(
    {
      inputs: {
        llvm: digest(mc),
        objdump: digest(objdump),
        xs: digest(xs),
        inventory: digest(inventory),
        matcher: digest(matcher),
      },
      cases,
    },
    null,
    2
  ) + '\n'
);
console.log(cases.length, 'AArch64 MOVW LLVM 17 relocation and rejection controls passed');
