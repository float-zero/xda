import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';

export function referenceAliases(stage, bin) {
  const load = (file) => JSON.parse(readFileSync(join(stage, 'audit/riscv', file)));
  const inventory = load('acceptance-inventory.json');
  const rule = new Map(load('rules.json').aliases.map((row) => [row.name, row]));
  const gates = {
    HasStdExtZihintpause: 'zihintpause',
    HasStdExtZihintntl: 'experimental-zihintntl',
    HasStdExtF: 'f',
    HasStdExtZfinx: 'zfinx',
    HasStdExtD: 'd',
    HasStdExtZdinx: 'zdinx',
    HasStdExtZfhOrZfhmin: 'zfh',
    HasStdExtZfh: 'zfh',
    HasStdExtZhinx: 'zhinx',
    HasStdExtZfa: 'experimental-zfa',
    HasStdExtZba: 'zba',
    HasStdExtZbb: 'zbb',
    HasStdExtZbs: 'zbs',
    HasVInstructions: 'v',
    HasVInstructionsAnyF: 'v',
    HasStdExtCOrZca: 'c',
    HasRVCHints: '',
    HasStdExtC: 'c',
    HasStdExtCOrZcfOrZce: 'c',
    HasStdExtCOrZcd: 'c',
    HasStdExtZcb: 'zcb',
    HasVendorXSfcie: 'xsfcie',
    HasVendorXCVmac: 'xcvmac',
    IsRV32: '',
    IsRV64: '',
  };
  const spelling = {
    move: 'move x11, x12',
    scall: 'scall',
    sbreak: 'sbreak',
    'fmv.s.x': 'fmv.s.x f11, x12',
    'fmv.x.s': 'fmv.x.s x11, f12',
  };
  function sample(kind, name, n) {
    if (kind === 'uimm2') return '1';
    if (kind === 'GPRCMem') return '8(x9)';
    if (kind === 'SPMem') return '8(sp)';
    if (kind === 'GPRC' || kind === 'AnyRegC' || /^FPR\d+C$/.test(kind))
      return (/FPR/.test(kind) ? 'f' : 'x') + (8 + (n % 5));
    if (/^FPR\d+$/.test(kind)) return 'f' + (11 + n);
    if (kind === 'GPR' || kind === 'AnyReg' || /^FPR\d+IN\d?\d?X$/.test(kind)) return 'x' + (12 + 2 * n);
    if (kind.startsWith('VR')) return 'v' + (8 + 8 * (n % 2));
    if (kind === 'VMaskOp') return ', v0.t';
    if (kind === 'csr_sysreg') return '0x300';
    if (kind === 'uimm7_opcode') return '0x13';
    if (kind === 'uimm2_opcode') return '1';
    if (kind.startsWith('simm') || kind.startsWith('uimm')) return '4';
    throw Error(kind + ' ' + name);
  }
  function probe(source, features, bits, disassemble = false, canonical = false) {
    const attrs = features.length ? ['--mattr=' + features.map((x) => '+' + x).join(',')] : [];
    const args = [
      '--triple=riscv' + bits,
      '--show-inst',
      ...attrs,
      disassemble ? '--disassemble' : '--show-encoding',
    ];
    if (canonical) args.push('-M', 'numeric', '-M', 'no-aliases');
    const r = spawnSync(bin, args, { input: source + '\n', encoding: 'utf8', timeout: 10000 });
    assert.ifError(r.error);
    const records = [...r.stdout.matchAll(/^(.*?)\s*# <MCInst #(\d+) (\w+)/gm)].map((m) => ({
      text: m[1].trim().replace(/\s+/g, ' '),
      uid: Number(m[2]),
      name: m[3],
    }));
    const bytes = [...r.stdout.matchAll(/encoding: \[([^\]]+)\]/g)].map((m) => m[1]).join(',');
    return {
      status: r.status,
      records,
      bytes: /^(?:0x[\da-f]{2},)*0x[\da-f]{2}$/.test(bytes) ? bytes.replaceAll(/0x|,/g, '') : null,
      diagnostic: r.stderr.trim(),
    };
  }

  const out = [];
  for (const row of inventory.aliases) {
    const related = rule.get(row.name);
    const predicates = related ? related.Predicates.slice(1, -1).split(', ').filter(Boolean) : row.features;
    const bits = predicates.includes('IsRV32') ? 32 : 64;
    const features = [
      ...new Set(
        predicates
          .map((x) => {
            assert(Object.hasOwn(gates, x), x);
            return gates[x];
          })
          .filter(Boolean)
      ),
    ];
    if (row.syntax.startsWith('hfence.')) features.push('h');
    let source = spelling[row.syntax];
    if (related) {
      const args = new Map([...related.ResultInst.matchAll(/(\w+):\$(\w+)/g)].map((m) => [m[2], m[1]]));
      const assigned = new Map();
      source = row.syntax.replaceAll(/\$\{?(\w+)\}?/g, (_, name) => {
        if (!assigned.has(name)) assigned.set(name, sample(args.get(name), name, assigned.size));
        return assigned.get(name);
      });
      source = source
        .replace(/^\.insn_/, ' .insn ')
        .replace(/\((8\((?:x9|sp)\))\)/g, '$1')
        .trim();
    }
    assert(source, row.name);
    const assembler = probe(source, features, bits);
    const disassembler =
      assembler.bytes && row.writers?.length
        ? probe(
            '[ ' +
              assembler.bytes
                .match(/../g)
                .map((b) => '0x' + b)
                .join(' ') +
              ' ]',
            features,
            bits,
            true
          )
        : null;
    const matched =
      row.kind === 'mnemonic' ||
      assembler.records.some((r) => r.uid === row.result) ||
      (inventory.instructions[row.result]?.scope === 'public-pseudo' && assembler.bytes);
    const canonical = disassembler
      ? probe(
          '[ ' +
            assembler.bytes
              .match(/../g)
              .map((b) => '0x' + b)
              .join(' ') +
            ' ]',
          features,
          bits,
          true,
          true
        )
      : null;
    out.push({
      name: row.name,
      source,
      bits,
      features,
      expectedUID: row.result,
      matcher: row.matcher?.length ?? 0,
      writer: row.writers?.length ?? 0,
      assembler,
      disassembler,
      canonical,
      matched: Boolean(matched),
    });
  }
  assert(
    out.every((row) => row.matched && row.assembler.status === 0 && row.assembler.bytes),
    'LLVM alias witness failed: ' +
      out
        .filter((row) => !row.matched || !row.assembler.bytes)
        .map((row) => row.name)
        .join(', ')
  );
  return out;
}
