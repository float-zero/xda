// Validate a reviewed four-target release before and after publication.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { lstatSync, readdirSync, readFileSync, realpathSync } from 'node:fs';
import { dirname, join, sep } from 'node:path';

const [stageArg, repoArg, approvalFile, phase] = process.argv.slice(2);
assert(
  stageArg && repoArg && approvalFile && ['before', 'after'].includes(phase),
  'usage: verify_joint_release.mjs STAGE REPO APPROVAL before|after'
);
const stage = realpathSync(stageArg);
const repo = realpathSync(repoArg);
assert(stage !== repo && !stage.startsWith(repo + sep), 'release stage must be external to the repository');
const approval = JSON.parse(readFileSync(approvalFile, 'utf8'));
const sha = (file) => createHash('sha256').update(readFileSync(file)).digest('hex');
const digest = (value) => typeof value === 'string' && /^[0-9a-f]{64}$/.test(value);

assert.equal(approval.schema, 1, 'unsupported approval schema');
const scope = approval.scope ?? 'maintenance';
assert(['maintenance', 'full-isa'].includes(scope), 'unknown release acceptance scope');
assert(digest(approval.stageManifest), 'missing reviewed stage manifest digest');
assert.equal(sha(join(stage, 'SHA256SUMS')), approval.stageManifest, 'stage manifest changed');
const manifest = new Map();
for (const line of readFileSync(join(stage, 'SHA256SUMS'), 'utf8').trim().split('\n')) {
  const entry = /^([0-9a-f]{64})  (.+)$/.exec(line);
  assert(entry && !manifest.has(entry[2]), 'invalid or duplicate stage manifest entry: ' + line);
  manifest.set(entry[2], entry[1]);
}
for (const file of ['STATUS', 'MODULES.tsv', 'RETIRED_MODULES.tsv', 'TOOLS.sha256']) {
  assert.equal(sha(join(stage, file)), manifest.get(file), 'stage metadata changed: ' + file);
}
const status = new Set(readFileSync(join(stage, 'STATUS'), 'utf8').trim().split('\n'));
assert(
  status.has('fixed-public-adapters=validated') &&
    status.has('publication=approved') &&
    status.has('public-context-smoke=passed'),
  'stage is still private or incomplete'
);
assert(
  !status.has('full-isa=validated') || scope === 'full-isa',
  'full ISA claim requires full-isa approval scope'
);

function fileAt(base, path) {
  assert(
    typeof path === 'string' &&
      /^(?:xs|patch|tools|tables|tests)\//.test(path) &&
      path.split('/').every((part) => /^[A-Za-z0-9_][A-Za-z0-9_.-]*$/.test(part)),
    'invalid release path: ' + path
  );
  const file = join(base, path);
  const directory = dirname(file);
  assert.equal(realpathSync(directory), directory, 'symlink or missing directory: ' + directory);
  let info;
  try {
    info = lstatSync(file);
  } catch (error) {
    if (error.code === 'ENOENT') return null;
    throw error;
  }
  assert(info.isFile(), 'expected regular file: ' + file);
  return sha(file);
}

const files = new Map();
assert(Array.isArray(approval.files), 'missing reviewed file list');
for (const entry of approval.files) {
  const { path, before, after } = entry;
  assert(!files.has(path), 'duplicate release path: ' + path);
  assert(before === null || digest(before), 'invalid predecessor digest: ' + path);
  assert(after === null || digest(after), 'invalid replacement digest: ' + path);
  assert(before !== null || after !== null, 'empty release operation: ' + path);
  const installed = fileAt(repo, path);
  assert.equal(
    installed,
    phase === 'before' ? before : after,
    (phase === 'before' ? 'published predecessor changed: ' : 'installed file differs: ') + path
  );
  if (after !== null) {
    assert.equal(manifest.get(path), after, 'approval disagrees with stage inventory: ' + path);
    assert.equal(fileAt(stage, path), after, 'staged replacement changed: ' + path);
  }
  files.set(path, entry);
}

const fixed = ['features', 'fixed_catalog', 'fixed_native', 'fixed_matcher', 'fixed_writer', 'fixed_encoder'];
const requiredTargets = {
  aarch64: ['features', 'names', 'regs', 'dis', 'matcher', 'emit', 'writer', 'helpers'],
  x86: ['features', 'predicates', 'selector', 'operands', 'writer', 'encoder', 'match_rules'],
  arm: fixed,
  riscv: [...fixed, 'fixed_pseudo', 'fixed_compression'],
};
const listedModules = new Set();
for (const line of readFileSync(join(stage, 'MODULES.tsv'), 'utf8').trim().split('\n')) {
  const [target, module, excess] = line.split('\t');
  assert(
    Object.hasOwn(requiredTargets, target) && /^[a-z][a-z0-9_]*\.xs$/.test(module) && excess === undefined,
    'invalid module inventory entry: ' + line
  );
  const path = 'xs/xda/gen/' + target + '/' + module;
  assert(!listedModules.has(path), 'duplicate generated module: ' + path);
  assert(files.has(path) && files.get(path).after !== null, 'approval omits a generated module: ' + path);
  listedModules.add(path);
}
for (const [target, modules] of Object.entries(requiredTargets))
  for (const module of modules) {
    const path = 'xs/xda/gen/' + target + '/' + module + '.xs';
    assert(listedModules.has(path), 'missing required generated module: ' + path);
  }
const retiredModules = new Set();
for (const path of readFileSync(join(stage, 'RETIRED_MODULES.tsv'), 'utf8')
  .trim()
  .split('\n')
  .filter(Boolean)) {
  assert(
    /^xs\/xda\/gen\/(aarch64|x86|arm|riscv)\/[a-z][a-z0-9_]*\.xs$/.test(path) &&
      !retiredModules.has(path) &&
      !listedModules.has(path),
    'invalid retired module: ' + path
  );
  assert(
    files.get(path)?.after === null && fileAt(stage, path) === null,
    'approval omits a generated module retirement: ' + path
  );
  retiredModules.add(path);
}
for (const target of Object.keys(requiredTargets)) {
  const directory = 'xs/xda/gen/' + target;
  for (const module of readdirSync(join(repo, directory)).filter((name) => name.endsWith('.xs'))) {
    const path = directory + '/' + module;
    assert(
      listedModules.has(path) || (phase === 'before' && retiredModules.has(path)),
      'unaccounted published generated module: ' + path
    );
  }
}
if (scope === 'full-isa') {
  const { acceptanceRuntimePaths, requireFullAcceptance } = await import('./acceptance_gate.mjs');
  requireFullAcceptance(stage, manifest);
  const runtime = new Set(acceptanceRuntimePaths(manifest));
  for (const path of runtime) {
    const planned = files.get(path);
    const installed = phase === 'before' && planned ? planned.after : fileAt(repo, path);
    assert.equal(installed, manifest.get(path), 'publication differs from oracle runtime graph: ' + path);
  }
  function checkRuntime(dir) {
    for (const entry of readdirSync(join(repo, dir), { withFileTypes: true })) {
      const path = dir + '/' + entry.name;
      if (entry.isDirectory()) checkRuntime(path);
      else if (entry.name.endsWith('.xs')) {
        const retiring = phase === 'before' && files.get(path)?.after === null;
        assert(runtime.has(path) || retiring, 'installed source missing from oracle runtime graph: ' + path);
      }
    }
  }
  checkRuntime('xs/xda');
}
if (phase === 'before')
  for (const [path, row] of files) {
    if (row.before !== row.after)
      process.stdout.write((row.after === null ? 'remove' : 'replace') + '\t' + path + '\n');
  }
