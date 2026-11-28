// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Fill the physical-record gaps left by the pinned RISC-V reference corpus.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const [stageArg, decodeArg, assemblyArg, option] = process.argv.slice(2);
assert(option === undefined || option === '--collect-only');
assert(
  stageArg && decodeArg && assemblyArg,
  'Usage: riscv_uid_oracle.mjs <staged graph> <reference-result.json> <reference-assemble.json> [--collect-only]'
);
const stage = fs.realpathSync(stageArg);
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
assert(
  stage.startsWith(fs.realpathSync(path.join(build, 'generated')) + path.sep),
  'Use an external generated graph'
);
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const load = (file) => JSON.parse(fs.readFileSync(file, 'utf8'));
const audit = load(path.join(stage, 'audit/riscv/rules.json'));
const corpus = load(decodeArg);
const assembly = load(assemblyArg);
assert.equal(audit.llvm, '17.0.6');
assert.equal(audit.target, 'RISCV');
const predicateIds = new Set(audit.decoder_predicates.map((rule) => rule.index));
assert.equal(predicateIds.size, audit.decoder_predicate_count);
const linkedPredicates = new Set();
for (const table of audit.decoder_tables) {
  for (const site of table.predicate_sites) {
    assert(predicateIds.has(site.predicate));
    for (const edge of [site.node, site.pass, site.fail]) assert(edge >= 0 && edge < table.nodes);
    linkedPredicates.add(site.predicate);
  }
}
assert.equal(linkedPredicates.size, predicateIds.size);
assert(corpus.cases.length > 0 && corpus.cases.every((row) => row.category === 'ExactText'));
const module = (name) => fs.readFileSync(path.join(stage, 'xs/xda/gen/riscv', name + '.xs'), 'utf8');
const ids = (source, syntax) => new Set(Array.from(source.matchAll(syntax), (match) => Number(match[1])));
const decoded = ids(module('fixed_native'), /mi\.opcode = (\d+)u;/g);
const encoded = ids(module('fixed_encoder'), /^        (\d+)u => \{\n            shape/gm);
const matched = ids(module('fixed_matcher'), /mi\.opcode = (\d+)u;/g);
const sourceKey = (row) => JSON.stringify([row.profile, row.features, row.bytes, row.opcode, row.recordName]);
const assemblyEvidence = new Set(
  assembly.checked.filter((row) => row.category === 'ExactBytes').map(sourceKey)
);
const corpusIds = new Set(
  corpus.cases.filter((row) => assemblyEvidence.has(sourceKey(row))).map((row) => row.opcode)
);
const digest = (value) => createHash('sha256').update(value).digest('hex');
const atoms = new Map(audit.features.map((row) => [row.name, row.Name]));
const predicates = new Map(audit.predicates.map((row) => [row.name, row.AssemblerCondDag]));
const modules = module('features');

function run(executable, args, input, timeout = 5_000) {
  const result = spawnSync(executable, args, {
    input,
    encoding: 'utf8',
    timeout,
    maxBuffer: 32 * 1024 * 1024,
  });
  assert.ifError(result.error);
  return result;
}
assert.match(run(mc, ['--version']).stdout, /LLVM version 17\.0\.6\b/);

function typedFeature(name) {
  const base = name.toUpperCase().replaceAll('-', '_x2D_').replaceAll('.', '_x2E_');
  for (const symbol of [base, base.replace(/^EXPERIMENTAL_x2D_/, '')]) {
    if (modules.includes('Feature.' + symbol + ' =>')) return symbol;
  }
  throw Error('No typed RISC-V feature ' + name);
}

function featureCandidates(record) {
  const all = new Set();
  for (const predicate of record.predicates) {
    const dag = (predicates.get(predicate) || '').replace(/\(not \w+\)/g, '');
    for (const [name] of dag.matchAll(/\bFeature\w+/g)) {
      const atom = atoms.get(name);
      if (atom && !['32bit', '64bit', 'e'].includes(atom)) all.add(atom);
    }
  }
  // LLVM's RV ISA parser requires a vector base for experimental Zv* roots.
  // LLVM's raw disassembler accepts these features without that prerequisite.
  if ([...all].some((name) => name.startsWith('experimental-zv'))) all.add('v');
  return [...all];
}

function candidateWords(record) {
  assert(['2', '4'].includes(record.Size), record.name);
  const bindings = record.Inst.slice(2, -2).split(', ').reverse();
  const diverse = Array.from({ length: 32 }, (_, i) => i + 32);
  const simple = [2, 3, 4, 8, 12, 16, 24, 31, 1, 0];
  const unique = new Map();
  for (const seed of [...diverse, ...simple]) {
    let word = 0;
    for (const [index, field] of bindings.entries()) {
      const indexed = field.match(/^(\w+)\{(\d+)\}$/);
      const single = /^[a-z_]\w*$/i.test(field) ? [field, field, '0'] : null;
      const ref = indexed || single;
      assert(ref || ['0', '1', '?'].includes(field), record.name + ' ' + field);
      let bit = Number(field === '1');
      if (ref) {
        const salt = [...ref[1]].reduce((value, char) => value * 3 + char.charCodeAt(0), 0);
        bit = ((seed < 32 ? seed : seed + salt) >>> Number(ref[2])) & 1;
      }
      word = (word | (bit << index)) >>> 0;
    }
    const bytes = Buffer.alloc(Number(record.Size));
    bytes.writeUIntLE(word, 0, bytes.length);
    unique.set(bytes.toString('hex'), bytes);
  }
  return unique;
}

function witness(record) {
  const flags = featureCandidates(record);
  const modes = record.predicates.includes('IsRV32')
    ? [32]
    : record.predicates.includes('IsRV64')
      ? [64]
      : [32, 64];
  for (const bits of modes) {
    const args = ['-triple=riscv' + bits, '-mattr=' + flags.map((name) => '+' + name).join(',')];
    for (const [hex, bytes] of candidateWords(record)) {
      const input = [...bytes].map((byte) => '0x' + byte.toString(16)).join(' ') + '\n';
      const d = run(mc, [...args, '-disassemble', '-M', 'numeric', '-M', 'no-aliases', '-show-inst'], input);
      const match = d.stdout.match(/^\s*(.*?)\s*#\s*<MCInst #(\d+) (\w+)/m);
      if (
        d.status !== 0 ||
        !match ||
        Number(match[2]) !== record.id ||
        match[3] !== record.name ||
        /invalid instruction encoding|potentially undefined/.test(d.stderr)
      )
        continue;
      const text = match[1].trim();
      const a = run(mc, [...args, '-show-encoding'], text + '\n');
      const result = a.stdout.match(/encoding: \[([^\]]+)\]/);
      if (a.status === 0 && result && Buffer.from(result[1].split(',').map(Number)).toString('hex') === hex) {
        return { id: record.id, name: record.name, bits, flags, hex, text };
      }
    }
  }
  return null;
}

const coverage = audit.instructions.map((record) => ({
  id: record.id,
  name: record.name,
  namespace: record.DecoderNamespace || '',
  width: Number(record.Size) * 8,
  predicates: record.predicates,
  physical:
    Number(record.Size) > 0 &&
    record.isPseudo !== '1' &&
    record.isCodeGenOnly !== '1' &&
    record.isAsmParserOnly !== '1',
  decode: decoded.has(record.id),
  match: matched.has(record.id),
  encode: encoded.has(record.id),
  reference: corpusIds.has(record.id),
}));
const byId = new Map(audit.instructions.map((record) => [record.id, record]));
const found = [];
const unresolved = [];
for (const row of coverage) {
  if (!row.physical || row.reference) continue;
  const candidate = witness(byId.get(row.id));
  if (candidate) found.push(candidate);
  else unresolved.push(row);
}

const reportPath = path.join(stage, 'riscv-uid-oracle.json');
const report = {
  coverage,
  found,
  unresolved,
  inputHashes: {
    decode: digest(fs.readFileSync(decodeArg)),
    assembly: digest(fs.readFileSync(assemblyArg)),
    modules: Object.fromEntries(
      ['fixed_native', 'fixed_matcher', 'fixed_encoder', 'fixed_writer', 'features'].map((name) => [
        name,
        digest(module(name)),
      ])
    ),
  },
  decoderTables: audit.decoder_tables,
  decoderPredicates: audit.decoder_predicates,
  failures: [],
  passed: [],
};

if (option === '--collect-only') {
  fs.writeFileSync(reportPath, JSON.stringify(report, null, 2) + '\n');
  console.log('LLVM17 RISC-V physical-UID witnesses', { found: found.length, unresolved: unresolved.length });
  assert.equal(unresolved.length, 0, reportPath);
  process.exit(0);
}

let source = `import context from "../xda/isa/riscv/context";
import config from "../xda/gen/riscv/features";
import target from "../xda/core/target";
import strbuf from "std/strbuf";

func test(ctx:context.RiscV, id:USize, word:USize, size:USize, text:StrView) {
    let bytes = Dsa[UByte; size];
    let i = 0u;
    while i < size do {
        bytes[i] = ((word >> (i * 8u)) & 255u) as UByte;
        i = i + 1u;
    };
    let d = ctx.decode_one(bytes, 0u, 0u64);
    let e = ctx.assemble_one(text, 0u64);
    let line = strbuf.StrBuf.create(64u);
    line.push_usize(id); line.push_str("|");
    line.push_usize(d.status); line.push_str("|");
    line.push_usize(d.consumed); line.push_str("|");
    line.push_usize(if d.status == target.OK then { d.inst.opcode.riscv() as USize } else { 0u }); line.push_str("|");
    if d.status == target.OK then { line.push_str(ctx.format(d.inst, 0u64)[..]); };
    line.push_str("|"); line.push_usize(e.status); line.push_str("|");
    i = 0u;
    while i < e.used do {
        if i != 0u then { line.push_str(","); };
        line.push_usize(e.data[i] as USize);
        i = i + 1u;
    };
    line.push_str("\\n"); write_str(line.to_str()[..]);
};
`;
const groups = new Map();
for (const row of found) {
  const key = JSON.stringify([row.bits, row.flags]);
  if (!groups.has(key)) groups.set(key, []);
  groups.get(key).push(row);
}
let pages = 0;
for (const rows of groups.values()) {
  for (let start = 0; start < rows.length; start += 35) {
    const { bits, flags } = rows[0];
    source += `func page${pages++}() {\n    let selected = Dsa[config.Feature; ${flags.length}u];\n`;
    for (const [i, feature] of flags.entries()) {
      source += `    selected[${i}u] = config.Feature.${typedFeature(feature)};\n`;
    }
    source += `    let active = config.initialize(selected, config.Profile.RV${bits}I, false);\n`;
    source += `    let ctx = context.RiscV.create(${bits}u, active);\n`;
    for (const row of rows.slice(start, start + 35)) {
      const bytes = Buffer.from(row.hex, 'hex');
      source += `    test(ctx, ${row.id}u, ${bytes.readUIntLE(0, bytes.length)}u, ${bytes.length}u, ${JSON.stringify(row.text)}[..]);\n`;
    }
    source += '};\n';
  }
}
source += 'func main():USize {\n';
for (let i = 0; i < pages; i++) source += `    page${i}();\n`;
source += '    0u\n};\n';

const entry = path.join(stage, 'xs/tests/rv_uid_probe.xs');
fs.writeFileSync(entry, source);
const candidate = run(xs, [entry], undefined, 1_200_000);
const actual = new Map(
  candidate.stdout
    .trim()
    .split('\n')
    .filter((line) => /^\d+\|/.test(line))
    .map((line) => {
      const [id, status, size, uid, text, encode, data] = line.split('|');
      return [
        Number(id),
        {
          status: Number(status),
          size: Number(size),
          uid: Number(uid),
          text,
          encode: Number(encode),
          hex: data ? Buffer.from(data.split(',').map(Number)).toString('hex') : '',
        },
      ];
    })
);
const normalize = (text) =>
  text
    .trim()
    .replace(/\s+/g, ' ')
    .replace(/\s*,\s*/g, ', ')
    .replace(/(?<![\w])(-?)0x([a-f0-9]+)/gi, (_, sign, hex) => sign + BigInt('0x' + hex).toString());
for (const row of found) {
  const result = actual.get(row.id);
  if (
    result?.status === 0 &&
    result.size === row.hex.length / 2 &&
    result.uid === row.id &&
    normalize(result.text) === normalize(row.text) &&
    result.encode === 0 &&
    result.hex === row.hex
  ) {
    report.passed.push(row.id);
  } else {
    report.failures.push({ expected: row, actual: result });
  }
}
const missingConsumers = coverage.filter((row) => row.physical && (!row.decode || !row.match || !row.encode));
report.missingConsumers = missingConsumers;
const passed = new Set(report.passed);
report.namespaces = audit.decoder_tables.map((table) => ({
  ...table,
  physical: coverage.filter(
    (row) => row.physical && row.namespace === table.namespace && row.width === table.width
  ).length,
  witnessed: coverage.filter(
    (row) =>
      row.physical &&
      row.namespace === table.namespace &&
      row.width === table.width &&
      (row.reference || passed.has(row.id))
  ).length,
}));
fs.writeFileSync(reportPath, JSON.stringify(report, null, 2) + '\n');
console.log('RISC-V physical-UID oracle', {
  decoderTables: report.namespaces.length,
  linkedPredicates: linkedPredicates.size,
  corpus: corpusIds.size,
  supplement: report.passed.length,
  unresolved: unresolved.length,
  failures: report.failures.length,
  missingConsumers: missingConsumers.length,
});
assert.equal(candidate.status, 0, candidate.stderr);
assert.equal(actual.size, found.length);
assert.equal(report.failures.length + unresolved.length + missingConsumers.length, 0, reportPath);
