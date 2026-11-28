import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {test} from 'node:test';
import {deriveSnapshot, gateCoverage} from '../coverage_gate.mjs';

const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const tool = path.resolve(import.meta.dirname, '../coverage_gate.mjs');
const targets = {x86: ['X86', 2], riscv: ['RISCV', 4], arm: ['ARM', 3]};

function data(arch, rows, suffix = '') {
  const [target, targetId] = targets[arch];
  const report = Buffer.from(JSON.stringify({
    schema: 1, llvm: '17.0.6', target,
    instructions: rows.map(([name, count], id) => ({
      id, name, rows: count, stage: count ? 'exported-unverified' : 'operand-lowering',
    })),
  }));
  const decode = Buffer.from(rows.map(([, count], id) =>
    ('tables.Instruction { opcode = ' + id + 'u, };\n').repeat(count)).join(''));
  const pack = Buffer.alloc(48);
  pack.write('XDAEXEC2');
  pack.writeUInt32LE(2, 8);
  pack.writeUInt32LE(targetId, 16);
  pack.writeUInt32LE(0x110006, 20);
  pack.writeUInt32LE(0x12345678, 44);
  const native = Buffer.from('typed native ' + suffix);
  const features = Buffer.from('feature model ' + arch);
  return {report, decode, pack, native, features};
}

const snapshot = (arch, d) => deriveSnapshot(arch, d.report, d.decode, d.pack, d.native, d.features);

test('generated execution rows bind the compact inventory', () => {
  const d = data('arm', [['First', 2], ['Second', 0]]);
  const result = snapshot('arm', d);
  assert.deepEqual(result.exports, [{id: 0, name: 'First', rows: 2}]);
  assert.equal(result.source_digest, 'recordkeeper-fnv1a32:12345678');
  assert.throws(() => snapshot('arm', {...d, decode: Buffer.from('')}), /inventory does not match/);
  assert.throws(() => snapshot('arm', {...d, pack: data('x86', [['First', 2]]).pack}), /pack identity mismatch/);
});

test('only explicit exact reviewed ID and row losses pass', () => {
  const previous = snapshot('arm', data('arm', [['First', 2], ['Second', 1]]));
  const addition = snapshot('arm', data('arm', [['First', 3], ['Second', 1], ['Added', 1]]));
  assert.deepEqual(gateCoverage([{previous, candidate: addition}]), []);
  const reduced = snapshot('arm', data('arm', [['First', 1], ['Second', 1]]));
  assert.throws(() => gateCoverage([{previous, candidate: reduced}]), /First: ID 0, 2 rows → ID 0, 1 rows/);
  const candidate = snapshot('arm', data('arm', [['Renamed', 1], ['Third', 1], ['Second', 1]]));
  const changes = [{previous, candidate}];
  assert.throws(() => gateCoverage(changes), /First: ID 0, 2 rows → ID missing, 0 rows[\s\S]*Second: ID 1, 1 rows → ID 2, 1 rows/);
  const saved = [
    {target: 'ARM', record: 'First', previous_id: 0, current_id: null, previous_rows: 2, current_rows: 0, reason: 'Rename Record'},
    {target: 'ARM', record: 'Second', previous_id: 1, current_id: 2, previous_rows: 1, current_rows: 1, reason: 'Update LLVM ID'},
  ];
  assert.equal(gateCoverage(changes, saved).length, 2);
  assert.throws(() => gateCoverage(changes, [{...saved[0], record: '*'}, saved[1]]), /invalid execution coverage allowance/);
  assert.throws(() => gateCoverage(changes, [saved[0], saved[0], saved[1]]), /duplicate coverage allowance/);
  assert.throws(() => gateCoverage([{previous, candidate: addition}], saved), /unused allowance/);
  assert.throws(() => gateCoverage([{previous: {...previous, source_digest: 'invalid'}, candidate}]), /invalid baseline source digest/);
  assert.throws(() => gateCoverage([{previous: {...previous, llvm: '16.0.0'}, candidate}]), /baseline identity mismatch/);
});

function fixture(t) {
  fs.mkdirSync(path.join(build, 'tests'), {recursive: true});
  const dir = fs.mkdtempSync(path.join(build, 'tests/coverage-gate-'));
  const formal = path.join(dir, 'gen');
  const stage = path.join(dir, 'stage');
  fs.mkdirSync(formal);
  fs.mkdirSync(stage);
  t.after(() => fs.rmSync(dir, {recursive: true, force: true}));
  return {dir, formal, stage};
}

function writeTarget(formal, stage, arch, d, baseline = true) {
  const dest = path.join(formal, arch);
  fs.mkdirSync(dest, {recursive: true});
  fs.mkdirSync(stage, {recursive: true});
  for (const [module, bytes] of [['decode.xs', d.decode], ['native.xs', d.native], ['features.xs', d.features]]) {
    fs.writeFileSync(path.join(stage, module), bytes);
    fs.writeFileSync(path.join(dest, module), bytes);
  }
  fs.writeFileSync(path.join(stage, 'coverage.json'), d.report);
  fs.writeFileSync(path.join(stage, 'target.pack'), d.pack);
  if (baseline) fs.writeFileSync(path.join(dest, 'coverage.json'), JSON.stringify(snapshot(arch, d)));
  return dest;
}

function gate(stage, formal, ...extra) {
  const result = spawnSync(process.execPath, [tool, '--stage', stage, '--gen', formal, ...extra], {
    encoding: 'utf8', env: {...process.env, XDA_COVERAGE_ALLOW: ''}, timeout: 30000,
  });
  assert(!result.error, String(result.error));
  return result;
}

test('locked gate detects a coherent concurrent replacement with unchanged rows', t => {
  const {formal, stage} = fixture(t);
  const d = data('arm', [['First', 1]]);
  const dest = writeTarget(formal, stage, 'arm', d);
  const initial = gate(stage, formal, '--arch', 'arm');
  assert.equal(initial.status, 0, initial.stderr);
  const verify = gate(stage, formal, '--arch', 'arm', '--locked');
  assert.equal(verify.status, 0, verify.stderr);

  const concurrent = data('arm', [['First', 1]], 'concurrent');
  fs.writeFileSync(path.join(dest, 'native.xs'), concurrent.native);
  fs.writeFileSync(path.join(dest, 'coverage.json'), JSON.stringify(snapshot('arm', concurrent)));
  const stale = gate(stage, formal, '--arch', 'arm', '--locked');
  assert.notEqual(stale.status, 0);
  assert.match(stale.stderr, /accepted baseline changed during staging/);
});

test('locked gate detects changing staged artifacts and staged snapshots', t => {
  const {formal, stage} = fixture(t);
  const d = data('arm', [['First', 1]]);
  writeTarget(formal, stage, 'arm', d);
  assert.equal(gate(stage, formal, '--arch', 'arm').status, 0);
  fs.writeFileSync(path.join(stage, 'native.xs'), Buffer.from('mutated stage native'));
  const bad = gate(stage, formal, '--arch', 'arm', '--locked');
  assert.notEqual(bad.status, 0);
  assert.match(bad.stderr, /staged execution artifacts changed/);
  fs.writeFileSync(path.join(stage, 'native.xs'), d.native);
  fs.writeFileSync(path.join(stage, 'coverage-baseline.json'), '{}');
  const changed = gate(stage, formal, '--arch', 'arm', '--locked');
  assert.notEqual(changed.status, 0);
  assert.match(changed.stderr, /staged coverage snapshot changed/);
});

test('missing baseline fails closed and seed verifies repeated nested feature module', t => {
  const {dir, formal, stage} = fixture(t);
  for (const arch of Object.keys(targets)) {
    const d = data(arch, [['First', 1]]);
    writeTarget(formal, path.join(stage, 'exec-' + arch), arch, d, false);
    fs.writeFileSync(path.join(stage, arch + '.xs'), d.features);
  }
  fs.mkdirSync(path.join(formal, 'aarch64'));
  fs.writeFileSync(path.join(formal, 'aarch64/features.xs'), 'aarch64 feature model');
  fs.writeFileSync(path.join(stage, 'aarch64.xs'), 'aarch64 feature model');
  const missing = gate(stage, formal);
  assert.notEqual(missing.status, 0);
  assert.match(missing.stderr, /missing accepted coverage baseline/);

  const output = path.join(dir, 'seed');
  fs.mkdirSync(output);
  fs.writeFileSync(path.join(stage, 'exec-arm/features.xs'), 'unexpected nested feature model');
  const mismatch = gate(stage, formal, '--seed', output);
  assert.notEqual(mismatch.status, 0);
  assert.match(mismatch.stderr, /seed stage differs from accepted artifact: .*arm\/features\.xs/);
  assert.deepEqual(fs.readdirSync(output), []);
  fs.writeFileSync(path.join(stage, 'exec-arm/features.xs'), data('arm', [['First', 1]]).features);
  const seeded = gate(stage, formal, '--seed', output);
  assert.equal(seeded.status, 0, seeded.stderr);
  fs.copyFileSync(path.join(output, 'arm.json'), path.join(formal, 'arm/coverage.json'));
  const repeat = gate(stage, formal, '--seed', output);
  assert.notEqual(repeat.status, 0);
  assert.match(repeat.stderr, /accepted baseline already exists/);
});

test('combined publication refuses an AArch64-only concurrent feature change', t => {
  const {formal, stage} = fixture(t);
  for (const arch of Object.keys(targets)) {
    const d = data(arch, [['First', 1]]);
    writeTarget(formal, path.join(stage, 'exec-' + arch), arch, d);
    fs.writeFileSync(path.join(stage, arch + '.xs'), d.features);
  }
  fs.mkdirSync(path.join(formal, 'aarch64'));
  fs.writeFileSync(path.join(formal, 'aarch64/features.xs'), 'accepted aarch64 feature model');
  fs.writeFileSync(path.join(stage, 'aarch64.xs'), 'candidate aarch64 feature model');
  const initial = gate(stage, formal);
  assert.equal(initial.status, 0, initial.stderr);
  const clean = gate(stage, formal, '--locked');
  assert.equal(clean.status, 0, clean.stderr);
  fs.writeFileSync(path.join(formal, 'aarch64/features.xs'), 'concurrent aarch64 feature model');
  const stale = gate(stage, formal, '--locked');
  assert.notEqual(stale.status, 0);
  assert.match(stale.stderr, /aarch64: published feature module changed during staging/);
});
