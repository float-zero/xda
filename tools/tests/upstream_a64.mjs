// Upstream golden validation. Downloads/cache/reports stay outside the repository.
// No upstream Python is executed and no runtime instruction tables are synthesized.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
import { fileURLToPath } from 'node:url';
import { spawn, spawnSync } from 'node:child_process';
import { physicalA64Attributes } from './a64_oracle_features.mjs';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const args = new Set(process.argv.slice(2));
for (const arg of args)
  assert(
    ['--offline', '--report-only', '--basic', '--keystone', '--decode-only', '--llvm17'].includes(arg),
    `unknown option: ${arg}`
  );
assert(!(args.has('--basic') && args.has('--keystone')), 'choose one subset');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const cache = path.join(build, 'upstream-tests');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
assert(
  !path.resolve(build).startsWith(root + path.sep) && path.resolve(build) !== root,
  'build/cache must be outside repository'
);
fs.mkdirSync(cache, { recursive: true });
const manifest = JSON.parse(fs.readFileSync(path.join(root, 'tests/upstream/sources.json'), 'utf8'));
const sha = (b) => crypto.createHash('sha256').update(b).digest('hex');
function command(bin, argv) {
  const r = spawnSync(bin, argv, { encoding: 'utf8', maxBuffer: 4 * 1024 * 1024 });
  assert(!r.error && r.status === 0, `${bin} failed: ${r.stderr || r.error}`);
  return r.stdout;
}
function prepare(spec) {
  const archive = path.join(cache, spec.name + '.tar.gz');
  if (!fs.existsSync(archive)) {
    assert(!args.has('--offline'), `offline cache missing: ${spec.name}`);
    const tmp = archive + '.partial';
    try {
      command('curl', ['-fLsS', '--connect-timeout', '15', '--max-time', '120', '-o', tmp, spec.url]);
      assert.equal(sha(fs.readFileSync(tmp)), spec.archiveSha256, 'archive integrity');
      fs.renameSync(tmp, archive);
    } finally {
      fs.rmSync(tmp, { force: true });
    }
  }
  assert.equal(sha(fs.readFileSync(archive)), spec.archiveSha256, `${spec.name} archive integrity`);
  const dir = path.join(cache, spec.name);
  fs.mkdirSync(dir, { recursive: true });
  const need = Object.keys(spec.files).some((p) => !fs.existsSync(path.join(dir, p)));
  if (need)
    command('tar', [
      'xzf',
      archive,
      '-C',
      dir,
      '--strip-components=1',
      ...spec.members.map((p) => `${spec.name}-${spec.version}/${p}`),
    ]);
  for (const [p, expected] of Object.entries(spec.files))
    assert.equal(sha(fs.readFileSync(path.join(dir, p))), expected, `${spec.name}/${p} integrity`);
  return dir;
}
const dirs = Object.fromEntries(manifest.sources.map((s) => [s.name, prepare(s)]));
const cases = [];
let disabled = 0;
function add(source, file, line, bytes, assembly, address = 0, branchAbsolute = false) {
  assert.equal(bytes.length, 4, 'A64 vector length');
  assert(!/[\r\n\t]/.test(assembly), 'single-line input');
  assert(
    bytes.every((x) => Number.isInteger(x) && x >= 0 && x < 256),
    'byte values'
  );
  const word = Buffer.from(bytes).readUInt32LE();
  const encoded = Buffer.from(bytes).toString('hex');
  const mode = 'AArch64-LE';
  const features = { profile: 'generic+v8a', all: true };
  cases.push({
    id: cases.length,
    source,
    sourceVersion: manifest.sources.find((spec) => spec.name === source).version,
    file,
    line,
    mode,
    features,
    address,
    assembly,
    word,
    bytes: encoded,
    expected: source === 'capstone' ? { bytes: encoded, text: assembly } : { bytes: encoded },
    addressModel: branchAbsolute ? 'absolute-target' : 'instruction-address',
  });
}
const capSpec = manifest.sources.find((s) => s.name === 'capstone');
for (const file of Object.keys(capSpec.files)
  .filter((p) => p.endsWith('.s.cs'))
  .sort()) {
  const lines = fs.readFileSync(path.join(dirs.capstone, file), 'utf8').split(/\r?\n/);
  assert.equal(lines[0].trim(), '# CS_ARCH_ARM64, 0, None', `unexpected mode: ${file}`);
  for (const [i, raw] of lines.entries()) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    if (line.startsWith('//')) {
      disabled++;
      continue;
    }
    const m = line.match(/^((?:0x[0-9a-fA-F]{2},?){4})\s*=\s*(.+)$/);
    assert(m, `${file}:${i + 1}: unsupported fixture syntax`);
    add(
      'capstone',
      file,
      i + 1,
      m[1]
        .split(',')
        .filter(Boolean)
        .map((x) => Number(x)),
      m[2]
    );
  }
}
assert.equal(cases.length, manifest.expected.capstoneCases);
assert.equal(disabled, manifest.expected.capstoneDisabledLines);
// Parse only the pinned ARM64 block; never eval/execute Python.
const branchFile = 'suite/regress/all_archs_branch_addr.py';
const branch = fs.readFileSync(path.join(dirs.keystone, branchFile), 'utf8');
const block = branch.match(/class TestARM64\([\s\S]*?(?=\nclass |\nif __name__)/)?.[0];
assert(block, 'missing ARM64 block');
for (const m of block.matchAll(
  /encoding, count = ks\.asm\(b"([^"\n]+)", (0x[0-9a-f]+)\)\s+self\.assertEqual\(encoding, \[([^\]]+)\]\)/g
)) {
  const line = branch.slice(0, branch.indexOf(block) + m.index).split('\n').length;
  add(
    'keystone',
    branchFile,
    line,
    m[3]
      .split(',')
      .filter((x) => x.trim())
      .map((x) => Number(x.trim())),
    m[1],
    Number(m[2]),
    true
  );
}
const allFile = 'suite/regress/test_all_archs.py';
const all = fs.readFileSync(path.join(dirs.keystone, allFile), 'utf8');
for (const m of all.matchAll(
  /self\.kstest\(KS_ARCH_ARM64, KS_MODE_LITTLE_ENDIAN, b"([^"\n]+)", \[([^\]]+)\]\)/g
))
  add(
    'keystone',
    allFile,
    all.slice(0, m.index).split('\n').length,
    m[2]
      .split(',')
      .filter((x) => x.trim())
      .map((x) => Number(x.trim())),
    m[1]
  );
assert.equal(cases.filter((x) => x.source === 'keystone').length, manifest.expected.keystoneCases);
const scope = args.has('--keystone') ? 'keystone' : args.has('--basic') ? 'basic' : 'full';
const selected =
  scope === 'keystone'
    ? cases.filter((c) => c.source === 'keystone')
    : scope === 'basic'
      ? cases.filter((c) => c.source === 'keystone' || c.file.endsWith('/basic-a64-instructions.s.cs'))
      : cases;
// Formatting-only equivalences. Never remove operands, brackets, signs or shifts.
function normalize(s) {
  return s
    .toLowerCase()
    .replace(/#(?=[+-]?(?:0x|\d))/g, '')
    .replace(/-?0x[0-9a-f]+\b/g, (s) =>
      s[0] === '-' ? (-BigInt(s.slice(1))).toString() : BigInt(s).toString()
    )
    .replace(/\s+/g, ' ')
    .replace(/\s*([,\[\]{}!])\s*/g, '$1')
    .trim();
}
assert.equal(normalize('ldr x0, [x1, #0x10]'), normalize('ldr\tx0,[x1,#16]'));
for (const s of ['ldr x0,[x1,#32]', 'ldr w0,[x1,#16]', 'ldr x0,[x1,#16', 'ldr x0,[x1,#-16]'])
  assert.notEqual(normalize(s), normalize('ldr x0,[x1,#16]'));
const reportDir = fs.mkdtempSync(path.join(cache, scope + '-'));
const input = selected
  .map((c) => `${c.id}\t${c.address.toString(16)}\t${c.word.toString(16)}\t${c.assembly}\n`)
  .join('');
fs.writeFileSync(path.join(reportDir, 'input.tsv'), input);
console.log(`Running ${selected.length} upstream vectors (${disabled} upstream-disabled lines excluded).`);
// A case heartbeat identifies the active vector. On a timeout/crash preserve results
// and resume after that exact vector in a fresh process, never silently skip it.
const byId = new Map(),
  runtimeFailures = new Map();
let lastProgress = 0;
async function batch(items) {
  return await new Promise((resolve, reject) => {
    const p = spawn(xs, [process.env.XDA_A64_ENTRY || path.join(root, 'xs/tests/upstream_a64.xs')], {
      cwd: root,
    });
    let pending = '',
      err = '',
      active = null,
      timedOut = false,
      finished = false,
      cursor = 0;
    let timer = setTimeout(expire, Number(process.env.XDA_COMPILE_TIMEOUT_MS || 1800000));
    function expire() {
      timedOut = true;
      p.kill('SIGKILL');
    }
    function reset() {
      clearTimeout(timer);
      timer = setTimeout(expire, 15000);
    }
    function fail(e) {
      if (finished) return;
      finished = true;
      clearTimeout(timer);
      p.kill('SIGKILL');
      reject(e);
    }
    p.on('error', fail);
    p.stdout.setEncoding('utf8');
    p.stderr.setEncoding('utf8');
    p.stdout.on('data', (chunk) => {
      fs.appendFileSync(path.join(reportDir, 'stdout.log'), chunk);
      pending += chunk;
      if (pending.length > 1024 * 1024) {
        fail(new Error('oversized XS record'));
        return;
      }
      let at;
      try {
        while ((at = pending.indexOf('\n')) >= 0) {
          const line = pending.slice(0, at);
          pending = pending.slice(at + 1);
          if (line.startsWith('#case\t')) {
            const id = Number(line.slice(6));
            assert.equal(id, items[cursor]?.id, 'out-of-order case heartbeat');
            assert(active === null || byId.has(active), 'duplicate/incomplete case heartbeat');
            active = id;
            reset();
            continue;
          }
          const fields = line.split('\t');
          assert.equal(fields.length, 9, 'malformed result');
          const id = Number(fields[0]);
          assert.equal(id, active, 'result does not match active vector');
          assert(!byId.has(id), 'duplicate result');
          byId.set(id, line);
          cursor++;
          reset();
          fs.appendFileSync(path.join(reportDir, 'actual.tsv'), line + '\n');
          if (byId.size - lastProgress >= 500) {
            console.log('  ' + byId.size + '/' + selected.length + ' rows');
            lastProgress = byId.size;
          }
        }
      } catch (e) {
        fail(e);
      }
    });
    p.stderr.on('data', (chunk) => {
      err += chunk;
      if (err.length > 4 * 1024 * 1024) fail(new Error('oversized XS stderr'));
    });
    p.on('close', (code, signal) => {
      clearTimeout(timer);
      fs.appendFileSync(path.join(reportDir, 'stderr.log'), err);
      if (finished) return;
      finished = true;
      if (code === 0) {
        try {
          assert.equal(pending, '', 'partial last row');
          assert(
            items.every((c) => byId.has(c.id)),
            'missing result'
          );
          resolve(null);
        } catch (e) {
          reject(e);
        }
      } else if (active !== null && !byId.has(active)) {
        resolve({ id: active, kind: timedOut ? 'runtime_timeout' : 'runtime_crash', code, signal });
      } else reject(new Error('XS failed outside an active vector; inspect local stderr.log'));
    });
    p.stdin.on('error', (e) => {
      if (e.code !== 'EPIPE') fail(e);
    });
    p.stdin.end(
      items
        .map(
          (c) => c.id + '\t' + c.address.toString(16) + '\t' + c.word.toString(16) + '\t' + c.assembly + '\n'
        )
        .join('')
    );
  });
}
let next = 0;
while (next < selected.length) {
  const failure = await batch(selected.slice(next));
  if (!failure) break;
  runtimeFailures.set(failure.id, failure);
  const index = selected.findIndex((c) => c.id === failure.id);
  assert(index >= next, 'invalid resume cursor');
  console.error(
    '  ' +
      failure.kind +
      ' in ' +
      selected[index].source +
      '/' +
      selected[index].file +
      ':' +
      selected[index].line +
      '; resuming after this case'
  );
  next = index + 1;
}
assert.equal(byId.size + runtimeFailures.size, selected.length, 'unaccounted vectors');
const counts = () => ({
  total: 0,
  decode_success: 0,
  decode_soft_fail: 0,
  decode_fail: 0,
  text_exact: 0,
  text_normalized: 0,
  text_mismatch: 0,
  asm_bytes_equal: 0,
  asm_parse_rejected: 0,
  asm_match_rejected: 0,
  asm_emit_rejected: 0,
  asm_bytes_different: 0,
  roundtrip_equal: 0,
  roundtrip_rejected: 0,
  roundtrip_different: 0,
  runtime_timeout: 0,
  runtime_crash: 0,
});
const groups = { capstone: counts(), keystone: counts() },
  files = {},
  results = [];
function count(g, key) {
  g[key]++;
}
for (const [i, c] of selected.entries()) {
  const failure = runtimeFailures.get(c.id);
  if (failure) {
    const fileKey = c.source + '/' + c.file;
    files[fileKey] ??= counts();
    for (const g of [groups[c.source], files[fileKey]]) {
      g.total++;
      g[failure.kind]++;
    }
    results.push({
      ...c,
      status: null,
      phase: null,
      diagnostic: null,
      actualText: null,
      assembled: null,
      roundtrip: null,
      roundtripPhase: null,
      flags: [failure.kind],
    });
    continue;
  }
  const p = byId.get(c.id).split('\t');
  assert.equal(p.length, 9, 'malformed XS output');
  assert.equal(p[0], String(c.id), 'out-of-order/duplicate result');
  for (const s of [...p.slice(1, 7), p[8]]) assert(/^\d+$/.test(s), 'invalid numeric result');
  const phase = Number(p[1]),
    diagnostic = Number(p[2]),
    assembled = BigInt(p[3]),
    status = Number(p[4]),
    rtPhase = Number(p[5]),
    rtWord = BigInt(p[6]);
  const text = p[7].replace(/\\([tnr\\])/g, (_, c) => ({ t: '\t', n: '\n', r: '\r', '\\': '\\' })[c]);
  const fileKey = c.source + '/' + c.file;
  files[fileKey] ??= counts();
  const gs = [groups[c.source], files[fileKey]];
  const flags = [];
  for (const g of gs) {
    g.total++;
    count(g, status === 2 ? 'decode_success' : status === 1 ? 'decode_soft_fail' : 'decode_fail');
  }
  if (status !== 2) flags.push('decode_' + (status === 1 ? 'soft_fail' : 'fail'));
  if (c.source === 'capstone') {
    const equal = normalize(text) === normalize(c.assembly);
    for (const g of gs) {
      if (text === c.assembly) g.text_exact++;
      count(g, equal ? 'text_normalized' : 'text_mismatch');
    }
    if (!equal) flags.push('text_mismatch');
  }
  const asmKey =
    phase === 0
      ? assembled === BigInt(c.word)
        ? 'asm_bytes_equal'
        : 'asm_bytes_different'
      : { 1: 'asm_parse_rejected', 2: 'asm_match_rejected', 3: 'asm_emit_rejected' }[phase];
  assert(asmKey, 'invalid assembly phase');
  for (const g of gs) count(g, asmKey);
  if (asmKey !== 'asm_bytes_equal') flags.push(asmKey);
  const rtKey =
    rtPhase !== 0
      ? 'roundtrip_rejected'
      : rtWord === BigInt(c.word)
        ? 'roundtrip_equal'
        : 'roundtrip_different';
  for (const g of gs) count(g, rtKey);
  if (rtKey !== 'roundtrip_equal') flags.push(rtKey);
  results.push({
    ...c,
    status,
    phase,
    diagnostic,
    decodedOpcode: status === 2 ? Number(p[8]) : null,
    actualText: text,
    assembled: assembled.toString(16),
    roundtrip: rtWord.toString(16),
    roundtripPhase: rtPhase,
    flags,
  });
}
function llvmReference() {
  const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
  const version = command(mc, ['--version']).match(/LLVM version [\d.]+/)?.[0];
  assert.equal(version, 'LLVM version 17.0.6');
  const physical = physicalA64Attributes(build);
  const run = (argv, input) => {
    const out = spawnSync(mc, argv, { input, encoding: 'utf8', maxBuffer: 16 * 1024 * 1024 });
    assert(!out.error && out.status === 0, out.stderr || String(out.error));
    return out;
  };
  const byteInput =
    selected
      .map((row) =>
        row.bytes
          .match(/../g)
          .map((value) => '0x' + value)
          .join(' ')
      )
      .join('\n') + '\n';
  const dis = run(['-triple=aarch64', '-mattr=' + physical.join(','), '--disassemble'], byteInput);
  fs.writeFileSync(path.join(reportDir, 'llvm17-disassembly.log'), dis.stdout);
  fs.writeFileSync(path.join(reportDir, 'llvm17-disassembly-errors.log'), dis.stderr);
  const diagnostic = new Map();
  for (const item of dis.stderr.matchAll(/^<stdin>:(\d+):\d+: warning: ([^\n]+)$/gm)) {
    assert(/invalid instruction encoding|potentially undefined instruction/.test(item[2]), item[2]);
    diagnostic.set(Number(item[1]) - 1, item[2].includes('invalid') ? 'invalid' : 'soft-fail');
  }
  const assembly = dis.stdout.trimEnd().split('\n').slice(1);
  let cursor = 0;
  const comparison = [];
  for (let i = 0; i < results.length; i++) {
    const row = results[i];
    const status = diagnostic.get(i) || 'ok';
    const text = status === 'invalid' ? null : (assembly[cursor++]?.trim() ?? null);
    assert(status === 'invalid' || text, row.file + ':' + row.line);
    const xdaStatus =
      row.status === 2 ? 'ok' : row.status === 1 ? 'soft-fail' : row.status === 0 ? 'invalid' : null;
    // llvm-mc annotates some immediates with a redundant optional comment.
    const annotation = text?.match(/\s+\/\/\s*=\s*([^\n]+)$/);
    let compareText = annotation ? text.slice(0, annotation.index) : text;
    if (compareText && row.addressModel === 'absolute-target') {
      const pcRelative = text.match(/^(\S+)\s+#([+-]?\d+)$/);
      assert(pcRelative, text);
      compareText = pcRelative[1] + ' #' + (BigInt(row.address) + BigInt(pcRelative[2])).toString();
    }
    const caseResult = {
      id: row.id,
      status,
      text,
      compareText,
      comment: annotation?.[1] ?? null,
      matchStatus: xdaStatus === status,
      matchText:
        compareText !== null && row.actualText !== null
          ? normalize(row.actualText) === normalize(compareText)
          : null,
    };
    if (row.source === 'keystone') {
      let input = row.assembly;
      if (row.addressModel === 'absolute-target') {
        // MC's numeric branch operand is a displacement. Keystone's API
        // supplies the absolute target together with the instruction address.
        const match = input.match(/^(\S+)\s+#(0x[0-9a-f]+)$/i);
        assert(match, input);
        input = match[1] + ' #' + (BigInt(match[2]) - BigInt(row.address)).toString();
      }
      const bytes = run(['-triple=aarch64', '-mattr=+v8a', '-show-encoding'], input + '\n');
      assert(!bytes.stderr, bytes.stderr);
      const encoded = bytes.stdout.match(/encoding: \[((?:0x[0-9a-f]{2},?\s*){4})\]/i);
      assert(encoded, input);
      caseResult.assembly = input;
      caseResult.bytes = encoded[1].replace(/0x|,|\s/g, '').toLowerCase();
      assert.equal(caseResult.bytes, row.expected.bytes, row.file + ':' + row.line);
    }
    comparison.push(caseResult);
    row.llvm17 = caseResult;
  }
  assert.equal(cursor, assembly.length);
  fs.writeFileSync(path.join(reportDir, 'llvm17-results.json'), JSON.stringify(comparison, null, 2) + '\n');
  return {
    version,
    defaultProfile: 'generic+v8a',
    attributes: physical,
    rawDecode: comparison.length,
    keystoneEncoded: comparison.filter((row) => row.bytes).length,
    decodeStatusMatches: comparison.filter((row) => row.matchStatus).length,
    normalizedTextMatches: comparison.filter((row) => row.matchText).length,
  };
}
const llvm17 = args.has('--llvm17') ? llvmReference() : null;
const findings = results.filter((r) => r.flags.length);
const summary = {
  schema: 1,
  scope,
  sources: manifest.sources.map(({ name, version, archiveSha256 }) => ({ name, version, archiveSha256 })),
  normalization: 'whitespace/punctuation-spacing, optional numeric #, hexadecimal-to-decimal only',
  capstoneDisabledLines: disabled,
  selected: selected.length,
  rowsWithFindings: findings.length,
  llvm17,
  groups,
  files,
};
fs.writeFileSync(path.join(reportDir, 'summary.json'), JSON.stringify(summary, null, 2) + '\n');
fs.writeFileSync(path.join(reportDir, 'results.json'), JSON.stringify(results, null, 2) + '\n');
fs.writeFileSync(path.join(reportDir, 'findings.json'), JSON.stringify(findings, null, 2) + '\n');
for (const [source, g] of Object.entries(groups))
  console.log(
    `${source}: ${g.total} cases; decode=${g.decode_success}; normalized text=${g.text_normalized}; asm bytes=${g.asm_bytes_equal}; roundtrip=${g.roundtrip_equal}`
  );
console.log(`${findings.length} cases with findings. Full details: ${path.relative(build, reportDir)}`);
if (llvm17)
  console.log(
    'LLVM17 checked ' +
      llvm17.rawDecode +
      ' archived words and ' +
      llvm17.keystoneEncoded +
      ' independent exact Keystone encodings. Status ' +
      llvm17.decodeStatusMatches +
      '/' +
      llvm17.rawDecode +
      ', text ' +
      llvm17.normalizedTextMatches +
      '/' +
      llvm17.rawDecode +
      '.'
  );
console.log(
  'Capstone assembly byte differences may be valid alternate encodings; only its disassembly text is an upstream golden. Keystone bytes are assembler goldens.'
);
const failures = args.has('--decode-only') ? results.filter((r) => r.status !== 2) : findings;
if (args.has('--decode-only'))
  console.log(
    `Decode-only acceptance: ${selected.length - failures.length}/${selected.length}; text/assembly findings remain in reports.`
  );
if (
  runtimeFailures.size ||
  (llvm17 && llvm17.decodeStatusMatches !== llvm17.rawDecode) ||
  (failures.length && !args.has('--report-only'))
)
  process.exitCode = 1;
