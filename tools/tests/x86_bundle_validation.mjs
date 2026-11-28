// Corrupt a staged canonical X86 execution bundle without editing its artifacts.
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';
import { spawnSync } from 'node:child_process';

const [stageInput] = process.argv.slice(2);
assert(stageInput, 'usage: x86_bundle_validation.mjs STAGE_DIRECTORY');
const stage = resolve(stageInput);
const validator = join(stage, 'xs/tools/validate_x86_exec.xs');
const flatPack = join(stage, 'target.pack');
const original = readFileSync(existsSync(flatPack) ? flatPack : join(stage, 'audit/x86/target.pack'));
const modules = join(stage, 'xs/xda/gen/x86');
const build = process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda');
const xs = process.env.XS_BIN || join(homedir(), 'projs/xs/target-xda/release/xs');
const reports = join(build, 'tests');
mkdirSync(reports, { recursive: true });
const report = mkdtempSync(join(reports, 'x86-bundle-validation-'));

function hash(data) {
  let out = 2166136261;
  for (const byte of data) out = Math.imul(out ^ byte, 16777619) >>> 0;
  return out;
}

function section(id, packet = original) {
  const dir = 56 + 20 * (id - 1);
  const start = 48 + packet.readUInt32LE(dir + 8);
  const end = start + packet.readUInt32LE(dir + 12);
  return { dir, start, end };
}

function fix(packet, id) {
  if (id !== undefined) {
    const { dir, start, end } = section(id, packet);
    packet.writeUInt32LE(hash(packet.subarray(start, end)), dir + 16);
  }
  packet.writeUInt32LE(hash(packet.subarray(48)), 40);
  return packet;
}

function readVar(packet, at) {
  const start = at;
  let value = 0n;
  let shift = 0n;
  for (let digits = 0; digits < 10; digits++) {
    const byte = packet[at++];
    assert(byte !== undefined);
    value |= BigInt(byte & 127) << shift;
    if ((byte & 128) === 0) return { start, end: at, value: Number(value) };
    shift += 7n;
  }
  assert.fail('invalid original varint');
}

function recordRole() {
  let at = readVar(original, section(6).start).end;
  const name = readVar(original, at);
  return name.end + name.value;
}

function recordFields(packet, matches) {
  const { start, end } = section(6, packet);
  let at = start;
  const field = () => {
    const value = readVar(packet, at);
    at = value.end;
    return value;
  };
  while (at < end) {
    const id = field();
    const length = field().value;
    const name = packet.toString('utf8', at, at + length);
    at += length;
    const role = field().value;
    field();
    field();
    field();
    const opcode = field();
    for (let i = 3; i < 20; i++) field();
    const operands = field().value;
    const kinds = Array.from({ length: operands }, () => [field().value, field().value]);
    const projection = field().value;
    const slots = Array.from({ length: projection }, () => [field().value, field().value]);
    const result = { id, name, role, opcode, kinds, slots };
    if (matches(result)) return result;
  }
  assert.fail('matching LLVM record missing');
}

function matcherPolicy(packet) {
  let at = section(8, packet).start;
  at = readVar(packet, at).end;
  const variant = readVar(packet, at);
  at = variant.end;
  for (let i = 0; i < 2; i++) {
    const text = readVar(packet, at);
    at = text.end + text.value;
  }
  const modes = readVar(packet, at);
  at = modes.end;
  for (let i = 0; i < modes.value; i++) at = readVar(packet, at).end;
  return { width: at, immediate: at + 1, commute: at + 2 };
}

function waitAlias(packet) {
  const { start, end } = section(9, packet);
  let at = start;
  const field = () => {
    const value = readVar(packet, at);
    at = value.end;
    return value;
  };
  while (at < end) {
    field();
    for (let i = 0; i < 2; i++) {
      const text = field();
      at += text.value;
    }
    const modes = field().value;
    for (let i = 0; i < modes; i++) field();
    const policy = field().value;
    if (policy === 0) continue;
    const body = field();
    if (policy === 2) return { body, prefix: field() };
  }
  assert.fail('LLVM 17 X86 generated x87 wait alias missing');
}

function firstOperand() {
  const { start, end } = section(6);
  let at = start;
  const field = () => {
    const value = readVar(original, at);
    at = value.end;
    return value;
  };
  while (at < end) {
    field();
    const name = field();
    at += name.value;
    field();
    field();
    for (let i = 0; i < 20; i++) field();
    const slots = field().value;
    if (!slots) {
      assert.equal(field().value, 0);
      continue;
    }
    field();
    const type = field();
    for (let i = 1; i < slots; i++) { field(); field(); }
    assert(field().value > 0);
    field();
    return { type: type.start, projection: at };
  }
  assert.fail('valid operand required');
}

function writerOperand() {
  const layout = section(10);
  let cursor = layout.start;
  const get = () => {
    const field = readVar(original, cursor);
    cursor = field.end;
    return field.value;
  };
  while (cursor < layout.end) {
    get();
    get();
    if (get() === 1) {
      const conditions = get();
      for (let i = 0; i < conditions; i++) {
        get();
        get();
      }
    }
    const commands = get();
    for (let i = 0; i < commands; i++) {
      if (get() === 1) {
        get();
        return cursor;
      }
      const length = get();
      cursor += length;
    }
  }
  assert.fail('valid writer operand required');
}

function mutate(prepare, id) {
  const packet = Buffer.from(original);
  prepare(packet);
  return fix(packet, id);
}

const probes = [
  ['wrong-target', 357, mutate(p => p.writeUInt32LE(3, 16))],
  ['old-schema', 357, mutate(p => p.writeUInt32LE(2, 12))],
  ['future-schema', 357, mutate(p => p.writeUInt32LE(4, 12))],
  ['wrong-helper-abi', 357, mutate(p => p.writeUInt32LE(8, 24))],
  ['duplicate-section-id', 318, mutate(p => p.writeUInt32LE(1, section(2, p).dir))],
  ['section-overlap', 318, mutate(p => p.writeUInt32LE(section(1, p).start - 48, section(2, p).dir + 8))],
  ['oversized-register-section-count', 319, mutate(p => p.writeUInt32LE(1048577, section(3, p).dir + 4))],
  ['section-content-hash', 320, mutate(p => { p[section(4, p).start] ^= 1; })],
  ['wrong-feature-model', 98, mutate(p => { p[readVar(p, section(2, p).start).end] ^= 1; }, 2)],
  ['invalid-context-identity', 314, mutate(p => {
    const { start } = section(4, p);
    // One compact varint still encodes a value past the largest context.
    const at = start + p.subarray(start, section(4, p).end).findIndex(b => b >= 128);
    assert(at >= start);
    p[at] = 255;
    p[at + 1] = 1;
  }, 4)],
  ['wrong-decoder-record-role', 336, mutate(p => { p[recordRole()] = 2; }, 6)],
  ['record-opcode-map-mismatch', 372, mutate(p => {
    let at = readVar(p, recordRole()).end;
    at = readVar(p, at).end;
    at = readVar(p, at).end;
    p[at] = 1;
  }, 6)],
  ['operand-field-type-mismatch', 369, mutate(p => { p[firstOperand().type] = 8; }, 6)],
  ['wrong-logical-projection', 370, mutate(p => { p[firstOperand().projection] = 5; }, 6)],
  ['writer-flat-index-out-of-bounds', 354, mutate(p => { p[writerOperand()] = 127; }, 10)],
  ['matcher-width-variant-mismatch', 375, mutate(p => { p[matcherPolicy(p).width] = 1; }, 8)],
  ['matcher-commutation-form-mismatch', 376, mutate(p => { p[matcherPolicy(p).commute] = 1; }, 8)],
  ['matcher-x87-nonwait-prefix', 378, mutate(p => {
    const { prefix } = waitAlias(p);
    const { id } = recordFields(p, record =>
      record.role === 2 && record.id.end - record.id.start === prefix.end - prefix.start);
    p.copy(p, prefix.start, id.start, id.end);
  }, 9)],
];

const siblings = section(11);
assert(siblings.end > siblings.start, 'LLVM 17 X86 mode sibling fixture missing');
probes.push(['decoder-sibling-invalid-role', 373, mutate(packet => {
  const canonical = readVar(packet, siblings.start);
  const alias = readVar(packet, canonical.end);
  const { id } = recordFields(packet, record =>
    record.role === 3 && record.id.end - record.id.start === alias.end - alias.start);
  packet.copy(packet, alias.start, id.start, id.end);
}, 11)]);
probes.push(['decoder-sibling-inconsistent-shape', 374, mutate(packet => {
  const canonical = readVar(packet, siblings.start);
  const alias = readVar(packet, canonical.end);
  const { opcode } = recordFields(packet, record => record.id.value === alias.value);
  packet[opcode.start] ^= 1;
}, 6)]);
const literals = section(12);
assert(literals.end > literals.start, 'LLVM 17 X86 literal intrinsic alias fixture missing');
probes.push(['literal-intrinsic-alias-nonliteral-target', 377, mutate(packet => {
  const source = readVar(packet, literals.start);
  const destination = readVar(packet, source.end);
  assert.equal(source.end - source.start, destination.end - destination.start);
  packet.copy(packet, destination.start, source.start, source.end);
}, 12)]);

let shiftCount;
let aliasCursor = literals.start;
while (aliasCursor < literals.end) {
  const source = readVar(original, aliasCursor);
  const destination = readVar(original, source.end);
  const literal = readVar(original, destination.end);
  aliasCursor = literal.end;
  if (literal.value !== 1) continue;
  const full = recordFields(original, row => row.id.value === source.value);
  const implicit = recordFields(original, row => row.id.value === destination.value);
  const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
  if ((full.opcode.value & 254) === 0xc0 &&
      implicit.opcode.value === full.opcode.value + 16 &&
      full.kinds.length === implicit.kinds.length + 1 &&
      full.slots.length === implicit.slots.length + 1 &&
      same(full.kinds.slice(0, -1), implicit.kinds) &&
      same(full.slots.slice(0, -1), implicit.slots)) {
    shiftCount = literal;
    break;
  }
}
assert(shiftCount, 'LLVM 17 implicit shift count fixture missing');
probes.push(['shift-alias-wrong-count', 377, mutate(packet => {
  packet[shiftCount.start] = 2;
}, 12)]);

const run = (name, input) => {
  const result = spawnSync(xs, [validator], { input, encoding: 'utf8', timeout: 60000, maxBuffer: 256 * 1024 });
  writeFileSync(join(report, `${name}.log`), (result.stdout || '') + (result.stderr || ''));
  assert(!result.error, `${name}: ${result.error}`);
  return result;
};

const good = run('valid', original);
assert.equal(good.status, 0, good.stderr);
assert.equal(good.stdout, 'validated canonical X86 execution pack\n');
for (const [name, code, packet] of probes) {
  const result = run(name, packet);
  assert.notEqual(result.status, 0, name);
  assert.match(result.stderr, new RegExp(`assertion failed with code ${code}\\b`), name);
}

const verify = resolve(import.meta.dirname, '../verify_x86_bundle.mjs');
const changed = mutate(p => { p[section(1, p).start] ^= 1; }, 1);
const packetPath = join(report, 'different-member.pack');
writeFileSync(packetPath, changed);
const members = spawnSync(process.execPath, [verify, packetPath, modules], { encoding: 'utf8' });
writeFileSync(join(report, 'bundle-mismatch.log'), (members.stdout || '') + (members.stderr || ''));
assert.notEqual(members.status, 0);
assert.match(members.stderr, /bundle member mismatch: features\.xs/);
console.log(`verified ${probes.length + 1} canonical X86 corruption probes: ${report}`);
