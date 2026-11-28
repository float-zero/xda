// Generate X86 corpus candidates from the normalized LLVM matcher inventory.
// LLVM 17 independently chooses the concrete opcode, bytes and print text.
import assert from 'node:assert/strict';
import { closeSync, existsSync, mkdtempSync, mkdirSync, openSync, readFileSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { spawnSync } from 'node:child_process';

const [stageInput, modelInput, requestedLimit] = process.argv.slice(2);
assert(stageInput && modelInput, 'usage: x86_canonical_oracle.mjs STAGE MATCH_AUDIT_JSON [ROW_LIMIT]');
const stage = resolve(stageInput);
const flatPack = join(stage, 'target.pack');
const packPath = existsSync(flatPack) ? flatPack : join(stage, 'audit/x86/target.pack');
const limit = requestedLimit === undefined ? Infinity : Number(requestedLimit);
assert(limit > 0);
const build = process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda');
const mc = process.env.XDA_ORACLE_LLVM_MC || join(build, 'oracle-llvm17-build/bin/llvm-mc');
const objdump = process.env.XDA_ORACLE_LLVM_OBJDUMP || join(dirname(mc), 'llvm-objdump');
const xs = process.env.XS_BIN || join(homedir(), 'projs/xs/target-xda/release/xs');
const reports = join(build, 'tests');
mkdirSync(reports, { recursive: true });
const report = mkdtempSync(join(reports, 'x86-canonical-oracle-'));

function run(program, args, input = '', timeout = 180000) {
  const result = spawnSync(program, args, { input, encoding: 'utf8', timeout, maxBuffer: 128 * 1024 * 1024 });
  assert(!result.error, `${program}: ${result.error}`);
  return result;
}
const version = run(mc, ['--version']).stdout;
assert.match(version, /LLVM version 17\.0\.6\b/);
const model = JSON.parse(readFileSync(modelInput, 'utf8'));
assert.equal(model.llvm, '17.0.6');
assert.equal(model.target, 'X86');

function u32(bytes, offset) { return bytes.readUInt32LE(offset); }
function registerCatalog() {
  const pack = readFileSync(packPath);
  const header = 56 + 2 * 20;
  let pos = 48 + u32(pack, header + 8);
  const number = () => {
    let value = 0;
    let shift = 0;
    while (true) {
      const byte = pack[pos++];
      value = value + ((byte & 127) * 2 ** shift);
      if (byte < 128) return value;
      shift += 7;
    }
  };
  const regs = new Map();
  for (let i = 0; i < u32(pack, header + 4); i++) {
    const id = number();
    const length = number();
    const name = pack.toString('utf8', pos, pos + length);
    pos += length;
    regs.set(id, { name, encoding: number() });
  }
  return regs;
}
const catalog = registerCatalog();

function wireSection(id) {
  const data = readFileSync(packPath);
  const dir = 56 + 20 * (id - 1);
  const count = u32(data, dir + 4);
  let cursor = 48 + u32(data, dir + 8);
  const end = cursor + u32(data, dir + 12);
  function number() {
    let value = 0;
    let shift = 0;
    while (true) {
      assert(cursor < end, 'invalid staged X86 section extent');
      const byte = data[cursor++];
      value += (byte & 127) * 2 ** shift;
      if (byte < 128) return value;
      shift += 7;
      assert(shift < 53, 'bounded fixture field exceeds JS exact integer range');
    }
  }
  const text = () => {
    const length = number();
    assert(cursor + length <= end);
    const value = data.toString('utf8', cursor, cursor + length);
    cursor += length;
    return value;
  };
  function finish() { assert.equal(cursor, end); }
  return { count, number, text, finish };
}

const physical = {
  reg: 1, rm: 2, rm64: 8, sib: 9, vsib: 10, vsib64: 16,
  byte: 19, word: 20, dword: 21, qword: 22, variable: 28, address: 29,
};
const regImmediate = new Set([18, 19, 20]); // LLVM operand TYPE_XMM/YMM/ZMM.
const memoryOperand = new Set([8, 9, 10, 11, 12]);

function rawRecords() {
  const wire = wireSection(6);
  const rows = new Map();
  for (let i = 0; i < wire.count; i++) {
    const uid = wire.number();
    const record = wire.text();
    const role = wire.number();
    wire.number(); // Execution predicate ID.
    const h = Array.from({ length: 20 }, () => wire.number());
    const count = wire.number();
    const ops = Array.from({ length: count }, () => [wire.number(), wire.number()]);
    const logical = wire.number();
    for (let part = 0; part < logical; part++) { wire.number(); wire.number(); }
    if (role === 3) rows.set(uid, { uid, record, h, ops });
  }
  wire.finish();
  return rows;
}

function rawAttributes() {
  const wire = wireSection(4);
  const masks = new Map();
  for (let bits = 0; bits < wire.count; bits++) {
    const key = wire.number();
    if (!masks.has(key)) masks.set(key, []);
    masks.get(key).push(bits);
  }
  wire.finish();
  return masks;
}

function rawOpcode(row, bits, map, opcode, modrm) {
  const [family, , , form, mandatory, operandSize, addressSize, wide, , vectorL, mask,
    zero, broadcast, vectorL2, rounding, , , repeat, locked, notrack] = row.h;
  const address = addressSize ? 8 * 2 ** addressSize : bits;
  if (bits === 64 ? address === 16 : address === 64 || (family === 0 && wide)) return undefined;
  const bytes = [];
  if (repeat) bytes.push(0xf3);
  if (address !== bits) bytes.push(0x67);
  const pp = mandatory === 4 ? 0 : mandatory;
  if (family === 0) {
    if ((operandSize === 1 && bits !== 16) || (operandSize === 2 && bits === 16)) bytes.push(0x66);
    if (locked) bytes.push(0xf0);
    if (notrack) bytes.push(0x3e);
    if (pp) bytes.push([0, 0x66, 0xf3, 0xf2][pp]);
    if (wide) bytes.push(0x48);
    if (map === 1) bytes.push(0x0f);
    if (map === 2) bytes.push(0x0f, 0x38);
    if (map === 3) bytes.push(0x0f, 0x3a);
    if (map === 7) bytes.push(0x0f, 0x0f);
    if (![0, 1, 2, 3, 7].includes(map)) return undefined;
  } else {
    const numericMap = [0, 1, 2, 3, 8, 9, 10, 0, 5, 6][map];
    if (family === 3) {
      const length = rounding ? 0 : ((vectorL2 << 6) | (vectorL << 5));
      bytes.push(0x62, 0xf0 | numericMap, 0x7c | (wide << 7) | pp,
        8 | (zero << 7) | length | (broadcast << 4) | mask);
    } else {
      bytes.push(family === 2 ? 0x8f : 0xc4, 0xe0 | numericMap, 0x78 | (wide << 7) | (vectorL << 2) | pp);
    }
  }
  if (map !== 7) bytes.push(opcode);
  if (form >= 20) {
    bytes.push(modrm);
    const mod = modrm >> 6;
    const rm = modrm & 7;
    if (mod !== 3) {
      if (address !== 16 && rm === 4) bytes.push(0x08);
      const displacement = mod === 1 ? 1 : mod === 2 ? address === 16 ? 2 : 4 :
        address === 16 && rm === 6 ? 2 : address !== 16 && rm === 5 ? 4 : 0;
      for (let i = 0; i < displacement; i++) bytes.push(0);
    }
  }
  if (map === 7) bytes.push(opcode);
  let shared = false;
  for (const [op, type] of row.ops) {
    let width = 0;
    if (op === physical.byte) {
      if (shared) { shared = false; continue; }
      width = 1;
      shared = regImmediate.has(type);
    } else if (op === physical.word) width = 2;
    else if (op === physical.dword) width = 4;
    else if (op === physical.qword) width = 8;
    else if (op === physical.address) width = address / 8;
    else if (op === physical.variable) width = operandSize === 1 ? 2 : operandSize === 2 ? 4 : bits === 16 ? 2 : 4;
    for (let i = 0; i < width; i++) bytes.push(0);
  }
  return bytes.length <= 15 ? Buffer.from(bytes).toString('hex') : undefined;
}

function extendDecodeCorpus(inventory, groups, records) {
  const observed = new Set(inventory.filter(row => row.expected).map(row => row.expected.uid));
  const needed = new Map([...records].filter(([uid]) => !observed.has(uid)));
  const tested = new Set();
  const contexts = rawAttributes();
  const wire = wireSection(5);
  for (let i = 0; i < wire.count; i++) {
    const map = wire.number();
    const context = wire.number();
    const opcode = wire.number();
    const type = wire.number();
    const length = wire.number();
    for (let index = 0; index < length; index++) {
      const uid = wire.number();
      const row = needed.get(uid);
      if (!row) continue;
      const modeMasks = contexts.get(context);
      const cases = modeMasks?.some(value => value & 1) ? [64] : [32, 16];
      const neededSib = row.ops.some(([op]) => op >= physical.sib && op <= physical.vsib64);
      const requiredMemory = row.ops.some(([, val]) => memoryOperand.has(val));
      const adjustedRM = neededSib ? 4 : 0;
      let modrm = type === 4 ? index :
        type === 3 ? index < 8 ? (index << 3) | adjustedRM : 0xc0 | ((index - 8) << 3) :
        type === 2 ? index < 8 ? (index << 3) | adjustedRM : 0xc0 | (index - 8) :
        type === 1 ? index === 0 ? adjustedRM : 0xc0 :
        requiredMemory ? adjustedRM : 0xc0;
      if (row.h[3] >= 64 && type === 0) modrm = 0xc0 + row.h[3] - 64;
      if (neededSib && (modrm & 7) !== 4) continue;
      if (requiredMemory && modrm >= 0xc0) continue;
      for (const bits of cases) {
        const hex = rawOpcode(row, bits, map, opcode, modrm);
        const key = uid * 100 + bits;
        if (!hex || tested.has(key)) continue;
        tested.add(key);
        const probe = { id: inventory.length, record: row.record, requestedUID: uid,
          bits, variant: 1, hex, text: '', decodeOnly: true };
        inventory.push(probe);
        const g = bits * 10 + 1;
        if (!groups.has(g)) groups.set(g, []);
        groups.get(g).push(probe);
      }
    }
  }
  wire.finish();
  for (const probes of groups.values()) readDisassembly(probes);
}

function allowedModes(predicates) {
  let modes = [16, 32, 64];
  for (const predicate of predicates) {
    switch (predicate) {
      case 'In16BitMode': modes = modes.filter(m => m === 16); break;
      case 'In32BitMode': modes = modes.filter(m => m === 32); break;
      case 'In64BitMode': modes = modes.filter(m => m === 64); break;
      case 'Not16BitMode': modes = modes.filter(m => m !== 16); break;
      case 'Not64BitMode': modes = modes.filter(m => m !== 64); break;
      default: throw new Error(`unmodeled LLVM matcher predicate: ${predicate}`);
    }
  }
  return modes;
}
function regName(name, variant) {
  return variant === 1 ? name : '%' + name;
}
function chooseRegister(route, bits, variant, index, seed, writemask) {
  let spellings = route.registers.map(reg => catalog.get(reg)).filter(r => r?.name);
  if (bits !== 64) {
    spellings = spellings.filter(r =>
      !/^r(?:[0-9]+[bwd]?|ax|bx|cx|dx|sp|bp|si|di|ip)$/.test(r.name) &&
      !/^(?:xmm|ymm|zmm)(?:[89]|[12][0-9]|3[01])$/.test(r.name) &&
      !/^(?:spl|bpl|sil|dil)$/.test(r.name));
  }
  if (writemask) spellings = spellings.filter(r => /^k[1-7]$/.test(r.name));
  if (!spellings.length) return undefined;
  return regName(spellings[(seed + index) % spellings.length].name, variant);
}
const memoryNames = new Map([
  [8, 'byte'], [16, 'word'], [32, 'dword'], [64, 'qword'], [80, 'tbyte'],
  [128, 'xmmword'], [256, 'ymmword'], [512, 'zmmword'],
]);

function memory(width, bits, variant, indexClass, sourceIndex = undefined, destination = false) {
  const size = memoryNames.get(width);
  const qualified = size ? `${size} ptr ` : '';
  const gpr = bits === 64 ? 'rax' : bits === 32 ? 'eax' : 'bx';
  if (sourceIndex !== undefined) {
    const implicit = bits === 64 ? 'r' + sourceIndex : bits === 32 ? 'e' + sourceIndex : sourceIndex;
    if (variant === 1) return `${qualified}${destination ? 'es:' : ''}[${implicit}]`;
    return `${destination ? '%es:' : ''}(%${implicit})`;
  }
  if (indexClass?.startsWith('RC')) {
    if (bits === 16) return undefined;
    const width = Number(indexClass.slice(2).replace(/X$/, ''));
    const bank = width === 128 ? 'xmm' : width === 256 ? 'ymm' : 'zmm';
    if (variant === 1) return `${qualified}[${gpr} + 4*${bank}5 + 64]`;
    return `64(%${gpr},%${bank}5,4)`;
  }
  if (indexClass?.startsWith('GR') && Number(indexClass.slice(2)) !== bits) return undefined;
  if (bits === 16) return variant === 1 ? `${qualified}[bx + si + 64]` : '64(%bx,%si)';
  return variant === 1 ? `${qualified}[${gpr} + 64]` : `64(%${gpr})`;
}

function targetOperand(route, bits, variant, index, immediate) {
  const name = route.class;
  if (name === 'AVX512RC') return '{rn-sae}';
  if (/^Imm/.test(name)) {
    const n = name === 'Imm' ? immediate : '3';
    return variant === 1 ? n : '$' + n;
  }
  if (/^VK.*Pair$/.test(name)) return regName(index % 2 ? 'k2' : 'k4', variant);
  if (/^GR\d+orGR/.test(name)) return regName(bits === 64 ? 'rax' : bits === 32 ? 'eax' : 'ax', variant);
  if (/^AbsMem/.test(name)) return '64';
  const implicit = /^(Src|Dst)Idx(\d+)$/.exec(name);
  if (implicit) return memory(Number(implicit[2]), bits, variant, undefined,
    implicit[1] === 'Src' ? 'si' : 'di', implicit[1] === 'Dst');
  const moffs = /^MemOffs(\d+)_(\d+)$/.exec(name);
  if (moffs) {
    if (Number(moffs[1]) !== bits) return undefined;
    const qualified = memoryNames.get(Number(moffs[2]));
    return variant === 1 ? `${qualified} ptr [64]` : '64';
  }
  if (name === 'SibMem') {
    if (bits === 16) return undefined;
    return variant === 1 ? `[${bits === 64 ? 'rsp' : 'esp'} + 64]` : `64(%${bits === 64 ? 'rsp' : 'esp'})`;
  }
  const sized = /^Mem(\d*)(?:_(.+))?$/.exec(name);
  if (sized) return memory(Number(sized[1]), bits, variant, sized[2]);
  return undefined;
}

function render(row, bits, seed, immediate = '3') {
  const values = row.classes.map((id, i) => {
    const route = model.classes[id];
    if (route.kind === 0) return route.token;
    if (route.kind === 1) {
      const previous = i === 0 ? undefined : model.classes[row.classes[i - 1]];
      return chooseRegister(route, bits, row.variant, i, seed, previous?.token === '{');
    }
    return targetOperand(route, bits, row.variant, i, immediate);
  });
  if (values.includes(undefined)) return undefined;
  for (const op of row.conversion) {
    if (op.kind === 1 && op.tied_first !== op.tied_second) values[op.tied_second] = values[op.tied_first];
  }
  const operands = [];
  let attach = false;
  let dereference = false;
  for (const value of values) {
    if (value === '*') { dereference = true; continue; }
    if (value === '{') {
      if (!operands.length) return undefined;
      operands[operands.length - 1] += ' {';
      attach = true;
    } else if (attach) {
      operands[operands.length - 1] += value;
      if (value === '}') attach = false;
    } else if (/^\{(?:z|1to\d+)\}$/.test(value)) {
      if (!operands.length) return undefined;
      operands[operands.length - 1] += ' ' + value;
    } else {
      operands.push((dereference ? '*' : '') + value);
      dereference = false;
    }
  }
  if (attach || dereference) return undefined;
  return row.mnemonic + (operands.length ? ' ' + operands.join(', ') : '');
}

const allRecords = rawRecords();
const prepared = process.env.XDA_X86_ORACLE_INVENTORY;
const retryReport = process.env.XDA_X86_ORACLE_RETRY_REPORT;
assert(!prepared || !retryReport, 'select an existing inventory or generate retry fixtures');
const retry = retryReport ? new Set(JSON.parse(readFileSync(retryReport, 'utf8')).unresolved.assemble) : null;
const inventory = prepared ? JSON.parse(readFileSync(prepared, 'utf8')) : [];
const groups = new Map();
if (process.env.XDA_X86_ORACLE_REASSEMBLE === '1') {
  assert(prepared, 'reassembly requires prepared source fixtures');
  for (const [id, row] of inventory.entries()) {
    assert.equal(row.id, id);
    assert(!row.hex && !row.expected && !row.skipped, 'reassembly fixture already contains an oracle result');
    const key = row.bits * 10 + row.variant;
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(row);
  }
}
if (!prepared) for (const [rowNumber, row] of model.rows.entries()) {
  if (rowNumber >= limit) break;
  if (retry && !retry.has(row.opcode)) continue;
  let allowed = allowedModes(row.predicates);
  const descriptor = allRecords.get(row.opcode);
  if (descriptor && ((descriptor.h[0] === 0 && descriptor.h[7]) || descriptor.h[6] === 3)) {
    allowed = allowed.filter(bits => bits === 64);
  }
  let produced = 0;
  for (const bits of allowed) {
    const fields = descriptor?.ops.map(([kind]) => kind) ?? [];
    const immediate = fields.includes(physical.qword) ? '0x1122334455667788' :
      fields.includes(physical.dword) ? '0x12345678' :
      fields.includes(physical.word) ? '0x1234' : '0x7f';
    const alias = retry && descriptor?.h[16] ? '{vex} ' : '';
    const spellings = new Set([render(row, bits, rowNumber % 11)]);
    if (retry) spellings.add(render(row, bits, (rowNumber + 3) % 11, immediate));
    for (const text of spellings) {
      if (text === undefined) continue;
      const entry = { id: inventory.length, row: rowNumber, record: row.record, source: row.source,
        requestedUID: row.opcode, bits, variant: row.variant, text: alias + text };
      inventory.push(entry);
      const key = bits * 10 + row.variant;
      if (!groups.has(key)) groups.set(key, []);
      groups.get(key).push(entry);
      produced++;
    }
  }
  if (produced === 0) inventory.push({ id: inventory.length, row: rowNumber, record: row.record,
    source: row.source, requestedUID: row.opcode, skipped: 'no representable generated test operand' });
}

function args(bits, variant) {
  const triple = bits === 64 ? 'x86_64' : 'i386';
  const features = bits === 16 ? ['-mattr=+16bit-mode,-32bit-mode'] : [];
  return [`-triple=${triple}`, `-output-asm-variant=${variant}`, ...features, '--show-inst'];
}
const normalize = text => text.trim().replace(/\s+/g, ' ').replace(/\s*,\s*/g, ', ');
function readAssembly(group) {
  const { bits, variant } = group[0];
  const source = [
    '.text', `.code${bits}`, variant === 1 ? '.intel_syntax noprefix' : '.att_syntax',
    ...group.flatMap(row => [`xcase${row.id}:`, row.text]),
  ].join('\n') + '\n';
  const result = run(mc, [...args(bits, variant), '--show-encoding'], source);
  const batchName = `asm-${bits}-${variant}-${group[0].id}-${group.at(-1).id}`;
  writeFileSync(join(report, `${batchName}.s`), source);
  writeFileSync(join(report, `${batchName}.stdout`), result.stdout);
  writeFileSync(join(report, `${batchName}.stderr`), result.stderr);
  let slot;
  const inputs = new Map(group.map(row => [row.id, row]));
  for (const line of result.stdout.split('\n')) {
    const label = /^xcase(\d+):/.exec(line);
    if (label) { slot = inputs.get(Number(label[1])); continue; }
    if (!slot) continue;
    const bytes = /# encoding: \[([^\]]+)\]/.exec(line);
    if (bytes) {
      const octets = bytes[1].split(',').map(word => word.trim());
      if (!octets.every(b => /^0x[\da-f]{2}$/i.test(b))) {
        slot.skipped = 'LLVM emits relocation or fixup in numeric oracle';
      } else if (slot.hex) {
        slot.skipped = 'LLVM assembler emitted several instructions';
      } else {
        slot.hex = octets.map(v => v.slice(2)).join('').toLowerCase();
      }
    }
    const inst = /# <MCInst #(\d+) (\w+)/.exec(line);
    if (inst) {
      slot.assembledUID = Number(inst[1]);
      slot.assembledOperands = [];
    }
    for (const operand of line.matchAll(/<MCOperand ([^>]+)>/g)) {
      slot.assembledOperands?.push(operand[1]);
    }
  }
  const missing = group.filter(row => !row.hex && !row.skipped);
  if (result.signal || /Assertion failed:|Stack dump:/.test(result.stderr)) {
    if (missing.length === 1) {
      missing[0].skipped = 'LLVM assembler aborted while evaluating the fixture';
    } else if (missing.length > 1) {
      const halfway = Math.floor(missing.length / 2);
      readAssembly(missing.slice(0, halfway));
      readAssembly(missing.slice(halfway));
    }
  } else {
    for (const row of missing) row.skipped = 'LLVM rejected generated test operands';
  }
}

function readDisassembly(group) {
  if (!group.length) return;
  const { bits, variant } = group[0];
  // llvm-mc allows bytes on consecutive lines to form one instruction.
  // Atomic blocks enforce the xda decode_one boundary for each probe.
  const source = group.map(x => '[ ' + x.hex.match(/../g).map(v => '0x' + v).join(' ') + ' ]')
    .join('\n') + '\n';
  const result = run(mc, [...args(bits, variant), '--disassemble'], source);
  const rows = [];
  for (const line of result.stdout.split('\n')) {
    const match = /^(.*?)\s*# <MCInst #(\d+) (\w+)/.exec(line);
    if (match) rows.push({ text: normalize(match[1]), uid: Number(match[2]), name: match[3], operands: [] });
    for (const operand of line.matchAll(/<MCOperand ([^>]+)>/g)) {
      rows.at(-1)?.operands.push(operand[1]);
    }
  }
  if (rows.length === group.length && !result.stderr) {
    for (const [i, item] of group.entries()) item.expected = rows[i];
    return;
  }
  if (group.length === 1) {
    const [item] = group;
    item.skipped = 'LLVM disassembler did not produce one record';
    item.oracleOutput = result.stdout + result.stderr;
    return;
  }
  const middle = Math.floor(group.length / 2);
  readDisassembly(group.slice(0, middle));
  readDisassembly(group.slice(middle));
}

for (const group of groups.values()) {
  readAssembly(group);
  readDisassembly(group.filter(row => row.hex && !row.skipped));
}
if (process.env.XDA_X86_ORACLE_VERIFY_RAW_INVENTORY === '1') {
  assert(prepared, 'raw inventory verification requires a previous inventory');
  const ready = inventory.filter(row => row.expected);
  for (const row of ready) delete row.expected;
  for (const group of byDialect(ready)) readDisassembly(group);
}
if (process.env.XDA_X86_ORACLE_RAW === '1') extendDecodeCorpus(inventory, new Map(), allRecords);
const candidates = inventory.filter(row => row.expected);
assert(candidates.length > 0, `no oracle cases: ${report}`);
if (process.env.XDA_X86_ORACLE_ADDRESSES === '1') {
  assert.match(run(objdump, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
  const addressed = new Map();
  for (const row of candidates) {
    const record = allRecords.get(row.expected.uid);
    // LLVM TYPE_REL and TYPE_RELv use different printed conventions in
    // llvm-mc and llvm-objdump. The public formatter uses absolute targets.
    if (!record?.ops.some(([, type]) => type === 1 || type === 29)) continue;
    const key = [row.bits, row.variant, row.hex].join(':');
    if (!addressed.has(key)) {
      const triple = row.bits === 64 ? 'x86_64' : 'i386';
      const object = join(report, 'numeric-branch.o');
      const bytes = row.hex.match(/../g).map(byte => '0x' + byte).join(',');
      const source = `.text\n.globl fixture\nfixture:\n.byte ${bytes}\n`;
      const assembled = run(mc, [`-triple=${triple}`, '-filetype=obj', '-o', object], source);
      assert.equal(assembled.status, 0, assembled.stderr);
      const options = row.bits === 16 ? ['--mattr=+16bit-mode,-32bit-mode'] : [];
      const printed = run(objdump, ['-d', '--no-show-raw-insn',
        `--x86-asm-syntax=${row.variant === 1 ? 'intel' : 'att'}`, ...options, object]);
      assert.equal(printed.status, 0, printed.stderr);
      const lines = printed.stdout.split('\n').flatMap(line => {
        const value = /^\s*[0-9a-f]+:\s+(.+)$/.exec(line);
        return value ? [normalize(value[1].replace(/\s+<fixture(?:[+-][^>]*)?>$/, ''))] : [];
      });
      if (lines.length === 1) addressed.set(key, lines[0]);
    }
    if (addressed.has(key)) row.expected.addressText = addressed.get(key);
  }
  writeFileSync(join(report, 'address-prints.json'), JSON.stringify(Object.fromEntries(addressed), null, 2));
}
writeFileSync(join(report, 'inventory.json'), JSON.stringify(inventory, null, 2));
const input = candidates.map(row => [row.bits, row.variant, row.hex, row.text].join('\t')).join('\n') + '\n';
writeFileSync(join(report, 'inputs.tsv'), input);
if (process.env.XDA_X86_ORACLE_COLLECT_ONLY === "1") {
  console.log(JSON.stringify({ report, generated: inventory.length, oracle: candidates.length }));
  process.exit(0);
}
const outputPath = join(report, 'actual.tsv');
const errorPath = join(report, 'runtime.stderr');
const output = openSync(outputPath, 'w');
const error = openSync(errorPath, 'w');
const executor = process.env.XDA_X86_ORACLE_INTERPRETER || 'msami';
let result;
try {
  result = spawnSync(xs, ['--interpreter', executor, join(stage, 'xs/tools/x86_candidate_batch.xs')], {
    input, timeout: 30 * 60 * 1000, stdio: ['pipe', output, error],
  });
} finally {
  closeSync(output);
  closeSync(error);
}
assert(!result.error, `${result.error}: ${report}`);
assert.equal(result.status, 0, `candidate failed: ${report}\n${readFileSync(errorPath, 'utf8')}`);
const lines = readFileSync(outputPath, 'utf8').trimEnd().split('\n');
assert.equal(lines.length, candidates.length);
const metrics = { decode: 0, record: 0, format: 0, assemble: 0, complete: 0 };
for (let i = 0; i < candidates.length; i++) {
  const row = candidates[i];
  const [status, size, uid, text, assembled, hex, directStatus, directHex] = lines[i].split('\t');
  row.result = {
    decode: Number(status) === 0 && Number(size) * 2 === row.hex.length,
    record: Number(uid) === row.expected.uid,
    format: normalize(text) === (row.expected.addressText ?? row.expected.text),
    assemble: row.decodeOnly ? null : Number(assembled) === 0 && hex === row.hex,
    actual: { status: Number(status), size: Number(size), uid: Number(uid), text,
      assembled: Number(assembled), hex, directStatus: Number(directStatus), directHex },
  };
  for (const key of ['decode', 'record', 'format', 'assemble']) metrics[key] += Number(row.result[key]);
  metrics.complete += Number(row.result.decode && row.result.record && row.result.format &&
    (row.decodeOnly || row.result.assemble));
}
function byDialect(rows) {
  const groups = new Map();
  for (const row of rows) {
    const key = row.bits * 10 + row.variant;
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(row);
  }
  return groups.values();
}

let privateUnresolved;
if (process.env.XDA_X86_ORACLE_DIRECT_ENCODER === '1') {
  const observed = new Set();
  const alternate = [];
  metrics.directEncode = 0;
  metrics.directEncodeExactMCOperands = 0;
  for (const row of candidates) {
    const value = row.result.actual;
    if (!row.result.decode || !row.result.record || value.directStatus !== 0 || !value.directHex)
      continue;
    if (value.directHex === row.hex) {
      observed.add(row.expected.uid);
      row.result.directEncode = { exactBytes: true };
      metrics.directEncode++;
    } else {
      alternate.push({ row, bits: row.bits, variant: row.variant, hex: value.directHex });
    }
  }
  for (const group of byDialect(alternate)) readDisassembly(group);
  for (const item of alternate) {
    const { row, expected } = item;
    const sameOperands = !!expected && expected.uid === row.expected.uid && !!row.expected.operands &&
      JSON.stringify(expected.operands) === JSON.stringify(row.expected.operands);
    row.result.directEncode = { exactBytes: false, exactMCOperands: sameOperands, llvm: expected ?? null };
    if (sameOperands) {
      observed.add(row.expected.uid);
      metrics.directEncodeExactMCOperands++;
    }
  }
  privateUnresolved = [...allRecords.keys()].filter(uid => !observed.has(uid));
}

if (process.env.XDA_X86_ORACLE_VERIFY_ALTERNATES === '1') {
  const differing = candidates.filter(row => row.result.assemble === false &&
    row.result.actual.assembled === 0 && row.result.actual.hex);
  // Some assemblers emit a different form for a source spelling or fail to
  // compress 16-bit EVEX displacements. Verify typed operands with LLVM,
  // and keep the literal byte check separate.
  const missing = differing.filter(row => !row.assembledOperands);
  const freshInputs = missing.map(row => ({ id: row.id, bits: row.bits, variant: row.variant, text: row.text }));
  for (const group of byDialect(freshInputs)) readAssembly(group);
  for (const [i, input] of freshInputs.entries()) {
    const original = missing[i];
    if (input.hex === original.hex && input.assembledUID === original.assembledUID)
      original.assembledOperands = input.assembledOperands;
  }
  const alternatives = differing.map(row => ({
    bits: row.bits, variant: row.variant, hex: row.result.actual.hex,
  }));
  for (const group of byDialect(alternatives)) readDisassembly(group);
  metrics.assembleExactMCOperands = 0;
  for (const [i, row] of differing.entries()) {
    const actual = alternatives[i].expected;
    const matches = !!actual && actual.uid === row.assembledUID && !!row.assembledOperands &&
      JSON.stringify(actual.operands) === JSON.stringify(row.assembledOperands);
    row.result.alternate = { exactMCOperands: matches, llvm: actual ?? null };
    metrics.assembleExactMCOperands += Number(matches);
  }
}
const decoded = new Set(candidates.filter(row => row.result.decode && row.result.record).map(row => row.expected.uid));
const formatted = new Set(candidates.filter(row => row.result.decode && row.result.record && row.result.format)
  .map(row => row.expected.uid));
const assembled = new Set(candidates.filter(row => row.result.assemble).map(row => row.assembledUID));
const skipped = Object.fromEntries(Object.entries(Object.groupBy(inventory.filter(row => row.skipped),
  row => row.skipped)).map(([reason, rows]) => [reason, rows.length]));
const unresolved = {
  decode: [...allRecords.keys()].filter(uid => !decoded.has(uid)),
  format: [...allRecords.keys()].filter(uid => !formatted.has(uid)),
  assemble: [...new Set(model.rows.map(row => row.opcode))].filter(uid => !assembled.has(uid)),
};
if (privateUnresolved) unresolved.encode = privateUnresolved;
writeFileSync(join(report, 'report.json'), JSON.stringify({
  version: version.trim(), executor, inventory: inventory.length, oracle: candidates.length, metrics, skipped, unresolved,
  cases: inventory,
}, null, 2));
const unresolvedCounts = Object.fromEntries(Object.entries(unresolved).map(([role, values]) => [role, values.length]));
console.log(JSON.stringify({ report, cases: candidates.length, metrics, skipped, unresolved: unresolvedCounts }));
if (metrics.complete !== candidates.length || Object.values(unresolvedCounts).some(value => value !== 0) ||
    skipped['no representable generated test operand']) process.exitCode = 1;
