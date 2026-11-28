#!/usr/bin/env node
import { spawn } from 'node:child_process';
import { createReadStream, writeSync } from 'node:fs';
import { homedir } from 'node:os';
import path from 'node:path';
import readline from 'node:readline';

const root = path.resolve(import.meta.dirname, '..');
const targets = new Map([
  ['aarch64', { id: 1, modes: ['64'] }],
  ['x86', { id: 2, modes: ['64', '32', '16'] }],
  ['arm', { id: 3, modes: ['32', '16'] }],
  ['riscv', { id: 4, modes: ['64', '32'] }],
]);
const statuses = [
  'ok',
  'unsupported',
  'truncated',
  'invalid',
  'operand_error',
  'range_error',
  'relocation_required',
];
const maxAddress = (1n << 64n) - 1n;
const lineLimit = 4096;
const inputLimit = 16 * 1024 * 1024;
const decodeWindow = 15;
const usage = `Usage: node tools/xda.mjs asm|dis --target TARGET [options]

--target aarch64|x86|arm|riscv    Little-endian target (required).
--mode BITS                      aarch64 64; x86 16/32/64; arm 32 (A32)/16 (Thumb);
                                 riscv 32/64. Defaults: aarch64 64, x86 64, arm 32, riscv 64.
--features NAME[,NAME...]|all    Enable named features or the target's all-features mode.
                                 With this option omitted the default target profile applies.
--syntax intel|att               x86 syntax (default intel).
--address UINT64                 Initial address in decimal or 0x hex (default 0).
--input FILE|-                   Read FILE or stdin (default -).
--input-format text|hex|binary   asm: text; dis: hex (default) or binary.
--output-format text|json        Text (default) or one version-1 JSON object per line.
--on-error stop|skip-byte        dis recovery (default stop). skip-byte still exits 4.

Assembly reads one instruction per line (4096 bytes maximum), skipping blank lines
and // comments. Addresses advance by each encoded length. Text output is hex.
Disassembly reads hex digits with optional ASCII whitespace, or raw bytes.
Input is processed incrementally and limited to 16 MiB per invocation.
Text output contains the address, encoding and instruction. JSON addresses are
hex strings. Diagnostics go to stderr. Exit: 0 success, 2 usage/configuration,
3 input, 4 instruction failure, 5 runtime failure.

XS_BIN selects the XS compiler. To start from a precompiled CLI, use
  xs -c -o /external/path/xda.ma xs/tools/xda_cli.xs
and set XDA_CLI_MA and MSAM_BIN.
`;

class CliError extends Error {
  constructor(exit, status, message, record = {}) {
    super(message);
    this.exit = exit;
    this.status = status;
    this.record = record;
  }
}

function parse(args) {
  const fail = (message) => {
    throw new CliError(2, 'usage_error', message);
  };
  const [operation, ...options] = args;
  if (operation !== 'asm' && operation !== 'dis') fail('Expected asm or dis');
  const values = new Map();
  const keys = new Set([
    'target',
    'mode',
    'features',
    'syntax',
    'address',
    'input',
    'input-format',
    'output-format',
    'on-error',
  ]);
  for (let i = 0; i < options.length; i += 2) {
    const key = options[i].slice(2);
    if (!options[i].startsWith('--') || !keys.has(key) || values.has(key))
      fail(`Invalid option ${options[i]}`);
    const value = options[i + 1];
    if (value === undefined || value.startsWith('--') || value.length === 0)
      fail(`Expected a value for --${key}`);
    values.set(key, value);
  }
  const name = values.get('target');
  const target = targets.get(name);
  if (!target) fail('Expected --target aarch64, x86, arm or riscv');
  const mode = values.get('mode') ?? target.modes[0];
  if (!target.modes.includes(mode)) fail(`Invalid mode ${mode} for ${name}`);
  const features = values.get('features') ?? '';
  if (features.length > 1024 || (features && !/^[a-zA-Z0-9_.-]+(?:,[a-zA-Z0-9_.-]+)*$/.test(features))) {
    fail('Expected --features all or a comma-separated list of feature names');
  }
  if (features !== 'all' && features.split(',').includes('all')) fail('Use all as the only feature');
  const syntax = values.get('syntax') ?? 'intel';
  if ((syntax !== 'intel' && syntax !== 'att') || (name !== 'x86' && values.has('syntax')))
    fail('Expected x86 --syntax intel or att');
  const addressText = values.get('address') ?? '0';
  if (!/^(?:[0-9]{1,20}|0[xX][0-9a-fA-F]{1,16})$/.test(addressText))
    fail('Expected an unsigned 64-bit address');
  const address = BigInt(addressText);
  if (address > maxAddress) fail('Address exceeds 64 bits');
  const formatIn = values.get('input-format') ?? (operation === 'asm' ? 'text' : 'hex');
  if (operation === 'asm' ? formatIn !== 'text' : !['hex', 'binary'].includes(formatIn))
    fail('Invalid input format for operation');
  const formatOut = values.get('output-format') ?? 'text';
  if (!['text', 'json'].includes(formatOut)) fail('Expected --output-format text or json');
  const onError = values.get('on-error') ?? 'stop';
  if (operation === 'asm' ? values.has('on-error') : !['stop', 'skip-byte'].includes(onError))
    fail('Invalid recovery policy for operation');
  return {
    operation,
    target,
    mode,
    features,
    syntax,
    address,
    formatIn,
    formatOut,
    onError,
    input: values.get('input') ?? '-',
  };
}

function print(fd, contents) {
  const bytes = Buffer.from(contents);
  let offset = 0;
  while (offset < bytes.length) offset += writeSync(fd, bytes, offset, bytes.length - offset);
}

const hexAddress = (address) => '0x' + address.toString(16);

function diagnostic(error, json) {
  if (json) {
    print(
      2,
      JSON.stringify({ version: 1, status: error.status, message: error.message, ...error.record }) + '\n'
    );
  } else {
    print(2, `xda: ${error.status}: ${error.message}\n`);
  }
}

class Engine {
  constructor() {
    const xs = process.env.XS_BIN || path.join(homedir(), 'projs/xs/target-xda/release/xs');
    const ma = process.env.XDA_CLI_MA;
    const msam = process.env.MSAM_BIN || path.join(path.dirname(xs), 'msam');
    this.child = ma
      ? spawn(msam, ['--interpreter', 'msami', ma])
      : spawn(xs, ['-l', 'off', path.join(root, 'xs/tools/xda_cli.xs')]);
    const lines = readline.createInterface({ input: this.child.stdout, crlfDelay: Infinity });
    this.lines = lines[Symbol.asyncIterator]();
    this.stderr = '';
    this.child.stderr.setEncoding('utf8').on('data', (text) => {
      this.stderr = (this.stderr + text).slice(-8192);
    });
    this.child.stdin.on('error', () => {}); // The write callback supplies the error to the active request.
    this.exited = new Promise((resolve) => {
      let spawnError;
      this.child.on('error', (error) => {
        spawnError = error;
      });
      this.child.on('close', (code) => resolve({ code, spawnError }));
    });
  }

  async request(text) {
    try {
      await new Promise((resolve, reject) => {
        this.child.stdin.write(text + '\n', (error) => {
          if (error) reject(error);
          else resolve();
        });
      });
    } catch (error) {
      const spawnError = error.code === 'EPIPE' ? (await this.exited).spawnError : undefined;
      throw this.failure(spawnError?.message ?? error.message);
    }
    const line = await this.lines.next();
    if (line.done) {
      const { spawnError } = await this.exited;
      throw this.failure(spawnError?.message ?? 'Unexpected end of Context worker output');
    }
    return line.value;
  }

  failure(message) {
    return new CliError(5, 'internal_error', this.stderr.trim() || message);
  }

  async initialize(options) {
    const all = options.features === 'all';
    const header = [
      options.target.id,
      options.mode,
      options.syntax,
      all ? 'all' : 'default',
      all ? '' : options.features,
    ];
    const response = await this.request(header.join('\t'));
    if (response === 'unsupported-config')
      throw new CliError(2, 'unsupported_config', 'Unknown or incompatible target features');
    if (response !== 'ready') throw this.failure('Unexpected Context worker handshake');
  }

  async instruction(operation, address, payload) {
    if (address > maxAddress) throw new CliError(3, 'input_error', 'Instruction address exceeds 64 bits');
    const line = await this.request(`${operation === 'asm' ? 'a' : 'd'}${address}\t${payload}`);
    const fields = /^(\d+)\t(\d+)\t([\s\S]*)$/.exec(line);
    const status = fields && statuses[Number(fields[1])];
    const length = fields && Number(fields[2]);
    const data = fields && fields[3];
    if (
      !status ||
      !Number.isSafeInteger(length) ||
      (status === 'ok'
        ? length === 0 ||
          (operation === 'asm'
            ? data.length !== 2 * length || !/^[a-f0-9]+$/.test(data)
            : data.length === 0 || 2 * length > payload.length)
        : length !== 0 || data.length !== 0)
    ) {
      throw this.failure('Malformed Context worker result');
    }
    return { status, length, data };
  }

  async close(abort) {
    if (abort) this.child.kill();
    this.child.stdin.end();
    const { code, spawnError } = await this.exited;
    if (!abort && code !== 0)
      throw this.failure(spawnError?.message ?? `Context worker exited with status ${code}`);
  }
}

async function* source(input) {
  const stream = input === '-' ? process.stdin : createReadStream(input);
  let size = 0;
  try {
    for await (const chunk of stream) {
      size += chunk.length;
      if (size > inputLimit) throw new CliError(3, 'input_error', 'Input exceeds 16 MiB');
      yield chunk;
    }
  } catch (error) {
    if (error instanceof CliError) throw error;
    throw new CliError(3, 'input_error', error.message);
  }
}

async function* assemblyLines(chunks) {
  let pending = Buffer.alloc(0);
  let line = 0;
  for await (const chunk of chunks) {
    let start = 0;
    while (start < chunk.length) {
      const newline = chunk.indexOf(10, start);
      const end = newline === -1 ? chunk.length : newline;
      if (pending.length + end - start > lineLimit) {
        throw new CliError(3, 'input_error', `Assembly line exceeds ${lineLimit} bytes`, { line: line + 1 });
      }
      pending = Buffer.concat([pending, chunk.subarray(start, end)]);
      if (newline === -1) break;
      yield { bytes: pending, line: ++line };
      pending = Buffer.alloc(0);
      start = newline + 1;
    }
  }
  if (pending.length) yield { bytes: pending, line: line + 1 };
}

async function* hexBytes(chunks) {
  let high = -1;
  let offset = 0;
  for await (const chunk of chunks) {
    const output = Buffer.allocUnsafe(Math.ceil(chunk.length / 2));
    let written = 0;
    for (const c of chunk) {
      const current = offset++;
      if (c === 32 || (c >= 9 && c <= 13)) continue;
      const lower = c | 32;
      const digit = c >= 48 && c <= 57 ? c - 48 : lower >= 97 && lower <= 102 ? lower - 87 : -1;
      if (digit < 0)
        throw new CliError(3, 'input_error', 'Invalid hexadecimal digit', { inputOffset: current });
      if (high < 0) high = digit;
      else {
        output[written++] = high * 16 + digit;
        high = -1;
      }
    }
    if (written) yield output.subarray(0, written);
  }
  if (high >= 0)
    throw new CliError(3, 'input_error', 'Odd number of hexadecimal digits', { inputOffset: offset });
}

function emit(options, record) {
  if (options.formatOut === 'json') print(1, JSON.stringify({ version: 1, status: 'ok', ...record }) + '\n');
  else
    print(
      1,
      (options.operation === 'asm' ? record.bytes : `${record.address}\t${record.bytes}\t${record.text}`) +
        '\n'
    );
}

async function assemble(engine, options, chunks) {
  let address = options.address;
  for await (const { bytes, line } of assemblyLines(chunks)) {
    let text = bytes.toString('latin1');
    text = text
      .split('//', 1)[0]
      .replace(/\r$/, '')
      .replace(/^[ \t]+|[ \t]+$/g, '');
    if (!text) continue;
    if (!/^[\t\x20-\x7e]+$/.test(text))
      throw new CliError(3, 'input_error', 'Expected ASCII assembly text', { line });
    const result = await engine.instruction('asm', address, text);
    const location = { address: hexAddress(address), line };
    if (result.status !== 'ok')
      throw new CliError(4, result.status, `Cannot assemble line ${line} at ${location.address}`, location);
    emit(options, { ...location, length: result.length, bytes: result.data });
    address += BigInt(result.length);
  }
  return 0;
}

async function disassemble(engine, options, chunks) {
  let address = options.address;
  let offset = 0;
  let pending = Buffer.alloc(0);
  let failed = false;
  const current = async (bytes) => {
    const result = await engine.instruction('dis', address, bytes.toString('hex'));
    const location = { address: hexAddress(address), offset };
    if (result.status !== 'ok') {
      const error = new CliError(
        4,
        result.status,
        `Cannot decode offset ${offset} at ${location.address}`,
        location
      );
      if (options.onError === 'stop') throw error;
      diagnostic(error, options.formatOut === 'json');
      failed = true;
      return 1;
    }
    emit(options, {
      ...location,
      length: result.length,
      bytes: bytes.subarray(0, result.length).toString('hex'),
      text: result.data,
    });
    return result.length;
  };
  for await (const chunk of chunks) {
    const bytes = Buffer.concat([pending, chunk]);
    let at = 0;
    while (bytes.length - at >= decodeWindow) {
      const used = await current(bytes.subarray(at, at + decodeWindow));
      at += used;
      offset += used;
      address += BigInt(used);
    }
    pending = bytes.subarray(at);
  }
  while (pending.length) {
    const used = await current(pending);
    pending = pending.subarray(used);
    offset += used;
    address += BigInt(used);
  }
  return failed ? 4 : 0;
}

async function main(args) {
  if (
    (args.length === 1 || (args.length === 2 && ['asm', 'dis'].includes(args[0]))) &&
    ['-h', '--help'].includes(args.at(-1))
  ) {
    print(1, usage);
    return 0;
  }
  let engine;
  let options;
  try {
    options = parse(args);
    engine = new Engine();
    await engine.initialize(options);
    const chunks = source(options.input);
    const status =
      options.operation === 'asm'
        ? await assemble(engine, options, chunks)
        : await disassemble(engine, options, options.formatIn === 'hex' ? hexBytes(chunks) : chunks);
    await engine.close(false);
    return status;
  } catch (error) {
    if (engine) await engine.close(true);
    const failure = error instanceof CliError ? error : new CliError(5, 'internal_error', error.message);
    const json = options
      ? options.formatOut === 'json'
      : args.some((arg, i) => arg === '--output-format' && args[i + 1] === 'json');
    diagnostic(failure, json);
    return failure.exit;
  }
}

process.exitCode = await main(process.argv.slice(2));
