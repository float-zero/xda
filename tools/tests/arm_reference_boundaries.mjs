// LLVM 17 reference distinctions for ARM records with shared or profile-specific spellings.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { acceptanceFingerprint, readAcceptanceManifest } from '../acceptance_gate.mjs';

const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const root = fs.realpathSync(process.env.XDA_SOURCE_ROOT || path.resolve(import.meta.dirname, '../..'));
const output = fs.mkdtempSync(path.join(build, 'tests/arm-reference-boundaries-'));
const digest = (file) => createHash('sha256').update(fs.readFileSync(file)).digest('hex');
const manifestPath = path.join(root, 'SHA256SUMS');
const fingerprint = fs.existsSync(manifestPath)
  ? acceptanceFingerprint(root, readAcceptanceManifest(root))
  : null;
if (fingerprint) assert(fs.readFileSync(path.join(root, 'TOOLS.sha256'), 'utf8').includes(digest(xs)));
const normalize = (text) =>
  text
    .trim()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ');
function invoke(tool, args, input) {
  const r = spawnSync(tool, args, { input, encoding: 'utf8', timeout: 600000 });
  assert.ifError(r.error);
  return r;
}
assert.match(invoke(mc, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
const reports = [];
function reference(triple, text, { feature, decode, rejected } = {}) {
  const args = ['-triple=' + triple, '-show-inst', '-show-encoding'];
  if (feature) args.push('-mattr=+' + feature);
  if (decode) args.push('-disassemble');
  const input = decode
    ? text
        .match(/../g)
        .map((b) => '0x' + b)
        .join(' ')
    : text;
  const r = invoke(mc, args, input + '\n');
  reports.push({ triple, input, args, stdout: r.stdout, stderr: r.stderr, status: r.status });
  if (rejected) {
    assert.notEqual(r.status, 0, text);
    assert.match(r.stderr, /error:/);
    assert(!r.stdout.includes('encoding:'));
    return r.stderr;
  }
  assert.equal(r.status, 0, r.stderr);
  assert.equal(r.stderr.trim(), '', text);
  const record = r.stdout.match(/<MCInst #(\d+) (\w+)/);
  assert(record, r.stdout);
  const printed = r.stdout
    .split('\n')
    .map((line) => line.trim())
    .find((line) => line && !line.startsWith('.'))
    ?.split(/\s+@/)[0];
  return {
    id: Number(record[1]),
    name: record[2],
    printed,
    hex: [...r.stdout.matchAll(/0x([\da-f]{2})(?=[,\]])/gi)].map((m) => m[1]).join(''),
  };
}
const generic = 'armv7-none-eabi';
const thumb = 'thumbv7-none-eabi';
const source = 'mov r0, r1';
const mov = reference(generic, source);
assert.equal(mov.name, 'MOVr_TC');
assert.equal(mov.hex, '0100a0e1');
const cases = [];
function probe(profile, feature, mode, text, raw, expect, evidence) {
  cases.push({ profile, feature, mode, text, raw, expect, evidence });
}
for (let rn = 0; rn < 16; rn++) {
  const raw = '0100' + (160 + rn).toString(16) + 'e1';
  const record = reference(generic, raw, { decode: true });
  assert.equal(record.name, rn ? 'MOVr_TC' : 'MOVr');
  probe('armv7-a', '', 'a32', source, raw, { hex: mov.hex, decodeID: record.id });
}
let compilerRejection;
for (const triple of [thumb, 'thumbv7-pc-windows-msvc']) {
  assert.equal(reference(triple, 'f9de', { decode: true }).name, 't__brkdiv0');
  const rejection = reference(triple, '__brkdiv0', { rejected: true });
  if (triple === thumb) compilerRejection = rejection;
  assert.equal(reference(triple, 'udf #249').hex, 'f9de');
}
const reserved = reference(thumb, 'f9de', { decode: true });
probe(
  'armv7-a',
  '',
  'thumb',
  '__brkdiv0',
  'f9de',
  { status: '1', hex: '', decodeID: reserved.id, text: reserved.printed },
  { sourceUid: reserved.id, rejection: compilerRejection }
);
probe('armv7-a', '', 'thumb', 'udf #249', 'f9de', {
  hex: 'f9de',
  decodeID: reserved.id,
  text: reserved.printed,
});
const trap = reference(generic, 'trap');
const nacl = reference('armv7-unknown-nacl', 'trap');
assert.equal(nacl.name, 'TRAPNaCl');
assert.notEqual(trap.hex, nacl.hex);
const udf = reference(generic, nacl.hex, { decode: true });
assert.equal(udf.name, 'UDF');
probe('armv7-a', '', 'a32', 'trap', nacl.hex, { hex: trap.hex, decodeID: udf.id });
for (const text of ['aut r12, lr, sp', 'bti', 'pac r12, lr, sp', 'pacbti r12, lr, sp']) {
  const profile = 'armv8.1-m.main';
  const triple = 'thumbv8.1m.main-none-eabi';
  const record = reference(triple, text, { feature: 'pacbti' });
  reference(thumb, text, { rejected: true });
  probe(profile, 'pacbti', 'thumb', text, record.hex, { hex: record.hex, decodeID: record.id });
}
const wideProfile = 'armv8.9-a';
const wideTriple = 'armv8.9a-none-eabi';
for (const [mnemonic, raw] of [
  ['stmda', '030069e8'],
  ['stmdb', '030069e9'],
  ['stm', '0300e9e8'],
  ['stmib', '0300e9e9'],
]) {
  const text = mnemonic + ' r9!, {r0, r1} ^';
  const rejection = reference(wideTriple, text, { rejected: true });
  assert.match(rejection, /system STM cannot have writeback register/i);
  const decoded = reference(wideTriple, raw, { decode: true });
  probe(
    wideProfile,
    '',
    'a32',
    text,
    raw,
    { status: '4', hex: '', decodeID: decoded.id, text: decoded.printed },
    { sourceUid: decoded.id, rejection }
  );
}
for (const delta of [0, 1, 8, 127, 255, 1020, -1, -8, -127, -255, -1020]) {
  const sourceText = 'adr r2, #' + delta;
  const sourceForm = reference(generic, sourceText);
  const decoded = reference(generic, sourceForm.hex, { decode: true });
  assert.notEqual(decoded.id, sourceForm.id);
  const address = 4096;
  probe(
    'armv7-a',
    '',
    'a32',
    'adr r2, ' + (address + 8 + delta),
    sourceForm.hex,
    { hex: sourceForm.hex, decodeID: decoded.id, text: decoded.printed },
    { sourceUid: sourceForm.id, sourceText, address }
  );
}
const input =
  cases
    .map((c) => [c.profile, c.feature, c.mode, c.text, c.raw, c.evidence?.address ?? 0, ''].join('\t'))
    .join('\n') + '\n';
fs.writeFileSync(path.join(output, 'llvm.json'), JSON.stringify(reports, null, 2));
const r = invoke(xs, [path.join(root, 'xs/tools/arm_numeric_stage_probe.xs')], input);
assert.equal(r.status, 0, r.stderr);
const rows = r.stdout.trimEnd().split('\n');
assert.equal(rows.length, cases.length);
fs.writeFileSync(
  path.join(output, 'results.json'),
  JSON.stringify(
    cases.map((c, i) => ({ ...c, actual: rows[i] })),
    null,
    2
  )
);
const comparisons = [];
for (const [i, c] of cases.entries()) {
  const [status, hex, matched, decoded, consumed, id, truncated, text] = rows[i].split('|');
  assert.deepEqual(
    [status, hex, decoded, Number(consumed), Number(id), truncated],
    [c.expect.status ?? '0', c.expect.hex, '0', c.raw.length / 2, c.expect.decodeID, '1'],
    c.text + ' ' + output
  );
  if (c.expect.text) assert.equal(normalize(text), normalize(c.expect.text), c.text);
  if (!c.evidence) continue;
  const { sourceUid, sourceText, rejection, address } = c.evidence;
  const decode = {
    expected: { status: 0, id: c.expect.decodeID, consumed: c.raw.length / 2 },
    actual: { status: Number(decoded), id: Number(id), consumed: Number(consumed) },
  };
  const print = { expected: normalize(c.expect.text), actual: normalize(text) };
  let assemble;
  if (rejection) {
    assemble = {
      method: 'llvm-arm-numeric-rejection',
      source: c.text,
      llvmDiagnostic: rejection,
      expected: { status: Number(c.expect.status), used: 0, bytes: '' },
      actual: { status: Number(status), used: hex.length / 2, bytes: hex },
    };
  } else {
    assert.equal(Number(matched), sourceUid, c.text);
    Object.assign(decode, { method: 'llvm-arm-canonical-address', sourceUid });
    assemble = { expected: c.expect.hex, actual: hex };
  }
  comparisons.push({
    key: 'instruction:' + sourceUid,
    input: c.raw,
    assembly: c.text,
    profile: c.profile,
    address,
    referenceAssembly: sourceText,
    checks: { decode, print, assemble },
  });
}
if (fingerprint) assert.equal(acceptanceFingerprint(root, readAcceptanceManifest(root)), fingerprint);
fs.writeFileSync(
  path.join(output, 'numeric-comparisons.json'),
  JSON.stringify(
    {
      schema: 1,
      arch: 'arm',
      fingerprint,
      oracle: { tool: 'llvm-mc', version: '17.0.6', binary: digest(mc) },
      cases: comparisons,
    },
    null,
    2
  ) + '\n'
);
console.log(cases.length + ' ARM reference boundary cases passed in ' + output);
