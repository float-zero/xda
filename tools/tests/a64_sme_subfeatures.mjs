// Evaluate LLVM SME matcher forms, feature closure, and operand rejection.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';

const argumentsForTest = process.argv.slice(2);
const bfloat = argumentsForTest.at(-1) === '--b16b16';
if (bfloat) argumentsForTest.pop();
const [stage, inventoryFile, physicalFile, aliasFile] = argumentsForTest.map((value) => path.resolve(value));
assert(
  stage && inventoryFile && physicalFile && aliasFile,
  'usage: a64_sme_subfeatures.mjs STAGE INVENTORY_JSON PHYSICAL_WITNESSES_JSON ALIAS_WITNESSES_JSON [--b16b16]'
);
const home = process.env.HOME;
const project = path.resolve(import.meta.dirname, '../..');
const build = path.resolve(process.env.XS_OHOS_BUILD || path.join(home, 'projs/xda'));
const relation = path.relative(project, build);
assert(relation.startsWith('..' + path.sep) || path.isAbsolute(relation), 'Use an external build directory');
const tests = path.join(build, 'tests');
fs.mkdirSync(tests, { recursive: true });
const work = fs.mkdtempSync(path.join(tests, bfloat ? 'a64-b16b16-' : 'a64-sme-subfeatures-'));
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(home, 'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const compiler = process.env.XS_BIN || path.join(home, 'projs/xs/target-xda/release/xs');
const roots = bfloat ? ['b16b16', 'sme2', 'sve2p1'] : ['sme2p1', 'sme-f16f16', 'sme-f64f64', 'sme-i16i64'];
const read = (file) => JSON.parse(fs.readFileSync(file, 'utf8'));
const inventory = read(inventoryFile);
const physical = read(physicalFile);
const alias = read(aliasFile);
const keywords = new Set(
  bfloat
    ? ['HasB16B16']
    : ['HasSME2p1', 'HasSMEF16F16', 'HasSMEF64F64', 'HasSMEI16I64', 'HasSVE2p1_or_HasSME2p1']
);
const physicalWitnesses = new Map(physical.cases.map((w) => [w.llvmUID, w]));
const aliasWitnesses = new Map(alias.details.map((w) => [w.name, w]));
const match = (row) => row.matcher.filter((form) => form.features.some((feature) => keywords.has(feature)));
const covered = {
  physical: inventory.instructions.flatMap((row) => {
    const forms = match(row);
    if (!forms.length || row.scope !== 'physical') return [];
    const witness = physicalWitnesses.get(row.id);
    assert(witness, row.name);
    return [{ name: row.name, id: row.id, source: witness.assembly, hex: witness.input, forms }];
  }),
  aliases: inventory.aliases.flatMap((row) => {
    const forms = match(row);
    if (!forms.length) return [];
    const witness = aliasWitnesses.get(row.name);
    assert(witness, row.name);
    return [{ name: row.name, id: row.result, source: witness.source, hex: witness.input, forms }];
  }),
};
const records = [
  ...covered.physical.map((row) => ({ ...row, text: row.source, kind: 'physical' })),
  ...covered.aliases.map((row) => ({ ...row, text: row.source, kind: 'alias' })),
];
const configs = [...Array(2 ** roots.length).keys()].map((mask) => roots.filter((_, i) => mask & (1 << i)));
if (bfloat) configs.push(['sme'], ['sve', 'b16b16'], ['sme2p1', 'b16b16'], ['all']);
else
  configs.push(
    ['sme'],
    ['sme2'],
    ['sve2p1'],
    ['sme2', 'sme-f64f64'],
    ['sme2', 'sme-i16i64'],
    ['sme2', 'sme-f16f16'],
    ['all']
  );

function run(args, input) {
  const result = spawnSync(mc, args, { input, encoding: 'utf8', timeout: 120_000, maxBuffer: 16777216 });
  assert.ifError(result.error);
  return result;
}
assert.match(run(['--version']).stdout, /LLVM version 17\.0\.6\b/);
const args = ['--triple=aarch64-none-eabi', '--show-inst', '--show-encoding'];
function llvm(features, rows) {
  const runArgs = features.length ? [...args, '--mattr=' + features.map((f) => '+' + f).join(',')] : args;
  const result = run(runArgs, rows.map((row) => row.text).join('\n') + '\n');
  const errors = new Map(
    [...result.stderr.matchAll(/^<stdin>:(\d+):\d+: error: (.*)$/gm)].map(([, line, message]) => [
      Number(line) - 1,
      message,
    ])
  );
  const accepted = [...result.stdout.matchAll(/encoding: \[([^\]]+)\][\s\S]*?<MCInst #(\d+) (\w+)/g)].map(
    ([, bytes, id, name]) => ({
      hex: Buffer.from(bytes.split(',').map(Number)).toString('hex'),
      id: Number(id),
      name,
    })
  );
  const output = rows.map((row, i) => (errors.has(i) ? { diagnostic: errors.get(i) } : accepted.shift()));
  assert(output.every(Boolean), result.stderr + result.stdout);
  assert.equal(accepted.length, 0, result.stdout);
  return output;
}
function llvmDecode(features, rows) {
  const runArgs = [...args, '--disassemble'];
  if (features.length) runArgs.push('--mattr=' + features.map((f) => '+' + f).join(','));
  const input =
    rows
      .map(
        (row) =>
          '[' +
          row.hex
            .match(/../g)
            .map((b) => '0x' + b)
            .join(' ') +
          ']'
      )
      .join('\n') + '\n';
  const result = run(runArgs, input);
  const rejected = new Set(
    [...result.stderr.matchAll(/^<stdin>:(\d+):\d+: warning: invalid instruction encoding/gm)].map(
      ([, line]) => Number(line) - 1
    )
  );
  assert(result.status === 0 || rejected.size > 0, result.stderr);
  const accepted = [
    ...result.stdout.matchAll(/^\s*(\S[^\n]*?)\s+\/\/ encoding: \[([^\]]+)\][\s\S]*?<MCInst #(\d+) (\w+)/gm),
  ].map(([, printed, bytes, id, name]) => ({
    text: printed.trim().replace(/\s+/g, ' '),
    hex: Buffer.from(bytes.split(',').map(Number)).toString('hex'),
    id: Number(id),
    name,
  }));
  const output = rows.map((row, i) => (rejected.has(i) ? { invalid: true } : accepted.shift()));
  assert(output.every(Boolean), result.stderr + result.stdout);
  assert.equal(accepted.length, 0, result.stdout);
  return output;
}
const channels = [];
for (const selected of configs) {
  const all = selected[0] === 'all';
  const attrs = all ? physical.attributes.map((x) => x.replace(/^\+/, '')) : selected;
  const assembled = llvm(attrs, records);
  const decoded = llvmDecode(attrs, records);
  for (const [i, item] of assembled.entries()) {
    if (!item.hex)
      assert.match(item.diagnostic, /instruction requires/, records[i].text + ' ' + attrs.join(','));
  }
  if (all) {
    assert(assembled.every((row) => row.hex));
    assert(decoded.every((row) => row.id));
  }
  channels.push({ selected, assembled, decoded });
  console.log(
    selected.join(',') || 'default',
    assembled.filter((row) => row.hex).length,
    decoded.filter((row) => row.hex).length
  );
}
function operands(text) {
  const mnemonic = text.trim().match(/^\S+/)[0];
  const tail = text.trim().slice(mnemonic.length).trim();
  const parts = [];
  let depth = 0,
    start = 0;
  for (const [i, c] of [...tail].entries()) {
    if ('([{'.includes(c)) depth++;
    if (')]}'.includes(c)) depth--;
    if (c === ',' && depth === 0) {
      parts.push(tail.slice(start, i).trim());
      start = i + 1;
    }
  }
  assert.equal(depth, 0, text);
  if (tail) parts.push(tail.slice(start).trim());
  return [mnemonic, parts];
}
const planned = [];
for (const row of records) {
  const [op, parts] = operands(row.text);
  for (const [index, value] of parts.entries()) {
    const variants = [];
    function add(type, changed) {
      if (changed === value) return;
      const copy = [...parts];
      copy[index] = changed;
      variants.push({ type, text: op + ' ' + copy.join(', ') });
    }
    add('operand_class', 'sp');
    add('operand_class', '#0x123456789abcdef');
    if (/^za\d*\.[bhsdq]\[/i.test(value)) {
      add('matrix_index_register', value.replace(/\bw\d+\b/, 'w7'));
      add('matrix_index', value.replace(/,\s*\d+/, ', 64'));
      add('matrix_vgx', value.replace(/vgx[24]/, 'vgx3'));
    }
    if (/z\d+\.[bhsdq]\[\d+\]/i.test(value)) {
      add('vector_index', value.replace(/\[\d+\]/, '[64]'));
    }
    planned.push({ kind: row.kind, name: row.name, id: row.id, operand: index, value, variants });
  }
}
const flat = planned.flatMap((row) => row.variants);
const llvmMutations = llvm(
  physical.attributes.map((x) => x.replace(/^\+/, '')),
  flat
);
assert.equal(llvmMutations.length, flat.length);
let index = 0;
for (const row of planned) {
  row.variants = row.variants.map((variant) => ({ ...variant, llvm: llvmMutations[index++] }));
}
const missing = planned.filter(
  (row) => !row.variants.some((v) => v.type === 'operand_class' && v.llvm.diagnostic)
);
const source = `import a64 from "../xda/isa/aarch64/context";
import features from "../xda/gen/aarch64/features";
import stream from "../xda/stream";
import strbuf from "std/strbuf";

func context(config:Str):a64.AArch64 {
    let list = Dsa[features.Feature; 0u];
    if config.len == 0u or config[..] == "all"[..] then {
        let all = config[..] == "all"[..];
        return a64.AArch64.create(features.initialize(list, features.Profile.Baseline, all), all);
    };
    let count = 1u;
    let i = 0u;
    while i < config.len do { if config[i] == 44ub then { count = count + 1u; }; i = i + 1u; };
    list = Dsa[features.Feature; count];
    let begin = 0u;
    let j = 0u;
    i = 0u;
    while i <= config.len do {
        if i == config.len or config[i] == 44ub then {
            list[j] = features.by_name(config[begin..i]);
            assert(list[j] != features.Feature.Unknown, 1);
            j = j + 1u;
            begin = i + 1u;
        };
        i = i + 1u;
    };
    a64.AArch64.create(features.initialize(list, features.Profile.Baseline, false), false)
};

func main():USize {
    let input = stream.read_all();
    let offset = 0u;
    let previous = Str("");
    let ctx = context(previous);
    while offset < input.used do {
        let start = offset;
        while offset < input.used and input.data[offset] != 9ub do { offset = offset + 1u; };
        assert(offset < input.used, 2);
        let cfg = Str(input.data[start..offset]);
        offset = offset + 1u;
        let hex_start = offset;
        while offset < input.used and input.data[offset] != 9ub do { offset = offset + 1u; };
        assert(offset < input.used, 4);
        let hex = Str(input.data[hex_start..offset]);
        offset = offset + 1u;
        let text_start = offset;
        while offset < input.used and input.data[offset] != 10ub do { offset = offset + 1u; };
        assert(offset < input.used, 3);
        let text = Str(input.data[text_start..offset]);
        offset = offset + 1u;
        if cfg[..] != previous[..] then { ctx = context(cfg); previous = cfg; };
        let answer = ctx.assemble_one(text[..], 0u64);
        let out = strbuf.StrBuf.create(32u);
        out.push_usize(answer.status);
        out.push_byte(124ub);
        out.push_usize(answer.used);
        out.push_byte(124ub);
        out.push_usize(answer.data.len);
        if hex.len != 0u then {
            let raw = Dsa[UByte; 4u];
            let i = 0u;
            while i < raw.len do {
                let left = hex[i * 2u];
                let right = hex[i * 2u + 1u];
                let high = if left <= 57ub then { left - 48ub } else { left - 87ub };
                let low = if right <= 57ub then { right - 48ub } else { right - 87ub };
                raw[i] = ((high as USize << 4u) as UByte) | low;
                i = i + 1u;
            };
            out.push_byte(124ub);
            i = 0u;
            while i < answer.used do {
                let byte = answer.data[i] as USize;
                if byte < 16u then { out.push_byte(48ub); };
                out.push_hex(byte);
                i = i + 1u;
            };
            let decoded = ctx.decode_one(raw, 0u, 0u64);
            out.push_byte(124ub);
            out.push_usize(decoded.status);
            out.push_byte(124ub);
            out.push_usize(decoded.consumed);
            out.push_byte(124ub);
            out.push_usize(decoded.inst.used);
            out.push_byte(124ub);
            out.push_usize(decoded.inst.opcode.aarch64() as USize);
            out.push_byte(124ub);
            if decoded.status == 0u then { out.push_str(ctx.format(decoded.inst, 0u64)[..]); };
        };
        out.push_byte(10ub);
        write_str(out.to_str()[..]);
    };
    0u
};
`;

assert.equal(missing.length, 0, 'Every written operand must have an LLVM-backed class rejection');
const keys = records.map((row) => row.kind + ':' + row.name);
const rows = channels.flatMap((channel) =>
  records.map((row, i) => ({
    roots: channel.selected,
    text: row.text,
    hex: row.hex,
    name: row.name,
    assembly: channel.assembled[i],
    decode: channel.decoded[i],
  }))
);
const positiveCount = rows.length;
for (const item of planned) {
  const rowIndex = keys.indexOf(item.kind + ':' + item.name);
  assert(rowIndex >= 0, item.name);
  const named = channels
    .filter((channel) => channel.selected[0] !== 'all' && channel.assembled[rowIndex].hex)
    .sort((a, b) => a.selected.length - b.selected.length)[0];
  const selected = [
    item.variants.find((variant) => variant.type === 'operand_class' && variant.llvm.diagnostic),
    ...item.variants.filter((variant) => variant.type !== 'operand_class' && variant.llvm.diagnostic),
  ];
  for (const control of selected) {
    for (const roots of [['all'], [], ...(named ? [named.selected] : [])]) {
      rows.push({ roots, hex: '', name: item.name, operand: item.operand, ...control });
    }
  }
}
rows.sort((a, b) => a.roots.join(',').localeCompare(b.roots.join(',')));
const input =
  rows.map((row) => [row.roots.join(','), row.hex, row.text.replaceAll('\t', ' ')].join('\t')).join('\n') +
  '\n';
const testGraph = path.join(work, 'xs');
fs.mkdirSync(path.join(testGraph, 'tests'), { recursive: true });
fs.cpSync(path.join(stage, 'xs/xda'), path.join(testGraph, 'xda'), { recursive: true });
const libs = path.resolve(process.env.XS_LIB_ROOT || path.join(project, '../xs/libs'));
fs.writeFileSync(
  path.join(testGraph, 'xs.toml'),
  '[dependencies]\ncore = { path = ' +
    JSON.stringify(path.join(libs, 'xs_core')) +
    ' }\nstd = { path = ' +
    JSON.stringify(path.join(libs, 'xs_std')) +
    ' }\n'
);
const probe = path.join(testGraph, 'tests/probe.xs');
fs.writeFileSync(probe, source);
const actual = spawnSync(compiler, ['-l', 'off', probe], {
  input,
  encoding: 'utf8',
  timeout: 1200000,
  maxBuffer: 16777216,
});
assert.ifError(actual.error);
assert.equal(actual.status, 0, actual.stderr);
const output = actual.stdout.trimEnd().split('\n');
assert.equal(output.length, rows.length);
const normalize = (text) => text.trim().toLowerCase().replace(/\s+/g, ' ');
const differences = [];
const failures = [];
for (const [i, row] of rows.entries()) {
  const pieces = output[i].split('|');
  const [status, used, capacity, bytes, decodeStatus, length, operandCount, id, printed] = pieces;
  let valid;
  if (!row.hex) {
    valid = ['4', '5'].includes(status) && used === '0' && capacity === '0';
  } else if (!row.assembly.hex) {
    valid =
      status === '1' &&
      used === '0' &&
      capacity === '0' &&
      decodeStatus === '1' &&
      length === '0' &&
      operandCount === '0';
  } else {
    valid =
      status === '0' &&
      used === '4' &&
      bytes === row.assembly.hex &&
      decodeStatus === '0' &&
      length === '4' &&
      Number(id) === row.decode.id &&
      Boolean(printed);
    if (valid && normalize(printed) !== normalize(row.decode.text)) {
      const attrs =
        row.roots[0] === 'all' ? physical.attributes.map((value) => value.replace(/^\+/, '')) : row.roots;
      const [reassembled] = llvm(attrs, [{ text: printed }]);
      differences.push({ row, printed, reassembled });
      valid = reassembled.hex === row.hex;
    }
  }
  if (!valid) failures.push({ row, actual: output[i] });
}
const sha = (file) => createHash('sha256').update(fs.readFileSync(file)).digest('hex');
fs.writeFileSync(
  path.join(work, 'coverage.json'),
  JSON.stringify(
    {
      llvm: sha(mc),
      inventory: sha(inventoryFile),
      physical: sha(physicalFile),
      aliases: sha(aliasFile),
      features: sha(path.join(stage, 'xs/xda/gen/aarch64/features.xs')),
      positiveCount,
      negativeCount: rows.length - positiveCount,
      failures,
      differences,
      outcomes: rows.map((row, i) => ({ ...row, xda: output[i] })),
    },
    null,
    2
  ) + '\n'
);
if (failures.length) console.error(failures.slice(0, 8));
assert.equal(failures.length, 0, work);
console.log(
  positiveCount,
  'physical/alias configuration checks and',
  rows.length - positiveCount,
  'operand checks passed with LLVM 17 (' + work + ')'
);
