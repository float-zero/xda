// LLVM 17 differential checks for TableGen system-register operands.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {oracleToolchain} from './oracle_toolchain.mjs';
import {physicalA64Attributes} from './a64_oracle_features.mjs';

const root = process.env.XDA_SOURCE_ROOT || path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const mc = process.env.XDA_ORACLE_LLVM_MC || process.env.XDA_ORACLE_MC
    || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const stage = fs.mkdtempSync(path.join(build, 'tests/a64-sysreg-'));
const triple = 'aarch64-none-eabi';
const attributes = physicalA64Attributes(build);

function invoke(exe, args, input) {
    return spawnSync(exe, args, {input, encoding: 'utf8', timeout: 1_200_000, maxBuffer: 16 * 1024 * 1024});
}
function run(exe, args, input) {
    const r = invoke(exe, args, input);
    assert(!r.error && r.status === 0, `${exe}: ${r.error || r.stderr}`);
    return r.stdout;
}
const oracle = oracleToolchain(run, {...process.env, XDA_ORACLE_LLVM_MC: mc});
assert.equal(oracle.assemblerVersion, 'LLVM version 17.0.6');

const positives = [
    'mrs x8, trcstatr',
    'mrs x8, icc_iar1_el1',
    'msr ICC_EOIR1_EL1, x8',
    'mrs x0, DBGDTRRX_EL0',
    'msr dbgdtrtx_el0, x0',
    'mrs x9, trcextinselr',
    'msr trcextinselr, x11',
    'mrs x0, ZCR_EL1',
    'mrs x0, CCSIDR2_EL1',
    'mrs x0, VSCTLR_EL2',
    'mrs x4, S3_6_C15_C15_7',
    'msr s2_7_c15_c15_7, x5',
    'mrs x2, S3_1_C0_C0_2',
    'mrs x4, S3_0_C12_C12_0',
    'mrs x2, S0_0_C0_C0_0',
    'mrs x2, s1_0_c0_c0_0',
    'msr S0_1_C1_C1_1, x5',
    'msr s1_7_c15_c15_7, x5',
];
const rejects = [
    'msr TRCSTATR, x3',
    'mrs x0, ICC_EOIR1_EL1',
    'mrs x0, DBGDTRTX_EL0',
    'msr DBGDTRRX_EL0, x0',
    'mrs x0, unknown_el1',
    'mrs w0, TRCSTATR',
    'mrs x2, S4_0_C0_C0_0',
    'mrs x2, S3_8_C0_C0_0',
    'mrs x2, S3_0_C01_C0_0',
    'mrs x2, S3_0_C16_C0_0',
    'mrs x2, S3_0_C0_C0_8',
    'mrs x2, S03_0_C0_C0_0',
    'mrs x2, S3_0_C0_C00_0',
    'mrs x2, S3_0_C0_C0_0_',
];

const source = path.join(stage, 'cases.s'), object = path.join(stage, 'cases.o');
fs.writeFileSync(source, '.text\n' + positives.join('\n') + '\n');
oracle.assemble(source, object, {triple, attributes});
const dump = oracle.disassemble(object, {attributes, options: ['--print-imm-hex=false']});
fs.writeFileSync(path.join(stage, 'cases.dump'), dump);
const words = [...dump.matchAll(/^\s*([0-9a-f]+):[ \t]+([0-9a-f]{8})[ \t]+([^\n]+)$/gm)];
assert.equal(words.length, positives.length, dump);
const cases = [];
for (const [i, assembly] of positives.entries()) {
    const [, address, word, format] = words[i];
    const bad = rejects[i];
    if (bad) {
        const reference = invoke(mc, ['-triple=' + triple, '-mattr=' + attributes.join(',')], bad + '\n');
        assert(!reference.error && reference.status !== 0 && reference.stderr.includes('error:'), `LLVM accepted ${bad}`);
        cases.push({assembly: bad, address, word, format, reject: true});
    }
    cases.push({assembly, address, word, format, reject: false});
}
// Default AArch64 has none of these register-name requirements.
for (const asm of ['mrs x0, ZCR_EL1', 'mrs x0, CCSIDR2_EL1', 'mrs x0, VSCTLR_EL2']) {
    const reference = invoke(mc, ['-triple=' + triple, '-mattr=+v8a'], asm + '\n');
    assert(!reference.error && reference.status !== 0 && reference.stderr.includes('error:'));
}

const input = cases.map((c, i) => `${i}\t${c.address}\t${c.word}\t${c.assembly}\n`).join('');
fs.writeFileSync(path.join(stage, 'input.tsv'), input);
const actual = run(xs, [path.join(root, 'xs/tests/upstream_a64.xs')], input);
fs.writeFileSync(path.join(stage, 'actual.tsv'), actual);
const rows = actual.trimEnd().split('\n').filter(row => !row.startsWith('#case\t'));
assert.equal(rows.length, cases.length, actual);
const normalize = text => text.replaceAll('\\t', '\t').trim().replace(/[ \t]+/g, ' ');
const failures = [];
for (const [i, row] of rows.entries()) {
    const [id, phase, diagnostic, word, decode, roundtrip, reencoded, text] = row.split('\t');
    assert.equal(Number(id), i);
    const c = cases[i];
    const expected = Number.parseInt(c.word, 16);
    const assembled = c.reject ? phase !== '0' : phase === '0' && Number(word) === expected;
    if (!assembled || decode !== '2' || normalize(text) !== normalize(c.format)
        || roundtrip !== '0' || Number(reencoded) !== expected) {
        failures.push({...c, phase, diagnostic, word, decode, roundtrip, reencoded, text});
    }
}
fs.writeFileSync(path.join(stage, 'failures.json'), JSON.stringify(failures, null, 2) + '\n');
console.log(`A64 SysReg: ${cases.length - failures.length}/${cases.length} against ${oracle.assemblerVersion}: ${stage}`);
assert.equal(failures.length, 0, JSON.stringify(failures.slice(0, 6)));
