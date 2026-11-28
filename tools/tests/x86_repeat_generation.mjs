import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import {
  copyFileSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  statSync,
  writeFileSync,
} from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const [llvm, tblgen] = process.argv.slice(2);
assert(llvm && tblgen, 'usage: node tools/tests/x86_repeat_generation.mjs <llvm-source> <tblgen>');
const root = fileURLToPath(new URL('../..', import.meta.url));
const build = join(process.env.XS_OHOS_BUILD ?? join(homedir(), 'projs/xda'), 'generated');
mkdirSync(build, { recursive: true });
const stage = mkdtempSync(join(build, 'x86-repeat-generation.'));
const original = join(llvm, 'lib/Target/X86');
const policy = join(root, 'patch/llvm-17.0.6/td-overlays/X86Xda.td');
const canonical = readFileSync(policy, 'utf8');
const resolver = join(root, 'tools/x86_td_input.sh');

function run(tool, args) {
  const result = spawnSync(tool, args, { encoding: 'utf8', timeout: 180000 });
  assert(!result.error, String(result.error));
  return result;
}

const pinned = run('sh', [resolver, llvm, root]);
assert.equal(pinned.status, 0, pinned.stderr);
assert.equal(resolve(pinned.stdout.trim()), policy);
const driftRoot = join(stage, 'drift');
const drift = join(driftRoot, 'lib/Target/X86/X86InstrSystem.td');
mkdirSync(join(driftRoot, 'lib/Target/X86'), { recursive: true });
copyFileSync(join(original, 'X86InstrSystem.td'), drift);
writeFileSync(drift, '\n// fingerprint mutation for the rejection test\n', { flag: 'a' });
const wrongHash = run('sh', [resolver, driftRoot, root]);
assert.notEqual(wrongHash.status, 0);
assert.equal(wrongHash.stdout, '');
assert.match(wrongHash.stderr, /source fingerprint mismatch/);

const changedControl = join(driftRoot, 'lib/Target/X86/X86InstrControl.td');
copyFileSync(join(original, 'X86InstrSystem.td'), drift);
copyFileSync(join(original, 'X86InstrControl.td'), changedControl);
writeFileSync(changedControl, '\n// control source mutation\n', { flag: 'a' });
const wrongControl = run('sh', [resolver, driftRoot, root]);
assert.notEqual(wrongControl.status, 0);
assert.equal(wrongControl.stdout, '');
assert.match(wrongControl.stderr, /control-transfer TableGen source fingerprint mismatch/);

const definitions = [
  ['missing', null, /use the pinned X86Xda.td input/],
  ['bounds-empty', canonical.replace(/^def XdaIntelBndPrefix.*$/m, ''), /invalid Intel bounds prefix policy/],
  [
    'bounds-wrong-symbol',
    canonical.replace('XdaPolicySymbol = "BND_PREFIX"', 'XdaPolicySymbol = "MPX"'),
    /invalid Intel bounds prefix policy/,
  ],
  [
    'bounds-duplicate',
    canonical + '\ndef XdaExtraBndPrefix : XdaBoundsPrefixPolicy;\n',
    /invalid Intel bounds prefix policy/,
  ],
  ['empty', canonical.replace(/^def XdaPadLockRandomRepeat.*$/m, ''), /expected one pinned/],
  [
    'wrong',
    canonical.replace('XdaOptionalF3<XSTORE>', 'XdaOptionalF3<XCRYPTECB>'),
    /disagrees with the LLVM record/,
  ],
  ['duplicate', canonical + '\ndef XdaDuplicate : XdaOptionalF3<XSTORE>;\n', /duplicate repeat annotation/],
];
for (const [name, content, reason] of definitions) {
  const source = content === null ? join(original, 'X86.td') : join(stage, name + '.td');
  if (content !== null) {
    assert.notEqual(content, canonical);
    writeFileSync(source, content);
  }
  const pack = join(stage, name + '.pack');
  const failure = run(tblgen, [
    '-I',
    join(llvm, 'include'),
    '-I',
    original,
    source,
    '-gen-xda-x86-exec-pack',
    '-o',
    pack,
  ]);
  writeFileSync(join(stage, name + '.stderr'), failure.stderr);
  assert.notEqual(failure.status, 0, name);
  assert.match(failure.stderr, reason, name);
  assert(!existsSync(pack) || statSync(pack).size === 0, name);
}
console.log(definitions.length + 2 + ' X86 prefix-generation rejections passed in ' + stage);
