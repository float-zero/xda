// Build-time acceptance ledger for the LLVM RecordKeeper inventory.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { lstatSync, readFileSync, realpathSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { readElfObject } from './elf_acceptance.mjs';

export const targets = {
  aarch64: 'AArch64',
  arm: 'ARM',
  riscv: 'RISCV',
  x86: 'X86',
};
const operations = ['decode', 'print', 'assemble'];
const sha = (bytes) => createHash('sha256').update(bytes).digest('hex');
const digest = (value) => typeof value === 'string' && /^[0-9a-f]{64}$/.test(value);

export function acceptanceInventory(target) {
  return 'audit/' + target + '/acceptance-inventory.json';
}

export function readAcceptanceManifest(stage) {
  const manifest = new Map();
  for (const line of readFileSync(join(stage, 'SHA256SUMS'), 'utf8').trim().split('\n')) {
    const match = /^([0-9a-f]{64})  (.+)$/.exec(line);
    assert(match && !manifest.has(match[2]), 'invalid or duplicate SHA256SUMS entry: ' + line);
    manifest.set(match[2], match[1]);
  }
  return manifest;
}

export function acceptanceRuntimePaths(manifest) {
  return [...manifest.keys()].filter((path) => /^xs\/xda\/.*\.xs$/.test(path)).sort();
}

export function checkedFile(stage, manifest, path) {
  assert(
    path.split('/').every((part) => /^[A-Za-z0-9_][A-Za-z0-9_.-]*$/.test(part)),
    'invalid acceptance path: ' + path
  );
  const file = join(stage, path);
  assert.equal(realpathSync(dirname(file)), dirname(file), 'indirect acceptance directory: ' + path);
  assert(lstatSync(file).isFile(), 'acceptance requires a regular file: ' + path);
  const bytes = readFileSync(file);
  assert.equal(sha(bytes), manifest.get(path), 'acceptance artifact differs from stage manifest: ' + path);
  return bytes;
}

export function acceptanceFingerprint(stage, manifest) {
  const paths = [
    ...acceptanceRuntimePaths(manifest),
    'TOOLS.sha256',
    'xs/xs.toml',
    ...Object.keys(targets).map(acceptanceInventory),
  ];
  assert(paths.includes('xs/xda/api.xs'), 'acceptance requires a complete runtime graph');
  const hash = createHash('sha256');
  for (const path of paths) {
    checkedFile(stage, manifest, path);
    hash.update(path + '\0' + manifest.get(path) + '\n');
  }
  return hash.digest('hex');
}

const rawBytes = (value) => typeof value === 'string' && /^(?:[0-9a-f]{2})+$/.test(value);

function obligations(inventory, target) {
  assert.equal(inventory.schema, 1, 'unsupported acceptance inventory');
  assert.equal(inventory.llvm, '17.0.6', 'unexpected inventory LLVM version');
  assert.equal(inventory.target, targets[target], 'acceptance inventory target mismatch');
  const rows = new Map();
  function add(key, record, scope, needed) {
    assert(!rows.has(key), 'duplicate acceptance obligation: ' + key);
    rows.set(key, {
      name: record.name,
      scope,
      ...(needed.includes('decode')
        ? { decodeIds: record.canonical_candidates ?? [record.id ?? record.result] }
        : {}),
      states: Object.fromEntries(
        operations.map((operation) => [
          operation,
          needed.includes(operation)
            ? { status: 'missing', reason: 'no candidate-bound oracle comparison' }
            : { status: 'not-applicable' },
        ])
      ),
    });
  }
  for (const [id, record] of inventory.instructions.entries()) {
    const { scope } = record;
    assert.equal(record.id, id, 'unexpected LLVM instruction number');
    assert(
      [
        'physical',
        'public-pseudo',
        'public-directive',
        'public-prefix',
        'internal-pseudo',
        'codegen-encoding',
        'codegen-lowering',
        'decoder-record',
        'unclassified',
      ].includes(scope),
      'unknown instruction scope: ' + record.name
    );
    assert(
      scope !== 'internal-pseudo' ||
        (record.codegen_only === true &&
          record.matcher.length === 0 &&
          ((record.pseudo === true &&
            (record.parser_only === false || (record.parser_only === true && record.syntax === ''))) ||
            (target === 'x86' &&
              record.namespace === 'X86' &&
              record.x86_form === 'Pseudo' &&
              record.assembler_visible === false &&
              record.force_decode === false &&
              record.parser_only === false) ||
            (target === 'arm' &&
              record.namespace === 'ARM' &&
              record.syntax === '' &&
              record.has_encoding_bits === false &&
              record.assembler_visible === false))),
      'internal exclusion lacks compiler-only provenance: ' + record.name
    );
    if (scope === 'public-directive') {
      assert(
        record.namespace === targets[target] && record.syntax.trimStart().startsWith('.'),
        'public directive lacks LLVM spelling: ' + record.name
      );
    }
    if (scope === 'public-prefix') {
      assert(
        target === 'x86' &&
          record.namespace === 'X86' &&
          record.x86_form === 'PrefixByte' &&
          record.assembler_visible === true,
        'public prefix lacks LLVM assembler provenance: ' + record.name
      );
    }
    if (scope === 'codegen-lowering' || scope === 'decoder-record') {
      const hiddenX86 =
        target === 'x86' &&
        record.namespace === 'X86' &&
        !record.pseudo &&
        !record.parser_only &&
        record.assembler_visible === false &&
        record.matcher.length === 0 &&
        typeof record.x86_form === 'string' &&
        !['', 'Pseudo', 'PrefixByte'].includes(record.x86_form);
      const source =
        scope === 'codegen-lowering'
          ? record.codegen_only === true && record.force_decode === false
          : record.force_decode === true;
      assert(hiddenX86 && source, 'X86 scoped record lacks LLVM provenance: ' + record.name);
    }
    if (scope === 'codegen-encoding') {
      const candidates = record.canonical_candidates;
      assert(
        record.codegen_only === true &&
          !record.pseudo &&
          Array.isArray(candidates) &&
          candidates.length &&
          candidates.every((candidate) => inventory.instructions[candidate]?.scope === 'physical'),
        'compiler encoding has no equivalent physical record: ' + record.name
      );
    }
    const needed =
      scope === 'internal-pseudo'
        ? []
        : ['public-pseudo', 'public-directive', 'public-prefix'].includes(scope)
          ? ['assemble']
          : operations;
    add('instruction:' + id, record, scope, needed);
  }
  for (const alias of inventory.aliases) {
    assert(['mnemonic', 'instruction'].includes(alias.kind), 'unknown alias kind');
    const roles = [];
    if (alias.kind === 'mnemonic' || alias.matcher.length) roles.push('assemble');
    if (alias.kind === 'instruction') {
      assert(rows.has('instruction:' + alias.result), 'unknown alias target: ' + alias.name);
      if (alias.writers.length) roles.push('print');
    }
    add(
      'alias:' + alias.name,
      alias,
      roles.length ? alias.kind + '-alias' : 'unclassified',
      roles.length ? roles : ['assemble', 'print']
    );
  }
  for (const encoding of inventory.additional_encodings) {
    assert(
      rows.has('instruction:' + encoding.result),
      'unknown additional encoding target: ' + encoding.name
    );
    add('encoding:' + encoding.name, encoding, 'additional-encoding', ['decode', 'print']);
  }
  return rows;
}

function checkCompilerLowering(inventory, declaration, lowering, comparison, key) {
  const { kind, source, canonical, mode, syntax, input, oracleRecords } = lowering ?? {};
  assert(
    source?.id === declaration.id &&
      source.name === declaration.name &&
      Array.isArray(source.operands) &&
      source.operands.every((operand) => typeof operand === 'string') &&
      [16, 32, 64].includes(mode) &&
      [0, 1].includes(syntax) &&
      rawBytes(input),
    'lowering lacks a mode-specific LLVM source record: ' + key
  );
  assert(
    ['single-instruction', 'prefix-stream', 'compiler-expansion'].includes(kind) &&
      ['physical', 'decoder-record'].includes(inventory.instructions[canonical]?.scope),
    'lowering has an invalid kind or canonical target: ' + key
  );
  if (kind === 'compiler-expansion') {
    const trace = lowering.compilerTrace;
    assert(
      trace?.file === 'llvm/lib/Target/X86/X86MCInstLower.cpp' &&
        trace.sourceRecord === declaration.name &&
        digest(trace.sha256) &&
        typeof trace.operation === 'string' &&
        typeof trace.mcAssembly === 'string' &&
        typeof trace.mcDisassembly === 'string' &&
        trace.sourceOperandSchema?.file === 'llvm/lib/Target/X86/X86InstrCompiler.td' &&
        digest(trace.sourceOperandSchema.sha256) &&
        isDeepStrictEqual(trace.sourceOperandSchema.operands, source.operands),
      'compiler expansion lacks pinned LLVM lowering evidence: ' + key
    );
  }
  const { decode, print, assemble } = comparison;
  assert(
    decode?.method === 'llvm-lowered-stream' &&
      print?.method === 'llvm-lowered-stream' &&
      assemble?.method === 'llvm-lowered-stream',
    'lowering needs decode, print and assemble evidence: ' + key
  );
  const { status, consumed, records } = decode.expected ?? {};
  assert(
    status === 0 &&
      consumed === input.length / 2 &&
      Array.isArray(records) &&
      records.length > 0 &&
      (kind === 'prefix-stream' ? records.length > 1 : records.length === 1),
    'lowered stream lacks full byte consumption: ' + key
  );
  assert(
    records.at(-1)?.id === canonical &&
      records.every(
        (record, index) =>
          Number.isSafeInteger(record.id) &&
          Number.isSafeInteger(record.consumed) &&
          record.consumed > 0 &&
          (index === records.length - 1 ||
            (record.consumed === 1 && inventory.instructions[record.id]?.scope === 'public-prefix'))
      ) &&
      records.reduce((size, record) => size + record.consumed, 0) === consumed,
    'lowered stream has invalid prefixes, target or record lengths: ' + key
  );
  assert(
    Array.isArray(oracleRecords) &&
      oracleRecords.length === records.length &&
      oracleRecords.every(
        (record, index) =>
          record.uid === records[index].id &&
          typeof record.name === 'string' &&
          record.name === inventory.instructions[record.uid]?.name &&
          Array.isArray(record.operands) &&
          record.operands.every((operand) => typeof operand === 'string')
      ),
    'lowering must retain the complete typed LLVM stream: ' + key
  );
  assert(
    Array.isArray(print.expected) &&
      print.expected.length === records.length &&
      print.expected.every(
        (entry, index) =>
          entry.id === records[index].id && typeof entry.text === 'string' && entry.text.trim()
      ),
    'lowered print must cover the complete stream in order: ' + key
  );
  assert(
    typeof lowering.assemblySource === 'string' &&
      lowering.assemblySource.trim() &&
      rawBytes(assemble.expected),
    'lowered assembly needs independent source and bytes: ' + key
  );
}

const a64RelocationDirective = (target, record) =>
  target === 'aarch64' &&
  record.scope === 'public-directive' &&
  record.pseudo === true &&
  record.codegen_only === true;

function checkObjectAssembly(inventory, target, row, key, operation, check, evidence, verifyArtifact) {
  const id = Number(key.slice('instruction:'.length));
  const record = inventory.instructions[id];
  const object = check.object;
  assert(
    operation === 'assemble' &&
      key === 'instruction:' + id &&
      record &&
      object?.record === record.name &&
      digest(evidence.fingerprint),
    'ELF witness must identify an assembly record and a candidate: ' + key
  );
  const a64 = a64RelocationDirective(target, record) && /^aarch64(?:-[a-z0-9_]+)*$/.test(object.triple);
  const rv =
    target === 'riscv' &&
    row.scope === 'public-pseudo' &&
    /^riscv(?:32|64)(?:-[a-z0-9_]+)*$/.test(object.triple) &&
    Array.isArray(record.object_assembly?.operands) &&
    record.object_assembly.operands.length > 0 &&
    record.object_assembly.operands.every((name) =>
      ['bare_symbol', 'call_symbol', 'pseudo_jump_symbol', 'tprel_add_symbol'].includes(name)
    );
  assert(a64 || rv, 'ELF witness lacks an LLVM symbolic source record: ' + key);
  assert(
    object.address === '0' &&
      Array.isArray(object.features) &&
      object.features.every((feature) => /^[+-][a-z0-9_.-]+$/.test(feature)) &&
      new Set(object.features.map((feature) => feature.slice(1))).size === object.features.length,
    'ELF witness lacks a reproducible target configuration: ' + key
  );
  function attached(path, extension) {
    assert(
      typeof path === 'string' &&
        /^audit\/evidence\/[A-Za-z0-9_-][A-Za-z0-9_.-]+$/.test(path) &&
        path.endsWith(extension),
      'invalid ELF witness artifact: ' + key
    );
    return verifyArtifact(path);
  }
  const source = attached(object.source, '.s').toString('utf8');
  assert(source.endsWith('\n'), 'ELF witness must preserve the assembler input: ' + key);
  const statements = source.slice(0, -1).split('\n');
  const [mnemonic, operands = ''] = record.syntax.trim().split(/\s+/, 2);
  const arity = operands ? record.syntax.trim().slice(mnemonic.length).split(',').length : 0;
  const matching = statements.filter((statement) => {
    const line = statement.trim();
    const [name] = line.split(/\s+/, 1);
    const argumentsText = line.slice(name.length).trim();
    return name === mnemonic && (argumentsText ? argumentsText.split(',').length : 0) === arity;
  });
  assert.equal(matching.length, 1, 'ELF witness does not identify the LLVM record spelling: ' + key);
  if (a64) {
    const trace = attached(object.llvmTrace, '.log').toString('utf8');
    assert(
      trace.includes('<MCInst #' + id + ' ' + record.name + '\n'),
      'ELF directive needs an independent LLVM MC record trace: ' + key
    );
  }
  const expected = readElfObject(attached(object.llvmObject, '.o'), object.triple);
  const inputNames = new Set(matching[0].match(/[a-zA-Z_.$][a-zA-Z0-9_.$]*/g));
  assert(
    expected.relocations.some((entry) => inputNames.has(entry.target.external)),
    'LLVM ELF has no relocation for the witnessed symbol: ' + key
  );
  assert.deepEqual(check.expected, expected, 'ELF reference differs from the LLVM object: ' + key);
  const publicResult = JSON.parse(attached(object.publicResult, '.json'));
  const compiler = verifyArtifact('TOOLS.sha256').toString('utf8').split('\n')[1]?.split('  ')[0];
  assert(
    publicResult.schema === 1 &&
      digest(compiler) &&
      publicResult.compilerSHA256 === compiler &&
      publicResult.candidateFingerprint === evidence.fingerprint &&
      publicResult.record === object.record &&
      publicResult.triple === object.triple &&
      publicResult.address === object.address &&
      publicResult.status === 0 &&
      publicResult.statementIndex === statements.length,
    'ELF public observation has mismatched candidate, tool, target or result: ' + key
  );
  assert.deepEqual(publicResult.features, object.features, 'ELF public features differ: ' + key);
  assert.deepEqual(publicResult.statements, statements, 'ELF public statements differ: ' + key);
  assert.deepEqual(
    check.actual,
    { bytes: publicResult.bytes, relocations: publicResult.relocations },
    'ELF comparison does not use the candidate result: ' + key
  );
}

export function evaluateAcceptance(inventory, target, evidence, fingerprint, verifyArtifact) {
  const rows = obligations(inventory, target);
  if (evidence) {
    assert.equal(evidence.schema, 1, 'unsupported acceptance evidence');
    assert.equal(evidence.arch, target, 'acceptance evidence target mismatch');
    assert(evidence.fingerprint === null || digest(evidence.fingerprint), 'invalid evidence fingerprint');
    assert(
      evidence.oracle?.version === '17.0.6' &&
        ['llvm-mc', 'llvm-mc+llvm-objdump'].includes(evidence.oracle?.tool) &&
        digest(evidence.oracle.binary) &&
        (evidence.oracle.tool !== 'llvm-mc+llvm-objdump' || digest(evidence.oracle.objdump)),
      'independent LLVM 17 oracle required'
    );
    assert(/^audit\/evidence\/[A-Za-z0-9_.-]+$/.test(evidence.artifact), 'invalid oracle artifact path');
    const artifact = JSON.parse(verifyArtifact(evidence.artifact));
    assert.equal(artifact.schema, 1, 'unsupported oracle comparisons');
    assert.equal(artifact.arch, target, 'oracle comparison target mismatch');
    assert.equal(artifact.fingerprint, evidence.fingerprint, 'oracle fingerprint mismatch');
    assert.deepEqual(artifact.oracle, evidence.oracle, 'oracle metadata mismatch');
    assert(Array.isArray(artifact.cases), 'missing oracle comparisons');
    const current = evidence.fingerprint !== null && evidence.fingerprint === fingerprint;
    for (const [caseIndex, comparison] of artifact.cases.entries()) {
      const { key, checks, classification, printerRole, rejection } = comparison;
      const row = rows.get(key);
      assert(row && checks && Object.keys(checks).length, 'unknown or empty oracle obligation: ' + key);
      if (classification !== undefined || printerRole !== undefined || rejection !== undefined) {
        assert(
          key.startsWith('alias:') &&
            ['applicable', 'frontend-rewrite'].includes(classification) &&
            ['preferred-output', 'suppressed-in-witness', 'not-applicable'].includes(printerRole),
          'invalid alias witness classification: ' + key
        );
        assert(
          classification !== 'frontend-rewrite' ||
            (rejection &&
              typeof rejection.source === 'string' &&
              typeof rejection.llvm === 'string' &&
              typeof rejection.passed === 'boolean'),
          'frontend rewrite needs an independently rejected spelling: ' + key
        );
        row.applicability = { kind: classification, printerRole, ...(rejection ? { rejection } : {}) };
      }
      if (row.scope === 'codegen-lowering') {
        const index = Number(key.slice('instruction:'.length));
        checkCompilerLowering(inventory, inventory.instructions[index], comparison.lowering, checks, key);
      } else {
        assert(comparison.lowering === undefined, 'unexpected compiler-lowering evidence: ' + key);
      }
      for (const [operation, check] of Object.entries(checks)) {
        assert(
          Object.hasOwn(row.states, operation) && row.states[operation].status !== 'not-applicable',
          'unexpected oracle operation: ' + key + ' ' + operation
        );
        assert(
          check &&
            Object.hasOwn(check, 'expected') &&
            check.expected !== null &&
            Object.hasOwn(check, 'actual'),
          'missing oracle comparison: ' + key + ' ' + operation
        );
        const expected = check.expected;
        if (operation === 'assemble' && key.startsWith('instruction:')) {
          const record = inventory.instructions[Number(key.slice('instruction:'.length))];
          const needsObject =
            a64RelocationDirective(target, record) ||
            (target === 'riscv' && record.object_assembly !== undefined);
          assert(
            !needsObject || check.method === 'llvm-elf-object',
            'symbolic assembly requires LLVM ELF relocation evidence: ' + key
          );
        }
        if (row.scope === 'codegen-lowering') {
          assert(check.method === 'llvm-lowered-stream', 'missing lowered stream comparison: ' + key);
        } else if (check.method === 'llvm-elf-object') {
          checkObjectAssembly(inventory, target, row, key, operation, check, evidence, verifyArtifact);
        } else if (check.method === 'llvm-arm-numeric-rejection') {
          const record = inventory.instructions[Number(key.slice('instruction:'.length))];
          const restriction = new Map([
            [
              'system-store-writeback',
              { diagnostic: /system STM cannot have writeback register/i, status: 4 },
            ],
            ['compiler-environment', { diagnostic: /error:.*too many operands/i, status: 1 }],
          ]).get(record?.numeric_assembly_rejection);
          assert(
            target === 'arm' &&
              operation === 'assemble' &&
              row.scope === 'physical' &&
              key.startsWith('instruction:') &&
              restriction &&
              typeof check.source === 'string' &&
              check.source.trim() &&
              comparison.assembly === check.source &&
              typeof check.llvmDiagnostic === 'string' &&
              restriction.diagnostic.test(check.llvmDiagnostic) &&
              rawBytes(comparison.input) &&
              checks.decode?.expected?.id === record.id &&
              checks.decode.expected.consumed * 2 === comparison.input.length &&
              checks.print &&
              isDeepStrictEqual(expected, { status: restriction.status, used: 0, bytes: '' }),
            'ARM numeric rejection lacks generated provenance or a matching raw decode witness: ' + key
          );
        } else if (check.method === 'llvm-arm-canonical-address') {
          const record = inventory.instructions[Number(key.slice('instruction:'.length))];
          assert(
            target === 'arm' &&
              operation === 'decode' &&
              row.scope === 'physical' &&
              key.startsWith('instruction:') &&
              record?.canonical_address_decode === true &&
              check.sourceUid === record.id &&
              expected.id !== record.id &&
              inventory.instructions[expected.id]?.scope === 'physical' &&
              expected.status === 0 &&
              expected.consumed === 4 &&
              rawBytes(comparison.input) &&
              expected.consumed * 2 === comparison.input.length &&
              checks.assemble?.expected === comparison.input &&
              checks.print,
            'ARM address witness lacks an independent source and canonical decode: ' + key
          );
        } else if (check.method === 'llvm-rejection') {
          assert(
            operation === 'assemble' &&
              row.scope === 'decoder-record' &&
              typeof check.source === 'string' &&
              check.source.trim() &&
              typeof check.llvmDiagnostic === 'string' &&
              check.llvmDiagnostic.trim() &&
              isDeepStrictEqual(expected, { accepted: false, used: 0, bytes: '' }),
            'assembly rejection lacks an independent decoder-record control: ' + key
          );
        } else if (operation === 'decode') {
          assert(
            expected.status === 0 &&
              row.decodeIds.includes(expected.id) &&
              Number.isSafeInteger(expected.consumed) &&
              expected.consumed > 0,
            'decode coverage requires a positive LLVM UID and length: ' + key
          );
        } else if (operation === 'assemble' && check.method === 'llvm-mc-operands') {
          assert(
            Number.isSafeInteger(expected.uid) &&
              expected.uid >= 0 &&
              Array.isArray(expected.operands) &&
              expected.operands.every((value) => typeof value === 'string') &&
              rawBytes(check.expectedBytes) &&
              rawBytes(check.observedBytes),
            'non-unique encoding needs exact LLVM operands and both byte sequences: ' + key
          );
        } else if (operation === 'assemble' || check.method === 'llvm-reassembly') {
          assert(rawBytes(expected), 'encoding coverage requires independent bytes: ' + key);
        } else {
          assert(
            typeof expected === 'string' && expected.trim(),
            'print coverage requires independent text: ' + key
          );
        }
        const rewriteRejected = rejection?.passed === false && operation === 'assemble';
        const pass = isDeepStrictEqual(check.expected, check.actual) && !rewriteRejected;
        const reason = rewriteRejected ? 'rewrite accepted a spelling rejected by LLVM' : check.reason;
        assert(pass || (typeof reason === 'string' && reason.length > 0), 'missing failure reason: ' + key);
        const status = pass ? 'pass' : 'fail';
        const prior = row.states[operation];
        if (prior.status === 'fail' || prior.evidence?.observed === 'fail') continue;
        row.states[operation] = {
          status: current ? status : 'historical',
          evidence: {
            artifact: evidence.artifact,
            caseIndex,
            observed: status,
            ...(status === 'fail' ? { reason } : {}),
          },
        };
      }
    }
  }
  const summary = { scopes: {}, operation: {}, open: 0 };
  for (const row of rows.values()) {
    summary.scopes[row.scope] = (summary.scopes[row.scope] || 0) + 1;
    let closed = row.scope !== 'unclassified';
    for (const [operation, state] of Object.entries(row.states)) {
      const counts = (summary.operation[operation] ??= {});
      counts[state.status] = (counts[state.status] || 0) + 1;
      closed &&= state.status === 'pass' || state.status === 'not-applicable';
    }
    if (!closed) ++summary.open;
  }
  return { summary, rows: Object.fromEntries(rows) };
}

export function acceptanceLedger(stage, manifest) {
  const fingerprint = acceptanceFingerprint(stage, manifest);
  const reports = {};
  for (const target of Object.keys(targets)) {
    const inventory = JSON.parse(checkedFile(stage, manifest, acceptanceInventory(target)));
    const path = 'audit/acceptance-' + target + '.json';
    const evidence = manifest.has(path) ? JSON.parse(checkedFile(stage, manifest, path)) : null;
    reports[target] = evaluateAcceptance(inventory, target, evidence, fingerprint, (artifact) =>
      checkedFile(stage, manifest, artifact)
    );
  }
  return { schema: 1, fingerprint, reports };
}

export function requireFullAcceptance(stage, manifest) {
  const ledger = acceptanceLedger(stage, manifest);
  for (const [target, { summary }] of Object.entries(ledger.reports))
    assert.equal(summary.open, 0, target + ' full ISA acceptance has open obligations');
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const [input, option] = process.argv.slice(2);
  assert(input && (!option || option === '--full'), 'usage: acceptance_gate.mjs STAGE [--full]');
  const stage = realpathSync(input);
  const manifest = readAcceptanceManifest(stage);
  if (option) requireFullAcceptance(stage, manifest);
  else console.log(JSON.stringify(acceptanceLedger(stage, manifest), null, 2));
}
