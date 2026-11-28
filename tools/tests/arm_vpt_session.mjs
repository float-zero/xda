import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { acceptanceFingerprint, readAcceptanceManifest } from '../acceptance_gate.mjs';

const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const root = path.resolve(process.env.XDA_SOURCE_ROOT || path.join(import.meta.dirname, '../..'));
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const tblgen = process.env.TBLGEN || path.join(build, 'build-tblgen/llvm-tblgen');
const llvm = process.env.LLVM_SRC || path.join(build, 'llvm-src/llvm');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT || path.resolve(root, '../xs/libs');
const out = fs.mkdtempSync(path.join(build, 'tests/arm-vpt-session-'));
const triple = '-triple=thumbv8.1m.main-none-eabi';
const features = '-mattr=+mve,+mve.fp';
const whitespace = (text) => text.trim().replace(/\s+/g, ' ');
const sha256 = (file) => createHash('sha256').update(fs.readFileSync(file)).digest('hex');

function invoke(bin, args, input) {
  const result = spawnSync(bin, args, {
    input,
    encoding: 'utf8',
    maxBuffer: 24 * 1024 ** 2,
    timeout: 1200000,
  });
  assert.ifError(result.error);
  return result;
}

const inventoryPath = path.join(root, 'audit/arm/acceptance-inventory.json');
let inventory;
if (fs.existsSync(inventoryPath)) {
  inventory = JSON.parse(fs.readFileSync(inventoryPath, 'utf8'));
} else {
  const arm = path.join(llvm, 'lib/Target/ARM');
  const generated = invoke(tblgen, [
    '-gen-xda-acceptance-inventory',
    '-I',
    path.join(llvm, 'include'),
    '-I',
    arm,
    path.join(arm, 'ARM.td'),
  ]);
  assert.equal(generated.status, 0, generated.stderr);
  inventory = JSON.parse(generated.stdout);
}
assert.match(invoke(mc, ['--version']).stdout, /LLVM version 17\.0\.6\b/);

function referenceEncoding(source, target = triple) {
  const assembly = invoke(mc, [target, features, '-show-inst', '-show-encoding'], source.join('\n') + '\n');
  assert.equal(assembly.status, 0, assembly.stderr);
  const emitted = [...assembly.stdout.matchAll(/encoding: \[([^\]]+)\]/g)].map((match) =>
    match[1].replaceAll('0x', '').replaceAll(',', '')
  );
  const ids = [...assembly.stdout.matchAll(/<MCInst #(\d+) /g)].map((match) => Number(match[1]));
  assert.equal(emitted.length, source.length, assembly.stdout);
  assert.equal(ids.length, source.length, assembly.stdout);
  return source.map((statement, index) => ({ statement, bytes: emitted[index], uid: ids[index] }));
}

const disassemblyInput = (block) =>
  block
    .map((row) =>
      row.bytes
        .match(/../g)
        .map((byte) => '0x' + byte)
        .join(' ')
    )
    .join('\n') + '\n';

function reference(source) {
  const block = referenceEncoding(source);
  const decoded = invoke(mc, [triple, features, '-disassemble', '-show-inst'], disassemblyInput(block));
  assert.equal(decoded.status, 0, decoded.stderr);
  assert.equal(decoded.stderr.trim(), '');
  const ids = [...decoded.stdout.matchAll(/<MCInst #(\d+) /g)].map((match) => Number(match[1]));
  const text = decoded.stdout
    .split('\n')
    .filter((line) => /^\s+\w/.test(line))
    .map((line) => whitespace(line.split(/\s+@/)[0]));
  assert.equal(ids.length, source.length, decoded.stdout);
  assert.equal(text.length, source.length, decoded.stdout);
  return block.map((row, index) => ({ ...row, uid: ids[index], text: text[index] }));
}

const aliases = inventory.aliases.filter((alias) => alias.kind === 'mnemonic');
const map = new Map(aliases.map((alias) => [alias.syntax, alias.result_mnemonic]));
const unpredicated = (name) => name.replace(/[te](?=\.)/, '');
const blockAliases = aliases.filter((alias) => {
  const base = unpredicated(alias.syntax);
  return alias.syntax !== base && map.get(base) === unpredicated(alias.result_mnemonic);
});
assert.equal(blockAliases.length, 44);
const positive = blockAliases.map((alias) => {
  const condition = alias.syntax.match(/([te])\./)[1];
  const operands = /\.([suf])?64$/.test(alias.syntax) ? ' q0, [r0, q1, uxtw #3]' : ' q0, [r0]';
  const line = alias.syntax + operands;
  const block = reference(condition === 't' ? ['vpst', line] : ['vpste', 'vldrbt.u8 q0, [r0]', line]);
  assert.equal(block.at(-1).text, alias.result_mnemonic + operands);
  const standalone = [];
  for (const mnemonic of [alias.syntax, alias.result_mnemonic]) {
    const rejected = invoke(mc, [triple, features, '-show-encoding'], mnemonic + operands + '\n');
    assert.notEqual(rejected.status, 0);
    assert.match(rejected.stderr, /VPT predicated instructions must be in VPT block/);
    standalone.push(rejected.stderr);
  }
  return { key: 'alias:' + alias.name, block, standalone };
});
const controls = [
  reference(['vpt.i8 eq, q0, q1', 'vaddt.i32 q2, q3, q4']),
  reference([
    'vpstete',
    'vaddt.i32 q2, q3, q4',
    'vadde.i32 q2, q3, q4',
    'vaddt.i32 q2, q3, q4',
    'vadde.i32 q2, q3, q4',
  ]),
];
const breakpointBlocks = [
  { profile: 'V81MMAINLINE', target: triple, instruction: 'bkpt #1' },
  { profile: 'V81MMAINLINE', target: triple, instruction: 'bkpt' },
  { profile: 'V8A', target: '-triple=thumbv8-none-eabi', instruction: 'hlt #1' },
].map(({ profile, target, instruction }) => {
  const block = referenceEncoding(['vpst', instruction, 'nop'], target);
  const decoded = invoke(mc, [target, features, '-disassemble', '-show-inst'], disassemblyInput(block));
  assert.equal(decoded.status, 0, decoded.stderr);
  // ARMDisassembler retains its SoftFail even though ARMAsmParser allows the trap.
  assert.match(decoded.stderr, /potentially undefined instruction encoding/);
  return { profile, target, block, decoderWarning: decoded.stderr };
});
const negativeControls = [
  { source: ['vpste', 'vldrbe.8 q0, [r0]'], diagnostic: /incorrect predication in VPT block/ },
  { source: ['vpste', 'vldrb.8 q0, [r0]'], diagnostic: /incorrect predication in VPT block/ },
  { source: ['vpste', 'nop'], diagnostic: /instruction in VPT block must be predicable/ },
  { source: ['vpst'], args: [triple], diagnostic: /instruction requires: mve/ },
  { source: ['vpst', 'hlt #1'], diagnostic: /instruction requires: armv8/ },
  { source: ['vpst', 'udf #1'], diagnostic: /instruction in VPT block must be predicable/ },
].map(({ source, diagnostic, args = [triple, features] }) => {
  const result = invoke(mc, [...args, '-show-encoding'], source.join('\n') + '\n');
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, diagnostic);
  return { source, args, stderr: result.stderr };
});

function testStatement(row, index) {
  const word = row.bytes.match(/../g).reverse().join('');
  return `exact(context, session, active, decode_state, ${JSON.stringify(row.statement)}[..], 0x${word}u, ${row.bytes.length / 2}u, ${row.uid}u, ${JSON.stringify(row.text)}[..], ${index === 0});`;
}
const positiveSource = [...positive.map((row) => row.block), ...controls]
  .map((block) => block.map(testStatement).join('\n    '))
  .join('\n    ');
const breakpointsSource = breakpointBlocks
  .map(({ profile, block }, index) => {
    const setup = `config.profile = target.Profile.Arm(target.ArmProfile.${profile});
    let breakpoint_context${index} = api.Context.create(config);
    let breakpoint_session${index} = breakpoint_context${index}.start_assembly();`;
    const checks = block.map(
      (row, step) =>
        `breakpoint_step(breakpoint_context${index}, breakpoint_session${index}, ${JSON.stringify(row.statement)}[..], ` +
        `0x${row.bytes.match(/../g).reverse().join('')}u, ${row.bytes.length / 2}u, ${row.uid}u, ${step === 0 ? 1 : 0}u);`
    );
    return [setup, ...checks].join('\n    ');
  })
  .join('\n    ');
const checks = `
import api from "../xda/api";
import target from "../xda/core/target";
import model from "../xda/core/mc";
import asm from "../xda/core/asm";
import thumb_stream from "../xda/isa/arm/thumb_stream";
import native from "../xda/gen/arm/fixed_native";
import features from "../xda/gen/arm/features";
import generated from "../xda/gen/arm/fixed_catalog";
import writer from "../xda/gen/arm/fixed_writer";
import strbuf from "std/strbuf";

func exact(context:api.Context, session:api.AssemblySession, active:features.Active,
    stream:thumb_stream.ThumbStream, source:StrView, expected:USize, size:USize, uid:USize, text:StrView, header:Bool) {
    let single = context.assemble_one(source, 0u64);
    let out = session.assemble(source, 0u64);
    let observed = strbuf.StrBuf.create(128u);
    observed.push_str("VPT|");
    observed.push_usize(out.status);
    observed.push_byte(124ub);
    assert(out.status == target.OK and out.used == size and out.data.len == size, 1);
    let raw = 0u;
    let index = 0u;
    while index < size do {
        let byte = out.data[index] as USize;
        if byte < 16u then { observed.push_byte(48ub); };
        observed.push_hex(byte);
        raw = raw | (out.data[index] as USize << (index * 8u));
        index = index + 1u;
    };
    assert(raw == expected, 2);
    let word = if size == 4u then { (raw << 16u & 0xffff0000u) | (raw >> 16u) } else { raw };
    let inst = model.mc();
    assert(native.decode_stream(inst, word, size, active, stream) == native.Outcome.Success, 3);
    assert(inst.opcode == uid, 4);
    let printed = writer.format_public(generated.build(), inst, writer.predicate_cache(active, true), 0u64);
    observed.push_byte(124ub);
    observed.push_usize(inst.opcode);
    observed.push_byte(124ub);
    observed.push_str(printed[..]);
    observed.push_byte(10ub);
    write_str(observed.to_str()[..]);
    assert(asm.trim(printed[..])[..] == text, 5);
    assert(session.remaining() == stream.vector_left, 6);
    if header then { assert(single.status == target.OK, 7); }
    else { assert(single.status != target.OK and single.used == 0u and single.data.len == 0u, 7); };
};

func rejected(session:api.AssemblySession, source:StrView, slots:USize) {
    let out = session.assemble(source, 0u64);
    assert(out.status != target.OK and out.used == 0u and out.data.len == 0u, 8);
    assert(session.remaining() == slots, 9);
};

func breakpoint_step(context:api.Context, session:api.AssemblySession, source:StrView,
    expected:USize, size:USize, uid:USize, slots:USize) {
    let out = session.assemble(source, 0u64);
    assert(out.status == target.OK and out.used == size and out.data.len == size, 21);
    let raw = 0u;
    let index = 0u;
    let observed = strbuf.StrBuf.create(48u);
    observed.push_str("VPT-BREAK|");
    while index < size do {
        let byte = out.data[index] as USize;
        if byte < 16u then { observed.push_byte(48ub); };
        observed.push_hex(byte);
        raw = raw | (byte << (index * 8u));
        index = index + 1u;
    };
    assert(raw == expected and session.remaining() == slots, 22);
    let decoded = context.decode_one(out.data, 0u, 0u64);
    let actual_uid = decoded.inst.opcode.arm() as USize;
    assert(decoded.status == target.OK and decoded.consumed == size and actual_uid == uid, 23);
    observed.push_byte(124ub);
    observed.push_usize(actual_uid);
    observed.push_byte(10ub);
    write_str(observed.to_str()[..]);
};

func main():USize {
    let config = target.thumbv7();
    config.profile = target.Profile.Arm(target.ArmProfile.V81MMAINLINE);
    let disabled = api.Context.create(config).start_assembly();
    rejected(disabled, "vpst"[..], 0u);
    let selected = Dsa[features.Feature; 2u];
    selected[0u] = features.Feature.MVE;
    selected[1u] = features.Feature.MVE_x2E_FP;
    config.enable(target.Extension.Arm(selected[0u]));
    config.enable(target.Extension.Arm(selected[1u]));
    let active = features.initialize(selected, features.Profile.V81MMAINLINE, false);
    let context = api.Context.create(config);
    let session = context.start_assembly();
    let other = context.start_assembly();
    let decode_state = thumb_stream.create();
    ${positiveSource}
    assert(session.remaining() == 0u, 10);
    rejected(session, "vldrbt.8 q0, [r0]"[..], 0u);
    assert(session.assemble("vpste"[..], 0u64).status == target.OK, 11);
    match session.finish() do {
        api.Diagnostic.Failure(detail) => { assert(detail.cause == api.Cause.IncompleteBlock, 12); },
        _ => { assert(false, 13); },
    };
    rejected(session, "vpst"[..], 2u);
    rejected(session, "vldrbe.8 q0, [r0]"[..], 2u);
    rejected(session, "vldrb.8 q0, [r0]"[..], 2u);
    rejected(session, "nop"[..], 2u);
    rejected(other, "vldrbt.8 q0, [r0]"[..], 0u);
    let address_error = session.assemble("vldrbt.8 q0, [r0]"[..], 4294967296u64);
    assert(address_error.status == target.RANGE_ERROR and address_error.used == 0u and address_error.data.len == 0u, 18);
    assert(other.assemble("vpst"[..], 0u64).status == target.OK and session.remaining() == 2u, 19);
    assert(other.assemble("vldrbt.8 q0, [r0]"[..], 4u64).status == target.OK and other.remaining() == 0u, 20);
    let independent = context.assemble_one("vldrbt.8 q0, [r0]"[..], 0u64);
    assert(independent.status != target.OK and independent.used == 0u and independent.data.len == 0u, 14);
    assert(session.assemble("vldrbt.8 q0, [r0]"[..], 4u64).status == target.OK, 15);
    rejected(session, "vldrbt.8 q0, [r0]"[..], 1u);
    assert(session.assemble("vldrbe.8 q0, [r0]"[..], 8u64).status == target.OK, 16);
    match session.finish() do { api.Diagnostic.None => { }, _ => { assert(false, 17); }, };
    assert(session.assemble("vpst"[..], 0u64).status == target.OK, 24);
    let disabled_hlt = session.assemble("hlt #1"[..], 4u64);
    assert(disabled_hlt.status == target.UNSUPPORTED and disabled_hlt.used == 0u and disabled_hlt.data.len == 0u, 25);
    assert(session.remaining() == 1u, 26);
    rejected(session, "udf #1"[..], 1u);
    rejected(session, "bkptt #1"[..], 1u);
    assert(session.assemble("bkpt #1"[..], 4u64).status == target.OK and session.remaining() == 0u, 27);
    ${breakpointsSource}
    rejected(api.Context.create(target.armv7()).start_assembly(), "vpst"[..], 0u);
    0u
};
`;
fs.mkdirSync(path.join(out, 'tests'));
fs.cpSync(path.join(root, 'xs/xda'), path.join(out, 'xda'), { recursive: true });
fs.writeFileSync(
  path.join(out, 'xs.toml'),
  '[dependencies]\ncore = { path = ' +
    JSON.stringify(path.join(libs, 'xs_core')) +
    ' }\nstd = { path = ' +
    JSON.stringify(path.join(libs, 'xs_std')) +
    ' }\n'
);
const test = path.join(out, 'tests/arm_vpt_session.xs');
fs.writeFileSync(test, checks);
const fingerprint = fs.existsSync(path.join(root, 'SHA256SUMS'))
  ? acceptanceFingerprint(root, readAcceptanceManifest(root))
  : null;
if (fingerprint) {
  assert(fs.readFileSync(path.join(root, 'TOOLS.sha256'), 'utf8').includes(sha256(xs)));
}
const result = invoke(xs, ['-l', 'off', test]);
fs.writeFileSync(path.join(out, 'runtime.log'), result.stdout + result.stderr);
assert.equal(result.status, 0, out + '\n' + result.stderr);
const observed = result.stdout
  .split('\n')
  .filter((line) => line.startsWith('VPT|'))
  .map((line) => {
    const [, status, bytes, uid, text] = line.split('|');
    assert.equal(status, '0');
    return { bytes, uid: Number(uid), text: whitespace(text) };
  });
const expected = [...positive.map((row) => row.block), ...controls]
  .flat()
  .map(({ bytes, uid, text }) => ({ bytes, uid, text }));
assert.deepEqual(observed, expected);
const observedBreakpoints = result.stdout
  .split('\n')
  .filter((line) => line.startsWith('VPT-BREAK|'))
  .map((line) => {
    const [, bytes, uid] = line.split('|');
    return { bytes, uid: Number(uid) };
  });
const expectedBreakpoints = breakpointBlocks.flatMap(({ block }) =>
  block.map(({ bytes, uid }) => ({ bytes, uid }))
);
assert.deepEqual(observedBreakpoints, expectedBreakpoints);
let cursor = 0;
fs.writeFileSync(
  path.join(out, 'oracle.json'),
  JSON.stringify(
    {
      schema: 1,
      arch: 'arm',
      fingerprint,
      oracle: { tool: 'llvm-mc', version: '17.0.6', binary: sha256(mc) },
      runtime: { compiler: sha256(xs), test: sha256(test), output: sha256(path.join(out, 'runtime.log')) },
      cases: positive.map((row) => {
        const actual = observed.slice(cursor, cursor + row.block.length);
        cursor += row.block.length;
        return {
          ...row,
          actual,
          assembly: row.block.map((statement) => statement.statement).join('\n'),
          checks: { assemble: { expected: row.block.at(-1).bytes, actual: actual.at(-1).bytes } },
        };
      }),
      controls,
      negativeControls,
      breakpointBlocks,
      observedBreakpoints,
    },
    null,
    2
  ) + '\n'
);
console.log('ARM VPT assembly: 44 TableGen aliases and VPT/VPST controls passed LLVM 17 comparison. ' + out);
