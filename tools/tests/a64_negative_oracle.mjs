import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';

const home = process.env.HOME;
const repository = path.resolve(import.meta.dirname, '../..');
const build = path.resolve(process.env.XS_OHOS_BUILD || path.join(home, 'projs/xda'));
const published = process.argv[2];
assert(
  published && process.env.XDA_CLI_MA && process.env.MSAM_BIN,
  'usage: XDA_CLI_MA=WORKER.ma MSAM_BIN=MSAM node tools/tests/a64_negative_oracle.mjs EVIDENCE-DIR'
);
const tests = path.join(build, 'tests');
const relative = path.relative(repository, build);
assert(
  relative.startsWith('..' + path.sep) || path.isAbsolute(relative),
  'Build directory must be outside the repository'
);
fs.mkdirSync(tests, { recursive: true });
const root = fs.mkdtempSync(path.join(tests, 'a64-negative-'));
const llvm = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const msam = process.env.MSAM_BIN;
const ma = process.env.XDA_CLI_MA;
const properties = fs.readFileSync(path.join(published, 'aarch64-physical.json'));
const aliases = fs.readFileSync(path.join(published, 'aarch64-alias-applicability.json'));
const physical = JSON.parse(properties);
const assertions = [
  ...physical.cases.map((record, index) => ({
    key: `physical:${index}:${record.record}`,
    text: record.assembly,
    hex: record.input,
  })),
  ...JSON.parse(aliases).details.map((record, index) => ({
    key: `alias:${index}:${record.name}`,
    text: record.source,
    hex: record.input,
  })),
];
const hash = (contents) => createHash('sha256').update(contents).digest('hex');
const flags = ['--triple=aarch64-none-eabi', '--show-encoding'];

function invoke(tool, args, input) {
  const result = spawnSync(tool, args, {
    input,
    encoding: 'utf8',
    timeout: 1_200_000,
    maxBuffer: 32 * 1024 * 1024,
  });
  assert.ifError(result.error);
  return result;
}

function references(sources, attributes = []) {
  const out = Array(sources.length);
  const ordinary = [];
  const batches = [];
  for (const [index, text] of sources.entries()) {
    assert(!/[\r\n]/.test(text));
    const row = { index, text };
    if (/^\s*movprfx\b/i.test(text)) batches.push([row]);
    else ordinary.push(row);
  }
  for (let first = 0; first < ordinary.length; first += 400) batches.push(ordinary.slice(first, first + 400));
  for (const batch of batches) {
    const r = invoke(
      llvm,
      [...flags, ...(attributes.length ? ['--mattr=' + attributes.join(',')] : [])],
      batch.map((row) => row.text).join('\n') + '\n'
    );
    const errors = new Map();
    for (const m of r.stderr.matchAll(/^<stdin>:(\d+):\d+: error: (.*)$/gm)) {
      errors.set(Number(m[1]) - 1, m[2]);
    }
    assert(r.status === 0 || errors.size, r.stderr);
    const bytes = [...r.stdout.matchAll(/encoding: \[([^\]]+)\]/g)].map((m) =>
      Buffer.from(m[1].split(',').map(Number)).toString('hex')
    );
    for (const [local, row] of batch.entries()) {
      const diagnostic = errors.get(local);
      out[row.index] = diagnostic ? { diagnostic } : { bytes: bytes.shift() };
      assert(diagnostic || out[row.index].bytes, row.text + '\n' + r.stdout);
    }
    assert.equal(bytes.length, 0, r.stdout);
  }
  return out;
}

function referenceDecodes(sources) {
  const decodes = [];
  for (let first = 0; first < sources.length; first += 400) {
    const batch = sources.slice(first, first + 400);
    const input =
      batch
        .map((hex) =>
          hex
            .match(/../g)
            .map((byte) => '0x' + byte)
            .join(' ')
        )
        .join('\n') + '\n';
    const result = invoke(llvm, ['--triple=aarch64-none-eabi', '--disassemble', '--show-inst'], input);
    const rejected = new Map();
    for (const match of result.stderr.matchAll(/^<stdin>:(\d+):\d+: warning: (.*)$/gm)) {
      rejected.set(Number(match[1]) - 1, match[2]);
    }
    assert.equal(result.status, 0, result.stderr);
    const accepted = [...result.stdout.matchAll(/^\s*(.*?)\s*\/\/ <MCInst #(\d+) ([^\s>]+)/gm)];
    batch.forEach((hex, index) => {
      const diagnostic = rejected.get(index);
      if (diagnostic) decodes.push({ diagnostic });
      else {
        const row = accepted.shift();
        assert(row, hex + ': ' + result.stderr);
        decodes.push({ text: row[1], uid: Number(row[2]), record: row[3] });
      }
    });
    assert.equal(accepted.length, 0, result.stdout);
  }
  return decodes;
}

function negative(text, kind) {
  const split = /^(\S+)(?:\s+([\s\S]*))?$/.exec(text.trim());
  assert(split, text);
  const operands = split[2];
  if (!operands) return split[1] + ' z31.q';
  let depth = 0;
  let separator = -1;
  for (const [i, c] of [...operands].entries()) {
    if (c === '[' || c === '{' || c === '(') depth++;
    if (c === ']' || c === '}' || c === ')') depth--;
    if (c === ',' && depth === 0) separator = i;
  }
  const last = operands.slice(separator + 1).trim();
  const replacement = /^(?:#|[-+]?\d)/.test(last) ? 'sp' : '#0x123456789abcdef';
  if (kind === 'extra') return text + ', z31.q, z31.q';
  if (kind === 'end') return text + ' @x';
  return split[1] + ' ' + (separator < 0 ? '' : operands.slice(0, separator + 1) + ' ') + replacement;
}

function replay(config, operation, sources) {
  const input =
    `1\t64\tintel\t${config}\t\n` + sources.map((item) => operation + '0\t' + item).join('\n') + '\n';
  const r = invoke(msam, ['--interpreter', 'msami', ma], input);
  assert.equal(r.status, 0, r.stderr);
  const [ready, ...out] = r.stdout.trimEnd().split('\n');
  assert.equal(ready, 'ready');
  assert.equal(out.length, sources.length);
  return out.map((row) => {
    const parts = /^(\d+)\t(\d+)(?:\t(.*))?$/.exec(row);
    assert(parts, row);
    return { status: Number(parts[1]), length: Number(parts[2]), data: parts[3] || '' };
  });
}

const version = invoke(llvm, ['--version']).stdout;
assert.match(version, /LLVM version 17\.0\.6\b/);
const positive = references(
  assertions.map((row) => row.text),
  physical.attributes
);
assert(
  positive.every((row) => row.bytes),
  'Original witness must assemble with the recorded features'
);
const negatives = assertions.map((row) => negative(row.text, 'type'));
const reasons = references(negatives, physical.attributes);
for (const kind of ['extra', 'end']) {
  const retry = reasons.flatMap((result, i) => (result.diagnostic ? [] : [i]));
  if (retry.length === 0) break;
  const mutated = retry.map((i) => negative(assertions[i].text, kind));
  const classified = references(mutated, physical.attributes);
  retry.forEach((i, j) => {
    negatives[i] = mutated[j];
    reasons[i] = classified[j];
  });
}
assert(
  reasons.every((row) => typeof row.diagnostic === 'string'),
  'LLVM did not reject every final mutation'
);
const config = references(assertions.map((row) => row.text));
console.error('LLVM controls', assertions.length);
const negativesAll = replay('all', 'a', negatives);
console.error('All-features operand negatives', negativesAll.length);
const configBaseline = replay(
  'default',
  'a',
  assertions.map((row) => row.text)
);
const baselineDecode = replay(
  'default',
  'd',
  assertions.map((row) => row.hex)
);
const referenceDecode = referenceDecodes(assertions.map((row) => row.hex));
const details = assertions.map((row, i) => ({
  ...row,
  operandNegative: { source: negatives[i], llvm: reasons[i].diagnostic, xda: negativesAll[i] },
  baseline: { llvm: config[i], xda: configBaseline[i] },
  baselineDecode: { llvm: referenceDecode[i], xda: baselineDecode[i] },
}));
const normalize = (text) =>
  text
    .trim()
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ')
    .replace(/#(-?)0x([a-f0-9]+)/gi, (_, sign, hex) => '#' + sign + BigInt('0x' + hex).toString());
const differing = details.filter(
  (row) =>
    row.baselineDecode.llvm.text &&
    row.baselineDecode.xda.status === 0 &&
    normalize(row.baselineDecode.llvm.text) !== normalize(row.baselineDecode.xda.data)
);
const reassemblies = references(differing.map((row) => row.baselineDecode.xda.data));
differing.forEach((row, index) => {
  row.baselineDecode.reassembled = reassemblies[index];
});
const counts = {};
for (const row of details) {
  const neg = 'operand:' + row.operandNegative.xda.status;
  const base = (row.baseline.llvm.bytes ? 'baseline-success:' : 'baseline-reject:') + row.baseline.xda.status;
  counts[neg] = (counts[neg] ?? 0) + 1;
  counts[base] = (counts[base] ?? 0) + 1;
  const decode =
    (row.baselineDecode.llvm.text ? 'decode-success:' : 'decode-reject:') + row.baselineDecode.xda.status;
  counts[decode] = (counts[decode] ?? 0) + 1;
}
const failures = details.filter(
  (row) =>
    row.operandNegative.xda.length !== 0 ||
    row.operandNegative.xda.data !== '' ||
    ![4, 5].includes(row.operandNegative.xda.status) ||
    (row.baseline.llvm.bytes
      ? row.baseline.xda.status !== 0 || row.baseline.xda.data !== row.baseline.llvm.bytes
      : row.baseline.xda.status !== 1 || row.baseline.xda.length !== 0 || row.baseline.xda.data !== '') ||
    (row.baselineDecode.llvm.text
      ? row.baselineDecode.xda.status !== 0 ||
        row.baselineDecode.xda.length !== 4 ||
        (row.baselineDecode.reassembled && row.baselineDecode.reassembled.bytes !== row.hex)
      : row.baselineDecode.xda.status !== 1 ||
        row.baselineDecode.xda.length !== 0 ||
        row.baselineDecode.xda.data !== '')
);
const report = {
  oracle: hash(fs.readFileSync(llvm)),
  worker: hash(fs.readFileSync(ma)),
  evidence: { physical: hash(properties), aliases: hash(aliases) },
  counts,
  failures,
  details,
};
fs.writeFileSync(path.join(root, 'coverage.json'), JSON.stringify(report, null, 2) + '\n');
console.log(counts, 'mismatches:', failures.length, root);
assert.equal(failures.length, 0, JSON.stringify(failures.slice(0, 5)));
