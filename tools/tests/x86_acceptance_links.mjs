// Bind code-generation-only encodings to independently tested public physical records.
// Produce evidence outside the candidate. The caller may incorporate it into the joint manifest.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, join, dirname } from 'node:path';
import { pathToFileURL } from 'node:url';

const [stage, proofPath, baselinePath, replayPath, tblgen, x86TD, llvmInclude, llvmMC, output] =
  process.argv.slice(2);
assert(
  output,
  'usage: x86_acceptance_links.mjs STAGE PROOF BASELINE REPLAY TBLGEN X86_TD LLVM_INCLUDE LLVM_MC OUT'
);
const read = (path) => JSON.parse(readFileSync(path));
const sha = (path) => createHash('sha256').update(readFileSync(path)).digest('hex');
const { acceptanceFingerprint, evaluateAcceptance, readAcceptanceManifest } = await import(
  pathToFileURL(resolve(stage, 'tools/acceptance_gate.mjs'))
);
const manifest = readAcceptanceManifest(stage);
const fingerprint = acceptanceFingerprint(stage, manifest);
const inventoryName = 'audit/x86/acceptance-inventory.json';
const inventoryPath = join(stage, inventoryName);
const inventorySHA = sha(inventoryPath);
assert.equal(inventorySHA, manifest.get(inventoryName));
const inventory = read(inventoryPath);
const proof = read(proofPath);
assert.equal(proof.fingerprint, fingerprint);
assert.equal(sha(replayPath), proof.origins.currentReplay);
assert.equal(sha(llvmMC), proof.oracle.binary);
const replay = read(replayPath);
assert.equal(sha(baselinePath), replay.referenceSHA256);
const baseline = read(baselinePath).cases.filter((row) => row.expected);
assert.equal(baseline.length, replay.rows.length);

function llvm(tool, args, input) {
  const run = spawnSync(tool, args, {
    input,
    encoding: 'utf8',
    timeout: 600000,
    maxBuffer: 256 * 1024 * 1024,
  });
  assert.ifError(run.error);
  assert.equal(run.status, 0, run.stderr);
  assert.equal(run.stderr, '');
  return run.stdout;
}
assert.match(llvm(tblgen, ['--version']), /(?:llvm-tblgen|LLVM) version 17\.0\.6\b/);
const directory = dirname(x86TD);
const records = JSON.parse(llvm(tblgen, ['-I', llvmInclude, '-I', directory, x86TD, '--dump-json']));
const artifact = 'audit/evidence/x86-canonical-codegen-link-oracle.json';
const meta = { schema: 1, arch: 'x86', oracle: proof.oracle, fingerprint, artifact };
const original = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(proof));
const runChecks = [];
const normalText = (text) =>
  text
    .trim()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ');

function corroborate(row) {
  assert.equal(row, replay.rows[row.index]);
  const raw = baseline[row.index];
  assert.equal(raw.bits, row.mode);
  assert.equal(raw.variant, row.syntax);
  assert.equal(raw.text, row.source);
  assert.equal(raw.hex, row.bytes);
  assert.deepEqual(raw.expected, row.expected);
  return raw;
}

function operandSet(name, parents = new Set()) {
  if (parents.has(name)) return null;
  const member = records[name]?.MemberList;
  if (!member) return null;
  const args = member.args.map((arg) => arg[0]);
  if (member.operator.def === 'sequence') {
    const [format, start, end] = args;
    if (
      !/^[A-Z][A-Z0-9]*%u$/.test(format) ||
      !Number.isInteger(start) ||
      !Number.isInteger(end) ||
      end - start > 512 ||
      end < start
    )
      return null;
    return Array.from({ length: end - start + 1 }, (_, index) => format.replace('%u', index + start));
  }
  if (member.operator.def !== 'add') return null;
  const next = new Set([...parents, name]);
  const children = args.map((arg) => operandSet(arg.def, next));
  return children.every(Boolean) ? children.flat() : null;
}

function sameFields(left, right, fields) {
  return fields.every((field) => JSON.stringify(left[field]) === JSON.stringify(right[field]));
}

function normalizeOperand(source, target) {
  const members = operandSet(source);
  if (members && JSON.stringify(members) === JSON.stringify(operandSet(target)))
    return { registerMembers: members };
  const lhs = records[source];
  const rhs = records[target];
  const fields = [
    'ParserMatchClass',
    'PrintMethod',
    'MIOperandInfo',
    'OperandType',
    'EncoderMethod',
    'DecoderMethod',
    'MCOperandPredicate',
  ];
  if (!lhs || !rhs || lhs.OperandType !== 'OPERAND_MEMORY' || !sameFields(lhs, rhs, fields)) return null;
  return {
    memoryOperand: {
      parserClass: lhs.ParserMatchClass.def,
      printMethod: lhs.PrintMethod,
      miOperands: lhs.MIOperandInfo.args.map((arg) => arg[0].def),
    },
  };
}

function compareRecords(source, target) {
  const lhs = records[source];
  const rhs = records[target];
  const encoding = [
    'AsmString',
    'Form',
    'Constraints',
    'Uses',
    'Defs',
    'Predicates',
    'TSFlags',
    'Opcode',
    'OpMap',
    'OpEnc',
    'Size',
    'Inst',
  ];
  if (!lhs || !rhs || !sameFields(lhs, rhs, encoding)) return null;
  const differences = [];
  for (const kind of ['OutOperandList', 'InOperandList']) {
    const from = lhs[kind].args;
    const to = rhs[kind].args;
    if (from.length !== to.length) return null;
    for (const [index, [src, name]] of from.entries()) {
      const [dst, targetName] = to[index];
      if (name !== targetName) return null;
      if (src.def === dst.def) continue;
      const normalized = normalizeOperand(src.def, dst.def);
      if (!normalized) return null;
      differences.push({ kind, name, source: src.def, target: dst.def, ...normalized });
    }
  }
  return differences;
}

function sameModeInstruction(source, mode, syntax, bytes, uid, name) {
  if (![16, 32, 64].includes(mode) || ![0, 1].includes(syntax)) return null;
  const target = [
    '--triple=' + (mode === 64 ? 'x86_64' : 'i386'),
    '--output-asm-variant=' + syntax,
    '--show-inst',
  ];
  const text =
    (mode === 16 ? '.code16\n' : '') + (syntax === 1 ? '.intel_syntax noprefix\n' : '') + source + '\n';
  const assembled = llvm(llvmMC, [...target, '--show-encoding'], text);
  const input =
    '[ ' +
    bytes
      .match(/../g)
      .map((value) => '0x' + value)
      .join(' ') +
    ' ]\n';
  const decoded = llvm(
    llvmMC,
    [...target, ...(mode === 16 ? ['--mattr=+16bit-mode,-32bit-mode'] : []), '--disassemble'],
    input
  );
  const encoding = assembled.match(/encoding: \[(.*?)\]/)?.[1].replace(/0x|[, ]/g, '');
  if (encoding !== bytes) return null;
  function typed(trace) {
    const instructions = [...trace.matchAll(/<MCInst #(\d+) (\w+)/g)];
    if (instructions.length !== 1 || Number(instructions[0][1]) !== uid || instructions[0][2] !== name)
      return null;
    return [...trace.matchAll(/<MCOperand ([^>]+)>/g)].map((match) => match[1]);
  }
  const operands = typed(assembled);
  return operands && JSON.stringify(operands) === JSON.stringify(typed(decoded)) ? operands : null;
}

const positives = new Map();
for (const row of replay.rows) {
  if (
    !row.record ||
    !row.formatted ||
    !row.assemble ||
    row.expected.uid !== row.assembledUID ||
    row.actual.directHex !== row.bytes ||
    row.sourceRecord !== inventory.instructions[row.expected.uid]?.name
  )
    continue;
  const raw = corroborate(row);
  assert.equal(row.actual.status, 0);
  assert.equal(row.actual.assembled, 0);
  assert.equal(row.actual.directStatus, 0);
  assert.equal(row.actual.uid, row.expected.uid);
  assert.equal(row.actual.size, row.bytes.length / 2);
  assert.equal(row.actual.hex, row.bytes);
  assert.equal(normalText(row.actual.text), row.expected.addressText ?? row.expected.text);
  assert(Array.isArray(row.expected.operands));
  if (
    raw.assembledOperands &&
    JSON.stringify(raw.assembledOperands) !== JSON.stringify(row.expected.operands)
  )
    continue;
  if (!positives.has(row.expected.uid)) positives.set(row.expected.uid, row);
}

function singleMode(key, provenance, row) {
  return {
    key,
    provenance,
    origin: row.index,
    source: row.source,
    bits: row.mode,
    syntax: row.syntax,
    bytes: row.bytes,
    operands: row.expected.operands,
    checks: {
      decode: {
        expected: { status: 0, id: row.expected.uid, consumed: row.bytes.length / 2 },
        actual: { status: row.actual.status, id: row.actual.uid, consumed: row.actual.size },
      },
      print: { expected: row.expected.addressText ?? row.expected.text, actual: normalText(row.actual.text) },
      assemble: { expected: row.bytes, actual: row.actual.hex },
    },
  };
}

function operationWitness(key, provenance, target, operation, index) {
  const witness = proof.cases[index];
  assert.equal(witness.key, 'instruction:' + target.id);
  const check = witness.checks[operation];
  assert.deepEqual(check.expected, check.actual);
  if (witness.origin === undefined) {
    const { observed } = witness;
    if (
      operation !== 'assemble' ||
      witness.llvmUID !== target.id ||
      witness.llvmRecord !== target.name ||
      observed?.asmStatus !== 0 ||
      observed?.decodeStatus !== 0 ||
      observed?.decodedUID !== target.id ||
      observed.bytes !== check.expected ||
      observed.consumed !== observed.bytes.length / 2
    )
      return null;
    const operands = sameModeInstruction(
      witness.assembly,
      witness.mode,
      witness.syntax,
      observed.bytes,
      target.id,
      target.name
    );
    return (
      operands && {
        key,
        provenance,
        priorCaseIndex: index,
        source: witness.assembly,
        bits: witness.mode,
        syntax: witness.syntax,
        bytes: observed.bytes,
        operands,
        checks: { [operation]: check },
      }
    );
  }
  const raw = replay.rows[witness.origin];
  const baselineRow = corroborate(raw);
  assert.equal(witness.bits, raw.mode);
  assert.equal(witness.syntax, raw.syntax);
  assert.equal(witness.bytes, raw.bytes);
  assert.equal(operation === 'assemble' ? raw.assembledUID : raw.expected.uid, target.id);
  return {
    key,
    provenance,
    origin: raw.index,
    source: raw.source,
    bits: raw.mode,
    syntax: raw.syntax,
    bytes: raw.bytes,
    operands:
      operation === 'assemble'
        ? (baselineRow.assembledOperands ?? baselineRow.expected.operands)
        : raw.expected.operands,
    checks: { [operation]: check },
  };
}

for (const source of inventory.instructions) {
  if (source.scope !== 'codegen-encoding') continue;
  const key = 'instruction:' + source.id;
  if (!Object.values(original.rows[key].states).every((state) => state.status === 'missing')) continue;
  const candidates = source.canonical_candidates.flatMap((id) => {
    const target = inventory.instructions[id];
    const operands = compareRecords(source.name, target.name);
    return operands === null ? [] : [{ target, operands }];
  });
  for (const { target, operands } of candidates) {
    const provenance = {
      inventorySHA,
      sourceRecord: source.name,
      sourceUID: source.id,
      canonicalRecord: target.name,
      canonicalUID: target.id,
      operandNormalization: operands,
    };
    const raw = positives.get(target.id);
    if (raw) {
      runChecks.push(singleMode(key, provenance, raw));
      break;
    }
    const states = original.rows['instruction:' + target.id].states;
    if (!Object.values(states).every((state) => state.status === 'pass')) continue;
    const checks = Object.entries(states).map(([operation, state]) =>
      operationWitness(key, provenance, target, operation, state.evidence.caseIndex)
    );
    if (checks.every(Boolean)) {
      runChecks.push(...checks);
      break;
    }
  }
}

const merged = {
  ...proof,
  canonicalLinks: {
    inventory: inventorySHA,
    tblgen: sha(tblgen),
    strictProof: sha(proofPath),
    baseline: sha(baselinePath),
    replay: sha(replayPath),
  },
  cases: [...proof.cases, ...runChecks],
};
const result = evaluateAcceptance(inventory, 'x86', meta, fingerprint, () => JSON.stringify(merged));
const closed = new Set(runChecks.map((row) => row.key));
for (const key of closed)
  assert(Object.values(result.rows[key].states).every((state) => state.status === 'pass'));
assert.equal(original.summary.open - closed.size, result.summary.open);
writeFileSync(output, JSON.stringify(merged) + '\n');
const normalized = new Set(
  runChecks.filter((row) => row.provenance.operandNormalization.length).map((row) => row.key)
);
console.log(
  JSON.stringify({
    fingerprint,
    closed: closed.size,
    normalized: normalized.size,
    remainingOpen: result.summary.open,
  })
);
