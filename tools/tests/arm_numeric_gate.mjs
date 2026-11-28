// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';

const output = fs.realpathSync(process.argv[2]);
const generated = fs.realpathSync(path.join(process.env.HOME, 'projs/xda/generated'));
assert(output.startsWith(generated + path.sep), 'Use an external staged build directory');
const tblgen = process.env.XDA_LLVM_TBLGEN || path.join(output, 'llvm-tblgen');
const llvm = process.env.XDA_LLVM_DIR || path.join(process.env.HOME, 'projs/xda/llvm-src/llvm');
const arm = path.join(llvm, 'lib/Target/ARM');
const faults = [
  [
    'record-encoder',
    'encoder',
    'ARMInstrInfo.td',
    'ADR',
    'let EncoderMethod = "getAdrLabelOpValue";',
    'let EncoderMethod = "getXdaInjectedEncoder";',
  ],
  [
    'matcher',
    'matcher',
    'ARMInstrInfo.td',
    'ADR',
    'def AdrLabelAsmOperand : AsmOperandClass { let Name = "AdrLabel"; }',
    'def AdrLabelAsmOperand : AsmOperandClass { let Name = "AdrLabel"; let PredicateMethod = "isXdaInjectedMatcher"; }',
  ],
  [
    'native',
    'decoder',
    'ARMInstrInfo.td',
    'ADR',
    '  bits<14> label;\n  let Inst{27-25}',
    '  bits<14> label;\n  let DecoderMethod = "DecodeXdaInjectedDecoder";\n  let Inst{27-25}',
  ],
  [
    'alias-writer',
    'canonical printer',
    'ARMInstrInfo.td',
    'ADR',
    'let PrintMethod = "printAdrLabelOperand<0>";',
    'let PrintMethod = "printXdaInjectedPrinter";',
  ],
  // Keep a working decoder table and operand program but disconnect the
  // record from every public route by assigning it to a new table.
  [
    'native',
    'decoder',
    'ARMInstrThumb.td',
    'tADC',
    '  def tADC :',
    '  let DecoderNamespace = "XdaInjectedUnrouted" in\n  def tADC :',
  ],
];
const work = fs.mkdtempSync(path.join(output, 'arm-numeric-gate.'));
for (const [action, stage, file, record, original, changed] of faults) {
  // LLVM instructions and operands are unchanged in the maintained source.
  const input = path.join(work, action + '-' + record);
  fs.mkdirSync(input);
  for (const item of fs.readdirSync(arm).filter((name) => name.endsWith('.td')))
    fs.copyFileSync(path.join(arm, item), path.join(input, item));
  const rules = path.join(input, file);
  const source = fs.readFileSync(rules, 'utf8');
  assert.equal(source.split(original).length, 2, 'Ambiguous fault injection for ' + stage);
  fs.writeFileSync(rules, source.replace(original, changed));
  const target = path.join(input, 'unexpected.xs');
  const result = spawnSync(
    tblgen,
    [
      '-gen-xda-fixed-' + action,
      '-I',
      path.join(llvm, 'include'),
      '-I',
      input,
      path.join(input, 'ARM.td'),
      '-o',
      target,
    ],
    { encoding: 'utf8', timeout: 120_000 }
  );
  if (result.error) throw result.error;
  fs.writeFileSync(path.join(input, 'result.log'), result.stderr);
  assert.equal(result.status, 1, result.stderr);
  assert(result.stderr.includes('xda ARM numeric ' + stage + ' missing for ' + record), result.stderr);
  assert(!fs.existsSync(target), 'Faulty generation published an output file');
}
console.log(
  'ARM numeric generator rejected missing decoder, matcher, encoder and canonical printer and a disconnected decoder table.'
);
