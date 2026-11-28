import assert from 'node:assert/strict';
import { spawn, spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { performance } from 'node:perf_hooks';
import readline from 'node:readline';

const root = path.resolve(import.meta.dirname, '../..');
const project = path.resolve(process.env.XDA_PERF_SOURCE ?? root);
const build = path.resolve(process.env.XS_OHOS_BUILD ?? path.join(os.homedir(), 'projs/xda'));
const libs = path.resolve(process.env.XS_LIB_ROOT ?? path.join(root, '../xs/libs'));
const xs = path.resolve(process.env.XS_BIN ?? path.join(os.homedir(), 'projs/xs/target-xda/release/xs'));
const msam = path.resolve(process.env.MSAM_BIN ?? path.join(path.dirname(xs), 'msam'));
const source = 'xs/tools/performance_probe.xs';
const repeats = 3;
const targets = {
  aarch64: { mode: 64, features: 'default' },
  x64: { mode: 64, features: 'Baseline64, Intel syntax' },
  thumb: { mode: 16, features: 'ARMv7-A' },
  rv64c: { mode: 64, features: 'RV64I + C' },
};
const phases = { initialize: 1, decode: 3000, format: 2000, assemble: 3000 };

function command(binary, args) {
  const result = spawnSync(binary, args, {
    cwd: root,
    encoding: 'utf8',
    env: { ...process.env, LC_ALL: 'C' },
    maxBuffer: 8 * 1024 * 1024,
  });
  if (result.error) throw result.error;
  assert.equal(result.status, 0, [binary, ...args].join(' ') + '\n' + result.stderr + result.stdout);
  return result;
}

function sha256(file) {
  return createHash('sha256').update(fs.readFileSync(file)).digest('hex');
}

function describeTree(directory) {
  const files = fs
    .readdirSync(directory, { recursive: true })
    .filter((file) => file.endsWith('.xs') || file.endsWith('.toml'))
    .sort();
  const hash = createHash('sha256');
  let bytes = 0;
  for (const file of files) {
    const contents = fs.readFileSync(path.join(directory, file));
    hash.update(file).update('\0').update(createHash('sha256').update(contents).digest());
    bytes += contents.length;
  }
  return { files: files.length, bytes, sha256: hash.digest('hex') };
}

function summary(values) {
  const sorted = values.toSorted((a, b) => a - b);
  return {
    median: sorted[Math.floor(sorted.length / 2)],
    min: sorted[0],
    max: sorted.at(-1),
    samples: values,
  };
}

function compile(entry, artifact, log) {
  const start = performance.now();
  return new Promise((resolve, reject) => {
    const child = spawn(xs, ['-l', 'off', '-c', '-o', artifact, entry], {
      cwd: root,
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    let output = '';
    const collect = (stream) =>
      stream.setEncoding('utf8').on('data', (text) => {
        output += text;
      });
    collect(child.stdout);
    collect(child.stderr);
    let peakRssKiB = 0;
    const statusFile = `/proc/${child.pid}/status`;
    const monitor = setInterval(() => {
      try {
        const status = fs.readFileSync(statusFile, 'utf8');
        const match = status.match(/^VmHWM:\s+(\d+)\s+kB$/m);
        if (match) peakRssKiB = Math.max(peakRssKiB, Number(match[1]));
      } catch (error) {
        if (error.code !== 'ENOENT' && error.code !== 'ESRCH') {
          child.kill();
          clearInterval(monitor);
          reject(error);
        }
      }
    }, 100);
    child.on('error', (error) => {
      clearInterval(monitor);
      reject(error);
    });
    child.on('close', (code) => {
      clearInterval(monitor);
      const wallMs = performance.now() - start;
      fs.writeFileSync(log, `${output}\nWall ms: ${wallMs}\nPeak RSS high-water KiB: ${peakRssKiB}\n`);
      if (code !== 0 || peakRssKiB === 0) {
        reject(new Error(`XS compile exited ${code}; peak RSS ${peakRssKiB} KiB\n${output}`));
      } else {
        resolve({ wallMs, peakRssKiB, maBytes: fs.statSync(artifact).size });
      }
    });
  });
}

function runMa(artifact) {
  const expected = ['overhead'];
  for (const name of Object.keys(targets)) {
    for (const phase of Object.keys(phases)) expected.push(`${name}.${phase}`);
  }
  return new Promise((resolve, reject) => {
    const child = spawn(msam, ['--interpreter', 'msami', artifact], {
      cwd: root,
      stdio: ['pipe', 'pipe', 'pipe'],
    });
    const lines = readline.createInterface({ input: child.stdout });
    const durations = {};
    let stderr = '';
    let target = '';
    let pending;
    let start;
    const timer = setTimeout(() => {
      child.kill();
      reject(new Error(`Runtime probe timed out after ${Object.keys(durations).join(', ')}\n${stderr}`));
    }, 120_000);
    const fail = (error) => {
      clearTimeout(timer);
      child.kill();
      reject(error);
    };
    child.stderr.setEncoding('utf8').on('data', (text) => {
      stderr += text;
    });
    child.on('error', fail);
    child.stdin.on('error', fail);
    lines.on('line', (line) => {
      try {
        if (line === 'done' && pending) {
          durations[pending] = performance.now() - start;
          pending = undefined;
        } else if (Object.hasOwn(targets, line) && !pending) {
          target = line;
        } else {
          assert(!pending, `Expected completion for ${pending}, received ${line}`);
          pending = target ? `${target}.${line}` : line;
          assert.equal(pending, expected[Object.keys(durations).length], `Unexpected probe output ${line}`);
          start = performance.now();
          child.stdin.write(Buffer.from([1]));
        }
      } catch (error) {
        fail(error);
      }
    });
    child.on('close', (code) => {
      clearTimeout(timer);
      if (code !== 0 || Object.keys(durations).length !== expected.length) {
        reject(
          new Error(`Runtime probe exited ${code} after ${Object.keys(durations).join(', ')}\n${stderr}`)
        );
      } else {
        resolve(durations);
      }
    });
  });
}

// The compiler runs sequentially with fresh output files; keep artifacts outside the source tree.
const scratchRoot = path.join(build, 'tests');
const relativeBuild = path.relative(root, build);
assert(
  relativeBuild.startsWith('..' + path.sep) || path.isAbsolute(relativeBuild),
  'XS_OHOS_BUILD must be outside the repository'
);
assert.match(fs.readFileSync('/proc/self/status', 'utf8'), /^VmHWM:\s+\d+\s+kB$/m);
fs.mkdirSync(scratchRoot, { recursive: true });
const scratch = fs.mkdtempSync(path.join(scratchRoot, 'performance.'));
const repoStatus = command('git', ['status', '--porcelain']).stdout.trimEnd();
const xsVersion = command(xs, ['-V']).stdout.trim();
const compilerSha256 = sha256(xs);
const runtimeSha256 = sha256(msam);
const fixtureSha256 = sha256(path.join(root, source));
const frozen = path.join(scratch, 'project');
fs.mkdirSync(path.join(frozen, 'xs/tools'), { recursive: true });
const sourceGraph = path.join(project, 'xs/xda');
const graph = path.join(frozen, 'xs/xda');
const xsGraph = describeTree(sourceGraph);
fs.cpSync(sourceGraph, graph, { recursive: true });
assert.deepEqual(describeTree(graph), xsGraph, 'XS sources changed during the snapshot');
fs.copyFileSync(path.join(root, source), path.join(frozen, source));
fs.writeFileSync(
  path.join(frozen, 'xs/xs.toml'),
  `[dependencies]
core = { path = ${JSON.stringify(path.join(libs, 'xs_core'))} }
std = { path = ${JSON.stringify(path.join(libs, 'xs_std'))} }
`
);
const dependencyDigests = () =>
  Object.fromEntries(['xs_core', 'xs_std'].map((name) => [name, describeTree(path.join(libs, name))]));
const dependencies = dependencyDigests();
const generated = Object.fromEntries(
  ['aarch64', 'arm', 'riscv', 'x86'].map((name) => [name, describeTree(path.join(graph, 'gen', name))])
);
const compiles = [];
const timings = [];
console.error(`Performance logs and artifacts at ${scratch}`);
for (let i = 1; i <= repeats; i++) {
  const artifact = path.join(scratch, `probe-${i}.ma`);
  console.error(`Cold compile ${i}/${repeats}`);
  compiles.push(await compile(path.join(frozen, source), artifact, path.join(scratch, `compile-${i}.log`)));
  console.error(`Run precompiled probe ${i}/${repeats}`);
  const runtime = await runMa(artifact);
  timings.push(runtime);
  fs.writeFileSync(path.join(scratch, `runtime-${i}.json`), JSON.stringify(runtime, null, 2) + '\n');
}
assert.deepEqual(describeTree(graph), xsGraph, 'XS snapshot changed during the benchmark');
assert.deepEqual(dependencyDigests(), dependencies, 'XS dependencies changed during the benchmark');

const report = {
  revision: command('git', ['rev-parse', 'HEAD']).stdout.trim(),
  repoStatus,
  project,
  xsGraph,
  dependencies,
  generated,
  host: {
    platform: os.platform(),
    type: os.type(),
    release: os.release(),
    machine: os.arch(),
    node: process.version,
  },
  tools: {
    xs: { path: xs, version: xsVersion, sha256: compilerSha256 },
    msam: { path: msam, sha256: runtimeSha256 },
  },
  repetitions: repeats,
  targets,
  fixture: { source, sha256: fixtureSha256, address: 0, operationsPerSample: phases },
  protocol: {
    compile:
      'one fresh XS compiler process per sample; no output reused; sources pre-read for fingerprints; OS page cache not flushed',
    peakRss: 'maximum /proc/<compiler pid>/status VmHWM observed with 100 ms polling',
    runtime:
      'fresh MSAMI process per sample using precompiled MA; times exclude MA startup and include stdin/stdout handshake',
    initialize:
      'first Context per target in each process, in the target order given here; Config already constructed',
    warmup:
      'one untimed decode, format and assemble per successful instruction after each Context initialization; format phases compare against saved formatter output',
    workload:
      'per target two successful instruction forms; one third of decode calls are truncated and one third of assembly calls are rejected',
    backgroundLoad: process.env.XDA_PERF_LOAD ?? 'uncontrolled',
  },
  compile: Object.fromEntries(
    Object.keys(compiles[0]).map((key) => [key, summary(compiles.map((run) => run[key]))])
  ),
  runtimeMs: Object.fromEntries(
    Object.keys(timings[0]).map((key) => [key, summary(timings.map((run) => run[key]))])
  ),
};
const json = JSON.stringify(report, null, 2) + '\n';
fs.writeFileSync(path.join(scratch, 'report.json'), json);
process.stdout.write(json);
