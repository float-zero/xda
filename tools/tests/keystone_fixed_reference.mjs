// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Read test inputs and assertions from the pinned Keystone tree.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import {spawnSync} from 'node:child_process';
import {manifest,verifySource} from './fixed_reference_support.mjs';

const home = os.homedir();
const build = process.env.XS_OHOS_BUILD || path.join(home, 'projs/xda');
const source = process.env.XDA_REFERENCE_KEYSTONE || path.join(build, 'reference-backends/keystone');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(build, 'oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(home, 'projs/xs/target-xda/release/xs');
const repo = path.resolve(import.meta.dirname, '../..');
const libs = process.env.XS_LIB_ROOT || path.resolve(repo,'../xs/libs');
fs.mkdirSync(path.join(build, 'tests'), {recursive:true});
const stage = fs.mkdtempSync(path.join(build, 'tests/keystone-fixed-'));

function run(binary, args, input = '') {
  const result = spawnSync(binary, args, {input, encoding:'utf8', maxBuffer:32*1024*1024,
    timeout:1_200_000, env:{...process.env, XS_LIB_ROOT:libs}});
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  return result.stdout;
}
const {revision} = manifest.sources.keystone;
verifySource('keystone',source,dir=>run('git',['-C',dir,'rev-parse','HEAD']).trim());
assert.match(run(mc, ['--version']), /LLVM version 17\.0\.6\b/);
const lines = new Map();
function sourceLine(file, line) {
  if (!lines.has(file)) lines.set(file,run('git', ['-C', source, 'show', revision+':'+file]).split(/\r?\n/));
  const content = lines.get(file)[line-1];
  assert(content, `${file}:${line}`);
  return content;
}
const hex = bytes => Buffer.from(bytes).toString('hex');
const bytesFrom = text => [...text.matchAll(/0x[\da-f]+/gi)].map(match => Number(match[0]));
const normalize = text => text.trim().toLowerCase().replace(/\s+/g,'')
  .replace(/(#?)(-?)0x([\da-f]+)/g, (_,hash,neg,value) => hash+neg+Number.parseInt(value,16));

const cases = manifest.keystone.fixtures.map(fixture => {
  const input = sourceLine(fixture.path, fixture.inputLine);
  const text = input.match(/"([^"]+)"/)?.[1];
  const expected = sourceLine(fixture.path, fixture.bytesLine).match(/\[([^\]]+)\]/)?.[1];
  assert(text && expected, input);
  const bytes = bytesFrom(expected);
  const arch = fixture.arch;
  const triple = arch === 'riscv' ? `riscv${fixture.bits}` : fixture.bits === 32 ? 'armv7a' : 'thumbv7a';
  let address = 0;
  let target;
  let llvmText = text;
  if (fixture.absolute) {
    address = Number(input.match(/",\s*(?:addr=)?(0x[\da-f]+)/i)?.[1]);
    target = Number(text.match(/0x[\da-f]+/i)?.[0]);
    assert(Number.isInteger(address) && Number.isInteger(target));
    let pc = address + (fixture.absolute==='arm-pc' ? 8 : 4);
    if (fixture.absolute==='aligned-thumb-pc') pc = Math.floor(pc/4)*4;
    llvmText = text.replace(/#?0x[\da-f]+/i, '#'+(target-pc));
  }
  const sourceText = arch === 'arm' ? '.syntax unified\n'+llvmText+'\n' : llvmText+'\n';
  const printedBytes = run(mc, ['-triple='+triple, '-show-encoding'], sourceText);
  const groups = [...printedBytes.matchAll(/encoding: \[(.*?)\]/g)];
  assert.equal(groups.length,1,printedBytes);
  assert.equal(hex(bytesFrom(groups[0][1])),hex(bytes),printedBytes);
  const disassemble = ['-triple='+triple, '-disassemble', '-show-inst'];
  const byteInput = bytes.map(byte=>'0x'+byte.toString(16)).join(' ')+'\n';
  const printed = run(mc, disassemble, byteInput);
  const result = printed.match(/^\s*(.*?)\s+[@#]\s*<MCInst #(\d+) (\w+)/m);
  assert(result, printed);
  const expectedText = result[1];
  const alternatives = [expectedText];
  if (target !== undefined)
    alternatives[0] = expectedText.replace(/#-?\d+$/, target.toString());
  if (arch === 'riscv') {
    const canonical = run(mc, [...disassemble, '-M', 'no-aliases', '-M', 'numeric'], byteInput);
    const match = canonical.match(/^\s*(.*?)\s+#\s*<MCInst #(\d+) (\w+)/m);
    assert(match, canonical);
    assert.equal(match[2],result[2]);
    alternatives.push(match[1]);
  }
  return {...fixture, text, llvmText, address, bytes, expectedHex:hex(bytes),
    record:Number(result[2]), recordName:result[3], alternatives};
});
for (const item of manifest.keystone.exclusions) sourceLine(item.path,item.line);

const inputs = [];
for (const row of cases) {
  inputs.push({row, bytes:row.bytes, decStatus:0, len:row.bytes.length});
  for (let length=0;length<row.bytes.length;++length)
    inputs.push({row, bytes:row.bytes.slice(0,length), decStatus:2, len:0});
}
const stdin = inputs.map(({row,bytes})=>[row.arch,row.bits,'',row.address,hex(bytes),row.text].join('\t')).join('\n')+'\n';
const actual = run(xs, [path.join(process.env.XDA_REFERENCE_PUBLIC_ROOT || repo,'xs/tests/extensions_batch.xs')], stdin).trimEnd().split('\n');
assert.equal(actual.length,inputs.length);
const results = inputs.map(({row,bytes,decStatus,len},index)=>{
  const [status,consumed,text,assembleStatus,encoded,record] = actual[index].split('\t');
  const printPass = status==='0' ? row.alternatives.some(wanted=>normalize(wanted)===normalize(text)) : text==='';
  const decodePass = Number(status)===decStatus && Number(consumed)===len &&
    (len!==0 ? Number(record)===row.record : Number(record)===0);
  const assemblePass = assembleStatus==='0' && encoded===row.expectedHex;
  return {...row,inputHex:hex(bytes),actual:{status,consumed,text,assembleStatus,encoded,record},
    decodePass,printPass,assemblePass,pass:decodePass&&printPass&&assemblePass};
});
const complete = results.filter(row=>row.inputHex===row.expectedHex);
const truncated = results.filter(row=>row.inputHex!==row.expectedHex);
const summary = {sourceFixtures:complete.length,truncations:truncated.length,
  encoded:complete.filter(row=>row.assemblePass).length,
  decoded:complete.filter(row=>row.decodePass).length,
  printed:complete.filter(row=>row.printPass).length,
  truncatedOK:truncated.filter(row=>row.decodePass&&row.printPass).length,
  exact:results.filter(row=>row.pass).length,exclusions:manifest.keystone.exclusions.length};
const report = path.join(stage,'results.json');
fs.writeFileSync(report,JSON.stringify({revision,summary,results,exclusions:manifest.keystone.exclusions},null,2)+'\n');
console.log(summary);
console.log(report);
assert.equal(summary.exact,results.length);
