// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { join } from 'node:path';

export function referencePseudos(stage, records, llvm, objdump, run) {
  const witnesses = readFileSync(new URL('./fixtures/riscv-public-pseudos.tsv', import.meta.url), 'utf8')
    .trimEnd()
    .split('\n')
    .map((line) => {
      const [record, extensions, text] = line.split('\t');
      return { record, extensions, text };
    });
  const uid = new Map(records.map((row) => [row.name, row.id]));
  assert.deepEqual([...uid.keys()].sort(), witnesses.map((row) => row.record).sort());
  assert.match(run(objdump, ['--version']).stdout, /LLVM version 17\.0\.6\b/);
  const scratch = mkdtempSync(join(stage, 'riscv-pseudo-relocations.'));
  try {
    return witnesses.map((row) => {
      const input = row.text + '\n';
      const attrs = row.extensions ? ['--mattr=+' + row.extensions] : [];
      const flags = ['--triple=riscv64', ...attrs];
      const common = { ...row, uid: uid.get(row.record), pseudo: true };
      const reference = run(llvm, [...flags, '--show-inst', '--show-encoding'], input);
      assert.equal(reference.status, 0, row.text + '\n' + reference.stderr);
      const expansion = [...reference.stdout.matchAll(/<MCInst #(\d+) ([\w_]+)/g)].map((match) => ({
        uid: Number(match[1]),
        name: match[2],
      }));
      assert(expansion.length, row.text);
      if (row.text.includes('xda_external')) {
        const object = join(scratch, row.record + '.o');
        const assembled = run(llvm, [...flags, '--filetype=obj', '-o', object], input);
        assert.equal(assembled.status, 0, row.text + '\n' + assembled.stderr);
        const dumped = run(objdump, ['-r', object]);
        assert.equal(dumped.status, 0, dumped.stderr);
        const relocations = dumped.stdout
          .split('\n')
          .filter((line) => /\bR_RISCV_/.test(line))
          .map((line) => line.trim());
        assert(relocations.length, row.text);
        return { ...common, relocationRequired: true, oracle: { expansion, relocations } };
      }
      const bytes = [...reference.stdout.matchAll(/encoding: \[([^\]]+)\]/g)]
        .map((match) => {
          assert.match(match[1], /^(?:0x[0-9a-f]{2},)*0x[0-9a-f]{2}$/);
          return match[1].replaceAll(/0x|,/g, '');
        })
        .join('');
      assert(bytes.length, row.text);
      return { ...common, oracle: { expansion, bytes } };
    });
  } finally {
    rmSync(scratch, { recursive: true });
  }
}
