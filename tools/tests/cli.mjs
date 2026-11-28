import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '../..');
const build = path.resolve(process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda'));
const relative = path.relative(root, build);
assert(
  relative.startsWith('..' + path.sep) || path.isAbsolute(relative),
  'Build directory must be outside the repository'
);
fs.mkdirSync(path.join(build, 'tests'), { recursive: true });
const work = fs.mkdtempSync(path.join(build, 'tests/cli-tests-'));
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');

function run(executable, args, { input, env, timeout = 180_000 } = {}) {
  return new Promise((resolve, reject) => {
    const child = spawn(executable, args, { cwd: root, env, timeout });
    let stdout = '';
    let stderr = '';
    child.stdout.setEncoding('utf8').on('data', (chunk) => {
      stdout += chunk;
    });
    child.stderr.setEncoding('utf8').on('data', (chunk) => {
      stderr += chunk;
    });
    child.on('error', reject);
    child.stdin.on('error', (error) => {
      if (error.code !== 'EPIPE') reject(error);
    });
    child.stdin.end(input);
    child.on('close', (code) => resolve({ code, stdout, stderr }));
  });
}

const ma = process.env.XDA_CLI_MA || path.join(work, 'xda.ma');
if (!process.env.XDA_CLI_MA) {
  const compiled = await run(xs, ['-l', 'off', '-c', '-o', ma, 'xs/tools/xda_cli.xs'], {
    timeout: 1_800_000,
  });
  assert.equal(compiled.code, 0, compiled.stderr);
}
const env = { ...process.env, XS_BIN: xs, XDA_CLI_MA: ma };
const jsonLines = (text) =>
  text
    .trim()
    .split('\n')
    .filter(Boolean)
    .map((line) => JSON.parse(line));
async function cli(args, code, input, extraEnv = {}) {
  const out = await run(process.execPath, ['tools/xda.mjs', ...args], {
    input,
    env: { ...env, ...extraEnv },
  });
  assert.equal(out.code, code, `${args.join(' ')}\n${out.stdout}\n${out.stderr}`);
  return out;
}

{
  const out = await cli(['--help'], 0);
  assert.match(out.stdout, /--features/);
  assert.match(out.stdout, /skip-byte/);
}
{
  const out = await cli(['dis', '--target', 'riscv', '--mode', '16', '--output-format', 'json'], 2);
  assert.equal(jsonLines(out.stderr)[0].status, 'usage_error');
  assert.equal(out.stdout, '');
}
{
  const out = await cli(['asm', '--target', 'x86', '--address', '18446744073709551616'], 2);
  assert.match(out.stderr, /Address exceeds 64 bits/);
}
{
  const out = await cli(['asm', '--target', 'x86', '--output-format', 'json'], 5, 'nop', {
    MSAM_BIN: path.join(work, 'missing'),
  });
  assert.equal(jsonLines(out.stderr)[0].status, 'internal_error');
}

const binary = path.join(work, 'thumb.bin');
fs.writeFileSync(binary, Buffer.from('881801eb0200', 'hex'));

await Promise.all([
  (async () => {
    const out = await cli(
      ['asm', '--target', 'x86', '--mode', '64', '--address', '4096', '--output-format', 'json'],
      0,
      '\n // comment\r\n  je 4102 // comment\r\nnop'
    );
    assert.equal(out.stderr, '');
    assert.deepEqual(jsonLines(out.stdout), [
      { version: 1, status: 'ok', address: '0x1000', line: 3, length: 2, bytes: '7404' },
      { version: 1, status: 'ok', address: '0x1002', line: 4, length: 1, bytes: '90' },
    ]);
  })(),
  (async () => {
    const out = await cli(['dis', '--target', 'x86', '--address', '0x1000'], 0, 'E9 04 00\n00 00');
    assert.equal(out.stdout, '0x1000\te904000000\tjmp 0x1009\n');
    assert.equal(out.stderr, '');
  })(),
  (async () => {
    const out = await cli(
      [
        'dis',
        '--target',
        'arm',
        '--mode',
        '16',
        '--input-format',
        'binary',
        '--input',
        binary,
        '--address',
        '0x2000',
        '--output-format',
        'json',
      ],
      0
    );
    assert.equal(out.stderr, '');
    const rows = jsonLines(out.stdout);
    assert.deepEqual(
      rows.map(({ address, offset, length, bytes }) => [address, offset, length, bytes]),
      [
        ['0x2000', 0, 2, '8818'],
        ['0x2002', 2, 4, '01eb0200'],
      ]
    );
    assert.match(rows[0].text, /^adds\s+r0, r1, r2$/);
    assert.match(rows[1].text, /^add\.w\s+r0, r1, r2$/);
  })(),
]);

await Promise.all([
  (async () => {
    const out = await cli(['dis', '--target', 'x86', '--output-format', 'json'], 4, '90 0f');
    assert.equal(jsonLines(out.stdout)[0].bytes, '90');
    assert.deepEqual(jsonLines(out.stderr), [
      {
        version: 1,
        status: 'truncated',
        message: 'Cannot decode offset 1 at 0x1',
        address: '0x1',
        offset: 1,
      },
    ]);
  })(),
  (async () => {
    const out = await cli(['dis', '--target', 'riscv', '--output-format', 'json'], 4, 'b3027302');
    assert.equal(out.stdout, '');
    assert.equal(jsonLines(out.stderr)[0].status, 'unsupported');
  })(),
  (async () => {
    const out = await cli(
      ['dis', '--target', 'riscv', '--features', 'm', '--output-format', 'json'],
      0,
      'b3027302'
    );
    assert.equal(out.stderr, '');
    assert.equal(jsonLines(out.stdout)[0].text, 'mul x5, x6, x7');
  })(),
]);

await Promise.all([
  (async () => {
    const out = await cli(['dis', '--target', 'x86', '--output-format', 'json'], 3, '90 x');
    assert.equal(out.stdout, '');
    assert.equal(jsonLines(out.stderr)[0].inputOffset, 3);
  })(),
  (async () => {
    const out = await cli(
      ['dis', '--target', 'x86', '--on-error', 'skip-byte', '--output-format', 'json'],
      4,
      '06 90'
    );
    assert.equal(jsonLines(out.stderr)[0].offset, 0);
    assert.equal(jsonLines(out.stdout)[0].offset, 1);
  })(),
  (async () => {
    const out = await cli(
      ['asm', '--target', 'aarch64', '--features', 'not-a-feature', '--output-format', 'json'],
      2,
      'ret'
    );
    assert.equal(jsonLines(out.stderr)[0].status, 'unsupported_config');
  })(),
]);

await Promise.all([
  (async () => {
    const out = await cli(
      ['asm', '--target', 'x86', '--address', '0xffffffffffffffff', '--output-format', 'json'],
      3,
      'nop\nnop\n'
    );
    assert.equal(jsonLines(out.stdout)[0].address, '0xffffffffffffffff');
    assert.equal(jsonLines(out.stderr)[0].status, 'input_error');
  })(),
  (async () => {
    const opts = ['--target', 'aarch64', '--address', '0x8000000000000000', '--output-format', 'json'];
    const assembled = await cli(['asm', ...opts], 0, 'b 0x8000000000000004');
    assert.equal(jsonLines(assembled.stdout)[0].bytes, '01000014');
    const decoded = await cli(['dis', ...opts], 0, '01 00 00 14');
    const [record] = jsonLines(decoded.stdout);
    assert.equal(record.address, '0x8000000000000000');
    assert.equal(record.text, 'b\t#0x8000000000000004');
  })(),
  ...[
    ['aarch64', '.tlsdesccall tls_symbol'],
    ['riscv', 'la a0, symbol'],
  ].map(async ([arch, text]) => {
    const out = await cli(['asm', '--target', arch, '--output-format', 'json'], 4, text);
    assert.equal(out.stdout, '');
    const [record] = jsonLines(out.stderr);
    assert.equal(record.status, 'relocation_required');
    assert.equal(record.line, 1);
    assert.equal(record.address, '0x0');
  }),
  (async () => {
    const out = await cli(['dis', '--target', 'x86', '--input', path.join(work, 'missing.bin')], 3);
    assert.match(out.stderr, /input_error/);
  })(),
  (async () => {
    const out = await cli(['asm', '--target', 'x86'], 3, 'X'.repeat(4097));
    assert.match(out.stderr, /exceeds 4096 bytes/);
  })(),
  (async () => {
    const oversized = path.join(work, 'oversized.hex');
    fs.writeFileSync(oversized, Buffer.alloc(16 * 1024 * 1024 + 1, 32));
    const out = await cli(['dis', '--target', 'x86', '--input', oversized], 3);
    assert.match(out.stderr, /Input exceeds 16 MiB/);
  })(),
]);

console.log(`xda CLI checks passed (${work})`);
