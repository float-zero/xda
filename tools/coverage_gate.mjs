// Publishing-time audit of generated execution artifacts.
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {parseArgs} from 'node:util';

const targets = {x86: {name: 'X86', id: 2}, riscv: {name: 'RISCV', id: 4}, arm: {name: 'ARM', id: 3}};
const LLVM = '17.0.6';
const sha256 = bytes => createHash('sha256').update(bytes).digest('hex');
const readJSON = file => JSON.parse(fs.readFileSync(file, 'utf8'));
const word = value => Number.isSafeInteger(value) && value >= 0;
const recordName = value => typeof value === 'string' && /^[A-Za-z0-9_.$]+$/.test(value);
const snapshotName = 'coverage.json';
const candidateName = 'coverage-baseline.json';
const publicationPin = 'COVERAGE-PUBLICATION.json';

function executionRows(decodeBytes) {
  const emitted = new Map();
  for (const match of decodeBytes.toString().matchAll(/tables\.Instruction\s*\{\s*opcode\s*=\s*(\d+)u,/g)) {
    const id = Number(match[1]);
    emitted.set(id, (emitted.get(id) ?? 0) + 1);
  }
  return emitted;
}

export function deriveSnapshot(arch, reportBytes, decodeBytes, packBytes, nativeBytes, featureBytes) {
  const target = targets[arch];
  assert(target, 'unknown execution target ' + arch);
  const report = JSON.parse(reportBytes.toString());
  assert(report.schema === 1 && report.llvm === LLVM && report.target === target.name, 'coverage inventory identity mismatch');
  assert(Array.isArray(report.instructions) && report.instructions.length > 0, 'missing coverage inventory');

  const emitted = executionRows(decodeBytes);
  const exports = [];
  const names = new Set();
  for (const [id, row] of report.instructions.entries()) {
    assert(row.id === id && recordName(row.name) && !names.has(row.name), `${target.name}: invalid or repeated record at ${id}`);
    names.add(row.name);
    assert(word(row.rows) && (row.rows > 0) === (row.stage === 'exported-unverified'), `${target.name}/${row.name}: invalid coverage row count`);
    assert.equal(row.rows, emitted.get(id) ?? 0, `${target.name}/${row.name}: inventory does not match generated execution rows`);
    emitted.delete(id);
    if (row.rows > 0) exports.push({id, name: row.name, rows: row.rows});
  }
  assert(emitted.size === 0 && exports.length > 0, `${target.name}: missing or unknown execution rows`);
  assert(packBytes.length >= 48 && packBytes.subarray(0, 8).toString() === 'XDAEXEC2' &&
    packBytes.readUInt32LE(8) === 2 && packBytes.readUInt32LE(16) === target.id && packBytes.readUInt32LE(20) === 0x110006,
  `${target.name}: execution pack identity mismatch`);
  return {
    schema: 1, llvm: LLVM, target: target.name,
    source_digest: 'recordkeeper-fnv1a32:' + packBytes.readUInt32LE(44).toString(16).padStart(8, '0'),
    inventory_sha256: sha256(reportBytes), pack_sha256: sha256(packBytes), decode_sha256: sha256(decodeBytes),
    native_sha256: sha256(nativeBytes), features_sha256: sha256(featureBytes),
    exports,
  };
}

function verifyBaseline(baseline, expected) {
  assert(baseline.schema === expected.schema && baseline.llvm === expected.llvm && baseline.target === expected.target,
    `${expected.target}: accepted baseline identity mismatch`);
  assert(/^recordkeeper-fnv1a32:[0-9a-f]{8}$/.test(baseline.source_digest), `${expected.target}: invalid baseline source digest`);
  for (const digest of ['inventory_sha256', 'decode_sha256', 'pack_sha256', 'native_sha256', 'features_sha256']) {
    assert(/^[0-9a-f]{64}$/.test(baseline[digest]), `${expected.target}: invalid baseline ${digest}`);
  }
  assert(Array.isArray(baseline.exports) && baseline.exports.length > 0, `${expected.target}: empty accepted baseline`);
  let previous = -1;
  const names = new Set();
  for (const {id, name, rows} of baseline.exports) {
    assert(word(id) && id > previous && recordName(name) && !names.has(name) && word(rows) && rows > 0,
      `${expected.target}: invalid accepted baseline record ${name}`);
    names.add(name);
    previous = id;
  }
}

function allowanceKey(target, record, previous_id, current_id, previous_rows, current_rows) {
  return JSON.stringify([target, record, previous_id, current_id, previous_rows, current_rows]);
}

export function gateCoverage(updates, allowances = []) {
  assert(Array.isArray(allowances), 'coverage allowances must be a JSON array');
  const expectedTargets = updates.map(({candidate}) => candidate.target);
  const allowed = new Map();
  for (const rule of allowances) {
    assert(rule && typeof rule === 'object' && Object.keys(rule).length === 7 &&
      expectedTargets.includes(rule.target) && recordName(rule.record) && word(rule.previous_id) &&
      word(rule.previous_rows) && rule.previous_rows > 0 && word(rule.current_rows) &&
      (rule.current_rows === 0 ? rule.current_id === null : word(rule.current_id)) &&
      (rule.current_id !== rule.previous_id || rule.current_rows < rule.previous_rows) &&
      typeof rule.reason === 'string' && rule.reason.trim(), 'invalid execution coverage allowance');
    const key = allowanceKey(rule.target, rule.record, rule.previous_id, rule.current_id, rule.previous_rows, rule.current_rows);
    assert(!allowed.has(key), `duplicate coverage allowance for ${rule.target}/${rule.record}`);
    allowed.set(key, rule);
  }

  const approved = [];
  const refused = [];
  for (const {previous, candidate, formal} of updates) {
    verifyBaseline(previous, candidate);
    if (formal) verifyPublished(previous, formal);
    const next = new Map(candidate.exports.map(row => [row.name, row]));
    for (const old of previous.exports) {
      const newRow = next.get(old.name);
      const newId = newRow?.id ?? null;
      const newRows = newRow?.rows ?? 0;
      if (newId === old.id && newRows >= old.rows) continue;
      const key = allowanceKey(candidate.target, old.name, old.id, newId, old.rows, newRows);
      const detail = `${candidate.target}/${old.name}: ID ${old.id}, ${old.rows} rows → ID ${newId ?? 'missing'}, ${newRows} rows`;
      if (allowed.has(key)) {
        approved.push(`${detail}. Approved reason: ${allowed.get(key).reason}`);
        allowed.delete(key);
      } else {
        refused.push(detail);
      }
    }
  }
  for (const rule of allowed.values()) refused.push(`unused allowance: ${rule.target}/${rule.record}`);
  assert(refused.length === 0, 'execution coverage regressions:\n' + refused.join('\n'));
  return approved;
}

function equalFile(candidate, formal, reason = 'seed stage differs from accepted artifact') {
  assert(fs.readFileSync(candidate).equals(fs.readFileSync(formal)), `${reason}: ${formal}`);
}

function verifyPublished(baseline, formal) {
  const decode = fs.readFileSync(path.join(formal, 'decode.xs'));
  assert(sha256(decode) === baseline.decode_sha256 &&
    sha256(fs.readFileSync(path.join(formal, 'native.xs'))) === baseline.native_sha256 &&
    sha256(fs.readFileSync(path.join(formal, 'features.xs'))) === baseline.features_sha256,
  `${baseline.target}: accepted baseline does not match published modules`);
  const emitted = executionRows(decode);
  for (const row of baseline.exports) {
    assert.equal(emitted.get(row.id), row.rows, `${baseline.target}/${row.name}: accepted rows differ from published decoder`);
    emitted.delete(row.id);
  }
  assert(emitted.size === 0, `${baseline.target}: accepted baseline omits published execution rows`);
}

function main() {
  const {values: options} = parseArgs({options: {
    stage: {type: 'string'}, gen: {type: 'string'}, arch: {type: 'string'}, seed: {type: 'string'}, locked: {type: 'boolean'},
  }});
  assert(options.stage && options.gen, 'usage: coverage_gate.mjs --stage DIR --gen DIR [--arch TARGET | --seed OUTPUT_DIR]');
  const allowFile = process.env.XDA_COVERAGE_ALLOW;
  const allowances = allowFile ? readJSON(allowFile) : [];
  assert(!options.seed || (!options.arch && !allowFile && !options.locked), 'initial coverage seed requires a complete accepted snapshot');
  const arches = options.arch ? [options.arch] : Object.keys(targets);
  if (options.seed) {
    for (const arch of ['aarch64', ...arches]) {
      equalFile(path.join(options.stage, arch + '.xs'), path.join(options.gen, arch, 'features.xs'));
    }
  }

  const updates = [];
  const writes = [];
  const pinPath = path.join(options.stage, publicationPin);
  const pinned = options.locked ? readJSON(pinPath) : null;
  if (pinned) assert.deepEqual(Object.keys(pinned.targets), arches, 'coverage publication target set changed');
  const current = {features: {}, targets: {}};
  if (!options.arch && !options.seed) {
    for (const arch of ['aarch64', ...arches]) {
      const formal = path.join(options.gen, arch, 'features.xs');
      const generated = path.join(options.stage, arch + '.xs');
      const hashes = {accepted: sha256(fs.readFileSync(formal)), candidate: sha256(fs.readFileSync(generated))};
      if (pinned) {
        assert.equal(hashes.accepted, pinned.features[arch].accepted, `${arch}: published feature module changed during staging`);
        assert.equal(hashes.candidate, pinned.features[arch].candidate, `${arch}: staged feature module changed`);
      }
      current.features[arch] = hashes;
    }
  }
  for (const arch of arches) {
    assert(Object.hasOwn(targets, arch), 'unknown execution target ' + arch);
    const stage = options.arch ? options.stage : path.join(options.stage, 'exec-' + arch);
    const formal = path.join(options.gen, arch);
    const baseline = path.join(formal, snapshotName);
    const candidate = deriveSnapshot(arch, fs.readFileSync(path.join(stage, 'coverage.json')),
      fs.readFileSync(path.join(stage, 'decode.xs')), fs.readFileSync(path.join(stage, 'target.pack')),
      fs.readFileSync(path.join(stage, 'native.xs')), fs.readFileSync(path.join(stage, 'features.xs')));
    const encoded = JSON.stringify(candidate, null, 2) + '\n';
    const destination = options.seed ? path.join(options.seed, arch + '.json') : path.join(stage, candidateName);
    if (options.seed) {
      assert(!fs.existsSync(baseline), `accepted baseline already exists: ${baseline}`);
      for (const module of ['decode.xs', 'native.xs', 'features.xs']) equalFile(path.join(stage, module), path.join(formal, module));
    } else {
      assert(fs.existsSync(baseline), `missing accepted coverage baseline: ${baseline}`);
      if (!options.arch) equalFile(path.join(stage, 'features.xs'), path.join(options.stage, arch + '.xs'),
        `${candidate.target}: execution stage used a different feature module`);
      const previousBytes = fs.readFileSync(baseline);
      const hashes = {accepted: sha256(previousBytes), candidate: sha256(encoded)};
      if (pinned) {
        assert.equal(hashes.accepted, pinned.targets[arch].accepted, `${candidate.target}: accepted baseline changed during staging`);
        assert.equal(hashes.candidate, pinned.targets[arch].candidate, `${candidate.target}: staged execution artifacts changed`);
        assert.equal(fs.readFileSync(destination, 'utf8'), encoded, `${candidate.target}: staged coverage snapshot changed`);
      }
      current.targets[arch] = hashes;
      updates.push({previous: JSON.parse(previousBytes.toString()), candidate, formal});
    }
    writes.push({destination, encoded});
  }
  for (const detail of gateCoverage(updates, allowances)) console.log(detail);
  if (!options.locked) {
    for (const {destination, encoded} of writes) {
      fs.writeFileSync(destination, encoded, {flag: options.seed ? 'wx' : 'w'});
    }
    if (!options.seed) fs.writeFileSync(pinPath, JSON.stringify(current, null, 2) + '\n');
  }
  console.log('execution coverage verified: ' + arches.join(', '));
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) main();
