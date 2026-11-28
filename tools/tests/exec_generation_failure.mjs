// Exercise execution publication failures at distinct stages.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';

const root = path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
assert(path.resolve(build) !== root && !path.resolve(build).startsWith(root + path.sep));
const backend = process.env.TBLGEN || path.join(build, 'build-tblgen/llvm-tblgen');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
fs.mkdirSync(path.join(build, 'tests'), {recursive: true});
const dir = fs.mkdtempSync(path.join(build, 'tests/exec-failure-'));
const targets = {x86: 2, arm: 3, riscv: 4};
const modules = ['decode.xs', 'native.xs', 'features.xs', 'coverage.json'];

function latestPack(arch) {
  const generated = path.join(build, 'generated');
  const candidates = fs.readdirSync(generated).flatMap(name => {
    if (name.startsWith('exec-' + arch + '.')) return [path.join(generated, name)];
    if (name.startsWith('features.')) return [path.join(generated, name, 'exec-' + arch)];
    return [];
  }).filter(stage => fs.existsSync(path.join(stage, 'manifest.txt')))
    .sort((a, b) => fs.statSync(path.join(b, 'manifest.txt')).mtimeMs - fs.statSync(path.join(a, 'manifest.txt')).mtimeMs);
  for (const stage of candidates) {
    const file = path.join(stage, 'target.pack');
    const pack = fs.readFileSync(file);
    if (pack.length >= 48 && pack.subarray(0, 8).toString() === 'XDAEXEC2' &&
        pack.readUInt32LE(8) === 2 && pack.readUInt32LE(12) === 1 &&
        pack.readUInt32LE(16) === targets[arch] && pack.readUInt32LE(24) === 8) return file;
  }
  assert.fail('generate the current execution pack for ' + arch);
}

const fake = path.join(dir, 'tblgen');
fs.writeFileSync(fake, `#!/bin/sh
if [ "$XDA_TEST_CASE:$1" = atomic-invalid-pack:-gen-xda-exec-pack ]; then
  case "$*" in
    */ARM/ARM.td*) XDA_TEST_CASE=invalid-pack;;
  esac
fi
case "$XDA_TEST_CASE:$1" in
  backend-exit:*) echo 'injected backend exit' >&2; exit 1;;
  stale-features:-gen-xda-features-xs|invalid-pack:-gen-xda-exec-pack|wrong-target:-gen-xda-exec-pack) ;;
  *) exec "$XDA_REAL_TBLGEN" "$@";;
esac
while [ "$#" -gt 0 ]; do
  if [ "$1" = -o ]; then
    shift
    case "$XDA_TEST_CASE" in
      stale-features) printf stale > "$1";;
      invalid-pack) printf invalid > "$1";;
      wrong-target) cp "$XDA_TEST_PACK" "$1";;
    esac
    exit $?
  fi
  shift
done
exit 1
`, {mode: 0o700});
const validator = path.join(dir, 'xs');
fs.writeFileSync(validator, `#!/bin/sh
case "$1" in
  */validate_exec.xs) echo 'execution pack validator invoked' >&2;;
esac
exec "$XDA_REAL_XS" "$@"
`, {mode: 0o700});

let checks = 0;
for (const arch of Object.keys(targets)) {
  const dest = path.join(root, 'xs/xda/gen', arch);
  const before = modules.map(f => fs.readFileSync(path.join(dest, f)));
  const wrong = arch === 'arm' ? 'x86' : 'arm';
  const wrongPack = latestPack(wrong);
  for (const [name, expected, validates] of [
    ['backend-exit', /injected backend exit/, false],
    ['stale-features', /Feature modules are stale/, false],
    ['invalid-pack', /assert/i, true],
    ['wrong-target', new RegExp('Unexpected execution pack target for ' + arch + ': validated execution pack: ' + wrong), true],
  ]) {
    const r = spawnSync('sh', [path.join(root, 'tools/gen_exec.sh'), arch, '--install'], {
      encoding: 'utf8',
      env: {...process.env, TBLGEN: fake, XS_BIN: validator, XDA_REAL_TBLGEN: backend,
        XDA_REAL_XS: xs, XDA_TEST_CASE: name, XDA_TEST_PACK: wrongPack},
      timeout: 60000,
    });
    fs.writeFileSync(path.join(dir, `${arch}-${name}.log`), `${r.stdout || ''}\n${r.stderr || ''}`);
    assert(!r.error, `${arch}/${name}: ${r.error}`);
    assert.notEqual(r.status, 0, `${arch}/${name}: unexpected success`);
    assert.match(r.stderr, expected, `${arch}/${name}: wrong failure path`);
    assert.equal(r.stderr.includes('execution pack validator invoked'), validates);
    for (const [i, f] of modules.entries()) {
      assert.deepEqual(fs.readFileSync(path.join(dest, f)), before[i], `${arch}/${name}: changed ${f}`);
    }
    checks++;
  }
}
const published = [
  ...['aarch64', ...Object.keys(targets)].map(arch => path.join(root, 'xs/xda/gen', arch, 'features.xs')),
  ...Object.keys(targets).flatMap(arch => modules.filter(file => file !== 'features.xs').map(file => path.join(root, 'xs/xda/gen', arch, file))),
];
const snapshot = published.map(file => fs.readFileSync(file));
const batch = spawnSync('sh', [path.join(root, 'tools/gen_features.sh'), '--install'], {
  encoding: 'utf8', timeout: 600000,
  env: {...process.env, TBLGEN: fake, XS_BIN: validator, XDA_REAL_TBLGEN: backend,
    XDA_REAL_XS: xs, XDA_TEST_CASE: 'atomic-invalid-pack'},
});
fs.writeFileSync(path.join(dir, 'atomic-invalid-pack.log'), `${batch.stdout || ''}\n${batch.stderr || ''}`);
assert(!batch.error, String(batch.error));
assert.notEqual(batch.status, 0, 'invalid final target published a combined snapshot');
assert.match(batch.stdout, /validated execution pack: x86/);
assert.match(batch.stdout, /validated execution pack: riscv/);
assert.match(batch.stderr, /assertion failed with code 6\b/);
assert(!batch.stderr.includes('Feature modules are stale'));
for (const [i, file] of published.entries()) assert.deepEqual(fs.readFileSync(file), snapshot[i], file);
checks++;
console.log(`execution publication failure: ${checks} paths preserve all existing modules`);
