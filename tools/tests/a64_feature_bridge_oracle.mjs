// Independently check the AArch64 default and enable-all feature bridge.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { oracleToolchain } from './oracle_toolchain.mjs';

const root = process.env.XDA_SOURCE_ROOT
  ? path.resolve(process.env.XDA_SOURCE_ROOT)
  : path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const bin = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname, '../../../xs/libs');
const stage = fs.mkdtempSync(path.join(build, 'tests/a64-feature-bridge-'));

function run(exe, args) {
  const r = spawnSync(exe, args, { encoding: 'utf8', timeout: 1_200_000, maxBuffer: 16 * 1024 * 1024 });
  assert(!r.error && r.status === 0, `${exe}: ${r.error || r.stderr}`);
  return r.stdout;
}

assert(
  process.env.XDA_ORACLE_LLVM_MC || process.env.XDA_ORACLE_MC,
  'provide the independent LLVM 17 llvm-mc'
);
const oracle = oracleToolchain(run);
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');
const attributes = ['+crc', '+sve', '+sve2p1'];
const source = path.join(stage, 'fixture.s');
const object = path.join(stage, 'fixture.o');
fs.writeFileSync(source, '.text\nnop\ncrc32b w0, w1, w2\nptrue p0.b\nld1w { z0.q }, p0/z, [x0]\n');
oracle.assemble(source, object, { triple: 'aarch64-none-eabi', attributes });
const dump = oracle.disassemble(object, { attributes, options: ['--print-imm-hex=false'] });
fs.writeFileSync(path.join(stage, 'fixture.dump'), dump);
const fixtures = [
  ...dump.matchAll(/^\s*[0-9a-f]+:[ \t]+([0-9a-f]{8}|[0-9a-f]{2}(?: [0-9a-f]{2})*)[ \t]+([^\n]+)$/gm),
].map(([, raw, text]) => ({
  bytes: raw
    .split(' ')
    .flatMap((word) => word.match(/../g).reverse())
    .map((byte) => Number.parseInt(byte, 16)),
  text: text.trim().replace(/\s+/g, ' '),
}));
assert.equal(fixtures.length, 4, dump);
const recordListing = run(oracle.assembler, [
  '-triple=aarch64-none-eabi',
  '-mattr=' + attributes.join(','),
  '--show-inst',
  source,
]);
const records = [...recordListing.matchAll(/MCInst #(\d+) (\w+)/g)];
assert.equal(records.length, fixtures.length);
assert.equal(records[3][2], 'LD1W_Q_IMM');
const project = path.join(stage, 'xs');
const apps = path.join(project, 'apps');
fs.mkdirSync(apps, { recursive: true });
fs.cpSync(path.join(root, 'xs/xda'), path.join(project, 'xda'), { recursive: true });
fs.writeFileSync(
  path.join(project, 'xs.toml'),
  `[dependencies]
core = { path = "${libs}/xs_core" }
std = { path = "${libs}/xs_std" }
`
);
const check = path.join(apps, 'check.xs');
const calls = fixtures
  .map(
    ({ bytes, text }, row) => `
    let bytes${row} = Dsa[UByte; 4u];
    ${bytes.map((byte, i) => `bytes${row}[${i}u] = ${byte}ub;`).join(' ')}
    probe(baseline, bytes${row}, ${JSON.stringify(text)}[..]);
    probe(enabled, bytes${row}, ${JSON.stringify(text)}[..]);`
  )
  .join('\n');
fs.writeFileSync(
  check,
  `import api from "../xda/api";
import target from "../xda/core/target";
import strbuf from "std/strbuf";
func probe(context:api.Context, bytes:Dsa[UByte], assembly:StrView) {
    let d = context.decode_one(bytes, 0u, 0u64);
    let a = context.assemble_one(assembly, 0u64);
    let out = strbuf.StrBuf.create(128u);
    out.push_usize(d.status); out.push_str("\\t");
    out.push_usize(d.consumed); out.push_str("\\t");
    if d.status == target.OK then {
        let text = context.format(d.inst, 0u64);
        let i = 0u;
        while i < text.len do {
            let c = text[i];
            out.push_byte(if c == 9ub then { 32ub } else { c });
            i = i + 1u;
        };
    };
    out.push_str("\\t"); out.push_usize(a.status);
    out.push_str("\\t"); out.push_usize(a.used);
    let digits = "0123456789abcdef"; let i = 0u;
    out.push_str("\\t");
    while i < a.used do {
        let byte = a.data[i] as USize;
        out.push_byte(digits[byte >> 4u]); out.push_byte(digits[byte & 15u]);
        i = i + 1u;
    };
    out.push_str("\\t"); out.push_usize(if d.status == target.OK then { d.inst.opcode.aarch64() as USize } else { 0u });
    out.push_str("\\n"); write_str(out.to_str()[..]);
};
func main():USize {
    let config = target.a64();
    let baseline = api.Context.create(config);
    config.all_features = true;
    let enabled = api.Context.create(config);
    ${calls}
    0u
};
`
);
const output = run(bin, [check]);
fs.writeFileSync(path.join(stage, 'actual.tsv'), output);
const rows = output
  .trimEnd()
  .split('\n')
  .map((line) => line.split('\t'));
assert.equal(rows.length, fixtures.length * 2, output);
const normalized = (text) => text.replace(/\s+/g, '').toLowerCase();
for (const [i, { bytes, text }] of fixtures.entries()) {
  const [base, enabled] = rows.slice(i * 2, i * 2 + 2);
  assert.equal(base[3], '1', text);
  assert.equal(base[4], '0', text);
  assert.deepEqual(base.slice(0, 2), i === 0 ? ['0', '4'] : ['3', '0'], text);
  assert.deepEqual(enabled.slice(0, 2), ['0', '4'], text);
  assert.equal(enabled[6], records[i][1], text);
  assert.equal(normalized(enabled[2]), normalized(text), text);
  assert.equal(enabled[3], '0', text);
  assert.equal(enabled[4], '4', text);
  assert.equal(enabled[5], Buffer.from(bytes).toString('hex'), text);
}
console.log(
  `AArch64 default/enable-all bridge against ${oracle.assemblerVersion}: NOP, CRC32B, PTRUE and LD1W matched decode, format and assemble`
);
console.log(stage);
