// Crosswalk archived ARM/X86 oracle cases to current LLVM RecordKeeper obligations.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync, realpathSync } from 'node:fs';
import { join } from 'node:path';
import { acceptanceInventory, evaluateAcceptance } from '../acceptance_gate.mjs';

const [stageDir, armDecodePath, armAssemblePath, x86Path] = process.argv.slice(2);
assert(
  stageDir && armDecodePath && armAssemblePath && x86Path,
  'usage: acceptance_reference_links.mjs STAGE ARM-DECODE.json ARM-ASSEMBLE.json X86-STRICT.json'
);
const stage = realpathSync(stageDir);
const digest = (data) => createHash('sha256').update(data).digest('hex');
const origins = {};
function read(file, name) {
  const bytes = readFileSync(file);
  origins[name] = { file: realpathSync(file), sha256: digest(bytes) };
  return JSON.parse(bytes);
}
const inventories = {
  arm: read(join(stage, acceptanceInventory('arm')), 'arm-inventory'),
  x86: read(join(stage, acceptanceInventory('x86')), 'x86-inventory'),
};
const armDecode = read(armDecodePath, 'arm-decode');
const armAssemble = read(armAssemblePath, 'arm-assemble');
const x86 = read(x86Path, 'x86-strict');
assert.match(x86.version, /LLVM version 17\.0\.6\b/);
for (const inventory of Object.values(inventories)) assert.equal(inventory.llvm, '17.0.6');

const kinds = ['decode', 'print', 'assemble'];
const targets = {};
function target(name) {
  const inventory = inventories[name];
  const ledger = evaluateAcceptance(inventory, name, null, null, () => {});
  const byKey = new Map(
    Object.entries(ledger.rows).map(([key, row]) => [
      key,
      {
        scope: row.scope,
        name: row.name,
        required: Object.entries(row.states)
          .filter(([, operation]) => operation.status !== 'not-applicable')
          .map(([kind]) => kind),
        comparisons: {},
        blocked: [],
      },
    ])
  );
  const mismatches = [];
  function linkInstruction(uid, name, origin, index) {
    const key = 'instruction:' + uid;
    const row = byKey.get(key);
    if (!row || row.name !== name) {
      mismatches.push({ uid, name, inventoryName: row?.name, origin, index });
      return null;
    }
    return key;
  }
  function observe(key, kind, value) {
    if (!key) return;
    const row = byKey.get(key);
    if (!row.required.includes(kind)) return;
    (row.comparisons[kind] ??= []).push(value);
  }
  const result = { inventory, byKey, mismatches, linkInstruction, observe };
  targets[name] = result;
  return result;
}

const arm = target('arm');
function armKey(row) {
  return JSON.stringify([row.file, row.line, row.selector, row.bytes, row.record, row.recordName]);
}
const byARMSource = new Map(armDecode.cases.map((row, index) => [armKey(row), index]));
assert.equal(byARMSource.size, armDecode.cases.length);
for (const [index, row] of armDecode.cases.entries()) {
  const key = arm.linkInstruction(row.record, row.recordName, 'arm-decode', index);
  if (!key) continue;
  const witness = {
    origin: 'arm-decode',
    index,
    file: row.file,
    line: row.line,
    profile: row.selector,
    input: Buffer.from(row.bytes).toString('hex'),
  };
  if (row.llvmSoftFail) {
    arm.byKey.get(key).blocked.push({ ...witness, reason: 'LLVM SoftFail control' });
    continue;
  }
  const identity = row.xs?.status === 'OK' && row.xs.opcode === row.record;
  arm.observe(key, 'decode', {
    ...witness,
    outcome: identity ? 'incomplete' : 'failed',
    reason: identity
      ? 'archived driver recorded UID and status without consumed length'
      : 'decoded status or UID differs',
  });
  arm.observe(key, 'print', {
    ...witness,
    outcome: identity && row.category === 'ExactText' ? 'exact' : 'failed',
  });
}
for (const [index, row] of armAssemble.checked.entries()) {
  const sourceIndex = byARMSource.get(armKey(row));
  assert(sourceIndex !== undefined, 'ARM decode/assembly source tuple drift: ' + armKey(row));
  const key = arm.linkInstruction(row.record, row.recordName, 'arm-assemble', index);
  arm.observe(key, 'assemble', {
    origin: 'arm-assemble',
    index,
    decodeIndex: sourceIndex,
    file: row.file,
    line: row.line,
    profile: row.selector,
    input: Buffer.from(row.bytes).toString('hex'),
    source: row.sourceText,
    outcome: row.category === 'ExactBytes' ? 'exact' : 'failed',
  });
}
for (const [index, row] of armAssemble.excluded.entries()) {
  const key = arm.linkInstruction(row.record, row.recordName, 'arm-assemble-excluded', index);
  if (key)
    arm.byKey.get(key).blocked.push({
      origin: 'arm-assemble-excluded',
      index,
      file: row.file,
      line: row.line,
      profile: row.selector,
      input: Buffer.from(row.bytes).toString('hex'),
      source: row.sourceText,
      reason: row.reason,
    });
}

const intel = target('x86');
const x86Aliases = new Map(intel.inventory.aliases.map((alias) => [alias.name, alias]));
for (const [index, row] of x86.cases.entries()) {
  const witness = {
    origin: 'x86-strict',
    index,
    input: row.hex,
    source: row.text,
    requestedSource: row.source,
    bits: row.bits,
    writer: row.variant,
  };
  if (row.skipped) {
    const key = intel.linkInstruction(row.requestedUID, row.record, 'x86-strict', index);
    if (key) intel.byKey.get(key).blocked.push({ ...witness, reason: row.skipped });
    continue;
  }
  if (!row.result || !row.expected) continue;
  const decoded = intel.linkInstruction(row.expected.uid, row.expected.name, 'x86-strict', index);
  if (decoded) {
    const exact = row.result.decode && row.result.record;
    intel.observe(decoded, 'decode', { ...witness, outcome: exact ? 'exact' : 'failed' });
    intel.observe(decoded, 'print', { ...witness, outcome: exact && row.result.format ? 'exact' : 'failed' });
  }
  if (row.decodeOnly || row.result.assemble === null) continue;
  const assembledName = intel.inventory.instructions[row.assembledUID]?.name;
  if (!assembledName) continue;
  const ownForm = row.assembledUID === row.requestedUID && assembledName === row.record;
  const actualDecodedForm = row.assembledUID === row.expected.uid && assembledName === row.expected.name;
  const sourceAlias = x86Aliases.get(row.source);
  const aliasMatches =
    sourceAlias?.kind === 'instruction' && sourceAlias.matcher.some((row) => row.result === row.assembledUID);
  if (!ownForm && !actualDecodedForm && !aliasMatches) {
    intel.mismatches.push({
      ...witness,
      uid: row.assembledUID,
      inventoryName: assembledName,
      reason: 'no matching recorded instruction constructor or alias result',
    });
    continue;
  }
  const assembly = row.result.assemble
    ? 'exact'
    : row.result.alternate?.exactMCOperands
      ? 'equivalent'
      : 'failed';
  const outcome = { ...witness, outcome: assembly, uid: row.assembledUID };
  intel.observe('instruction:' + row.assembledUID, 'assemble', outcome);
  if (aliasMatches) intel.observe('alias:' + row.source, 'assemble', outcome);
}

const reports = {};
for (const [name, { byKey, mismatches }] of Object.entries(targets)) {
  const summary = {
    missing: {},
    partial: {},
    observedPass: {},
    observedFailure: {},
    mismatchedIdentity: mismatches.length,
  };
  for (const kind of kinds) {
    for (const bucket of ['missing', 'partial', 'observedPass', 'observedFailure']) summary[bucket][kind] = 0;
  }
  for (const row of byKey.values())
    for (const kind of row.required) {
      const observations = row.comparisons[kind] ?? [];
      if (observations.some((witness) => witness.outcome === 'failed')) ++summary.observedFailure[kind];
      else if (observations.some((witness) => ['exact', 'equivalent'].includes(witness.outcome)))
        ++summary.observedPass[kind];
      else if (observations.length) ++summary.partial[kind];
      else ++summary.missing[kind];
    }
  reports[name] = { summary, mismatches, records: Object.fromEntries(byKey) };
}
console.log(JSON.stringify({ schema: 1, scope: 'historical-reference-crosswalk', origins, reports }));
