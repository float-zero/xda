// Evaluate LLVM matcher witnesses under all named SVE2 child-root combinations.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';

const [stage, inventoryFile, witnessFile] = process.argv.slice(2).map((value) => path.resolve(value));
assert(
  stage && inventoryFile && witnessFile,
  'usage: a64_sve2_subfeatures.mjs STAGE INVENTORY_JSON PHYSICAL_WITNESSES_JSON'
);
const project = path.resolve(import.meta.dirname, '../..');
const home = process.env.HOME;
const build = path.resolve(process.env.XS_OHOS_BUILD || path.join(home, 'projs/xda'));
const relation = path.relative(project, build);
assert(relation.startsWith('..' + path.sep) || path.isAbsolute(relation), 'Use an external build directory');
const buildTests = path.join(build, 'tests');
fs.mkdirSync(buildTests, { recursive: true });
const work = fs.mkdtempSync(path.join(buildTests, 'a64-sve2-subfeatures-'));
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(home, 'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const read = (name) => JSON.parse(fs.readFileSync(name, 'utf8'));
const physical = read(witnessFile);
const inventory = read(inventoryFile);
const sourceToRow = new Map(physical.cases.map((row) => [row.llvmUID, row]));
const children = new Map([
  ['HasSVE2AES', 'sve2-aes'],
  ['HasSVE2BitPerm', 'sve2-bitperm'],
  ['HasSVE2SHA3', 'sve2-sha3'],
  ['HasSVE2SM4', 'sve2-sm4'],
]);
const configs = [...Array(2 ** children.size).keys()].map((mask) =>
  [...children.values()].filter((_, i) => mask & (1 << i))
);
configs.push(['sve2']);
const records = [];
const negative = [];
for (const entry of inventory.instructions) {
  const forms = entry.matcher.filter((form) => form.features.some((feature) => children.has(feature)));
  if (!forms.length) continue;
  assert.equal(entry.scope, 'physical');
  const features = forms[0].features.filter((f) => children.has(f));
  assert.equal(features.length, 1, entry.name);
  const root = children.get(features[0]);
  assert(forms.every((form) => form.features.includes(features[0]) && form.result === entry.id));
  const witness = sourceToRow.get(entry.id);
  assert(witness, entry.name);
  const [mnemonic, ...text] = witness.assembly.trim().split(/\s+/);
  const operands = text.join(' ').split(/,\s*/);
  const syntax = forms[0].syntax.replace(/^\S+\s+/, '').split(/,\s*/);
  assert(
    forms.every((form) => form.syntax === forms[0].syntax),
    entry.name
  );
  assert.equal(syntax.length, operands.length, entry.name);
  assert(
    operands.every((op) => /^z\d+\.[bhsdq]$/.test(op)),
    witness.assembly
  );
  const row = { id: entry.id, record: entry.name, root, forms, text: witness.assembly, hex: witness.input };
  records.push(row);
  function add(index, mutation, replacement) {
    const invalid = [...operands];
    invalid[index] = replacement;
    negative.push({ id: row.id, root, operand: index, mutation, text: mnemonic + ' ' + invalid.join(', ') });
  }
  for (const [i, op] of operands.entries()) {
    const suffix = op.at(-1);
    add(i, 'register_class', 'w0');
    add(i, 'register_index', 'z32.' + suffix);
    add(i, 'element_suffix', op.slice(0, -1) + (suffix === 'q' ? 'h' : 'q'));
    if (syntax[i].startsWith('$_')) {
      const index = Number(op.slice(1, op.indexOf('.')));
      add(i, 'tied_register', 'z' + ((index + 1) % 32) + '.' + suffix);
    }
  }
}
assert(records.length > 0);
assert.deepEqual(new Set(records.map((r) => r.root)), new Set(children.values()));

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
const results = [];
for (const roots of [...configs, ['all']]) {
  const all = roots[0] === 'all';
  const attrs = all ? physical.attributes.map((x) => x.replace(/^\+/, '')) : roots;
  const positives = llvm(attrs, records);
  const failures = llvm(attrs, negative);
  const decoded = llvmDecode(attrs, records);
  positives.forEach((result, i) => {
    const row = records[i];
    if (all || roots.includes(row.root))
      assert.deepEqual(result, { hex: row.hex, id: row.id, name: row.record });
    else assert.match(result.diagnostic, /instruction requires/);
  });
  failures.forEach((result, i) => {
    assert(result.diagnostic, negative[i].text + ': unexpectedly assembled with ' + attrs.join(','));
    if (all || roots.includes(negative[i].root))
      assert.doesNotMatch(
        result.diagnostic,
        /instruction requires/,
        negative[i].text + ' under ' + attrs.join(',')
      );
  });
  decoded.forEach((item, i) => {
    const row = records[i];
    if (all || roots.includes(row.root)) {
      assert.equal(item.id, row.id);
      assert.equal(item.hex, row.hex);
    } else assert(item.invalid, row.record);
  });
  results.push({ roots, positives, failures, decoded });
}
const output = path.join(work, 'reference.json');
const sha = (name) => createHash('sha256').update(fs.readFileSync(name)).digest('hex');
const provenance = {
  llvm: sha(mc),
  inventory: sha(inventoryFile),
  witnesses: sha(witnessFile),
  features: sha(path.join(stage, 'xs/xda/gen/aarch64/features.xs')),
};
fs.writeFileSync(output, JSON.stringify({ provenance, records, negative, results }, null, 2) + '\n');
console.log(
  records.length,
  'UIDs,',
  records.reduce((n, r) => n + r.forms.length, 0),
  'matcher variants,',
  negative.length,
  'operand mutations,',
  results.length,
  'configurations',
  output
);

const compiler =
  process.env.XS_BIN || path.join(process.env.HOME, 'projs/xs/target-xda-clean.PKdofF/release/xs');
const fixture = path.join(work, 'xs/tests/probe.xs');
const source = path.join(work, 'xs');
fs.mkdirSync(path.join(source, 'tests'), { recursive: true });
fs.cpSync(path.join(stage, 'xs/xda'), path.join(source, 'xda'), { recursive: true });
const libs = path.resolve(process.env.XS_LIB_ROOT || path.join(project, '../xs/libs'));
fs.writeFileSync(
  path.join(source, 'xs.toml'),
  '[dependencies]\ncore = { path = ' +
    JSON.stringify(path.join(libs, 'xs_core')) +
    ' }\nstd = { path = ' +
    JSON.stringify(path.join(libs, 'xs_std')) +
    ' }\n'
);
const names = [...new Set(records.map((row) => row.root))];
const body = `import a64 from "../xda/isa/aarch64/context";
import features from "../xda/gen/aarch64/features";
import target from "../xda/core/target";
import strbuf from "std/strbuf";

func normalized(text:StrView):Str {
    let b = strbuf.StrBuf.create(text.len);
    let i = 0u;
    let space = false;
    while i < text.len do {
        let byte = text[i];
        if byte == 9ub or byte == 32ub then {
            space = b.size() != 0u;
        } else {
            if space then { b.push_byte(32ub); };
            b.push_byte(byte);
            space = false;
        };
        i = i + 1u;
    };
    b.to_str()
};

func failed(context:a64.AArch64, text:StrView, id:ISize) {
    let a = context.assemble_one(text, 0u64);
    assert(a.status == target.OPERAND_ERROR and a.used == 0u and a.data.len == 0u, id);
};

func candidate(context:a64.AArch64, text:StrView, assembly_status:USize, word:USize,
               opcode:USize, expected:StrView, id:ISize) {
    let encoded = context.assemble_one(text, 0u64);
    assert(encoded.status == assembly_status, id);
    let raw = Dsa[UByte; 4u];
    let i = 0u;
    while i < 4u do {
        raw[i] = ((word >> (i * 8u)) & 255u) as UByte;
        i = i + 1u;
    };
    let decoded = context.decode_one(raw, 0u, 0u64);
    assert(decoded.status == assembly_status, id);
    if assembly_status != target.OK then {
        assert(encoded.used == 0u and encoded.data.len == 0u and decoded.consumed == 0u and decoded.inst.used == 0u, id);
        return;
    };
    assert(encoded.used == 4u and decoded.consumed == 4u and decoded.inst.opcode.aarch64() as USize == opcode, id);
    i = 0u;
    while i < 4u do {
        assert(encoded.data[i] == raw[i], id);
        i = i + 1u;
    };
    assert(normalized(context.format(decoded.inst, 0u64)[..])[..] == expected, id);
};

`;
const calls = [];
const methods = [];
let id = 2000;
const ids = [];
for (const [i, ref] of results.entries()) {
  const { roots } = ref;
  const all = roots[0] === 'all';
  const active = all ? [] : roots;
  let m = 'func feature_config' + i + '() {\n';
  m += '    let roots = Dsa[features.Feature; ' + active.length + 'u];\n';
  active.forEach((name, k) => {
    m += '    roots[' + k + 'u] = features.by_name(' + JSON.stringify(name) + '[..]);\n';
    m += '    assert(roots[' + k + 'u] != features.Feature.Unknown, ' + (1000 + i) + ');\n';
  });
  m += '    let profile = features.initialize(roots, features.Profile.Baseline, ' + all + ');\n';
  for (const name of [...names, 'sve2', 'sve']) {
    const enabled = all || (['sve', 'sve2'].includes(name) ? roots.length > 0 : roots.includes(name));
    m +=
      '    assert(profile.has(features.by_name(' +
      JSON.stringify(name) +
      '[..])) == ' +
      enabled +
      ', ' +
      (1100 + i) +
      ');\n';
  }
  m += '    let context = a64.AArch64.create(profile, ' + all + ');\n';
  records.forEach((row, n) => {
    const status = ref.positives[n].hex ? 0 : 1;
    const text = ref.decoded[n].text || '';
    m +=
      '    candidate(context, ' +
      JSON.stringify(row.text) +
      '[..], ' +
      status +
      'u, ' +
      Buffer.from(row.hex, 'hex').readUInt32LE() +
      'u, ' +
      row.id +
      'u, ' +
      JSON.stringify(text) +
      '[..], ' +
      id +
      ');\n';
    ids.push({ id: id++, roots, row });
  });
  negative.forEach((row, n) => {
    m += '    failed(context, ' + JSON.stringify(row.text) + '[..], ' + id + ');\n';
    ids.push({ id: id++, roots, row, llvm: ref.failures[n] });
  });
  m += '};\n\n';
  calls.push('    feature_config' + i + '();');
  methods.push(m);
}
const main =
  'func main():USize {\n' +
  calls.join('\n') +
  '\n    write_str("A64 SVE2 child roots and per-operand rejection: OK\\n");\n    0u\n};\n';
fs.writeFileSync(fixture, body + methods.join('') + main);
fs.writeFileSync(path.join(work, 'assertion-index.json'), JSON.stringify(ids, null, 2) + '\n');
const r = spawnSync(compiler, ['-l', 'off', fixture], {
  encoding: 'utf8',
  timeout: 1_200_000,
  maxBuffer: 16777216,
});
assert.ifError(r.error);
fs.writeFileSync(path.join(work, 'runtime.log'), r.stdout + r.stderr);
if (r.status !== 0) {
  const index = Number(/assertion failed with code (\d+)/.exec(r.stderr)?.[1]);
  console.error(
    ids.find((row) => row.id === index),
    r.stderr
  );
  process.exit(r.status ?? 1);
}
console.log(r.stdout.trim(), id - 2000, 'cases');
