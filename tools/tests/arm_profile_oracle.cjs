// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent ARM profile, CDE bank and public configuration regression oracle.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const { join, resolve } = require('node:path');
const { spawnSync } = require('node:child_process');
const { createHash } = require('node:crypto');

const [graph, output, witnessStage] = process.argv.slice(2);
assert(
  graph && output,
  'Usage: node tools/tests/arm_profile_oracle.cjs <staged-xs-graph> <external-output-dir> [candidate-with-arm-evidence]'
);
const stage = fs.realpathSync(graph);
const p = resolve(output);
assert(
  process.env.XDA_ORACLE_LLVM_MC && process.env.XS_BIN && process.env.XS_LIB_ROOT,
  'Set XDA_ORACLE_LLVM_MC, XS_BIN and XS_LIB_ROOT'
);
fs.mkdirSync(p, { recursive: true });
const mc = process.env.XDA_ORACLE_LLVM_MC;
const xs = process.env.XS_BIN;
const version = spawnSync(mc, ['--version'], { encoding: 'utf8' });
if (version.error) throw version.error;
assert.equal(version.status, 0, version.stderr);
assert.match(version.stdout, /LLVM version 17\.0\.6\b/);
const probes = [];
function run(args, stdin) {
  const result = spawnSync(mc, args, { input: stdin + '\n', encoding: 'utf8', timeout: 20000 });
  if (result.error) throw result.error;
  return result;
}
function oracle(triple, flags, text, rawExpected) {
  const args = ['-triple=' + triple + '-none-eabi', '-mattr=' + flags.join(','), '-show-inst'];
  const assembled = run([...args, '-show-encoding'], text);
  const m = assembled.stdout.match(/encoding: \[([^\]]+)\]/);
  const raw =
    m?.[1]
      .split(',')
      .map((x) => x.trim().slice(2))
      .join('') ||
    rawExpected ||
    '';
  const asmID = Number(assembled.stdout.match(/<MCInst #(\d+)/)?.[1]) || 0;
  const decodedResult = raw
    ? run(
        [...args, '-disassemble'],
        raw
          .match(/../g)
          .map((x) => '0x' + x)
          .join(' ')
      )
    : null;
  // llvm-mc can recover by interpreting a trailing Thumb halfword after
  // warning about the initial invalid word. This is not the same instruction.
  const rawMatches = [...(decodedResult?.stdout || '').matchAll(/^\s*(\S[^\n]*?)\s+@ <MCInst #(\d+)/gm)];
  const decodeDiagnostics = decodedResult?.stderr;
  if (decodedResult) assert.equal(decodedResult.status, 0, decodeDiagnostics);
  const invalid = /invalid instruction encoding|potentially undefined/.test(decodeDiagnostics || '');
  if (decodeDiagnostics?.trim()) assert(invalid, decodeDiagnostics);
  const decoder = rawMatches.length === 1 && !invalid ? rawMatches[0] : null;
  const decID = Number(decoder?.[2]) || 0;
  return {
    args,
    accepted: assembled.status === 0,
    asmID,
    raw,
    decID,
    decodedText: decoder?.[1],
    diagnostics: assembled.stderr,
    decodeDiagnostics,
  };
}
const v8M = 'armv8.1-m.main',
  tripleM = 'thumbv8.1m.main';
const securityOnly = ['-fpregs', '-vfp2', '-mve'];
const fpOnly = ['+fp-armv8', '-8msecext'];
for (const mnem of ['vldr', 'vstr'])
  for (const name of ['fpcxtns', 'fpcxts', 'fpscr', 'fpscr_nzcvqc', 'p0', 'vpr'])
    for (const addr of ['[r1,#8]', '[r0,#-0]!', '[r5],#4']) {
      const source = mnem + ' ' + name + ', ' + addr;
      const maximal = oracle(tripleM, ['+fp-armv8', '+mve'], source);
      assert(maximal.accepted && maximal.decID === maximal.asmID, source + JSON.stringify(maximal));
      for (const setup of [
        {
          flags: securityOnly,
          features: [],
          filter: '',
          group: 'secure without FP',
          registers: ['fpcxtns', 'fpcxts'],
        },
        {
          flags: fpOnly,
          features: ['fp-armv8'],
          filter: 'without-secure',
          group: 'FP without secure',
          registers: ['fpscr', 'fpscr_nzcvqc'],
        },
        {
          flags: ['+fp-armv8'],
          features: ['fp-armv8'],
          filter: '',
          group: 'secure with FP',
          registers: ['fpcxtns', 'fpcxts', 'fpscr', 'fpscr_nzcvqc'],
        },
        {
          flags: ['+mve'],
          features: ['mve'],
          filter: '',
          group: 'secure with MVE',
          registers: ['fpcxtns', 'fpcxts', 'fpscr', 'fpscr_nzcvqc', 'p0', 'vpr'],
        },
      ]) {
        const expected = oracle(tripleM, setup.flags, source, maximal.raw);
        const expectedAssemblyStatus = setup.registers.includes(name) ? 0 : 1;
        probes.push({
          profile: v8M,
          mode: 'thumb',
          source,
          features: setup.features,
          filter: setup.filter,
          group: setup.group,
          expected,
          expectedAssemblyStatus,
        });
      }
    }
const rgpr = [
  ['mrs sp, r10_fiq', 0, 1],
  ['qasx sp, r7, r6', 0, 1],
  ['qasx r5, sp, r6', 0, 1],
  ['qasx r5, r7, sp', 0, 1],
  ['shadd16 sp, r7, r6', 0, 1],
  ['shadd8 sp, r7, r6', 0, 1],
  ['qasx pc, r7, r6', 4, 4],
  ['qasx r5, r7, r6', 0, 0],
];
for (const [profile, triple] of [
  ['armv8-a', 'thumbv8a'],
  ['armv7-a', 'thumbv7a'],
  ['armv7e-m', 'thumbv7em'],
  [v8M, tripleM],
])
  for (const [source, v8aStatus, otherStatus] of rgpr) {
    const features = ['dsp', 'virtualization'];
    const expected = oracle(
      triple,
      features.map((x) => '+' + x),
      source
    );
    probes.push({
      profile,
      mode: 'thumb',
      source,
      features,
      group: 'rGPR',
      filter: '',
      expected,
      expectedAssemblyStatus: profile === 'armv8-a' ? v8aStatus : otherStatus,
    });
  }
for (const source of [
  'vldr.16 s0, [r0, #-0]',
  'vmov.f16 s0, r0',
  'vmov.f16 r0, s0',
  'vstr.16 s0, [r0, #-0]',
]) {
  const expected = oracle('armv8.9a', ['+fullfp16'], source);
  assert(expected.accepted && expected.decID === expected.asmID, source);
  probes.push({
    profile: 'armv8.9-a',
    mode: 'a32',
    source,
    features: ['fullfp16'],
    group: 'explicit FPRegs16 closure',
    filter: '',
    expected,
  });
}

// One independently pinned witness per CDE instruction record.
const cdeWitnesses = [
  ['cx1 p1, r1, #1420', '0bee0c11', 774, []],
  ['cx1a p1, r1, #1420', '0bfe0c11', 775, []],
  ['cx1d p0, r8, r9, #1491', '0beed380', 776, []],
  ['cx1da p0, r8, r9, #1491', '0bfed380', 777, []],
  ['cx2 p1, r1, r11, #396', '7bee0c11', 778, []],
  ['cx2a p1, r1, r11, #396', '7bfe0c11', 779, []],
  ['cx2d p0, r8, r9, r2, #467', '72eed380', 780, []],
  ['cx2da p0, r8, r9, r2, #467', '72fed380', 781, []],
  ['cx3 p1, r1, r11, r10, #12', '9bee81a1', 782, []],
  ['cx3a p1, r1, r11, r10, #12', '9bfe81a1', 783, []],
  ['cx3d p0, r8, r9, r2, r1, #19', 'a2ee7810', 784, []],
  ['cx3da p0, r8, r9, r2, r1, #19', 'a2fe7810', 785, []],
  ['vcx1a p5, d9, #1416', '2bfd0895', 786, ['fp-armv8']],
  ['vcx1a p5, s9, #1416', '6bfc0845', 787, ['fp-armv8']],
  ['vcx1a p5, q2, #1416', '2bfc4845', 788, ['mve']],
  ['vcx1 p5, d9, #1416', '2bed0895', 789, ['fp-armv8']],
  ['vcx1 p5, s9, #1416', '6bec0845', 790, ['fp-armv8']],
  ['vcx1 p5, q2, #1416', '2bec4845', 791, ['mve']],
  ['vcx2a p6, d2, d11, #33', '38fd1b26', 792, ['fp-armv8']],
  ['vcx2a p5, s9, s18, #8', '72fc0945', 793, ['fp-armv8']],
  ['vcx2a p5, q2, q3, #8', '32fc4645', 794, ['mve']],
  ['vcx2 p6, d2, d11, #33', '38ed1b26', 795, ['fp-armv8']],
  ['vcx2 p5, s9, s18, #8', '72ec0945', 796, ['fp-armv8']],
  ['vcx2 p5, q2, q3, #8', '32ec4645', 797, ['mve']],
  ['vcx3a p6, d2, d12, d11, #1', '8cfd1b26', 798, ['fp-armv8']],
  ['vcx3a p5, s9, s19, s18, #0', 'c9fc8945', 799, ['fp-armv8']],
  ['vcx3a p5, q2, q4, q3, #8', '88fd4645', 800, ['mve']],
  ['vcx3 p6, d2, d12, d11, #1', '8ced1b26', 801, ['fp-armv8']],
  ['vcx3 p5, s9, s19, s18, #0', 'c9ec8945', 802, ['fp-armv8']],
  ['vcx3 p5, q2, q4, q3, #8', '88ed4645', 803, ['mve']],
];
for (const [source, bytes, id, requiredFeatures] of cdeWitnesses) {
  const features = Array.from({ length: 8 }, (_, i) => 'cdecp' + i).concat(requiredFeatures);
  const expected = oracle(
    tripleM,
    features.map((x) => '+' + x),
    source
  );
  assert(
    expected.accepted && expected.raw === bytes && expected.decID === id && expected.asmID === id,
    source
  );
  probes.push({
    profile: v8M,
    mode: 'thumb',
    source,
    features,
    group: 'CDE instruction records',
    filter: '',
    expected,
  });
}

function addControl(profile, triple, mode, bank, source, expectedAssemblyStatus, diagnostic) {
  const feature = 'cdecp' + bank;
  const expected = oracle(triple, ['+' + feature], source);
  if (diagnostic) assert.match(expected.diagnostics, diagnostic);
  if (expectedAssemblyStatus === 1 && !diagnostic)
    assert.match(expected.diagnostics, /must be configured as (CDE|GCP)/);
  probes.push({
    profile,
    mode,
    source,
    features: [feature],
    group: 'CDE/GCP bank ' + bank,
    filter: '',
    expected,
    expectedAssemblyStatus,
  });
}
for (let bank = 0; bank < 8; bank++) {
  const other = (bank + 1) % 8;
  const cde = (n) => (n === bank ? 0 : 1);
  const gcp = (n) => (n === bank ? 1 : 0);
  const controls = new Map([
    ['cx1 p0, r1, #0', cde(0)],
    ['cx1 p1, r1, #1420', cde(1)],
    ['cx1 p7, r10, #8191', cde(7)],
    ['cx1 p8, r1, #0', 4],
    ['cx1 p1, sp, #8', 4],
    ['cx1 p1, r1, #8192', 4],
    ['cx1d p0, r8, r9, #1491', cde(0)],
    ['cx1d p0, r7, r8, #1491', 4],
    ['cx1d p0, r12, sp, #1491', 4],
    ['cdp p0, #0, c1, c2, c3, #0', gcp(0)],
    ['cdp p1, #0, c1, c2, c3, #0', gcp(1)],
    ['cx1 p' + bank + ', r1, #17', 0],
    ['cx1 p' + other + ', r1, #17', 1],
    ['cdp p' + bank + ', #0, c1, c2, c3, #0', 1],
    ['cdp p' + other + ', #0, c1, c2, c3, #0', 0],
    ['cx1d p' + other + ', r7, r8, #1491', 4],
  ]);
  for (const [source, status] of controls) addControl(v8M, tripleM, 'thumb', bank, source, status);
}
for (const [source, status, diagnostic] of [
  ['cdp p0, #0, c1, c2, c3, #0', 0],
  ['ldrexd r0, r1, [r2]', 0],
  ['ldrexd r12, sp, [r3]', 0],
  ['ldrexd r1, r2, [r3]', 4, /invalid operand|destination operands must be sequential/],
])
  addControl('armv7-a', 'armv7a', 'a32', 0, source, status, diagnostic);
addControl('armv7-a', 'thumbv7a', 'thumb', 0, 'ldrexd r1, r2, [r3]', 0);
addControl('armv7-a', 'thumbv7a', 'thumb', 0, 'swp r0, r1, [r2]', 1, /requires: arm-mode/);
addControl('armv7-a', 'armv7a', 'a32', 0, 'tbb [r0,r1]', 1, /requires: thumb2/);

assert.equal(probes.length, 340);

// Exercise each boundary with the instruction's normal and disabled profile.
// The labels describe xda's diagnostic contract. LLVM provides the independent
// accept/reject decision, bytes, decoded identity and canonical text.
const operandFamilies = [
  [
    'imm12',
    'thumbv7a',
    'armv7-a',
    [],
    'thumbv5te',
    'armv5te',
    [],
    [
      ['ldr.w r8, [r9, #0]', 0],
      ['ldr.w r8, [r9, #4095]', 0],
      ['ldr.w r8, [r9, #4096]', 5],
      ['ldr.w pc, [pc, #4096]!', 4],
    ],
  ],
  [
    'scaled doubleword',
    'thumbv7a',
    'armv7-a',
    [],
    'thumbv5te',
    'armv5te',
    [],
    [
      ['ldrd r0, r1, [r2, #-1020]', 0],
      ['ldrd r0, r1, [r2, #1020]', 0],
      ['ldrd r0, r1, [r2, #1024]', 5],
      ['ldrd r0, r1, [r2, #1021]', 5],
      ['ldrd pc, r1, [r2, #1024]', 4],
    ],
  ],
  [
    'bitfield endpoint',
    'thumbv7a',
    'armv7-a',
    [],
    'thumbv5te',
    'armv5te',
    [],
    [
      ['bfi r8, r9, #0, #32', 0],
      ['bfi r8, r9, #31, #1', 0],
      ['bfi r8, r9, #31, #2', 5],
      ['bfi r8, r9, #32, #1', 5],
      ['bfi r8, r9, #0, #0', 5],
      ['bfi r8, r9, r2, #1', 4],
      ['bfi pc, r9, #31, #2', 4],
    ],
  ],
  [
    'exclusive register pair',
    'armv7a',
    'armv7-a',
    [],
    null,
    null,
    [],
    [
      ['ldrexd r0, r1, [r2]', 0],
      ['ldrexd r12, sp, [r2]', 0],
      ['ldrexd r1, r2, [r3]', 4],
      ['ldrexd r0, r2, [r3]', 4],
    ],
  ],
  [
    'MVE widening immediate',
    tripleM,
    v8M,
    ['+mve'],
    tripleM,
    v8M,
    ['-mve'],
    [
      ['vshllb.s8 q0, q1, #1', 0],
      ['vshllb.s8 q0, q1, #8', 0],
      ['vshllb.s8 q0, q1, #9', 4],
      ['vshllb.s8 q9, q1, #9', 4],
    ],
  ],
  [
    'CDE immediate and bank',
    tripleM,
    v8M,
    ['+cdecp1'],
    tripleM,
    v8M,
    ['+cdecp0'],
    [
      ['cx1 p1, r1, #0', 0],
      ['cx1 p1, r1, #8191', 0],
      ['cx1 p1, r1, #8192', 4],
      ['cx1 p1, sp, #8192', 4],
    ],
  ],
];
for (const [
  group,
  onTriple,
  onProfile,
  onFlags,
  offTriple,
  offProfile,
  offFlags,
  sources,
] of operandFamilies) {
  const mode = onTriple.startsWith('thumb') ? 'thumb' : 'a32';
  for (const [source, status] of sources) {
    for (const [triple, profile, flags, active] of [
      [onTriple, onProfile, onFlags, true],
      [offTriple, offProfile, offFlags, false],
    ]) {
      if (!triple) continue; // LLVM also accepts LDREXD in older A32 configurations.
      const expectedAssemblyStatus = !active && status === 0 ? 1 : status;
      const expected = oracle(triple, flags, source);
      const features = flags.filter((flag) => flag.startsWith('+')).map((flag) => flag.slice(1));
      probes.push({
        group,
        profile,
        mode,
        features,
        source,
        filter: '',
        expected,
        expectedAssemblyStatus,
        diagnostic: { 0: 'none', 1: 'feature', 4: 'operand', 5: 'range' }[expectedAssemblyStatus],
      });
    }
  }
}
function matcherWitnesses(candidate) {
  const manifest = new Map(
    fs
      .readFileSync(join(candidate, 'SHA256SUMS'), 'utf8')
      .trim()
      .split('\n')
      .map((line) => [line.slice(66), line.slice(0, 64)])
  );
  const checked = (path) => {
    const bytes = fs.readFileSync(join(candidate, path));
    assert.equal(createHash('sha256').update(bytes).digest('hex'), manifest.get(path), path);
    return JSON.parse(bytes);
  };
  const meta = checked('audit/acceptance-arm.json');
  const proof = checked(meta.artifact);
  assert.equal(meta.fingerprint, proof.fingerprint);
  const inventory = checked('audit/arm/acceptance-inventory.json');
  assert.equal(inventory.llvm, '17.0.6');
  const physical = inventory.instructions.filter((row) => row.scope === 'physical');
  const generatedAliases = new Map(inventory.aliases.map((row) => ['alias:' + row.name, row]));
  const equivalentAliases = new Map();
  const domains = new Map();
  const source = new Map();
  for (const row of proof.cases) {
    const uid = /^instruction:(\d+)$/.exec(row.key)?.[1];
    const text = row.source ?? row.assembly;
    const assembled = row.checks?.assemble;
    const alias = generatedAliases.get(row.key);
    if (
      alias?.kind === 'instruction' &&
      row.classification === 'applicable' &&
      row.canonicalIdentity?.exact &&
      text &&
      row.llvmUID !== alias.result &&
      row.sourceRecordUID === alias.result &&
      row.runtimeUID === alias.result &&
      row.canonicalIdentity.canonical?.uid === row.llvmUID &&
      row.observedBytes &&
      row.observedBytes === assembled?.actual &&
      assembled.actual === assembled.expected
    ) {
      const identity = [row.mode, text, row.observedBytes, row.llvmUID].join('\t');
      if (!equivalentAliases.has(identity)) equivalentAliases.set(identity, []);
      equivalentAliases.get(identity).push({ name: alias.name, uid: alias.result });
    }
    if (
      !uid ||
      !row.profile ||
      !['a32', 'thumb'].includes(row.mode) ||
      !text ||
      typeof assembled?.expected !== 'string' ||
      assembled.actual !== assembled.expected
    )
      continue;
    if (!source.has(+uid)) source.set(+uid, []);
    source.get(+uid).push({ ...row, text, bytes: assembled.expected });
  }
  for (const row of physical)
    for (const matcher of row.matcher) {
      const signature = [...matcher.features].sort().join('+');
      if (!domains.has(signature)) domains.set(signature, new Set());
      domains.get(signature).add(row.id);
    }
  const chooseTriple = (profile, mode) =>
    (mode === 'thumb' ? 'thumb' : 'arm') + profile.slice(3).replaceAll('-', '');
  const overview = [];
  for (const [signature, ids] of domains) {
    let tested;
    const trials = new Set();
    for (const uid of ids) {
      if (tested || trials.size >= 32) break;
      for (const record of source.get(uid) ?? []) {
        if (trials.size >= 32) break;
        const triple = chooseTriple(record.profile, record.mode);
        const features =
          typeof record.features === 'string'
            ? record.features.split(',').filter(Boolean)
            : (record.features ?? []);
        const identity = [triple, features, record.text].join('\t');
        if (trials.has(identity)) continue;
        trials.add(identity);
        // At address zero Thumb BLX's public target includes the aligned PC
        // bias. llvm-mc accepts and prints the displacement instead.
        const blx = record.mode === 'thumb' && /^blx (0x[0-9a-f]+)$/i.exec(record.text);
        const oracleSource = blx ? 'blx #' + (BigInt(blx[1]) - 4n) : record.text;
        const expected = oracle(
          triple,
          features.map((feature) => '+' + feature),
          oracleSource
        );
        if (
          !expected.accepted ||
          expected.raw !== record.bytes ||
          expected.asmID !== uid ||
          expected.decID !== uid
        )
          continue;
        if (blx) {
          const displacement = /^blx\s+#(-?\d+)$/.exec(expected.decodedText);
          if (!displacement || BigInt(displacement[1]) + 4n !== BigInt(blx[1])) continue;
          expected.decodedText = record.text;
        }
        // A generated assembly alias can lower to a different MC opcode that
        // LLVM independently decodes to this physical instruction.
        const aliases = equivalentAliases.get([record.mode, record.text, expected.raw, uid].join('\t')) ?? [];
        tested = {
          group: 'matcher predicate witness',
          profile: record.profile,
          mode: record.mode,
          source: record.text,
          features,
          filter: '',
          expected,
          expectedAssemblyStatus: 0,
          diagnostic: 'none',
          oracleSource,
          signature,
          uid,
          aliases,
          population: ids.size,
        };
        probes.push(tested);
        break;
      }
    }
    overview.push({
      signature,
      ids: [...ids],
      witness: tested?.uid ?? null,
      profile: tested?.profile ?? null,
      trials: trials.size,
    });
  }
  fs.writeFileSync(
    join(p, 'predicate-witness-selection.json'),
    JSON.stringify(
      {
        referenceFingerprint: proof.fingerprint,
        physical: physical.length,
        sourceUIDs: physical.filter((row) => source.has(row.id)).length,
        signatures: overview,
      },
      null,
      2
    ) + '\n'
  );
}

if (witnessStage) matcherWitnesses(fs.realpathSync(witnessStage));
const input =
  probes
    .map((row) =>
      [
        row.profile,
        row.features.join(','),
        row.mode,
        row.source.replace(/\s+/g, ' '),
        row.expected.raw,
        '0',
        row.filter,
      ].join('\t')
    )
    .join('\n') + '\n';
fs.writeFileSync(join(p, 'profile-input.tsv'), input);
fs.writeFileSync(join(p, 'profile-expected.json'), JSON.stringify(probes, null, 2) + '\n');
const actualFile = join(p, 'profile-actual.txt');
{
  const result = spawnSync(xs, [join(stage, 'xs/tools/arm_profile_stage_probe.xs')], {
    input,
    encoding: 'utf8',
    maxBuffer: 32 * 1024 * 1024,
    timeout: 1200000,
  });
  if (result.error) throw result.error;
  fs.writeFileSync(actualFile, result.stdout);
  assert.equal(result.status, 0, result.stderr);
}
const lines = fs
  .readFileSync(actualFile, 'utf8')
  .trimEnd()
  .split('\n')
  .map((line) => line.split('|'));
assert.equal(lines.length, probes.length);
const norm = (text) => text?.toLowerCase().trim().replace(/\s+/g, ' ');
const tested = probes.map((probe, i) => {
  const [assembly, bytes, asmID, decode, consumed, decID, short, text] = lines[i];
  const diagnostic = lines[i].at(-1);
  const expected = probe.expected;
  let assemblyPass;
  if (probe.expectedAssemblyStatus !== undefined)
    assert.equal(
      expected.accepted,
      probe.expectedAssemblyStatus === 0,
      probe.source + ' ' + expected.diagnostics
    );
  const alias = probe.aliases?.find((row) => row.uid === Number(asmID));
  if (expected.accepted)
    assemblyPass =
      Number(assembly) === 0 && bytes === expected.raw && (Number(asmID) === expected.asmID || alias);
  else {
    const required = probe.expectedAssemblyStatus;
    assert(required === 1 || required === 4 || required === 5, 'Missing negative status for ' + probe.source);
    assemblyPass = Number(assembly) === required && bytes === '';
  }
  const decodePass = expected.decID
    ? Number(decode) === 0 &&
      Number(decID) === expected.decID &&
      Number(consumed) === expected.raw.length / 2 &&
      norm(text) === norm(expected.decodedText)
    : expected.raw
      ? Number(decode) === 1 && Number(consumed) === 0
      : true;
  return {
    ...probe,
    actual: lines[i],
    actualAssemblyAlias: alias,
    passed: Boolean(
      assemblyPass && decodePass && short === '1' && (!probe.diagnostic || diagnostic === probe.diagnostic)
    ),
    assemblyPass: Boolean(assemblyPass),
    decodePass,
  };
});
const failures = tested.filter((x) => !x.passed);
fs.writeFileSync(join(p, 'profile-result.json'), JSON.stringify({ tested, failures }, null, 2) + '\n');
console.log('ARM profile independently accepted', tested.length - failures.length, 'of', tested.length);
if (failures.length) {
  for (const x of failures)
    console.log(
      x.group,
      x.profile,
      x.source,
      JSON.stringify(x.actual),
      x.assemblyPass,
      x.decodePass,
      x.expected.decID
    );
  process.exitCode = 1;
}

const publicConfig = spawnSync(xs, [join(stage, 'xs/tools/arm_public_profile_probe.xs')], {
  encoding: 'utf8',
  timeout: 1200000,
});
if (publicConfig.error) throw publicConfig.error;
fs.writeFileSync(join(p, 'public-config.log'), publicConfig.stdout + publicConfig.stderr);
assert.equal(publicConfig.status, 0, publicConfig.stderr);
console.log(publicConfig.stdout.trim());
