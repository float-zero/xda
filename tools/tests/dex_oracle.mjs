// Compare every extracted DEX class, method, handler and instruction with dexlib2.
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import readline from 'node:readline';

const root = path.resolve(import.meta.dirname, '../..');
const build = path.resolve(process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda'));
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const java = process.env.JAVA_HOME ? path.join(process.env.JAVA_HOME, 'bin/java') : 'java';
const dexlib = process.env.XDA_DEXLIB_CLASSPATH || path.join(build, 'dex-oracle/*');
const files = process.argv.slice(2);
assert.ok(files.length, 'Usage: node tools/tests/dex_oracle.mjs classes.dex [classes2.dex ...]');
const jobs = Number(process.env.XDA_DEX_JOBS ?? 1);
assert.ok(Number.isSafeInteger(jobs) && jobs > 0, 'XDA_DEX_JOBS must be a positive integer');
fs.mkdirSync(build, { recursive: true });
const stage = fs.mkdtempSync(path.join(build, 'dex-oracle-run.'));

function run(command, args, output, input) {
  const stdin = input === undefined ? 'ignore' : fs.openSync(input, 'r');
  const stdout = fs.openSync(output, 'w');
  return new Promise((resolve, reject) => {
    try {
      const child = spawn(command, args, { cwd: root, stdio: [stdin, stdout, 'inherit'] });
      child.once('error', reject);
      child.once('exit', (code, signal) => {
        if (code === 0) resolve();
        else reject(new Error(`${command} exited with ${signal || code}. See ${output}`));
      });
    } finally {
      if (input !== undefined) fs.closeSync(stdin);
      fs.closeSync(stdout);
    }
  });
}

async function compare(expected, actual) {
  const lines = (file) => readline.createInterface({ input: fs.createReadStream(file), crlfDelay: Infinity });
  const left = lines(expected);
  const right = lines(actual);
  const found = right[Symbol.asyncIterator]();
  const counts = { C: 0, F: 0, M: 0, K: 0, T: 0, I: 0 };
  const opcodes = new Set();
  let method = '';
  let record = 0;
  let assembled = 0;
  try {
    for await (const line of left) {
      const actualLine = await found.next();
      const fields = line.split('\t');
      const kind = fields[0];
      record++;
      if (kind === 'M') method = fields.slice(4).join(' ');
      assert.equal(actualLine.value, line, `Mismatch in record ${record} near ${method}\nReference ${expected}\nXS ${actual}`);
      assert.ok(Object.hasOwn(counts, kind), `Unexpected record ${line}`);
      counts[kind]++;
      if (kind === 'I') {
        opcodes.add(fields[3]);
        if (fields.length === 6) assembled++;
      }
    }
    assert.ok((await found.next()).done, `XS produced extra records in ${actual}`);
  } finally {
    left.close();
    right.close();
  }
  return {
    classes: counts.C, fields: counts.F, methods: counts.M, codeItems: counts.K,
    tryBlocks: counts.T, instructions: counts.I, assembled, opcodes: [...opcodes].sort(),
  };
}

async function verifyDex(input, index) {
  const expected = path.join(stage, `${index}.dexlib2.tsv`);
  const actual = path.join(stage, `${index}.xda.tsv`);
  await Promise.all([
    run(java, ['-cp', dexlib, 'tools/tests/DexOracle.java', input], expected),
    run(xs, ['xs/tools/dex_oracle_batch.xs'], actual, input),
  ]);
  console.log(JSON.stringify({ file: input, ...await compare(expected, actual) }));
}

const pending = files.map((file, index) => ({ file: path.resolve(file), index, size: fs.statSync(file).size }));
if (jobs > 1) pending.sort((a, b) => a.size - b.size);
else pending.reverse();
await Promise.all(Array.from({ length: Math.min(jobs, pending.length) }, async () => {
  for (let entry; (entry = pending.pop());) await verifyDex(entry.file, entry.index);
}));
console.log(`DEX oracle records: ${stage}`);
