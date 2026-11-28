import assert from 'node:assert/strict';
import { evaluateAcceptance } from '../acceptance_gate.mjs';
import { readElfObject } from '../elf_acceptance.mjs';

const inventory = {
  schema: 1,
  llvm: '17.0.6',
  target: 'AArch64',
  instructions: [
    { id: 0, name: 'ADD', scope: 'physical', matcher: [] },
    { id: 1, name: 'MOVI', scope: 'public-pseudo', matcher: [{}] },
    {
      id: 2,
      name: 'COPY',
      scope: 'internal-pseudo',
      pseudo: true,
      parser_only: false,
      codegen_only: true,
      syntax: '',
      matcher: [],
    },
  ],
  aliases: [
    { name: 'Preferred', kind: 'instruction', result: 0, matcher: [{}], writers: [0] },
    { name: 'Spell', kind: 'mnemonic' },
  ],
  additional_encodings: [{ name: 'Alternative', result: 0 }],
};
const fingerprint = 'a'.repeat(64);
const oracle = { tool: 'llvm-mc', version: '17.0.6', binary: 'f'.repeat(64) };
const equal = (expected) => ({ expected, actual: expected });
const cases = [
  {
    key: 'instruction:0',
    checks: {
      decode: equal({ status: 0, id: 0, consumed: 4 }),
      print: equal('add x0, x1, x2'),
      assemble: equal('2000028b'),
    },
  },
  { key: 'instruction:1', checks: { assemble: equal('2000028b') } },
  { key: 'alias:Preferred', checks: { print: equal('alias'), assemble: equal('2000028b') } },
  { key: 'alias:Spell', checks: { assemble: equal('2000028b') } },
  {
    key: 'encoding:Alternative',
    checks: { decode: equal({ status: 0, id: 0, consumed: 4 }), print: equal('alias') },
  },
];
const evidence = { schema: 1, arch: 'aarch64', oracle, fingerprint, artifact: 'audit/evidence/mock.json' };
const evaluate = (ref = evidence, vectors = cases, scope = inventory) =>
  evaluateAcceptance(scope, 'aarch64', ref, fingerprint, () =>
    Buffer.from(
      JSON.stringify({ schema: 1, arch: 'aarch64', oracle, fingerprint: ref.fingerprint, cases: vectors })
    )
  );

assert.equal(evaluate().summary.open, 0);
assert.equal(evaluate(null).summary.open, 5);
assert.equal(evaluate({ ...evidence, fingerprint: 'b'.repeat(64) }).summary.open, 5);
assert.equal(
  evaluate({ ...evidence, fingerprint: null }).rows['instruction:0'].states.decode.status,
  'historical'
);
assert.equal(evaluate(evidence, cases.slice(0, 4)).summary.open, 1);
assert.equal(evaluate().rows['instruction:1'].states.decode.status, 'not-applicable');
assert.throws(
  () => evaluate(evidence, [...cases, { key: 'instruction:2', checks: { assemble: equal('2000028b') } }]),
  /unexpected oracle operation/
);
assert.throws(
  () => evaluate(evidence, [...cases, { key: 'alias:Typo', checks: { assemble: equal('2000028b') } }]),
  /unknown or empty oracle obligation/
);
const failure = {
  key: 'instruction:0',
  checks: { print: { expected: 'add', actual: '', reason: 'empty format' } },
};
const failed = evaluate(evidence, [failure, ...cases]);
assert.equal(failed.summary.open, 1);
assert.equal(failed.rows['instruction:0'].states.print.evidence.reason, 'empty format');
assert.throws(
  () =>
    evaluate(evidence, [
      ...cases,
      {
        key: 'instruction:0',
        checks: { decode: { expected: { status: 0, id: 0, consumed: 4 }, actual: null } },
      },
    ]),
  /missing failure reason/
);
assert.throws(
  () =>
    evaluate(evidence, cases, {
      ...inventory,
      instructions: [...inventory.instructions.slice(0, 2), { ...inventory.instructions[2], matcher: [{}] }],
    }),
  /internal exclusion lacks compiler-only provenance/
);
console.log('acceptance ledger: complete, missing, historical, invalid and failing comparisons passed');

const rewrite = {
  ...cases[2],
  classification: 'frontend-rewrite',
  printerRole: 'suppressed-in-witness',
  rejection: { source: 'wide x0, x1', llvm: 'error: invalid operand', passed: true },
};
const rewrittenCases = cases.map((row) => (row.key === rewrite.key ? rewrite : row));
assert.equal(evaluate(evidence, rewrittenCases).rows[rewrite.key].applicability.kind, 'frontend-rewrite');
assert.equal(evaluate(evidence, rewrittenCases).summary.open, 0);
const incorrectRewrite = { ...rewrite, rejection: { ...rewrite.rejection, passed: false } };
assert.equal(
  evaluate(
    evidence,
    rewrittenCases.map((row) => (row.key === rewrite.key ? incorrectRewrite : row))
  ).rows[rewrite.key].states.assemble.status,
  'fail'
);
assert.throws(
  () =>
    evaluate(
      evidence,
      rewrittenCases.map((row) => (row.key === rewrite.key ? { ...rewrite, rejection: undefined } : row))
    ),
  /independently rejected spelling/
);

const directives = {
  ...inventory,
  instructions: [
    ...inventory.instructions,
    { id: 3, name: 'EmitWord', scope: 'public-directive', syntax: '.word $code', namespace: 'AArch64' },
    { id: 4, name: 'ADDWideClass', scope: 'codegen-encoding', codegen_only: true, canonical_candidates: [0] },
  ],
};
const extraChecks = [
  { key: 'instruction:3', checks: { assemble: equal('2000028b') } },
  { key: 'instruction:4', checks: cases[0].checks },
];
const extended = evaluate(evidence, [...cases, ...extraChecks], directives);
assert.equal(extended.summary.open, 0);
assert.equal(extended.rows['instruction:3'].states.decode.status, 'not-applicable');
const invalidEncoding = {
  ...extraChecks[1],
  checks: {
    ...extraChecks[1].checks,
    decode: equal({ status: 0, id: 4, consumed: 4 }),
  },
};
assert.throws(
  () => evaluate(evidence, [...cases, extraChecks[0], invalidEncoding], directives),
  /positive LLVM UID/
);

// llvm-mc 17.0.6 -triple=aarch64 -filetype=obj, with the source preserved below.
const tlsObject = Buffer.from(
  [
    'f0VMRgIBAQAAAAAAAAAAAAEAtwABAAAAAAAAAAAAAAAAAAAAAAAAANAAAAAAAAAAAAAAAEAAAAAAAEAA',
    'BQABACAAP9YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIwAAAAAAAgAAAAAAAAAAAAAAAAAAAAAA',
    'DAAAABYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA5AgAAAgAAAAAAAAAAAAAAAC5yZWxhLnRleHQA',
    'c3ltYm9sAC5zdHJ0YWIALnN5bXRhYgAkeC4wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATAAAAAwAAAAAAAAAAAAAAAAAAAAAAAACoAAAA',
    'AAAAACgAAAAAAAAAAAAAAAAAAAABAAAAAAAAAAAAAAAAAAAABgAAAAEAAAAGAAAAAAAAAAAAAAAAAAAA',
    'QAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAABAAAAAAAAAAAAAAAAAAAAAEAAAAEAAAAQAAAAAAAAAAAAAAA',
    'AAAAAJAAAAAAAAAAGAAAAAAAAAAEAAAAAgAAAAgAAAAAAAAAGAAAAAAAAAAbAAAAAgAAAAAAAAAAAAAA',
    'AAAAAAAAAABIAAAAAAAAAEgAAAAAAAAAAQAAAAIAAAAIAAAAAAAAABgAAAAAAAAA',
  ].join(''),
  'base64'
);
const tlsModel = {
  bytes: '20003fd6',
  relocations: [{ offset: 0, kind: 569, target: { external: 'symbol' }, addend: '0' }],
};
assert.deepEqual(readElfObject(tlsObject, 'aarch64'), tlsModel);
assert.throws(() => readElfObject(tlsObject, 'riscv64'), /class or target/);
assert.throws(() => readElfObject(tlsObject.subarray(0, 200), 'aarch64'), /exceeds the file/);
const tlsRecord = {
  id: 0,
  name: 'TLSDESCCALL',
  namespace: 'AArch64',
  scope: 'public-directive',
  pseudo: true,
  codegen_only: true,
  syntax: '.tlsdesccall $sym',
};
const tlsInventory = { ...inventory, instructions: [tlsRecord], aliases: [], additional_encodings: [] };
const tlsWitness = {
  record: tlsRecord.name,
  triple: 'aarch64',
  features: [],
  address: '0',
  source: 'audit/evidence/tls.s',
  llvmObject: 'audit/evidence/tls.o',
  llvmTrace: 'audit/evidence/tls.log',
  publicResult: 'audit/evidence/observation.json',
};
const tlsInput = ['.tlsdesccall symbol', 'blr x1'];
const compiler = 'd'.repeat(64);
const tlsObservation = {
  schema: 1,
  candidateFingerprint: fingerprint,
  compilerSHA256: compiler,
  record: tlsRecord.name,
  triple: tlsWitness.triple,
  features: [],
  address: '0',
  statements: tlsInput,
  status: 0,
  statementIndex: tlsInput.length,
  ...tlsModel,
};
function evaluateObject(assembly, observation = tlsObservation) {
  const files = new Map([
    [
      evidence.artifact,
      JSON.stringify({ ...evidence, cases: [{ key: 'instruction:0', checks: { assemble: assembly } }] }),
    ],
    [tlsWitness.source, tlsInput.join('\n') + '\n'],
    [tlsWitness.llvmTrace, '  // <MCInst #0 TLSDESCCALL\n'],
    [tlsWitness.llvmObject, tlsObject],
    [tlsWitness.publicResult, JSON.stringify(observation)],
    ['TOOLS.sha256', 'tblgen hash omitted in fixture\n' + compiler + '  /xs\n'],
  ]);
  return evaluateAcceptance(tlsInventory, 'aarch64', evidence, fingerprint, (path) => {
    assert(files.has(path), path);
    return Buffer.from(files.get(path));
  });
}
const tlsCheck = { method: 'llvm-elf-object', object: tlsWitness, ...equal(tlsModel) };
assert.equal(evaluateObject(tlsCheck).summary.open, 0);
assert.throws(() => evaluateObject(equal(tlsModel.bytes)), /requires LLVM ELF relocation evidence/);
assert.throws(
  () => evaluateObject(tlsCheck, { ...tlsObservation, candidateFingerprint: 'b'.repeat(64) }),
  /mismatched candidate/
);
const changedRelocation = {
  bytes: tlsModel.bytes,
  relocations: [{ ...tlsModel.relocations[0], addend: '1' }],
};
assert.equal(
  evaluateObject(
    { ...tlsCheck, actual: changedRelocation, reason: 'wrong relocation addend' },
    { ...tlsObservation, ...changedRelocation }
  ).rows['instruction:0'].states.assemble.status,
  'fail'
);
assert.throws(
  () => evaluateObject({ ...tlsCheck, actual: changedRelocation }),
  /does not use the candidate result/
);

const machineOperands = equal({ uid: 0, operands: ['Reg:1', 'Imm:1'] });
const nonUnique = {
  ...cases[0],
  checks: {
    ...cases[0].checks,
    assemble: {
      ...machineOperands,
      method: 'llvm-mc-operands',
      expectedBytes: '2000028b',
      observedBytes: '2004028b',
    },
  },
};
assert.equal(evaluate(evidence, [nonUnique, ...cases.slice(1)]).summary.open, 0);

const x86 = {
  schema: 1,
  llvm: '17.0.6',
  target: 'X86',
  instructions: [
    {
      id: 0,
      name: 'NoEncoding',
      namespace: 'X86',
      scope: 'internal-pseudo',
      pseudo: false,
      codegen_only: true,
      parser_only: false,
      syntax: '',
      matcher: [],
      x86_form: 'Pseudo',
      assembler_visible: false,
      force_decode: false,
    },
    {
      id: 1,
      name: 'Prefix',
      namespace: 'X86',
      scope: 'public-prefix',
      x86_form: 'PrefixByte',
      assembler_visible: true,
      syntax: 'prefix',
      matcher: [{}],
    },
  ],
  aliases: [],
  additional_encodings: [],
};
const x86Result = evaluateAcceptance(x86, 'x86', null, fingerprint, () => {});
assert.deepEqual(
  Object.values(x86Result.rows['instruction:0'].states).map((value) => value.status),
  ['not-applicable', 'not-applicable', 'not-applicable']
);
assert.deepEqual(
  Object.values(x86Result.rows['instruction:1'].states).map((value) => value.status),
  ['not-applicable', 'not-applicable', 'missing']
);
assert.throws(
  () =>
    evaluateAcceptance(
      { ...x86, instructions: [{ ...x86.instructions[0], force_decode: true }, x86.instructions[1]] },
      'x86',
      null,
      fingerprint,
      () => {}
    ),
  /compiler-only provenance/
);

const unencodedArm = {
  id: 0,
  name: 'InternalCodeGenRecord',
  namespace: 'ARM',
  scope: 'internal-pseudo',
  pseudo: false,
  codegen_only: true,
  parser_only: false,
  syntax: '',
  matcher: [],
  has_encoding_bits: false,
  assembler_visible: false,
};
const arm = {
  schema: 1,
  llvm: '17.0.6',
  target: 'ARM',
  instructions: [unencodedArm],
  aliases: [],
  additional_encodings: [],
};
const evaluateArm = (record) =>
  evaluateAcceptance({ ...arm, instructions: [record] }, 'arm', null, fingerprint, () => {});
assert.deepEqual(
  Object.values(evaluateArm(unencodedArm).rows['instruction:0'].states).map((value) => value.status),
  ['not-applicable', 'not-applicable', 'not-applicable']
);
for (const inadmissible of [
  { has_encoding_bits: true },
  { has_encoding_bits: undefined },
  { assembler_visible: true },
  { syntax: 'public' },
  { matcher: [{}] },
  { codegen_only: false },
]) {
  assert.throws(() => evaluateArm({ ...unencodedArm, ...inadmissible }), /compiler-only provenance/);
}

const armBoundaries = {
  ...arm,
  instructions: [
    {
      id: 0,
      name: 'UserStore',
      scope: 'physical',
      matcher: [{}],
      numeric_assembly_rejection: 'system-store-writeback',
    },
    { id: 1, name: 'AddressSource', scope: 'physical', matcher: [{}], canonical_address_decode: true },
    { id: 2, name: 'ArithmeticDecode', scope: 'physical', matcher: [{}] },
  ],
};
const armEvidence = { ...evidence, arch: 'arm' };
const evaluateArmBoundaries = (vectors, scope = armBoundaries) =>
  evaluateAcceptance(scope, 'arm', armEvidence, fingerprint, () =>
    JSON.stringify({ ...armEvidence, cases: vectors })
  );
const armReject = {
  key: 'instruction:0',
  input: '030069e8',
  assembly: 'stmda r9!, {r0, r1} ^',
  checks: {
    decode: equal({ status: 0, id: 0, consumed: 4 }),
    print: equal('stmda r9!, {r0, r1} ^'),
    assemble: {
      method: 'llvm-arm-numeric-rejection',
      source: 'stmda r9!, {r0, r1} ^',
      llvmDiagnostic: 'error: system STM cannot have writeback register',
      ...equal({ status: 4, used: 0, bytes: '' }),
    },
  },
};
const armAddress = {
  key: 'instruction:1',
  input: '00208fe2',
  checks: {
    decode: {
      method: 'llvm-arm-canonical-address',
      sourceUid: 1,
      ...equal({ status: 0, id: 2, consumed: 4 }),
    },
    print: equal('add r2, pc, #0'),
    assemble: equal('00208fe2'),
  },
};
const armResult = evaluateArmBoundaries([armReject, armAddress]);
assert.equal(armResult.summary.open, 1);
assert.equal(armResult.rows[armReject.key].states.assemble.status, 'pass');
assert.equal(armResult.rows[armAddress.key].states.decode.status, 'pass');
const mismatchedAddress = { ...armAddress, input: '01208fe2' };
assert.throws(() => evaluateArmBoundaries([mismatchedAddress]), /independent source and canonical decode/);
const missingDecode = { ...armReject, checks: { assemble: armReject.checks.assemble } };
assert.throws(() => evaluateArmBoundaries([missingDecode]), /matching raw decode witness/);
const unsupportedRejection = {
  ...armBoundaries,
  instructions: [
    { ...armBoundaries.instructions[0], numeric_assembly_rejection: undefined },
    ...armBoundaries.instructions.slice(1),
  ],
};
assert.throws(() => evaluateArmBoundaries([armReject], unsupportedRejection), /generated provenance/);

const decoderRecord = {
  id: 2,
  name: 'Forced',
  namespace: 'X86',
  scope: 'decoder-record',
  pseudo: false,
  parser_only: false,
  codegen_only: false,
  x86_form: 'MRMSrcReg',
  assembler_visible: false,
  force_decode: true,
  matcher: [],
};
const loweringRecord = {
  ...decoderRecord,
  id: 3,
  name: 'CompilerWrapper',
  scope: 'codegen-lowering',
  codegen_only: true,
  force_decode: false,
};
const x86Lowering = {
  ...x86,
  instructions: [
    ...x86.instructions,
    decoderRecord,
    loweringRecord,
    { id: 4, name: 'Canonical', namespace: 'X86', scope: 'physical', matcher: [{}] },
    { id: 5, name: 'Other', namespace: 'X86', scope: 'physical', matcher: [{}] },
  ],
};
const x86Evidence = { ...evidence, arch: 'x86' };
const evalX86 = (vectors, scope = x86Lowering) =>
  evaluateAcceptance(scope, 'x86', x86Evidence, fingerprint, () =>
    JSON.stringify({ ...x86Evidence, cases: vectors })
  );
const reject = {
  key: 'instruction:2',
  checks: {
    assemble: {
      method: 'llvm-rejection',
      source: 'forced spelling',
      llvmDiagnostic: 'error: invalid operand',
      ...equal({ accepted: false, used: 0, bytes: '' }),
    },
  },
};
assert.equal(evalX86([reject]).rows[reject.key].states.assemble.status, 'pass');
const rejectBefore = structuredClone(reject);
rejectBefore.checks.assemble.actual = { accepted: true, used: 1, bytes: '90' };
rejectBefore.checks.assemble.reason = 'assembly unexpectedly emitted a byte';
assert.equal(evalX86([rejectBefore]).rows[reject.key].states.assemble.status, 'fail');
assert.throws(() => evalX86([{ ...reject, key: 'instruction:4' }]), /decoder-record control/);
assert.throws(
  () =>
    evalX86([reject], {
      ...x86Lowering,
      instructions: x86Lowering.instructions.map((row) =>
        row.id === 2 ? { ...row, force_decode: false } : row
      ),
    }),
  /lacks LLVM provenance/
);

const lower = {
  key: 'instruction:3',
  lowering: {
    kind: 'prefix-stream',
    source: { id: 3, name: 'CompilerWrapper', operands: ['Reg:12'] },
    canonical: 4,
    mode: 64,
    syntax: 1,
    input: 'f0669090',
    assemblySource: 'prefix canonical',
    oracleRecords: [
      { uid: 1, name: 'Prefix', operands: [] },
      { uid: 4, name: 'Canonical', operands: ['Reg:12'] },
    ],
  },
  checks: {
    decode: {
      method: 'llvm-lowered-stream',
      ...equal({
        status: 0,
        consumed: 4,
        records: [
          { id: 1, consumed: 1 },
          { id: 4, consumed: 3 },
        ],
      }),
    },
    print: {
      method: 'llvm-lowered-stream',
      ...equal([
        { id: 1, text: 'prefix' },
        { id: 4, text: 'canonical' },
      ]),
    },
    assemble: { method: 'llvm-lowered-stream', ...equal('f0669090') },
  },
};
assert(Object.values(evalX86([lower]).rows[lower.key].states).every((value) => value.status === 'pass'));
assert.throws(
  () =>
    evalX86([lower], {
      ...x86Lowering,
      instructions: x86Lowering.instructions.map((row) =>
        row.id === 3 ? { ...row, assembler_visible: true, matcher: [{}] } : row
      ),
    }),
  /lacks LLVM provenance/
);
const noPrefix = structuredClone(lower);
noPrefix.checks.decode.actual = { status: 0, consumed: 3, records: [{ id: 4, consumed: 3 }] };
noPrefix.checks.decode.reason = 'the decoder lost the prefix byte';
assert.equal(evalX86([noPrefix]).rows[lower.key].states.decode.status, 'fail');
const falseStream = structuredClone(lower);
falseStream.checks.decode.expected = { status: 0, consumed: 4, records: [{ id: 4, consumed: 4 }] };
assert.throws(() => evalX86([falseStream]), /full byte consumption/);
const badTarget = structuredClone(lower);
badTarget.lowering.canonical = 5;
assert.throws(() => evalX86([badTarget]), /invalid prefixes, target or record lengths/);
const badLength = structuredClone(lower);
badLength.checks.decode.expected.records[1].consumed = 2;
assert.throws(() => evalX86([badLength]), /invalid prefixes, target or record lengths/);
const badSource = structuredClone(lower);
badSource.lowering.source.id = 4;
assert.throws(() => evalX86([badSource]), /mode-specific LLVM source record/);
const noPrefixText = structuredClone(lower);
noPrefixText.checks.print.expected = [{ id: 4, text: 'canonical' }];
assert.throws(() => evalX86([noPrefixText]), /complete stream in order/);
const noTypedPrefix = structuredClone(lower);
noTypedPrefix.lowering.oracleRecords = noTypedPrefix.lowering.oracleRecords.slice(1);
assert.throws(() => evalX86([noTypedPrefix]), /complete typed LLVM stream/);
console.log('X86 lowering, prefix streams and decoder-record rejection controls passed');
const noCompilerTrace = structuredClone(lower);
noCompilerTrace.lowering.kind = 'compiler-expansion';
assert.throws(() => evalX86([noCompilerTrace]), /pinned LLVM lowering evidence/);
