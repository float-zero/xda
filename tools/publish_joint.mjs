import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import {
  chmodSync,
  closeSync,
  existsSync,
  fsyncSync,
  lstatSync,
  mkdirSync,
  mkdtempSync,
  openSync,
  readFileSync,
  realpathSync,
  readdirSync,
  renameSync,
  unlinkSync,
  writeFileSync,
  writeSync,
} from 'node:fs';
import { homedir } from 'node:os';
import { basename, dirname, join, resolve, sep } from 'node:path';

const [repo, action, ...args] = process.argv.slice(2);
const control = join(repo, '.tmp');
const pending = join(control, 'publish.pending');
const sha = (data) => createHash('sha256').update(data).digest('hex');
const digest = (value) => typeof value === 'string' && /^[0-9a-f]{64}$/.test(value);
const pathValid = (path) =>
  typeof path === 'string' &&
  /^(?:xs|patch|tools|tables|tests)\//.test(path) &&
  path.split('/').every((part) => /^[A-Za-z0-9_][A-Za-z0-9_.-]*$/.test(part));
const targets = ['aarch64', 'x86', 'arm', 'riscv'];
const controlFiles = new Set([
  'tools/publish.sh',
  'tools/publish_joint.sh',
  'tools/publish_joint.mjs',
  'tools/verify_joint_release.mjs',
  'tools/acceptance_gate.mjs',
]);

function info(path) {
  return lstatSync(path, { throwIfNoEntry: false });
}

function read(path) {
  const stat = info(path);
  if (!stat) return null;
  assert(stat.isFile(), 'expected regular file: ' + path);
  const data = readFileSync(path);
  return { data, digest: sha(data), mode: stat.mode & 0o777 };
}

function external(work) {
  assert(work !== repo && !work.startsWith(repo + sep), 'publication journal must be outside the repository');
}

function sync(path) {
  const fd = openSync(path, 'r');
  try {
    fsyncSync(fd);
  } finally {
    closeSync(fd);
  }
}

function mkdirDurable(path) {
  if (existsSync(path)) return;
  mkdirDurable(dirname(path));
  mkdirSync(path, { recursive: true });
  sync(dirname(path));
}

function replace(path, data, mode, temp, phase) {
  if (info(temp)) unlinkSync(temp);
  writeFileSync(temp, data, { flag: 'wx', mode });
  chmodSync(temp, mode);
  sync(temp);
  if (phase) fault(phase + '-temp');
  renameSync(temp, path);
  if (phase) fault(phase + '-rename');
  sync(dirname(path));
}

function destination(path) {
  assert(pathValid(path), 'invalid release path: ' + path);
  const file = join(repo, path);
  assert.equal(realpathSync(dirname(file)), dirname(file), 'symlink or missing destination parent: ' + path);
  return file;
}

function inventory() {
  return Object.fromEntries(
    targets.map((target) => {
      const dir = join(repo, 'xs/xda/gen', target);
      assert.equal(realpathSync(dir), dir, 'symlink in generated inventory: ' + dir);
      return [
        target,
        readdirSync(dir)
          .filter((name) => name.endsWith('.xs'))
          .sort(),
      ];
    })
  );
}

function fault(name) {
  if (process.env.XDA_PUBLISH_TEST !== '1') return;
  if (process.env.XDA_PUBLISH_KILL_AT === name) process.kill(process.pid, 'SIGKILL');
  if (process.env.XDA_PUBLISH_STOP_AT === name) {
    writeSync(1, 'Paused at ' + name + '\n');
    process.kill(process.pid, 'SIGSTOP');
  }
}

function verify(stage, approval, phase) {
  const result = spawnSync(
    process.execPath,
    [join(repo, 'tools/verify_joint_release.mjs'), stage, repo, approval, phase],
    { encoding: 'utf8' }
  );
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr || 'release verification failed');
}

function clearPending() {
  unlinkSync(pending);
  sync(control);
}

function temporary(dest, work) {
  return join(dirname(dest), '.' + basename(dest) + '.' + basename(work) + '.tmp');
}

function recover() {
  const marker = read(pending);
  if (!marker) return false;
  const { work, journalHash } = JSON.parse(marker.data);
  assert(typeof work === 'string' && digest(journalHash), 'invalid publication marker');
  external(work);
  assert.equal(realpathSync(work), work, 'publication journal moved or unavailable');
  const journal = read(join(work, 'journal.json'));
  assert.equal(journal?.digest, journalHash, 'publication journal damaged or missing: ' + work);
  const { schema, repository, beforeInventory, rows } = JSON.parse(journal.data);
  assert(schema === 1 && repository === repo && Array.isArray(rows), 'invalid publication journal: ' + work);

  // Check every backup and live path before restoring any of them.
  const seen = new Set();
  const expectedInventory = inventory();
  for (const [index, row] of rows.entries()) {
    const { path, before, after } = row;
    assert(
      !seen.has(path) && (before === null || digest(before)) && (after === null || digest(after)),
      'invalid journal entry: ' + path
    );
    seen.add(path);
    const dest = destination(path);
    assert.equal(read(join(work, 'before-' + index))?.digest ?? null, before, 'backup damaged: ' + path);
    const live = read(dest)?.digest ?? null;
    assert(live === before || live === after, 'unexpected live file, keeping pending marker: ' + path);
    const generated = /^xs\/xda\/gen\/(aarch64|x86|arm|riscv)\/([^/]+\.xs)$/.exec(path);
    if (generated) {
      const [, target, name] = generated;
      const files = expectedInventory[target].filter((file) => file !== name);
      if (before !== null) files.push(name);
      expectedInventory[target] = files.sort();
    }
  }
  assert.deepEqual(
    expectedInventory,
    beforeInventory,
    'unexpected generated module inventory, keeping pending marker'
  );

  for (const [index, { path, before }] of rows.entries()) {
    if (process.env.XDA_PUBLISH_TEST === '1' && Number(process.env.XDA_PUBLISH_FAIL_RESTORE) === index + 1)
      throw new Error('restore failed at ' + path + '; journal kept at ' + work);
    const dest = destination(path);
    const temp = temporary(dest, work);
    if (info(temp)) unlinkSync(temp);
    const backup = read(join(work, 'before-' + index));
    if (backup) {
      assert.equal(backup.digest, before, 'backup changed during recovery: ' + path);
      replace(dest, backup.data, backup.mode, temp);
    } else {
      assert.equal(before, null, 'backup vanished during recovery: ' + path);
      if (info(dest)) unlinkSync(dest);
      sync(dirname(dest));
    }
    fault('restore-' + (index + 1));
  }
  for (const { path, before } of rows)
    assert.equal(read(destination(path))?.digest ?? null, before, 'recovery verification failed: ' + path);
  assert.deepEqual(inventory(), beforeInventory, 'restored module inventory differs');
  clearPending();
  console.log('Recovered previous publication from ' + work);
  return true;
}

function publish(stageArg, approvalArg) {
  const stage = realpathSync(resolve(stageArg));
  const build = resolve(process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda'));
  // Resolve existing ancestors before creating any generated directory.
  let ancestor = build;
  while (!existsSync(ancestor)) ancestor = dirname(ancestor);
  const buildPath = join(realpathSync(ancestor), build.slice(ancestor.length));
  external(buildPath);
  const generated = join(buildPath, 'generated');
  if (existsSync(generated)) external(realpathSync(generated));
  mkdirDurable(generated);
  const work = mkdtempSync(join(realpathSync(generated), 'joint-publication.'));
  sync(dirname(work));
  console.log(work);

  const approval = join(work, 'APPROVAL.json');
  writeFileSync(approval, readFileSync(approvalArg));
  verify(stage, approval, 'before');
  const rows = JSON.parse(readFileSync(approval)).files;
  const beforeInventory = inventory();

  let backups = 0;
  for (const [index, { path, before, after }] of rows.entries()) {
    assert(
      before === after || !controlFiles.has(path),
      'publication control file must remain stable: ' + path
    );
    const dest = destination(path);
    // Probe destination directory sync before exposing the pending marker.
    sync(dirname(dest));
    const predecessor = read(dest);
    assert.equal(predecessor?.digest ?? null, before, 'published predecessor changed: ' + path);
    if (predecessor) {
      ++backups;
      if (process.env.XDA_PUBLISH_TEST === '1' && Number(process.env.XDA_PUBLISH_FAIL_BACKUP) === backups)
        throw new Error('backup failed at ' + path);
      replace(join(work, 'before-' + index), predecessor.data, predecessor.mode, join(work, '.copy'));
    }
    if (after !== null && before !== after) {
      const replacement = read(join(stage, path));
      assert.equal(replacement?.digest, after, 'staged replacement changed: ' + path);
      replace(
        join(work, 'after-' + index),
        replacement.data,
        predecessor?.mode ?? replacement.mode,
        join(work, '.copy')
      );
    }
  }
  const journal = JSON.stringify({ schema: 1, repository: repo, beforeInventory, rows });
  replace(join(work, 'journal.json'), journal, 0o600, join(work, '.copy'));
  sync(repo);
  fault('before-pending');
  replace(pending, JSON.stringify({ work, journalHash: sha(journal) }), 0o600, pending + '.new');
  fault('prepared');

  let step = 0;
  for (const [index, { path, before, after }] of rows.entries()) {
    if (before === after) continue;
    const dest = destination(path);
    ++step;
    if (process.env.XDA_PUBLISH_TEST === '1' && Number(process.env.XDA_PUBLISH_FAIL_COPY_AT) === step)
      throw new Error('copy failed at ' + path);
    if (after === null) {
      unlinkSync(dest);
      sync(dirname(dest));
    } else {
      const replacement = read(join(work, 'after-' + index));
      assert.equal(replacement?.digest, after, 'prepared replacement damaged: ' + path);
      replace(dest, replacement.data, replacement.mode, temporary(dest, work), 'apply-' + step);
    }
    fault('apply-' + step);
  }

  verify(stage, approval, 'after');
  fault('before-commit');
  clearPending();
  fault('committed');
}

try {
  assert(!info(join(control, 'publish.lock')), 'legacy publication lock exists; inspect before proceeding');
  if (action === '--recover') {
    if (!recover()) console.log('No pending joint publication');
  } else {
    assert(!info(pending), 'publication recovery required: run tools/publish_joint.sh --recover');
    try {
      publish(action, args[0]);
    } catch (error) {
      if (info(pending)) recover();
      throw error;
    }
  }
} catch (error) {
  console.error('publish: ' + error.message);
  process.exitCode = 1;
}
