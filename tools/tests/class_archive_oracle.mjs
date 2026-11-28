// Compare every Class in the supplied JARs and directories with OpenJDK's javap library.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const inputs = process.argv.slice(2).map(file => path.resolve(file));
assert(inputs.length, 'Usage: node tools/tests/class_archive_oracle.mjs archive.jar|class-directory […]');
const root = fileURLToPath(new URL('../../', import.meta.url));
const build = path.resolve(process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda'));
const jdk = name => process.env.JAVA_HOME ? path.join(process.env.JAVA_HOME, 'bin', name) : name;
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const moduleOptions = ['--add-modules', 'jdk.jdeps', '--add-exports', 'jdk.jdeps/com.sun.tools.classfile=ALL-UNNAMED'];
// Bound the live bytecode and heap use across large, debug-heavy Class files.
const batchLimit = 256 * 1024;
fs.mkdirSync(build, {recursive: true});
const work = fs.mkdtempSync(path.join(build, 'class-oracle-'));

function run(command, args, stdio = ['ignore', 'inherit', 'inherit']) {
    const result = spawnSync(command, args, {stdio});
    if (result.error) throw result.error;
    assert.equal(result.status, 0, `${command} failed with ${result.signal || result.status}`);
}

function runXs(frames, actual) {
    const data = fs.readFileSync(frames);
    const batch = path.join(work, 'batch.bin');
    const output = fs.openSync(actual, 'w');
    let start = 0;
    try {
        while (start < data.length) {
            let end = start;
            do {
                const length = data.readUInt32BE(end);
                assert(length > 0 && length <= data.length - end - 4, 'Invalid Class frame');
                if (end > start && end + 4 + length - start > batchLimit) break;
                end += 4 + length;
            } while (end < data.length);
            fs.writeFileSync(batch, data.subarray(start, end));
            const input = fs.openSync(batch, 'r');
            try {
                run(xs, [path.join(root, 'xs/tests/class_archive_oracle.xs')], [input, output, 'inherit']);
            } finally {
                fs.closeSync(input);
            }
            start = end;
        }
    } finally {
        fs.closeSync(output);
    }
}

function compare(oracle, actual, archive) {
    const want = fs.readFileSync(oracle, 'utf8').split('\n');
    const got = fs.readFileSync(actual, 'utf8').split('\n');
    let className = '';
    let method = '';
    let classes = 0;
    let fields = 0;
    let methods = 0;
    let code = 0;
    let codeBytes = 0;
    let instructions = 0;
    let sourceFiles = 0;
    let lineRows = 0;
    let locals = 0;
    let signatures = 0;
    const opcodes = new Set();
    const attributes = new Set();
    for (let i = 0; i < Math.max(want.length, got.length); i++) {
        const expected = want[i];
        const [kind, name, second, fourth, mnemonic] = (expected ?? '').split('\t');
        switch (kind) {
            case 'C': classes++; className = name; method = ''; break;
            case 'D': fields++; break;
            case 'M': methods++; method = name + second; break;
            case 'A': attributes.add(name); break;
            case 'B': code++; codeBytes += Number(fourth); break;
            case 'I': instructions++; opcodes.add(mnemonic); break;
            case 'S': sourceFiles++; break;
            case 'L': lineRows++; break;
            case 'V': locals++; break;
            case 'G': signatures++; break;
        }
        // All numeric operands remain in the comparison. Pool reference comments
        // use xda's own symbolic display format.
        const observed = kind === 'I' ? got[i]?.split(' // ', 1)[0] : got[i];
        if (observed !== expected) {
            throw new Error(`${archive} ${className} ${method} at row ${i + 1}\n` +
                `JDK ${JSON.stringify(expected)}\nxda ${JSON.stringify(got[i])}`);
        }
    }
    assert(classes > 0, `No decoded classes in ${archive}`);
    console.log(`${label(archive)}: ${classes} classes, ${fields} fields, ${methods} methods (${code} with Code), ` +
        `${instructions} instructions, ${codeBytes} code bytes, ${opcodes.size} mnemonics, ${attributes.size} attribute kinds, ` +
        `${sourceFiles} SourceFile attributes, ${lineRows} line rows, ${locals} local descriptors, ${signatures} local signatures`);
}

function label(input) {
    return fs.statSync(input).isDirectory() ? input : path.basename(input);
}

try {
    let inputsWithClasses = 0;
    run(jdk('javac'), [...moduleOptions, '-d', work, path.join(root, 'tools/tests/ClassArchiveOracle.java')]);
    for (const archive of inputs) {
        const frames = path.join(work, 'classes.bin');
        const oracle = path.join(work, 'jdk.tsv');
        const actual = path.join(work, 'xda.tsv');
        const oracleOut = fs.openSync(oracle, 'w');
        try {
            run(jdk('java'), ['-Dfile.encoding=UTF-8', ...moduleOptions, '-cp', work, 'ClassArchiveOracle', archive, frames],
                ['ignore', oracleOut, 'inherit']);
        } finally {
            fs.closeSync(oracleOut);
        }
        if (fs.statSync(frames).size === 0) {
            console.log(`${label(archive)}: no Class entries`);
            continue;
        }
        inputsWithClasses++;
        runXs(frames, actual);
        compare(oracle, actual, archive);
    }
    assert(inputsWithClasses > 0, 'No supplied input contained Class entries');
} finally {
    fs.rmSync(work, {recursive: true, force: true});
}
