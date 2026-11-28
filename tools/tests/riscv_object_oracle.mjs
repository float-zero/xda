// Verify the structured public assembly against independently assembled ELF.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { readElfObject } from '../elf_acceptance.mjs';

const stage = path.resolve(process.argv[2] || '.');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const libs = path.resolve(process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname, '../../../xs/libs'));
const oracle = path.join(build, 'oracle-llvm17-build/bin');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(oracle, 'llvm-mc');
const fingerprint = process.env.XDA_CANDIDATE_FINGERPRINT || '';
const hash = (bytes) => createHash('sha256').update(bytes).digest('hex');

function run(executable, args, input, shouldFail = false) {
  const result = spawnSync(executable, args, {
    env: { ...process.env, XS_LIB_ROOT: libs },
    input,
    encoding: 'utf8',
    timeout: 1_200_000,
    maxBuffer: 32 * 1024 * 1024,
  });
  assert.ifError(result.error);
  assert.equal(result.signal, null, result.stderr);
  if (shouldFail) assert.notEqual(result.status, 0, input);
  else assert.equal(result.status, 0, result.stderr);
  return result.stdout;
}
assert.match(run(mc, ['--version']), /LLVM version 17\.0\.6\b/);

const cases = [];
function witness(record, source, features = [], bits = 64) {
  cases.push({ record, bits, features, statements: [source], numericStatus: 6 });
}
witness('PseudoAddTPRel', 'add a0, a1, tp, %tprel_add(xda_external)');
witness('PseudoCALL', 'call xda_external');
witness('PseudoCALLReg', 'call s1, xda_external');
witness('PseudoJump', 'jump xda_external, s1');
witness('PseudoTAIL', 'tail xda_external');
for (const [name, stem] of [
  ['LA', 'la'],
  ['LLA', 'lla'],
  ['LGA', 'lga'],
  ['LA_TLS_IE', 'la.tls.ie'],
  ['LA_TLS_GD', 'la.tls.gd'],
  ...['LB', 'LBU', 'LH', 'LHU', 'LW', 'LWU', 'LD'].map((name) => [name, name.toLowerCase()]),
]) {
  witness('Pseudo' + name, stem + ' a0, xda_external');
}
for (const name of ['SB', 'SH', 'SW', 'SD'])
  witness('Pseudo' + name, name.toLowerCase() + ' a0, xda_external, a1');
for (const [width, feature] of [
  ['H', 'zfh'],
  ['W', 'f'],
  ['D', 'd'],
]) {
  for (const stem of ['FL', 'FS']) {
    const name = stem + width;
    witness('Pseudo' + name, name.toLowerCase() + ' fa0, xda_external, a1', [feature]);
  }
}
assert.equal(cases.length, 27);
const positive = cases.length;
const inventory = path.join(stage, 'audit/riscv/acceptance-inventory.json');
if (fs.existsSync(inventory)) {
  const { instructions } = JSON.parse(fs.readFileSync(inventory));
  const eligible = instructions
    .filter((row) => row.object_assembly)
    .map((row) => row.name)
    .sort();
  assert.deepEqual(cases.map((row) => row.record).sort(), eligible);
}
cases.push(
  {
    record: 'rv64-c-addends-and-rebase',
    bits: 64,
    features: ['c'],
    statements: [
      'addi a0, a0, 1',
      'la a1, Sym + 4',
      'sw a2, Other - 8, a3',
      'call Func@plt',
      'add a0, a1, tp, %tprel_add(tls - 4)',
      'lga a0, Got + 16',
      'la.tls.ie a1, InitialExec - 32',
    ],
  },
  {
    record: 'rv32-pairs',
    bits: 32,
    features: [],
    statements: [
      'la a0, Local + 8',
      'lga a1, Global',
      'la.tls.ie a2, InitialExec',
      'la.tls.gd a3, Dynamic',
      'la a4, High + 0x180000000',
      'la a5, Binary + 0b101',
      'la a6, Octal + 014',
    ],
  },
  {
    record: 'rv64-call-symbol-suffixes',
    bits: 64,
    features: [],
    numericStatus: 6,
    statements: ['call Func@PLT', 'call Func@plt', 'tail Func@pLt', 'call s1, Func@other'],
  },
  {
    record: 'rv64-dollar-in-symbol',
    bits: 64,
    features: [],
    statements: ['la a0, Sym$12', 'jump $abc, a0', 'add a0, a1, tp, %tprel_add($abc)'],
  },
  ...['$12', '$', '$abc'].map((symbol, i) => ({
    record: 'rv64-invalid-bare-symbol-' + i,
    bits: 64,
    features: [],
    statements: ['la a0, ' + symbol],
    failure: [4, 0],
    numericStatus: 4,
    llvmReject: true,
  })),
  {
    record: 'disabled-feature-and-atomic-failure',
    bits: 64,
    features: [],
    statements: ['la a0, xda_external', 'fld fa0, xda_external, a1'],
    failure: [1, 1],
  },
  {
    record: 'bad-register-and-atomic-failure',
    bits: 64,
    features: [],
    statements: ['la a0, xda_external', 'add a0, a1, a2, %tprel_add(xda_external)'],
    failure: [4, 1],
  },
  {
    record: 'invalid-operands-before-disabled-feature',
    bits: 64,
    features: [],
    statements: ['fld bogus, xda_external, a1'],
    failure: [4, 0],
  },
  {
    record: 'rv32-rv64-load-gate',
    bits: 32,
    features: [],
    statements: ['ld a0, xda_external'],
    failure: [1, 0],
  },
  { record: 'retry-after-failure', bits: 64, features: [], statements: ['la a0, xda_external'] }
);

fs.mkdirSync(path.join(build, 'tests'), { recursive: true });
const output =
  process.env.XDA_RISCV_OBJECT_EVIDENCE || fs.mkdtempSync(path.join(build, 'tests/riscv-object-oracle-'));
fs.mkdirSync(output, { recursive: true });
const workspace = fs.mkdtempSync(path.join(build, 'tests/riscv-object-xs-'));
fs.mkdirSync(path.join(workspace, 'xs/tools'), { recursive: true });
fs.cpSync(path.join(stage, 'xs/xda'), path.join(workspace, 'xs/xda'), { recursive: true });
fs.writeFileSync(
  path.join(workspace, 'xs/xs.toml'),
  [
    '[dependencies]',
    'core = { path = ' + JSON.stringify(path.join(libs, 'xs_core')) + ' }',
    'std = { path = ' + JSON.stringify(path.join(libs, 'xs_std')) + ' }',
    '',
  ].join('\n')
);

const code = `import api from "../xda/api";
import target from "../xda/core/target";
import features from "../xda/gen/riscv/features";
import { U64 } from "builtins";
import strbuf from "std/strbuf";

func inspect(context:api.Context, input:Dsa[Str], index:USize, numeric:USize) {
    let actual = context.assemble_object(input, 0u64);
    let out = strbuf.StrBuf.create(128u);
    out.push_usize(index); out.push_str("|");
    out.push_usize(actual.status); out.push_str("|");
    out.push_usize(actual.statement_index); out.push_str("|");
    let hash = "0123456789abcdef";
    let i = 0u;
    while i < actual.data.len do {
        let byte = actual.data[i] as USize;
        out.push_byte(hash[byte >> 4u]); out.push_byte(hash[byte & 15u]);
        i = i + 1u;
    };
    i = 0u;
    while i < actual.relocations.len do {
        let relocation = actual.relocations[i];
        out.push_str("|"); out.push_usize(relocation.offset);
        out.push_str(","); out.push_usize(relocation.kind as USize); out.push_str(",");
        match relocation.symbol do {
            api.RelocationSymbol.Anchor(offset) => { out.push_str("@"); out.push_usize(offset); },
            api.RelocationSymbol.External(name) => { out.push_str(name[..]); },
        };
        out.push_str(",");
        let digit = 16u;
        while digit > 0u do {
            digit = digit - 1u;
            out.push_byte(hash[((relocation.addend >> ((digit * 4u) as U64)) & 15u64) as USize]);
        };
        i = i + 1u;
    };
    if numeric != 0u then {
        let old = context.assemble_one(input[0u][..], 0u64);
        assert(old.status == numeric and old.used == 0u and old.data.len == 0u, 91);
    };
    out.push_str("\\n"); write_str(out.to_str()[..]);
};
`;
let setup = '';
const functions = [];
const grouped = Map.groupBy(cases.entries(), ([, row]) => [row.bits, ...row.features].join(','));
for (const entries of grouped.values()) {
  const fn = 'group' + functions.length;
  const { bits, features } = entries[0][1];
  setup += `    ${fn}();\n`;
  functions.push(`func ${fn}() {
    let config = target.a64(); config.arch = target.RISCV; config.bits = ${bits}u;
    let selected = Dsa[target.Extension; ${features.length}u];
${features.map((name, i) => `    selected[${i}u] = target.Extension.RiscV(features.Feature.${name.toUpperCase()});`).join('\n')}
    config.extensions = selected;
    let context = api.Context.create(config);
${entries
  .map(
    ([index, row]) => `    if true then {
        let input = Dsa[Str; ${row.statements.length}u];
${row.statements.map((source, i) => `        input[${i}u] = Str(${JSON.stringify(source)});`).join('\n')}
        inspect(context, input, ${index}u, ${row.numericStatus || 0}u);
    };`
  )
  .join('\n')}
};`);
}
const entry = path.join(workspace, 'xs/tools/riscv_object_oracle.xs');
fs.writeFileSync(entry, code + functions.join('\n') + '\nfunc main():USize {\n' + setup + '    0u\n};\n');

const inputs = cases.map((row) => {
  if (row.llvmReject) {
    run(
      mc,
      ['-triple=riscv' + row.bits, '-filetype=obj', '-o', '/dev/null'],
      row.statements.join('\n') + '\n',
      true
    );
  }
  if (row.failure) return null;
  const stem = 'rv-object-' + row.record;
  const source = stem + '.s';
  const llvmObject = stem + '.o';
  const triple = 'riscv' + row.bits;
  const features = row.features.map((name) => '+' + name);
  const input = row.statements.join('\n') + '\n';
  fs.writeFileSync(path.join(output, source), input);
  run(
    mc,
    [
      '-triple=' + triple,
      '-filetype=obj',
      '-o',
      path.join(output, llvmObject),
      ...(features.length ? ['-mattr=' + features.join(',')] : []),
    ],
    input
  );
  return {
    record: row.record,
    triple,
    features,
    source,
    llvmObject,
    publicResult: stem + '.json',
    address: '0',
  };
});
process.stderr.write('LLVM ELF cases staged in ' + output + '\n');
const encoded = run(xs, [entry]);
fs.writeFileSync(path.join(output, 'runtime.log'), encoded);
const result = new Map();
for (const line of encoded.trim().split('\n')) {
  const [index, status, statement, bytes, ...tail] = line.split('|');
  assert(!result.has(+index), line);
  const relocations = tail.map((text) => {
    const [offset, kind, symbol, addend] = text.split(',');
    const target = symbol.startsWith('@') ? { anchor: +symbol.slice(1) } : { external: symbol };
    return {
      offset: +offset,
      kind: +kind,
      target,
      addend: BigInt.asIntN(64, BigInt('0x' + addend)).toString(),
    };
  });
  result.set(+index, { status: +status, statement: +statement, bytes, relocations });
}
assert.equal(result.size, cases.length);
const compiler = hash(fs.readFileSync(xs));
for (const [index, row] of cases.entries()) {
  const { status, statement, bytes, relocations } = result.get(index);
  if (row.failure) {
    assert.deepEqual([status, statement, bytes, relocations], [...row.failure, '', []], row.record);
    continue;
  }
  assert.deepEqual([status, statement], [0, row.statements.length], row.record);
  const input = inputs[index];
  assert.deepEqual(
    { bytes, relocations },
    readElfObject(fs.readFileSync(path.join(output, input.llvmObject)), input.triple),
    row.record
  );
  fs.writeFileSync(
    path.join(output, input.publicResult),
    JSON.stringify(
      {
        schema: 1,
        candidateFingerprint: fingerprint,
        compilerSHA256: compiler,
        record: row.record,
        triple: input.triple,
        features: input.features,
        address: input.address,
        statements: row.statements,
        status,
        statementIndex: statement,
        bytes,
        relocations,
      },
      null,
      2
    ) + '\n'
  );
}
fs.writeFileSync(
  path.join(output, 'riscv-object-evidence.json'),
  JSON.stringify(inputs.slice(0, positive), null, 2) + '\n'
);
process.stdout.write(
  `RISC-V public object assembly: ${positive} symbolic LLVM forms and ${cases.length - positive} controls OK\n${output}\n`
);
