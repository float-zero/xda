// Exhaust ARM and Thumb modified immediate encodings against independent LLVM.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {oracleToolchain} from './oracle_toolchain.mjs';

const root = path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const dir = fs.mkdtempSync(path.join(build, 'tests/arm-immediate-'));

function invoke(exe, args, input) {
    return spawnSync(exe, args, {input, encoding: 'utf8', timeout: 1_200_000, maxBuffer: 64 * 1024 * 1024});
}

function run(exe, args, input) {
    const r = invoke(exe, args, input);
    assert(!r.error && r.status === 0, `${exe}: ${r.error || r.stderr}`);
    return r.stdout;
}
const toolchain = oracleToolchain(run);

function assembleArgs(name, mode, instructions) {
    const src = path.join(dir, `${name}.s`);
    const obj = src + '.o';
    fs.writeFileSync(src, ['.syntax unified', '.arch armv7-a', '.text', mode, ...instructions, ''].join('\n'));
    const args = toolchain.assembleArgs(src, obj, {triple:'armv7-none-eabi'});
    return {obj, args};
}

function oracle(name, mode, instructions) {
    const {obj, args} = assembleArgs(name, mode, instructions);
    run(toolchain.assembler, args);
    const dump = toolchain.disassemble(obj, {options:['--print-imm-hex=false']});
    fs.writeFileSync(obj + '.dump', dump);
    const rows = [...dump.matchAll(/^\s*[0-9a-f]+:[ \t]+([0-9a-f]{8}|[0-9a-f]{4}(?: [0-9a-f]{4})?|[0-9a-f]{2}(?: [0-9a-f]{2})*)[ \t]+([^\n]+)$/gm)];
    assert.equal(rows.length, instructions.length, obj);
    return rows.map(([, raw, text]) => ({
        hex: raw.split(' ').flatMap(word => word.match(/../g).reverse()).join(''),
        text: text.trim().replace(/\s+/g, ' '),
    }));
}

const cases = [];
const exhaustive = !process.argv.includes('--boundaries');
for (const bits of [32, 16]) {
    const mode = bits === 32 ? '.arm' : '.thumb';
    const prefix = bits === 32 ? 'arm' : 'thumb';
    const orr = bits === 32 ? 'orr' : 'orr.w';
    const seed = oracle(prefix + '-seed', mode, [`${orr} r4, r5, #0`])[0];
    if (exhaustive) {
        const code = Buffer.from(seed.hex, 'hex');
        const base = bits === 32 ? code.readUInt32LE() : code.readUInt16LE() * 65536 + code.readUInt16LE(2);
        const encodings = Array.from({length: 4096}, (_, raw) => {
            const word = bits === 32 ? base + raw : base + ((raw & 2048) << 15) + ((raw & 1792) << 4) + (raw & 255);
            return `${bits === 32 ? '.inst' : '.inst.w'} 0x${word.toString(16)}`;
        });
        const decoded = oracle(prefix + '-encoding-space', mode, encodings);
        const reassembled = oracle(prefix + '-canonical', mode, decoded.map(x => x.text));
        for (let i = 0; i < decoded.length; i++) {
            const x = decoded[i];
            // LLVM accepts the three unpredictable Thumb zero-splat forms and
            // prints them as #0, whose canonical encoding differs from the input.
            if (bits === 32 || ![256, 512, 768].includes(i)) {
                assert.equal(reassembled[i].hex, x.hex, `LLVM modified immediate ${bits}:${i}`);
            } else {
                assert.equal(reassembled[i].hex, seed.hex);
            }
            cases.push({...x, bits, asm: x.text, expectedHex: reassembled[i].hex, status: '0'});
        }
    }
    const extras = bits === 32
        ? ['orrsne r4, r5, #0xf000000f', 'orrcs r4, r5, #0x80000000', 'orrcc r4, r5, #0x80000000',
            'orral r4, r5, #2147483648', 'orr r14, r13, #-2147483648', 'orr r4, r5, #2147483648',
            'movw sp, #65535', 'movt lr, #0xbeef', 'cmn r12, #0x80000000', 'tst r0, #0x80000000']
        : ['orr r4, r5, #0xff00ff00', 'orr r12, lr, #0x80000000', 'movw r12, #65535',
            'movt lr, #0xbeef', 'cmn r12, #0x80000000', 'tst r0, #0x80000000'];
    oracle(prefix + '-boundaries', mode, extras).forEach((x, i) => {
        cases.push({...x, bits, asm: extras[i], expectedHex: x.hex, status: '0'});
    });
    const rejected = [`orr r4, r5, #0x12345678`, `orr r4, r5, #0x100000000`,
        'movw pc, #1', 'movw r0, #65536', 'movt lr, #65536',
        ...(bits === 32 ? ['orr r4, r5, #256, #2', 'orr r4, r5, #4, #1', 'orr r4, r5, #4, #32']
            : ['movw sp, #1', 'orr r4, sp, #0x80000000'])];
    rejected.forEach((asm, i) => {
        const status = invoke(toolchain.assembler, assembleArgs(prefix + '-reject-' + i, mode, [asm]).args).status;
        // LLVM's parser narrows modified immediates to 32 bits. The public
        // API reports an operand error for values outside the 32-bit range.
        // A32 MOVW PC can assemble in LLVM, but its decoder signals SoftFail.
        if (!asm.endsWith('#0x100000000') && !(bits === 32 && asm === 'movw pc, #1')) {
            assert.notEqual(status, 0, asm);
        }
        // MOVW/MOVT have a fixed unsigned 16-bit field. Modified immediate
        // forms can reject a value that fits 32 bits but has no representation.
        cases.push({...seed, bits, asm, expectedHex: '', status: asm.endsWith('#65536') ? '5' : '4'});
    });
}

const input = cases.map(c => `arm\t${c.bits}\t\t0\t${c.hex}\t${c.asm}\n`).join('');
fs.writeFileSync(path.join(dir, 'input.tsv'), input);
const output = run(xs, [path.join(root, 'xs/tests/extensions_batch.xs')], input);
fs.writeFileSync(path.join(dir, 'actual.tsv'), output);
const rows = output.trimEnd().split('\n');
assert.equal(rows.length, cases.length, dir);
const normalized = text => text.toLowerCase().replace(/\s+/g, '');
const failures = [];
cases.forEach((c, i) => {
    const [decoded, length, text, status, hex] = rows[i].split('\t');
    if (decoded !== '0' || Number(length) !== c.hex.length / 2 || normalized(text) !== normalized(c.text)
        || status !== c.status || hex !== c.expectedHex) failures.push({...c, actual: rows[i]});
});
fs.writeFileSync(path.join(dir, 'failures.json'), JSON.stringify(failures, null, 2) + '\n');
console.log(`${cases.length - failures.length}/${cases.length} cases passed against ${toolchain.assemblerVersion} / ${toolchain.disassemblerVersion}`);
console.log(dir);
assert.equal(failures.length, 0, JSON.stringify(failures.slice(0, 10)));
