// Compare each LLVM 17 RISC-V .insn encoding record against the staged runtime.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { copyFileSync, mkdirSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve, sep } from 'node:path';
import { acceptanceFingerprint, readAcceptanceManifest } from '../acceptance_gate.mjs';
import { referencePseudos } from './riscv_pseudo_witnesses.mjs';

const root = resolve(import.meta.dirname, '../..');
const stage = realpathSync(process.argv[2] ?? '');
assert(stage !== root && !stage.startsWith(root + sep), 'pass an external candidate stage');
const build = join(homedir(), 'projs/xda');
const llvm = process.env.XDA_ORACLE_LLVM_MC ?? join(build, 'oracle-llvm17-build/bin/llvm-mc');
const objdump = process.env.XDA_ORACLE_LLVM_OBJDUMP ?? join(build, 'oracle-llvm17-build/bin/llvm-objdump');
const xs = process.env.XS_BIN ?? join(homedir(), 'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT ?? resolve(root, '../xs/libs');

function run(executable, args, input) {
  const result = spawnSync(executable, args, {
    input,
    encoding: 'utf8',
    timeout: 1_200_000,
    maxBuffer: 8 * 1024 * 1024,
    env: { ...process.env, XS_LIB_ROOT: libs },
  });
  assert.ifError(result.error);
  assert(!result.signal, result.stderr);
  return result;
}
assert.match(run(llvm, ['--version']).stdout, /LLVM version 17\.0\.6\b/);

const witnesses = {
  InsnB: 'b BRANCH, 0, x10, x10, 6',
  InsnCA: 'ca C1, 0, 0, x9, x10',
  InsnCB: 'cb C1, 0, x10, -4',
  InsnCI: 'ci C1, 0, x9, 0',
  InsnCIW: 'ciw C0, 0, x9, 0',
  InsnCJ: 'cj C1, 0, -6',
  InsnCL: 'cl C0, 2, x9, 4(x10)',
  InsnCR: 'cr C2, 8, x9, x10',
  InsnCS: 'cs C0, 6, x10, 4(x10)',
  InsnCSS: 'css C2, 6, x10, 4',
  InsnI: 'i OP_IMM, 0, x9, x10, -9',
  InsnI_Mem: 'i LOAD, 2, x9, 4(x10)',
  InsnJ: 'j JAL, x9, 30',
  InsnR: 'r OP, 0, 0, x9, x10, x11',
  InsnR4: 'r4 MADD, 0, 0, f9, f10, f11, f12',
  InsnS: 's STORE, 2, x10, 4(x11)',
  InsnU: 'u LUI, x9, 0x12345',
};
const inventory = JSON.parse(readFileSync(join(stage, 'audit/riscv/acceptance-inventory.json'), 'utf8'));
const manifest = readAcceptanceManifest(stage);
const fingerprint = acceptanceFingerprint(stage, manifest);
const sha = (bytes) => createHash('sha256').update(bytes).digest('hex');
assert(readFileSync(join(stage, 'TOOLS.sha256'), 'utf8').includes(sha(readFileSync(xs))));
const oracle = {
  tool: 'llvm-mc+llvm-objdump',
  version: '17.0.6',
  binary: sha(readFileSync(llvm)),
  objdump: sha(readFileSync(objdump)),
};
const records = inventory.instructions.filter((row) => row.scope === 'public-directive');
assert.deepEqual(records.map((row) => row.name).sort(), Object.keys(witnesses).sort());
const cases = records.map((record) => ({
  record: record.name,
  uid: record.id,
  text: '.insn ' + witnesses[record.name],
  extensions: 'c',
}));
cases.push(
  { text: '.insn sb 0x63, 0, x10, x10, 6', record: 'InsnB', extensions: '' },
  { text: '.insn uj 0x6f, x9, 30', record: 'InsnJ', extensions: '' },
  { text: '.insn r MADD, 0, 0, f9, f10, f11, f12', record: 'InsnR4', extensions: '' },
  { text: '.insn ci C1, 0, x9, 0', record: 'InsnCI', extensions: 'zca' },
  { text: '.insn ci C1, 0, x9, 0', extensions: '', reject: true },
  { text: '.insn ci 3, 0, x9, 0', extensions: 'c', reject: true },
  { text: '.insn i 128, 0, x9, x10, 0', extensions: '', reject: true },
  { text: '.insn nonsense 0, 0', extensions: '', reject: true },
  { text: '.insn i op_imm, 0, x9, x10, 0', record: 'InsnI', extensions: '' },
  { text: '.insn ci c1, 0, x9, 0', extensions: 'c', reject: true },
  { text: '.insn_i 0x13, 0, x9, x10, 0', extensions: '', reject: true }
);

const selected = cases.map((row, index) => {
  const attrs = row.extensions ? ['--mattr=+' + row.extensions] : [];
  const reference = run(
    llvm,
    ['--triple=riscv64', '--show-inst', '--show-encoding', ...attrs],
    row.text + '\n'
  );
  if (row.reject) {
    assert.notEqual(reference.status, 0, row.text);
    return { ...row, index, oracle: { diagnostic: reference.stderr } };
  }
  assert.equal(reference.status, 0, row.text + '\n' + reference.stderr);
  const identity = /<MCInst #(\d+) ([\w_]+)/.exec(reference.stdout);
  assert.equal(identity?.[2], row.record, row.text + '\n' + reference.stdout);
  if (row.uid !== undefined) assert.equal(Number(identity[1]), row.uid);
  const hex = /encoding: \[([^\]]+)\]/.exec(reference.stdout)?.[1];
  assert.match(hex ?? '', /^(?:0x[0-9a-f]{2},)*0x[0-9a-f]{2}$/);
  return { ...row, index, oracle: { uid: Number(identity[1]), bytes: hex.replaceAll(/0x|,/g, '') } };
});

const pseudos = referencePseudos(
  stage,
  inventory.instructions.filter((row) => row.scope === 'public-pseudo'),
  llvm,
  objdump,
  run
);
const recoveryText = 'addi a0, a1, -1';
const recoveryLLVM = run(llvm, ['--triple=riscv64', '--show-encoding'], recoveryText + '\n');
assert.equal(recoveryLLVM.status, 0, recoveryLLVM.stderr);
const recoveryBytes = /encoding: \[([^\]]+)\]/.exec(recoveryLLVM.stdout)?.[1].replaceAll(/0x|,/g, '');
assert.match(recoveryBytes, /^(?:[0-9a-f]{2})+$/);
for (const pseudo of pseudos) {
  selected.push({ ...pseudo, index: selected.length });
  if (pseudo.relocationRequired)
    selected.push({
      text: recoveryText,
      extensions: pseudo.extensions,
      recovery: true,
      oracle: { bytes: recoveryBytes },
      index: selected.length,
    });
}
for (const text of [
  'call 4',
  'add a0, a1, a2, %tprel_add(xda_external)',
  'la a0, xda_external@plt',
  'jump xda_external@plt, a0',
]) {
  const reference = run(llvm, ['--triple=riscv64', '--show-encoding'], text + '\n');
  assert.notEqual(reference.status, 0, text);
  selected.push({
    text,
    extensions: '',
    reject: true,
    symbolControl: true,
    oracle: { diagnostic: reference.stderr },
    index: selected.length,
  });
}

const entry = join(stage, 'xs/tools/riscv_acceptance_batch.xs');
copyFileSync(join(root, 'xs/tools/riscv_acceptance_batch.xs'), entry);
const input = selected.map((row) => [row.index, row.extensions, row.text].join('\t')).join('\n') + '\n';
const reply = run(xs, [entry], input);
assert.equal(reply.status, 0, reply.stderr);
const outputs = new Map(
  reply.stdout
    .trimEnd()
    .split('\n')
    .map((line) => {
      const [index, status, bytes] = line.split('|');
      return [Number(index), { status: Number(status), bytes }];
    })
);
assert.equal(outputs.size, selected.length);
const results = selected.map((row) => {
  const candidate = outputs.get(row.index);
  assert(candidate, row.text);
  const passed = row.relocationRequired
    ? candidate.status === 6 && candidate.bytes === ''
    : row.reject
      ? candidate.status !== 0 && candidate.status !== 6 && candidate.bytes === ''
      : candidate.status === 0 && candidate.bytes === row.oracle.bytes;
  return { ...row, candidate, passed };
});
assert.equal(acceptanceFingerprint(stage, readAcceptanceManifest(stage)), fingerprint);
const artifact = 'audit/evidence/riscv-public-pseudos-directives.json';
const evidence = { schema: 1, arch: 'riscv', oracle, fingerprint, artifact };
const comparisons = results
  .filter((row) => row.uid !== undefined && !row.relocationRequired)
  .map((row) => ({
    key: 'instruction:' + row.uid,
    record: row.record,
    assembly: row.text,
    features: row.extensions,
    llvmEvidence: row.oracle,
    checks: {
      assemble: {
        expected: row.oracle.bytes,
        actual: row.candidate.status === 0 ? row.candidate.bytes : null,
        reason: 'public assembly status ' + row.candidate.status + ' or numeric bytes differed',
      },
    },
  }));
mkdirSync(join(stage, 'audit/evidence'), { recursive: true });
for (const [path, value] of [
  ['audit/acceptance-riscv.json', evidence],
  [artifact, { schema: 1, arch: evidence.arch, oracle, fingerprint, cases: comparisons }],
  ['audit/evidence/riscv-public-controls.json', { schema: 1, fingerprint, oracle, results }],
]) {
  const content = JSON.stringify(value, null, 2) + '\n';
  writeFileSync(join(stage, path), content);
  manifest.set(path, sha(content));
}
writeFileSync(
  join(stage, 'SHA256SUMS'),
  [...manifest].map(([path, hash]) => hash + '  ' + path).join('\n') + '\n'
);
const directives = results.filter((row) => !row.pseudo && !row.recovery && !row.symbolControl);
const numeric = results.filter((row) => row.pseudo && !row.relocationRequired);
const unresolved = results.filter((row) => row.relocationRequired);
console.log('RISC-V .insn', directives.filter((row) => row.passed).length, '/', directives.length);
console.log('RISC-V numeric pseudos', numeric.filter((row) => row.passed).length, '/', numeric.length);
console.log(
  'RISC-V unresolved symbolic pseudos report RELOCATION_REQUIRED with zero bytes',
  unresolved.filter((row) => row.passed).length,
  '/',
  unresolved.length
);
for (const row of results.filter((row) => !row.passed)) console.error(row.text, row.oracle, row.candidate);
assert(results.every((row) => row.passed));
