// Build-time verification of the X86 module digests in the typed execution pack.
import { createHash } from 'node:crypto';
import { readFileSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';

const major = 2;
const minor = 3;
const memberNames = [
  'features.xs', 'predicates.xs', 'selector.xs', 'operands.xs',
  'match_rules.xs', 'writer.xs', 'encoder.xs',
];
const [packetName, modulesName] = process.argv.slice(2);
if (!packetName || !modulesName) throw new Error('usage: verify_x86_bundle.mjs target.pack MODULE_DIRECTORY');
if (statSync(packetName).size > 16777216) throw new Error('X86 execution pack exceeds build-time size limit');
const packet = readFileSync(packetName);
const field = (at) => packet.readUInt32LE(at);
if (packet.length < 520 || packet.toString('ascii', 0, 8) !== 'XDAEXEC2' ||
    field(8) !== major || field(12) !== minor || field(16) !== 2 ||
    field(20) !== 0x110006 || field(24) !== 9 || field(28) !== 7 ||
    field(36) !== packet.length - 48 || field(48) !== 12 ||
    field(56) !== 1 || field(60) !== memberNames.length ||
    field(64) !== 248 || field(68) !== memberNames.length * 32) {
  throw new Error('unexpected canonical X86 execution bundle');
}
for (const [index, name] of memberNames.entries()) {
  const fileName = join(resolve(modulesName), name);
  const member = readFileSync(fileName);
  const digest = createHash('sha256').update(member).digest();
  const offset = 296 + index * 32;
  if (member.length === 0 || !digest.equals(packet.subarray(offset, offset + 32))) {
    throw new Error(`X86 execution bundle member mismatch: ${name}`);
  }
}
console.log('verified seven canonical X86 bundle members');
