// Emit a disposable target-Context batch probe using the staged source and XS compiler.
import assert from 'node:assert/strict';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

export function replayA64(stage, xs, witnesses, run) {
  let source = `import a64 from "../../xda/isa/aarch64/context";
  import features from "../../xda/gen/aarch64/features";
  import target from "../../xda/core/target";
  import strbuf from "std/strbuf";

  func probe(ctx:a64.AArch64, index:USize, word:USize, text:StrView) {
      let bytes = Dsa[UByte; 4u];
      let i = 0u;
      while i < bytes.len do {
          bytes[i] = ((word >> (i * 8u)) & 255u) as UByte;
          i = i + 1u;
      };
      let decoded = ctx.decode_one(bytes, 0u, 0u64);
      let assembled = ctx.assemble_one(text, 0u64);
      let line = strbuf.StrBuf.create(120u);
      line.push_usize(index); line.push_str("|");
      line.push_usize(decoded.status); line.push_str("|");
      line.push_usize(decoded.consumed); line.push_str("|");
      line.push_usize(decoded.inst.opcode.aarch64() as USize); line.push_str("|");
      if decoded.status == target.OK then { line.push_str(ctx.format(decoded.inst, 0u64)[..]); };
      line.push_str("|"); line.push_usize(assembled.status); line.push_str("|");
      i = 0u;
      while i < assembled.used do {
          if i != 0u then { line.push_str(","); };
          line.push_usize(assembled.data[i] as USize); i = i + 1u;
      };
      line.push_str("\\n"); write_str(line.to_str()[..]);
  };
  `;
  const pages = [];
  for (let start = 0; start < witnesses.length; start += 48) {
    const name = 'page' + pages.length;
    pages.push(name);
    source += 'func ' + name + '(ctx:a64.AArch64) {\n';
    witnesses.slice(start, start + 48).forEach((witness, offset) => {
      assert.match(witness.input, /^[0-9a-f]{8}$/);
      const word = Buffer.from(witness.input, 'hex').readUInt32LE();
      source +=
        '    probe(ctx, ' +
        (start + offset) +
        'u, ' +
        word +
        'u, ' +
        JSON.stringify(witness.text) +
        '[..]);\n';
    });
    source += '};\n';
  }
  source +=
    `func main():USize {
      let active = features.initialize(Dsa[features.Feature; 0u], features.Profile.Baseline, true);
      let ctx = a64.AArch64.create(active, true);
  ` +
    pages.map((page) => '    ' + page + '(ctx);\n').join('') +
    '    0u\n};\n';

  const work = mkdtempSync(join(stage, 'xs/tests/a64-acceptance-'));
  const entry = join(work, 'probe.xs');
  writeFileSync(entry, source, { flag: 'wx' });
  const output = run(xs, [entry]);
  writeFileSync(join(work, 'candidate.log'), output);
  const actual = output
    .trimEnd()
    .split('\n')
    .map((line, index) => {
      const [id, status, consumed, uid, text, asmStatus, bytes] = line.split('|');
      assert.equal(Number(id), index, 'invalid XS witness row order');
      return {
        status: Number(status),
        id: Number(uid),
        consumed: Number(consumed),
        text,
        assemblyStatus: Number(asmStatus),
        bytes: Number(asmStatus) === 0 ? Buffer.from(bytes.split(',').map(Number)).toString('hex') : null,
      };
    });
  assert.equal(actual.length, witnesses.length, 'XS did not report every witness');

  return actual;
}

export function decodeA64Reference(llvm, flags, encodings, run) {
  const input = encodings
    .map((hex) =>
      hex
        .match(/../g)
        .map((byte) => '0x' + byte)
        .join(' ')
    )
    .join('\n');
  const output = run(llvm, ['--disassemble', '--show-inst', ...flags], input + '\n');
  const records = [...output.matchAll(/^\s*(.*?)\s*\/\/ <MCInst #(\d+) ([^\s>]+)/gm)].map((match) => ({
    text: match[1],
    uid: Number(match[2]),
    name: match[3],
  }));
  assert.equal(records.length, encodings.length, 'LLVM did not decode every supplied witness');
  return records;
}

export function assembleA64Reference(llvm, flags, statements, run) {
  const indices = statements.map((text, index) => ({ text, index }));
  // LLVM checks MOVPRFX against the following instruction within one invocation.
  const batches = [
    indices.filter((row) => !/^\s*movprfx\b/i.test(row.text)),
    ...indices.filter((row) => /^\s*movprfx\b/i.test(row.text)).map((row) => [row]),
  ];
  const result = Array(statements.length);
  for (const batch of batches) {
    if (!batch.length) continue;
    const output = run(llvm, ['--show-encoding', ...flags], batch.map((row) => row.text).join('\n') + '\n');
    const encodings = [...output.matchAll(/encoding: \[([^\]]+)\]/g)].map((match) =>
      Buffer.from(match[1].split(',').map(Number)).toString('hex')
    );
    assert.equal(encodings.length, batch.length, 'LLVM did not assemble every supplied witness');
    batch.forEach((row, index) => {
      result[row.index] = encodings[index];
    });
  }
  return result;
}
