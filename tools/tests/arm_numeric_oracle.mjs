// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {spawnSync} from 'node:child_process';

const stage = path.resolve(process.argv[2]);
const xs = process.env.XS_BIN || path.join(process.env.HOME, 'projs/xs/target-xda/release/xs');
const mc = process.env.XDA_ORACLE_LLVM_MC ||
  path.join(process.env.HOME, 'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const probe = path.join(stage, 'xs/tools/arm_numeric_stage_probe.xs');
const output = path.dirname(stage);
const profiles = {
  'armv7-a': ['armv7a', 'a32'],
  'armv4t': ['thumbv4t', 'thumb'],
  'armv5te': ['thumbv5te', 'thumb'],
  'armv6-m': ['thumbv6m', 'thumb'],
  'armv8-m.base': ['thumbv8m.base', 'thumb'],
  'armv8-m.main': ['thumbv8m.main', 'thumb'],
  'armv7-thumb': ['thumbv7a', 'thumb'],
  'armv8.1-m.main': ['thumbv8.1m.main', 'thumb'],
};
function run(command, args, input) {
  const result = spawnSync(command, args, {input, encoding: 'utf8', timeout: 600_000});
  if (result.error) throw result.error;
  return result;
}
assert.match(run(mc, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
const cases = [];
function add(profile, feature, source, options = {}) {
  const [triple, mode] = profiles[profile];
  if (profile === 'armv7-thumb') profile = 'armv7-a';
  const {
    address = 0, oracleSource = source, assemblyStatus = 0,
    decodeStatus = 0, knownBytes = '', publicText, matchID, matchText, writerInput = 'typed',
  } = options;
  const args = ['-triple=' + triple + '-none-eabi', optionalFeature(feature), '-show-inst']
    .filter(Boolean);
  let hex = knownBytes, assembledID = matchID, decodedID, text;
  if (assemblyStatus === 0) {
    const oracle = run(mc, [...args, '-show-encoding'], oracleSource + '\n');
    const encoding = oracle.stdout.match(/encoding: \[([^\]]+)\]/);
    assert.equal(oracle.status, 0, source + '\n' + oracle.stderr);
    assert(encoding, oracle.stdout);
    hex = encoding[1].split(',').map(octet => octet.trim().slice(2)).join('');
    assembledID ??= Number(oracle.stdout.match(/<MCInst #(\d+)/)[1]);
  }
  if (hex && decodeStatus === 0) {
    const bytes = hex.match(/../g).map(octet => '0x' + octet).join(' ');
    const oracle = run(mc, [...args, '-disassemble'], bytes + '\n');
    const decoded = oracle.stdout.match(/^\s*(\S[^\n]*?)\s+@ <MCInst #(\d+)/m);
    assert(decoded, oracle.stdout + oracle.stderr);
    decodedID = Number(decoded[2]);
    text = publicText ?? decoded[1];
  }
  cases.push({profile, feature, source, oracleSource, mode, address, hex, assemblyStatus,
    decodeStatus: hex ? decodeStatus : 2, assembledID, decodedID, text, matchText, writerInput});
}
function optionalFeature(feature) {
  return feature ? '-mattr=+' + feature : '';
}
const a32 = 'armv7-a', mve = 'armv8.1-m.main';
for (const text of ['adr r0, #0', 'adr r1, #4', 'adrne r3, #-4', 'adr r7, #1024', 'adr r2, #-1024', 'adr r0, #-0',
  'adds r0, pc, #4']) add(a32, '', text, text.startsWith('adr') ? {matchText: text} : {});
add(a32, '', 'adr r0, #-0', {matchText: 'adr r0, #-0', writerInput: 'llvm-negative-zero'});
add(a32, '', 'adr r0, #-2147483648', {oracleSource: 'sub r0, pc, #0x80000000', matchID: 741, matchText: 'adr r0, #-2147483648'});
add(a32, '', 'adr r0, #0x80000000', {oracleSource: 'sub r0, pc, #0x80000000', matchID: 741, matchText: 'adr r0, #-2147483648'});
add(a32, '', 'adr r0, 0x80001008', {address: 0x1000, oracleSource: 'sub r0, pc, #0x80000000', matchID: 741, matchText: 'adr r0, #-2147483648'});
add(a32, '', 'adr r1, 0x100c', {address: 0x1000, oracleSource: 'adr r1, #4', matchText: 'adr r1, #4'});
add(a32, '', 'adr r1, 4', {address: 0xfffffffc, oracleSource: 'adr r1, #0', matchText: 'adr r1, #0'});
add(a32, '', 'adr r0, #257', {assemblyStatus: 5});
add(a32, '', 'adr r0, #0x100000000', {assemblyStatus: 5});
add(a32, '', 'adr r0, 0x100000000', {assemblyStatus: 5});
add(a32, '', 'adr r0, 0x100c', {address: 0x1002, assemblyStatus: 5});
for (const width of [8, 16]) {
  for (const end of ['b', 't']) {
    for (const sign of ['s', 'u']) {
      const name = 'vshll' + end + '.' + sign + width;
      add(mve, 'mve', name + ' q0, q1, #1');
      add(mve, 'mve', name + ' q7, q0, #' + (width - 1));
      add(mve, 'mve', name + ' q7, q0, #' + width);
    }
  }
}
for (const text of ['vshllb.s8 q0, q1, #0', 'vshllb.s8 q0, q1, #9', 'vshllt.u16 q7, q0, #17',
  'vshllb.s8 q8, q1, #1']) add(mve, 'mve', text, {assemblyStatus: 4});
add(mve, '', 'vshllb.s8 q0, q1, #1', {assemblyStatus: 1, knownBytes: 'a9ee420f', decodeStatus: 1});
for (const text of ['bfcsel #2, #4, #4, eq', 'bfcsel #2, #-4, #6, ne',
  'bfcsel #2, #-4096, #4, eq', 'bfcsel #30, #4094, #34, eq'])
  add(mve, 'lob', text);
for (const text of ['bfcsel #2, #4096, #4, eq', 'bfcsel #2, #-4098, #4, eq',
  'bfcsel #2, #4, #5, eq', 'bfcsel #2, #4, #8, eq', 'bfcsel #0, #4, #2, eq',
  'bfcsel #32, #4, #34, eq', 'bfcsel #2, #3, #4, eq'])
  add(mve, 'lob', text, {assemblyStatus: 5});
add(mve, 'lob', 'bfcsel #2, #4, #4, al', {assemblyStatus: 4});
add('armv8-m.main', '', 'bfcsel #2, #4, #4, eq', {assemblyStatus: 1, knownBytes: '80f003e0', decodeStatus: 1});

for (const profile of ['armv4t', 'armv5te', 'armv6-m', 'armv8-m.base']) {
  add(profile, '', 'bl 6', {oracleSource: 'bl #2', publicText: 'bl 0x6'});
  add(profile, '', 'bl 0xffc00004', {oracleSource: 'bl #-4194304', publicText: 'bl 0xffc00004'});
}
add('armv5te', '', 'blx 8', {oracleSource: 'blx #4', publicText: 'blx 0x8'});
add('armv5te', '', 'blx 8', {address: 2, oracleSource: 'blx #4', publicText: 'blx 0x8'});
for (const profile of ['armv4t', 'armv6-m', 'armv8-m.base'])
  add(profile, '', 'blx 8', {assemblyStatus: 1, knownBytes: '00f002e8', decodeStatus: 1});
for (const profile of ['armv4t', 'armv5te']) {
  add(profile, '', 'bl 0x400002', {oracleSource: 'bl #4194302', publicText: 'bl 0x400002'});
  add(profile, '', 'bl 0x400004', {assemblyStatus: 5, knownBytes: '00f000f0', decodeStatus: 3});
}
for (const profile of ['armv6-m', 'armv8-m.base']) {
  add(profile, '', 'bl 0x400004', {oracleSource: 'bl #4194304', publicText: 'bl 0x400004'});
  for (const text of ['dmb sy', 'dsb sy', 'isb sy', 'mrs r2, apsr', 'msr apsr_nzcvq, r2'])
    add(profile, '', text);
  add(profile, '', 'udf.w #1', {assemblyStatus: 1, knownBytes: 'f0f701a0', decodeStatus: 1});
}

for (const [hex, displacement, exchange] of [
  ['00f001d8', 8388610, false], ['00f001f0', 4194306, false],
  ['00f001d0', 12582914, false], ['fff7fedf', -8388612, false],
  ['00f002c8', 8388612, true], ['00f002e0', 4194308, true],
]) {
  const mnemonic = exchange ? 'blx' : 'bl';
  const absolute = '0x' + ((displacement + 4) >>> 0).toString(16);
  const source = mnemonic + ' ' + absolute;
  add('armv5te', '', source, {assemblyStatus: 5, knownBytes: hex, decodeStatus: 3});
  add('armv7-thumb', '', source, {oracleSource: mnemonic + ' #' + displacement, publicText: source});
  assert.equal(cases.at(-1).hex, hex, 'independent raw J-bit control');
}

const input = cases.map(test => [test.profile, test.feature, test.mode, test.source, test.hex,
  String(test.address), test.matchText === undefined ? '' : test.writerInput].join('\t')).join('\n') + '\n';
fs.writeFileSync(path.join(output, 'arm-numeric-expected.json'), JSON.stringify(cases, null, 2));
const execution = run(xs, [probe], input);
fs.writeFileSync(path.join(output, 'arm-numeric-actual.tsv'), execution.stdout);
assert.equal(execution.status, 0, execution.stderr);
const actual = execution.stdout.trimEnd().split('\n').map(line => line.split('|'));
assert.equal(actual.length, cases.length);
function normalize(text) {
  return text.trim().toLowerCase().replace(/\s+/g, ' ');
}
const failures = [];
for (const [index, test] of cases.entries()) {
  const [enc, hex, matcher, dec, consumed, decoder, prefix, text, matchText] = actual[index];
  try {
    assert.equal(Number(enc), test.assemblyStatus, 'assemble status');
    assert.equal(hex, test.assemblyStatus === 0 ? test.hex : '', 'encoding');
    if (test.assembledID !== undefined) assert.equal(Number(matcher), test.assembledID, 'match ID');
    assert.equal(Number(dec), test.decodeStatus, 'decode status');
    assert.equal(Number(consumed), test.decodeStatus === 0 ? test.hex.length / 2 : 0, 'consumed');
    if (test.decodedID !== undefined) assert.equal(Number(decoder), test.decodedID, 'decode ID');
    assert.equal(prefix, '1', 'all truncated prefixes');
    if (test.text !== undefined) assert.equal(normalize(text), normalize(test.text), 'text');
    if (test.matchText !== undefined) assert.equal(normalize(matchText), normalize(test.matchText), 'matched text');
  } catch (error) {
    failures.push({index, test, actual: actual[index], assertion: error.message});
  }
}
fs.writeFileSync(path.join(output, 'arm-numeric-failures.json'), JSON.stringify(failures, null, 2));
assert.equal(failures.length, 0, JSON.stringify(failures, null, 2));
console.log('ARM numeric public forms, record IDs, exact LLVM17 bytes/text and wrong-profile/feature/range/truncation:', cases.length);
