// Independent mutations of LLVM record bindings used by the direct A64 backend.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';

const root = path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const llvm = process.env.LLVM_SRC || path.join(build, 'llvm-src/llvm');
const backend = process.env.TBLGEN || path.join(build, 'build-tblgen/llvm-tblgen');
const target = path.join(llvm, 'lib/Target/AArch64');
assert(path.resolve(build) !== root && !path.resolve(build).startsWith(root + path.sep));
const stage = fs.mkdtempSync(path.join(build, 'tests/a64-direct-validation-'));
const records = path.join(stage, 'AArch64');
fs.cpSync(target, records, {recursive: true, filter: p => !path.extname(p) || p.endsWith('.td')});

function run(args) {
    const r = spawnSync(backend, args, {encoding: 'utf8', timeout: 300_000,
        maxBuffer: 16 * 1024 * 1024});
    assert(!r.error, String(r.error));
    return r;
}

const help = run(['--help']);
assert.equal(help.status, 0, help.stderr);
assert(!/--gen-xda-a64-(?:data|helpers)\s/.test(help.stdout));
for (const action of ['decoder', 'encoder', 'matcher', 'writer', 'metadata']) {
    assert(help.stdout.includes('--gen-xda-a64-record-' + action));
}

const includes = ['-I', path.join(llvm, 'include'), '-I', records];
const entry = path.join(records, 'AArch64.td');
const cases = [
    {
        action: 'decoder',
        source: 'AArch64InstrInfo.td',
        find: 'DecodeSyspXzrInstruction',
        replace: 'DecodeXdaUnboundInstruction',
        message: /unlowered A64 decode helper DecodeXdaUnboundInstruction/,
        fatal: true,
    },
    {
        action: 'writer',
        source: 'AArch64InstrFormats.td',
        find: 'printImmScale<4>',
        replace: 'printXdaUnboundScale<4>',
        message: /unsupported A64 writer printXdaUnboundScale/,
        fatal: false,
    },
    {
        action: 'encoder',
        source: 'AArch64InstrFormats.td',
        find: 'getAddSubImmOpValue',
        replace: 'getXdaUnboundAddSubOpValue',
        message: /unimplemented encoder helper getXdaUnboundAddSubOpValue/,
        fatal: false,
    },
];

for (const test of cases) {
    const file = path.join(records, test.source);
    const original = fs.readFileSync(file, 'utf8');
    assert(original.includes(test.find));
    const output = path.join(stage, test.action + '.xs');
    fs.writeFileSync(file, original.replace(test.find, test.replace));
    try {
        const r = run(['-gen-xda-a64-record-' + test.action, ...includes, entry, '-o', output]);
        if (test.fatal) {
            assert.notEqual(r.status, 0, r.stderr);
            assert.match(r.stderr, test.message);
            assert(!fs.existsSync(output) || fs.statSync(output).size === 0);
        } else if (test.action === 'encoder') {
            assert.equal(r.status, 0, r.stderr);
            const report = run(['-gen-xda-a64-rule-inventory', ...includes, entry]);
            assert.equal(report.status, 0, report.stderr);
            assert.match(report.stdout, test.message);
        } else {
            assert.equal(r.status, 0, r.stderr);
            assert.match(r.stderr, test.message);
        }
    } finally {
        fs.writeFileSync(file, original);
    }
}

const badRegister = path.join(stage, 'missing-alt-name.td');
fs.writeFileSync(badRegister, `include "AArch64.td"
def XdaMissingVectorName : Register<"test"> {
  let RegAltNameIndices = [vreg];
  let AltNames = [];
}
`);
const rejected = run(['-gen-xda-xs-registers', ...includes, badRegister]);
assert.notEqual(rejected.status, 0, rejected.stderr);
assert.match(rejected.stderr, /missing vreg alternate name/);
assert.equal(rejected.stdout, '');
console.log(`A64 direct backend: unknown decoder, encoder and printer methods and invalid register metadata audited in ${stage}`);
