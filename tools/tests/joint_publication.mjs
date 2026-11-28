// Exercise the four-target release gate and its journal using disposable files.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawn, spawnSync } from 'node:child_process';
import {
  copyFileSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  statSync,
  renameSync,
  writeFileSync,
} from 'node:fs';
import { acceptanceFingerprint, acceptanceInventory, targets as oracleTargets } from '../acceptance_gate.mjs';
import { homedir } from 'node:os';
import { dirname, join, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda');
mkdirSync(join(build, 'tests'), { recursive: true });
const workspace = mkdtempSync(join(build, 'tests/joint-publication-'));
const externalBuild = process.env.XDA_TEST_PUBLICATION_EXTERNAL_BUILD;
const fixed = ['features', 'fixed_catalog', 'fixed_native', 'fixed_matcher', 'fixed_writer', 'fixed_encoder'];
const targets = {
  aarch64: ['features', 'names', 'regs', 'dis', 'matcher', 'emit', 'writer', 'helpers'],
  x86: ['features', 'predicates', 'selector', 'operands', 'writer', 'encoder', 'match_rules'],
  arm: fixed,
  riscv: [...fixed, 'fixed_pseudo', 'fixed_compression'],
};
const oldPath = 'xs/xda/gen/x86/retired.xs';
const sha = (data) => createHash('sha256').update(data).digest('hex');
const statusReady = 'fixed-public-adapters=validated\npublication=approved\npublic-context-smoke=passed\n';
function put(base, file, contents) {
  mkdirSync(dirname(join(base, file)), { recursive: true });
  writeFileSync(join(base, file), contents);
}
function candidate(external = false) {
  const box = mkdtempSync(join(workspace, 'box-'));
  const stage = join(box, 'stage');
  const repo = join(box, 'repo');
  const files = [];
  put(repo, oldPath, 'retire only on commit\n');
  files.push({ path: oldPath, before: sha('retire only on commit\n'), after: null });
  const modules = [];
  for (const [target, parts] of Object.entries(targets))
    for (const part of parts) {
      const path = 'xs/xda/gen/' + target + '/' + part + '.xs';
      const old = 'old ' + path + '\n';
      const next = 'new ' + path + '\n';
      const before = part === 'selector' ? null : sha(old);
      if (before !== null) put(repo, path, old);
      put(stage, path, next);
      files.push({ path, before, after: sha(next) });
      modules.push(target + '\t' + part + '.xs');
    }
  put(stage, 'MODULES.tsv', modules.join('\n') + '\n');
  put(stage, 'RETIRED_MODULES.tsv', oldPath + '\n');
  put(stage, 'STATUS', statusReady);
  put(stage, 'TOOLS.sha256', 'test tool inventory\n');
  function approve() {
    const list = files.filter((x) => x.after !== null).map((x) => x.after + '  ' + x.path);
    for (const file of ['STATUS', 'MODULES.tsv', 'RETIRED_MODULES.tsv', 'TOOLS.sha256'])
      list.push(sha(readFileSync(join(stage, file))) + '  ' + file);
    put(stage, 'SHA256SUMS', list.join('\n') + '\n');
    put(
      box,
      'approval.json',
      JSON.stringify({ schema: 1, stageManifest: sha(readFileSync(join(stage, 'SHA256SUMS'))), files })
    );
  }
  approve();
  mkdirSync(join(repo, 'tools'));
  for (const name of [
    'publish_joint.sh',
    'publish_joint.mjs',
    'publish.sh',
    'verify_joint_release.mjs',
    'acceptance_gate.mjs',
  ])
    copyFileSync(join(root, 'tools', name), join(repo, 'tools', name));
  const buildRoot = external ? mkdtempSync(join(externalBuild, 'joint-publication-external-')) : box;
  return { box, stage, repo, files, approve, buildRoot };
}
const script = (test) => join(test.repo, 'tools/publish_joint.sh');
const publishArgs = (test) => [test.stage, join(test.box, 'approval.json')];
const environment = (test, extra) => ({ ...process.env, XS_OHOS_BUILD: test.buildRoot, ...extra });
const pending = (test) => join(test.repo, '.tmp/publish.pending');
function run(test, extra = {}, args = publishArgs(test)) {
  const result = spawnSync('sh', [script(test), ...args], {
    encoding: 'utf8',
    env: environment(test, extra),
    timeout: 10000,
  });
  assert.ifError(result.error);
  assert(!existsSync(join(test.repo, '.tmp/publish.lock')), 'journal leaked the lock');
  return result;
}
function graph(test, phase) {
  for (const row of test.files) {
    const file = join(test.repo, row.path);
    const digest = existsSync(file) ? sha(readFileSync(file)) : null;
    assert.equal(digest, row[phase], row.path);
  }
}
{
  const test = candidate();
  const result = run(test);
  assert.equal(result.status, 0, result.stderr);
  graph(test, 'after');
}
{
  const test = candidate();
  const result = run(test, { XDA_PUBLISH_TEST: '1', XDA_PUBLISH_FAIL_COPY_AT: '19' });
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /copy failed/);
  graph(test, 'before');
}
{
  const test = candidate();
  put(test.stage, 'STATUS', 'fixed-public-adapters=pending\npublication=disabled\n');
  test.approve();
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /private or incomplete/);
  graph(test, 'before');
}
{
  const test = candidate();
  const file = test.files[2].path;
  put(test.stage, file, 'changed after review\n');
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /staged replacement changed/);
  graph(test, 'before');
}
{
  const test = candidate();
  const file = test.files[2].path;
  put(test.repo, file, 'another publication\n');
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /published predecessor changed/);
  assert.equal(readFileSync(join(test.repo, file), 'utf8'), 'another publication\n');
  assert(existsSync(join(test.repo, oldPath)));
}
{
  const test = candidate();
  const path = join(test.stage, 'MODULES.tsv');
  const rows = readFileSync(path, 'utf8').trimEnd().split('\n');
  put(test.stage, 'MODULES.tsv', rows.slice(1).join('\n') + '\n');
  test.approve();
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /missing required generated module/);
  graph(test, 'before');
}
{
  const test = candidate();
  put(test.stage, 'STATUS', statusReady + 'other-adapter=ready\n');
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /stage metadata changed/);
  graph(test, 'before');
}
{
  const test = candidate();
  test.files.shift();
  test.approve();
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /approval omits a generated module retirement/);
  assert(existsSync(join(test.repo, oldPath)));
  graph(test, 'before');
}
{
  const test = candidate();
  const unexpected = 'xs/xda/gen/arm/extra.xs';
  put(test.repo, unexpected, 'generated concurrently\n');
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /unaccounted published generated module/);
  assert(existsSync(join(test.repo, unexpected)));
  graph(test, 'before');
}
{
  const test = candidate();
  put(test.repo, 'xs/xda/gen/x86/selector.xs', 'current graph\n');
  test.files.find((row) => row.path.endsWith('/selector.xs')).before = sha('current graph\n');
  const result = spawnSync(
    'sh',
    ['-c', '. "$1"; publish_lock "$2"', 'legacy-publication', join(test.repo, 'tools/publish.sh'), test.repo],
    { encoding: 'utf8' }
  );
  assert.ifError(result.error);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /joint backend graph requires/);
  assert(!existsSync(join(test.repo, '.tmp/publish.lock')));
  graph(test, 'before');
}

{
  const test = candidate();
  const approvalPath = join(test.box, 'approval.json');
  const approval = JSON.parse(readFileSync(approvalPath));
  approval.scope = 'full-isa';
  writeFileSync(approvalPath, JSON.stringify(approval));
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /acceptance requires a complete runtime graph/);
  graph(test, 'before');
}
{
  const test = candidate();
  put(test.stage, 'STATUS', statusReady + 'full-isa=validated\n');
  test.approve();
  const result = run(test);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /full ISA claim requires full-isa approval scope/);
  graph(test, 'before');
}
{
  const test = candidate();
  const manifestPath = join(test.stage, 'SHA256SUMS');
  const manifest = new Map(
    readFileSync(manifestPath, 'utf8')
      .trim()
      .split('\n')
      .map((line) => [line.slice(66), line.slice(0, 64)])
  );
  function record(path, value) {
    put(test.stage, path, value);
    manifest.set(path, sha(value));
  }
  record('xs/xda/api.xs', 'unchanged runtime in reviewed graph\n');
  record('xs/xs.toml', 'reviewed probe project\n');
  put(test.repo, 'xs/xda/api.xs', 'unreviewed local runtime\n');
  for (const [arch, target] of Object.entries(oracleTargets)) {
    record(
      acceptanceInventory(arch),
      JSON.stringify({
        schema: 1,
        llvm: '17.0.6',
        target,
        instructions: [{ id: 0, name: 'Mock', scope: 'physical', matcher: [] }],
        aliases: [],
        additional_encodings: [],
      })
    );
  }
  const fingerprint = acceptanceFingerprint(test.stage, manifest);
  const oracle = { tool: 'llvm-mc', version: '17.0.6', binary: 'a'.repeat(64) };
  for (const arch of Object.keys(oracleTargets)) {
    const artifact = 'audit/evidence/' + arch + '.json';
    const header = { schema: 1, arch, oracle, fingerprint };
    const constCheck = (expected) => ({ expected, actual: expected });
    record(
      artifact,
      JSON.stringify({
        ...header,
        cases: [
          {
            key: 'instruction:0',
            checks: {
              decode: constCheck({ status: 0, id: 0, consumed: 4 }),
              print: constCheck('mock'),
              assemble: constCheck('00000000'),
            },
          },
        ],
      })
    );
    record('audit/acceptance-' + arch + '.json', JSON.stringify({ ...header, artifact }));
  }
  record('STATUS', statusReady + 'full-isa=validated\n');
  put(test.stage, 'SHA256SUMS', [...manifest].map(([path, hash]) => hash + '  ' + path).join('\n') + '\n');
  const approvalPath = join(test.box, 'approval.json');
  const approval = JSON.parse(readFileSync(approvalPath));
  approval.scope = 'full-isa';
  approval.stageManifest = sha(readFileSync(manifestPath));
  writeFileSync(approvalPath, JSON.stringify(approval));
  const reject = run(test);
  assert.notEqual(reject.status, 0);
  assert.match(reject.stderr, /publication differs from oracle runtime graph/);
  graph(test, 'before');
  put(test.repo, 'xs/xda/api.xs', 'unchanged runtime in reviewed graph\n');
  const installed = run(test);
  assert.equal(installed.status, 0, installed.stderr);
  graph(test, 'after');
}
const fault = (type, point) => ({ XDA_PUBLISH_TEST: '1', [type]: point });
function killed(test, point, args) {
  const result = run(test, fault('XDA_PUBLISH_KILL_AT', point), args);
  assert.equal(result.signal, 'SIGKILL', result.stderr);
  return result;
}
function recover(test) {
  const result = run(test, {}, ['--recover']);
  assert.equal(result.status, 0, result.stderr);
  assert(!existsSync(pending(test)));
}

for (const point of [
  'before-pending',
  'prepared',
  'apply-1',
  'apply-2-temp',
  'apply-2-rename',
  'apply-12',
  'before-commit',
  'committed',
]) {
  const test = candidate();
  killed(test, point);
  if (point === 'before-pending' || point === 'committed') {
    assert(!existsSync(pending(test)), point);
    graph(test, point === 'committed' ? 'after' : 'before');
    continue;
  }
  assert(existsSync(pending(test)), point);
  const reader = run(test, {}, ['--read', 'printf', 'unexpected output']);
  assert.notEqual(reader.status, 0);
  assert.match(reader.stderr, /recovery required/);
  assert.equal(reader.stdout, '');
  const installer = run(test);
  assert.notEqual(installer.status, 0);
  assert.match(installer.stderr, /recovery required/);
  recover(test);
  graph(test, 'before');
  const retry = run(test);
  assert.equal(retry.status, 0, retry.stderr);
  graph(test, 'after');
}

{
  const test = candidate();
  killed(test, 'before-commit');
  killed(test, 'restore-2', ['--recover']);
  assert(existsSync(pending(test)));
  recover(test);
  graph(test, 'before');
}
{
  const test = candidate();
  const result = run(test, {
    XDA_PUBLISH_TEST: '1',
    XDA_PUBLISH_FAIL_COPY_AT: '3',
    XDA_PUBLISH_FAIL_RESTORE: '2',
  });
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /restore failed/);
  assert(existsSync(pending(test)));
  recover(test);
  graph(test, 'before');
}
{
  const test = candidate();
  const result = run(test, fault('XDA_PUBLISH_FAIL_BACKUP', '3'));
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /backup failed/);
  assert(!existsSync(pending(test)));
  graph(test, 'before');
}
{
  const test = candidate();
  killed(test, 'apply-2');
  const marker = JSON.parse(readFileSync(pending(test)));
  const backup = join(marker.work, 'before-0');
  const saved = readFileSync(backup);
  writeFileSync(backup, 'corrupt backup');
  const bad = run(test, {}, ['--recover']);
  assert.notEqual(bad.status, 0);
  assert.match(bad.stderr, /backup damaged/);
  assert(existsSync(pending(test)));
  assert(!existsSync(join(test.repo, oldPath)), 'recovery changed a live file despite invalid backup');
  writeFileSync(backup, saved);
  const path = test.files[1].path;
  put(test.repo, path, 'local change');
  const drifted = run(test, {}, ['--recover']);
  assert.notEqual(drifted.status, 0);
  assert.match(drifted.stderr, /unexpected live file/);
  assert(existsSync(pending(test)));
  assert.equal(readFileSync(join(test.repo, path), 'utf8'), 'local change');
  put(test.repo, path, readFileSync(join(test.stage, path)));
  recover(test);
  graph(test, 'before');
}
{
  const test = candidate();
  killed(test, 'apply-2');
  const { work } = JSON.parse(readFileSync(pending(test)));
  renameSync(work, work + '.offline');
  const unavailable = run(test, {}, ['--recover']);
  assert.notEqual(unavailable.status, 0);
  assert(existsSync(pending(test)));
  renameSync(work + '.offline', work);
  recover(test);
  graph(test, 'before');
}

function launch(test, args, extra = {}) {
  const child = spawn('sh', [script(test), ...args], {
    env: environment(test, extra),
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  let stdout = '';
  let stderr = '';
  child.stdout.setEncoding('utf8').on('data', (chunk) => {
    stdout += chunk;
  });
  child.stderr.setEncoding('utf8').on('data', (chunk) => {
    stderr += chunk;
  });
  const timeout = setTimeout(() => child.kill('SIGKILL'), 10000);
  const done = new Promise((resolve, reject) => {
    child.on('error', reject);
    child.on('close', (status, signal) => {
      clearTimeout(timeout);
      resolve({ status, signal, stdout, stderr });
    });
  });
  return { child, done };
}

{
  const test = candidate();
  const writer = launch(test, publishArgs(test), fault('XDA_PUBLISH_STOP_AT', 'apply-2'));
  let reader;
  let secondWriter;
  try {
    await new Promise((resolve, reject) => {
      writer.child.stdout.on('data', (chunk) => {
        if (chunk.includes('Paused at apply-2')) resolve();
      });
      writer.done.then((result) => reject(new Error('writer exited before pause: ' + result.stderr)));
    });
    assert(existsSync(pending(test)));
    assert(!existsSync(join(test.repo, oldPath)));
    const probe = spawnSync('flock', ['-sn', join(test.repo, '.tmp/publish.flock'), 'true']);
    assert.equal(probe.status, 1, 'shared lock did not conflict with paused writer');
    reader = launch(test, [
      '--read',
      process.execPath,
      '-e',
      `
      const fs = require('node:fs'), crypto = require('node:crypto'), path = require('node:path');
      const [repo, plan] = process.argv.slice(1);
      for (const row of JSON.parse(plan)) {
        const file = path.join(repo, row.path);
        const digest = fs.existsSync(file) ? crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex') : null;
        if (digest !== row.after) throw new Error('mixed graph at ' + row.path);
      }
    `,
      test.repo,
      JSON.stringify(test.files),
    ]);
    secondWriter = launch(test, publishArgs(test));
    await new Promise((resolve) => setTimeout(resolve, 150));
    assert.equal(reader.child.exitCode, null, 'reader returned while writer was paused');
    assert.equal(secondWriter.child.exitCode, null, 'writer returned while another writer was paused');
    writer.child.kill('SIGCONT');
    const installed = await writer.done;
    assert.equal(installed.status, 0, installed.stderr);
    const read = await reader.done;
    assert.equal(read.status, 0, read.stderr);
    const competing = await secondWriter.done;
    assert.notEqual(competing.status, 0);
    assert.match(competing.stderr, /published predecessor changed/);
    graph(test, 'after');
  } finally {
    writer.child.kill('SIGKILL');
    reader?.child.kill('SIGKILL');
    secondWriter?.child.kill('SIGKILL');
  }
}
if (externalBuild) {
  const test = candidate(true);
  assert.notEqual(
    statSync(test.buildRoot).dev,
    statSync(test.repo).dev,
    'test needs different filesystem devices'
  );
  killed(test, 'apply-2');
  recover(test);
  graph(test, 'before');
  const result = run(test);
  assert.equal(result.status, 0, result.stderr);
  graph(test, 'after');
  console.log('cross-filesystem journal: ' + test.buildRoot);
}
console.log('joint publication checks passed: ' + workspace);
