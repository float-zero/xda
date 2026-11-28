// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { cpSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { dirname, join, sep } from 'node:path';
import { createHash } from 'node:crypto';

const stageArg = process.argv[2];
assert(stageArg, 'usage: node tools/tests/x86_reference_corpus.mjs EXTERNAL_STAGE [--report-only|--inventory-only]');
assert(process.argv.length === 3 || (process.argv.length === 4 && ['--report-only','--inventory-only'].includes(process.argv[3])));
const base = process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda');
const stage = realpathSync(stageArg);
assert(stage.startsWith(realpathSync(base) + sep), 'use an external build stage');
const capstone = process.env.XDA_REFERENCE_CAPSTONE || join(base, 'reference-backends/capstone');
const keystone = process.env.XDA_REFERENCE_KEYSTONE || join(base, 'reference-backends/keystone');
const mc = process.env.XDA_ORACLE_LLVM_MC || join(base, 'oracle-llvm17-build/bin/llvm-mc');
const objdump = process.env.XDA_ORACLE_LLVM_OBJDUMP || join(dirname(mc), 'llvm-objdump');
const xs = process.env.XS_BIN || join(homedir(), 'projs/xs/target-xda/release/xs');
const manifest = JSON.parse(readFileSync(new URL('./fixtures/x86_reference.json', import.meta.url), 'utf8'));
const sources = {};
const cases = [];
const excluded = [];
mkdirSync(join(base, 'tests'), {recursive:true});
const report = mkdtempSync(join(base, 'tests/x86-reference-'));

function run(tool, args, input) {
  const result = spawnSync(tool, args, { input, encoding: 'utf8', timeout: 1200000, maxBuffer: 64 * 1024 * 1024 });
  assert.ifError(result.error);
  return result;
}
function read(source, file) {
  const directory = source === 'capstone' ? capstone : keystone;
  const data = spawnSync('git', ['-C', directory, 'show', manifest.sources[source].commit + ':' + file],
    { maxBuffer: 32 * 1024 * 1024 });
  assert.ifError(data.error);
  assert.equal(data.status, 0, data.stderr.toString('utf8'));
  const bytes = data.stdout;
  sources[source].files[file] = createHash('sha256').update(bytes).digest('hex');
  return bytes.toString('utf8').split(/\r?\n/);
}
for (const [source, directory] of Object.entries({capstone, keystone})) {
  const info = manifest.sources[source];
  const revision = run('git', ['-C', directory, 'rev-parse', 'HEAD']);
  assert.equal(revision.status, 0, revision.stderr);
  assert.equal(revision.stdout.trim(), info.commit);
  sources[source] = { commit: info.commit, license: info.license, files: {} };
}
const version = run(mc, ['--version']);
assert.match(version.stdout, /LLVM version 17\.0\.6\b/);
const hexList = line => line.split(',').filter(byte => byte.trim()).map(byte => {
  assert.match(byte.trim(), /^(?:0[xX][0-9a-fA-F]+|[0-9]+)$/);
  const n = Number(byte);
  assert(n <= 255);
  return n.toString(16).padStart(2, '0');
}).join('');
function capstoneConfig(line) {
  const mode = /CS_MODE_(16|32|64)\b/.exec(line);
  const dialect = line.includes('CS_OPT_SYNTAX_ATT') ? 'att' : 'intel';
  const unsupported = manifest.scope.capstoneUnsupportedOptions.find(option => line.includes(option));
  return { bits: mode ? Number(mode[1]) : 0, dialect, unsupported };
}
function add(source, file, line, bits, dialect, address, input, expected) {
  assert([16, 32, 64].includes(bits));
  assert(['att', 'intel'].includes(dialect));
  assert.match(address, /^[0-9a-f]+$/);
  const row = { source, file, line, bits, dialect, address, features: 'all generated ISA extensions', input, expected };
  cases.push(row);
  return row;
}

const mcDir = manifest.sources.capstone.mc;
const listing = run('git', ['-C', capstone, 'ls-tree', '--name-only', '-r', manifest.sources.capstone.commit, '--', mcDir]);
assert.equal(listing.status, 0, listing.stderr);
const mcFiles = listing.stdout.trim().split('\n').filter(file => file.endsWith('.cs')).sort();
assert(mcFiles.length);
for (const file of mcFiles) {
  const [header, ...lines] = read('capstone', file);
  const { bits, dialect, unsupported } = capstoneConfig(header);
  assert(!unsupported);
  for (const [i, line] of lines.entries()) {
    if (!line.trim() || /^\s*(?:#|\/\/)/.test(line)) continue;
    const match = /^\s*((?:0x[0-9a-f]{2}\s*,\s*)*0x[0-9a-f]{2})\s*=\s*(.+)$/i.exec(line);
    assert(match, file + ':' + (i + 2) + ': ' + line);
    const bytes = hexList(match[1]);
    add('capstone', file, i + 2, bits, dialect, '0', {bytes}, {instructions: [{text: match[2], size: bytes.length / 2}]});
  }
}

// Treat the selected YAML blocks as data and extract just the sequence fields
// represented by decode_one. Exact detail fields remain in the pinned originals.
for (const file of manifest.sources.capstone.streams) {
  const lines = read('capstone', file);
  const starts = lines.flatMap((line, i) => /^  -(?:\s*$| input:)/.test(line) ? [i] : []);
  for (const [index, start] of starts.entries()) {
    const block = lines.slice(start, starts[index + 1]).join('\n');
    if (!/^ +arch:[ ]*"?CS_ARCH_X86\b/m.test(block)) continue;
    const data = /\bbytes:\s*\[([^\]]+)\]/.exec(block);
    const options = /\boptions:\s*\[([^\]]+)\]/.exec(block);
    if (!data || !options) {
      excluded.push({source:'capstone', file, line:start+1, reason:'fixture uses a non-inline bytes/options field'});
      continue;
    }
    const { bits, dialect, unsupported } = capstoneConfig(options[1]);
    if (unsupported || !bits) {
      excluded.push({source:'capstone', file, line:start+1, reason:unsupported ?? 'unrecognized mode'});
      continue;
    }
    const address = /\baddress:\s*(0x[0-9a-f]+|[0-9]+)/i.exec(block)?.[1] ?? '0';
    const bytes = hexList(data[1]);
    const instructions = [...block.matchAll(/^([ ]*(?:- )?)asm_text:\s*("(?:[^"\\]|\\.)*")/gm)].map((match, i, texts) => {
      const tail = block.slice(match.index, texts[i + 1]?.index);
      const size = new RegExp('^ {' + match[1].length + '}size:[ ]*(\\d+)', 'm').exec(tail);
      return { text: JSON.parse(match[2].replaceAll('\t', '\\t')), size: size ? Number(size[1]) : undefined };
    });
    assert(instructions.length || /insns:[ ]*\[\]/.test(block), file + ':' + (start + 1));
    const row = add('capstone', file, start + 1, bits, dialect, BigInt(address).toString(16), {bytes}, {instructions});
    row.upstreamOptions = options[1].match(/CS_[A-Z_0-9]+/g);
    const name = /\bname:[ ]*("(?:[^"\\]|\\.)*")/.exec(block);
    if (name) row.name = JSON.parse(name[1]);
  }
}

const regressionFiles = new Map();
for (const [name, line, bits, dialect, address, text, bytes] of manifest.assembly) {
  const file = 'suite/regress/' + name;
  if (!regressionFiles.has(file)) regressionFiles.set(file, read('keystone', file));
  assert(regressionFiles.get(file)[line-1]?.includes('.asm('));
  add('keystone', file, line, bits, dialect, address, {text}, {bytes, status:bytes === null ? 'rejected' : 'ok'});
}
const tests = [
  ['suite/test_xedparse.py', /^runTest\(\d+,\s*(True|False),\s*(0x[0-9a-f]+),\s*\[([^\]]*)\],\s*("(?:[^"\\]|\\.)*")\)/i],
  ['suite/regress/test_all_archs.py', /^\s*self\.kstest\(KS_ARCH_X86, KS_MODE_(16|32|64), b("(?:[^"\\]|\\.)*"), \[([^\]]*)\](, KS_OPT_SYNTAX_ATT)?\)/],
];
for (const [file, pattern] of tests) {
  for (const [i, line] of read('keystone', file).entries()) {
    const match = pattern.exec(line);
    if (!match) {
      assert(!/^runTest\(\d+|^\s*self\.kstest\(KS_ARCH_X86,/.test(line), file + ':' + (i + 1));
      continue;
    }
    const xed = file.endsWith('xedparse.py');
    const bytes = hexList(match[3]) || null;
    const bits = xed ? (/^True$/i.test(match[1]) ? 64 : 32) : Number(match[1]);
    const dialect = !xed && match[4] ? 'att' : 'intel';
    const address = xed ? BigInt(match[2]).toString(16) : '0';
    const text = JSON.parse(xed ? match[4] : match[2]);
    if (/[\r\n\t]/.test(text) || text.includes(';')) {
      excluded.push({source:'keystone', file, line:i+1, reason:'multiple statements or TSV control character', text, bytes});
      continue;
    }
    add('keystone', file, i + 1, bits, dialect, address, {text}, {bytes,status:bytes === null ? 'rejected' : 'ok'});
  }
}
const roundtripFile = 'suite/test_roundtrips.py';
for (const [i, line] of read('keystone', roundtripFile).entries()) {
  const match = /^\s*\("x(32|64)",\s*("(?:[^"\\]|\\.)*")\),\s*$/.exec(line);
  if (!match) {
    assert(!/^\s*\("x(?:32|64)",/.test(line), roundtripFile + ':' + (i + 1));
    continue;
  }
  const text = JSON.parse(match[2]);
  assert(!/[\r\n\t;]/.test(text));
  add('keystone', roundtripFile, i + 1, Number(match[1]), 'intel', '0', {text}, {roundtrip:'same-bytes'});
}
const input = cases.map(row => {
  const context = ({16:0,32:2,64:4})[row.bits] + Number(row.dialect === 'intel');
  const assembly = row.source === 'keystone';
  return [context, row.address, row.expected.roundtrip ? 'r' : assembly ? 'a' : 'd',
    row.input.bytes ?? '', row.input.text ?? ''].join('\t');
}).join('\n') + '\n';
writeFileSync(join(report, 'fixtures.json'), JSON.stringify({sources, excluded, cases}, null, 2) + '\n');
writeFileSync(join(report, 'inputs.tsv'), input);
if (process.argv.includes('--inventory-only')) {
  console.log(JSON.stringify({report, cases:cases.length, excluded:excluded.length}));
  process.exit(0);
}
const stagedXS = join(report, 'xs');
cpSync(join(stage, 'xs'), stagedXS, {recursive:true});
const modules = ['features', 'predicates', 'selector', 'operands', 'writer', 'encoder', 'match_rules'];
const artifactHashes = Object.fromEntries(modules.map(name => {
  const file = 'xda/gen/x86/' + name + '.xs';
  return [file, createHash('sha256').update(readFileSync(join(stagedXS, file))).digest('hex')];
}));
const driver = join(stagedXS, 'tools/x86_reference_batch.xs');
cpSync(new URL('../../xs/tools/x86_reference_batch.xs', import.meta.url), driver);
const result = run(xs, ['--interpreter', process.env.XDA_X86_ORACLE_INTERPRETER || 'msami', driver], input);
writeFileSync(join(report, 'runtime.stderr'), result.stderr);
writeFileSync(join(report, 'actual.tsv'), result.stdout);
assert.equal(result.status, 0, report + '\n' + result.stderr);
const lines = result.stdout.trimEnd().split('\n');
assert.equal(lines.length, cases.length, report);
const counts = {};
const normalize = text => text.trim().toLowerCase().replace(/\s+/g, ' ').replace(/\s*,\s*/g, ', ');
function oracle(row, bytes) {
  const args = ['--disassemble', '--show-inst', '-triple=' + (row.bits === 64 ? 'x86_64' : 'i386'),
    '-output-asm-variant=' + Number(row.dialect === 'intel')];
  if (row.bits === 16) args.push('-mattr=+16bit-mode,-32bit-mode');
  const input = '[ ' + (bytes.match(/../g) ?? []).map(b => '0x'+b).join(' ') + ' ]\n';
  const result = run(mc, args, input);
  return {status:result.status, text:result.stdout, diagnostics:result.stderr};
}
function typed(oracle) {
  if (oracle.status !== 0 || oracle.diagnostics) return null;
  const instructions = [...oracle.text.matchAll(/<MCInst #(\d+) (\w+)/g)];
  return instructions.length === 1 ? [instructions[0][1], ...[...oracle.text.matchAll(/<MCOperand ([^>]+)>/g)].map(m=>m[1])] : null;
}
function relativeTarget(row, bytes, result) {
  if (result.status !== 0 || result.diagnostics) return null;
  const decoded = /^\s*((?:j\w+|loop\w*|call\w*|xbegin)\s+(-?(?:0x[0-9a-f]+|[0-9]+)))\s+# <MCInst #\d+ /im.exec(result.text);
  if (!decoded) return null;
  const negative = decoded[2].startsWith('-');
  const displacement = BigInt(negative ? decoded[2].slice(1) : decoded[2]);
  const target = BigInt('0x' + row.address) + BigInt(bytes.length / 2) + (negative ? -displacement : displacement);
  if (row.bits === 64) return [decoded[1].split(/\s+/)[0], BigInt.asUintN(64, target).toString(16)];
  // An optional operand-size override can change the wrapping width. Only
  // equate non-64-bit targets when the arithmetic is in range for both forms.
  const limit = row.bits === 16 || bytes.match(/../g).includes('66') ? 0xffffn : 0xffffffffn;
  if (target < 0n || target > limit) return null;
  return [decoded[1].split(/\s+/)[0], target.toString(16)];
}
function assembleOracle(row) {
  const args = ['--show-encoding', '--show-inst', '-triple=' + (row.bits === 64 ? 'x86_64' : 'i386'),
    '-output-asm-variant=' + Number(row.dialect === 'intel')];
  const syntax = row.dialect === 'intel' ? '.intel_syntax noprefix' : '.att_syntax';
  const result = run(mc, args, ['.text', '.code'+row.bits, syntax, row.input.text, ''].join('\n'));
  return {status:result.status, text:result.stdout, diagnostics:result.stderr};
}
function encodedBytes(result) {
  if (result.status !== 0 || result.diagnostics) return null;
  const matches = [...result.text.matchAll(/# encoding: \[([^\]]+)\]/g)];
  if (matches.length !== 1) return null;
  const bytes = matches[0][1].split(',').map(x=>x.trim());
  return bytes.every(x=>/^0x[0-9a-f]{2}$/i.test(x)) ? hexList(bytes.join(',')) : null;
}
function oracleBoundaries(row, actual) {
  const bytes = row.input.bytes;
  const file = join(report, 'oracle-stream.o');
  const triple = row.bits === 64 ? 'x86_64' : 'i386';
  const source = '.text\n.globl fixture\nfixture:\n.byte ' + bytes.match(/../g).map(b=>'0x'+b).join(',') + '\n';
  const assembly = run(mc, ['-triple='+triple, '-filetype=obj', '-o', file], source);
  assert.equal(assembly.status, 0, assembly.stderr);
  const options = row.bits === 16 ? ['--mattr=+16bit-mode,-32bit-mode'] : [];
  const result = run(objdump, ['-d', '--adjust-vma=0x'+row.address,
    '--x86-asm-syntax='+row.dialect, ...options, file]);
  assert.equal(result.status, 0, result.stderr);
  const instructions = [...result.stdout.matchAll(/^[ \t]*([0-9a-f]+):[ \t]+((?:[0-9a-f]{2}[ \t]+)+)(\S[^\r\n]*)$/gm)]
    .map(match=>({address:match[1], bytes:match[2].replace(/[ \t]/g,''), text:match[3].trimEnd().replace(/\s+<.*>$/,'')}));
  assert.equal(instructions.map(insn=>insn.bytes).join(''),bytes,result.stdout);
  const invalid = instructions.findIndex(insn=>insn.text === '<unknown>');
  const recognized = invalid === -1 ? instructions : instructions.slice(0,invalid);
  const sameBoundary = recognized.length === actual.length && recognized.every((insn,i)=>insn.bytes.length === actual[i].size*2);
  const sameText = sameBoundary && recognized.every((insn,i)=>normalize(insn.text) === normalize(actual[i].text));
  const outcome = invalid !== -1 ? sameBoundary ? 'llvm-invalid-prefix-agrees' : 'llvm-invalid-prefix-differs' :
    sameText ? 'llvm-boundaries-and-text-agree' : sameBoundary ? 'llvm-boundaries-agree' : 'llvm-boundaries-differ';
  return {outcome, instructions};
}
const objdumpVersion = run(objdump, ['--version']);
assert.match(objdumpVersion.stdout, /LLVM version 17\.0\.6\b/);
for (const [i, row] of cases.entries()) {
  const fields = lines[i].split('|');
  let category;
  if (row.expected.roundtrip) {
    const [status, bytes, decoded, size, reassembled, replay, text] = fields;
    row.actual = {status:Number(status), bytes, decodeStatus:Number(decoded), size:Number(size),
      reassembleStatus:Number(reassembled), replay, text};
    if (status !== '0') category = 'assembly-failure';
    else if (decoded !== '0' || Number(size) * 2 !== bytes.length) category = 'decode-difference';
    else if (reassembled !== '0' || bytes !== replay) category = 'roundtrip-difference';
    else category = 'exact-roundtrip';
    if (category !== 'exact-roundtrip') {
      row.llvm = {source:assembleOracle(row)};
      if (bytes) row.llvm.candidate = oracle(row,bytes);
      if (replay) row.llvm.replay = oracle(row,replay);
    }
  } else if (row.source === 'keystone') {
    const [status, bytes] = fields;
    row.actual = {status:Number(status), bytes};
    if (row.expected.status === 'rejected') category = status !== '0' && bytes === '' ? 'exact' : 'unexpected-acceptance';
    else if (status === '0' && bytes === row.expected.bytes) category = 'exact';
    else if (status !== '0') category = 'assembly-failure';
    else {
      row.llvm = {reference:oracle(row,row.expected.bytes), candidate:oracle(row,bytes)};
      const from = typed(row.llvm.reference);
      const to = typed(row.llvm.candidate);
      const fromTarget = relativeTarget(row, row.expected.bytes, row.llvm.reference);
      const toTarget = relativeTarget(row, bytes, row.llvm.candidate);
      const numericBranch = /^\s*(?:j\w+|loop\w*|call\w*|xbegin)\s+(?:0x[0-9a-f]+|[0-9]+)\s*$/i.test(row.input.text);
      if (fromTarget || toTarget || numericBranch) {
        row.relative = {reference:fromTarget, candidate:toTarget};
        category = fromTarget && toTarget && JSON.stringify(fromTarget) === JSON.stringify(toTarget)
          ? 'equivalent-encoding' : 'byte-difference';
      } else {
        category = from && to && from.length > 1 && JSON.stringify(from) === JSON.stringify(to)
          ? 'equivalent-encoding' : 'byte-difference';
      }
    }
    if (!['exact','equivalent-encoding'].includes(category)) {
      row.llvm ??= {};
      row.llvm.source = assembleOracle(row);
      const independentlyEncoded = encodedBytes(row.llvm.source);
      row.llvm.sourceBytesMatchCandidate = independentlyEncoded !== null && independentlyEncoded === bytes;
      if (row.expected.bytes) row.llvm.reference ??= oracle(row, row.expected.bytes);
    }
  } else {
    assert.equal(fields.length % 3, 0, JSON.stringify(row));
    const instructions = [];
    for (let j = 0; j < fields.length; j+=3) instructions.push({status:Number(fields[j]), size:Number(fields[j+1]), text:fields[j+2]});
    row.actual = {instructions};
    const successful = instructions.filter(insn=>insn.status===0);
    const expected = row.expected.instructions;
    const sameShape = successful.length === expected.length &&
      expected.every((insn,j)=>insn.size === undefined || insn.size === successful[j].size);
    const sameText = sameShape && expected.every((insn,j)=>normalize(insn.text) === normalize(successful[j].text));
    category = sameText ? 'exact' : sameShape ? 'text-difference' : 'decode-difference';
    if (category !== 'exact') {
      row.llvm = oracle(row,row.input.bytes);
      if (sameShape) row.llvm.addressedText = oracleBoundaries(row,successful);
      else row.llvm.boundaries = oracleBoundaries(row,successful);
      const llvmText = [...row.llvm.text.matchAll(/^(.*?)\s*# <MCInst #\d+ /gm)].map(m=>normalize(m[1]));
      if (category === 'text-difference' && BigInt('0x' + row.address) === 0n && !row.llvm.diagnostics &&
          llvmText.length === successful.length && successful.every((insn,j)=>normalize(insn.text) === llvmText[j])) {
        category = 'llvm-spelling-different-from-capstone';
      }
    }
  }
  row.outcome = category;
  const bySource=counts[row.source] ??= {};
  bySource[category]=(bySource[category] ?? 0)+1;
}
const dimensions=Object.fromEntries(Object.entries(Object.groupBy(cases, x=>[x.source,x.bits,x.dialect].join('/')))
  .map(([key,value])=>[key,value.length]));
const boundaries = Object.fromEntries(Object.entries(Object.groupBy(cases.filter(row=>row.llvm?.boundaries),
  row=>row.llvm.boundaries.outcome)).map(([key,value])=>[key,value.length]));
const addressedText = Object.fromEntries(Object.entries(Object.groupBy(cases.filter(row=>row.llvm?.addressedText),
  row=>row.llvm.addressedText.outcome)).map(([key,value])=>[key,value.length]));
writeFileSync(join(report,'report.json'),JSON.stringify({sources, stage, artifactHashes, llvm:version.stdout,
  objdump:objdumpVersion.stdout, counts, dimensions, boundaries, addressedText, excluded, scope:manifest.scope, cases},null,2)+'\n');
console.log(JSON.stringify({report, counts, dimensions, boundaries, excluded:excluded.length}));
const differences=cases.filter(row=>!['exact','equivalent-encoding','exact-roundtrip'].includes(row.outcome));
if (differences.length && !process.argv.includes('--report-only')) process.exitCode=1;
