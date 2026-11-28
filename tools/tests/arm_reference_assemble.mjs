// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Reassemble LLVM or Capstone text from the pinned ARM reference corpus.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {assemblyDiagnostics, manifest} from './fixed_reference_support.mjs';

const home = process.env.HOME;
const capstoneSpelling = process.argv.includes('--capstone-spelling');
const regressions = process.argv.includes('--regressions');
assert(process.argv[2], 'Pass the staged XS graph with an ARM and Thumb reference corpus');
const stage = fs.realpathSync(process.argv[2]);
const generated = fs.realpathSync(path.join(home,'projs/xda/generated'));
assert(stage.startsWith(generated + path.sep), 'Use an external staged graph');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(home,'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(home,'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname,'../../../xs/libs');
function run(binary,args,input) {
  const result = spawnSync(binary,args,{input,encoding:'utf8',maxBuffer:64*1024*1024,timeout:1_200_000,
    env:{...process.env,XS_LIB_ROOT:libs}});
  if (result.error) throw new Error(result.stderr || result.error.message, {cause:result.error});
  return result;
}
assert.match(run(mc,['--version']).stdout,/LLVM version 17\.0\.6\b/);
const corpus = JSON.parse(fs.readFileSync(path.join(stage,'arm-reference-corpus.json'),'utf8'));

const profiles = ['armv7-a','armv7-a','armv8-a','armv8-a','armv7e-m','armv8.1-m.main'];
const full = ['vfp3','neon','hwdiv','hwdiv-arm','mp','trustzone','virtualization'];
const armv8 = ['fp-armv8','neon','hwdiv','hwdiv-arm','mp','trustzone','virtualization','crypto','crc'];
const extensions = [full,full,armv8,armv8,['vfp4d16sp','hwdiv'],['mve','mve.fp','fullfp16','hwdiv','pacbti']];
const triples = ['armv7a','thumbv7a','armv8a','thumbv8a','thumbv7em','thumbv8.1m.main'];
const group = new Map();
const witness = row => [row.file,row.line,row.selector,Buffer.from(row.bytes).toString('hex')].join(':');
const selected = new Set(manifest.armAssemblyRegressions.map(row=>[row.file,row.line,row.selector,row.bytes].join(':')));
const cases = regressions ? corpus.cases.filter(row=>selected.has(witness(row))) : corpus.cases;
if (regressions) assert.equal(cases.length, selected.size, 'Some pinned regression rows are missing');
for (const original of cases) {
  const row = {...original,sourceText:capstoneSpelling ? original.expected : original.oracle};
  // An explicit IT/VPT primer must not change the next independent source case.
  const stateStarter = row.recordName === 't2IT' ||
    row.recordName.startsWith('MVE_VPT') || row.recordName.startsWith('MVE_VPST');
  const key = stateStarter ? 'standalone:'+row.id : row.selector;
  if (!group.has(key)) group.set(key,[]);
  group.get(key).push(row);
}

const input = [], checked = [], excluded = [];
for (const rows of group.values()) {
  const {selector} = rows[0];
  const profile = profiles[selector], features = extensions[selector];
  const triple = triples[selector]+'-none-eabi';
  const thumb = triple.startsWith('thumb');
  const asmText = rows.map(row=>'xda_case_'+row.id+':\n'+row.sourceText+'\n').join('');
  const result = run(mc,['-triple='+triple,'-mattr='+features.map(name=>'+'+name).join(','),'-show-encoding'],asmText);
  assert(!result.signal, result.stderr);
  const words = new Map();
  const diagnostics = assemblyDiagnostics(result, rows);
  let token=0;
  for (const line of result.stdout.split('\n')) {
    const label=line.match(/^xda_case_(\d+):$/);
    if (label) { token = Number(label[1]); continue; }
    const printed=line.match(/encoding: \[(.*?)\]/);
    if (!printed || !token) continue;
    if (!words.has(token)) words.set(token,[]);
    const parts=printed[1].split(',');
    if (!parts.every(t=>/^\s*0x[0-9a-f]{2}\s*$/i.test(t))) continue;
    const bytes=Buffer.from(parts.map(Number));
    if (!(thumb ? [2,4] : [4]).includes(bytes.length)) continue;
    const word = !thumb ? bytes.readUInt32LE() :
      bytes.length===2 ? bytes.readUInt16LE() : bytes.readUInt16LE()*65536 + bytes.readUInt16LE(2);
    words.get(token).push(word);
  }
  const usable=[];
  for (const row of rows) {
    const expected=words.get(row.id);
    if (expected?.length) usable.push({...row,expected});
    else excluded.push({...row,reason:diagnostics.get(row.id)?.join(' | ') ||
      'LLVM17 did not emit resolved numeric bytes for this text'});
  }
  checked.push(...usable);
  for (const row of usable)
    input.push([profile,features.join(','),thumb?'thumb':'a32',row.id,row.sourceText.replace(/\s+/g,' ')].join('\t'));
}
const entry=path.join(stage,'xs/tools/fixed_arm_reference_assemble.xs');
fs.mkdirSync(path.dirname(entry),{recursive:true});
fs.copyFileSync(path.join(import.meta.dirname,'../../xs/tools/fixed_arm_reference_assemble.xs'),entry);
console.log('LLVM17 reassembled ARM and Thumb references',checked.length,'text assembly exclusions',excluded.length);
const result=run(xs,[entry],input.join('\n')+'\n');
assert.equal(result.status,0,result.stderr);
const candidates=new Map(result.stdout.trim().split('\n').map(line=>{
  const [id,words,status,opcode]=line.split('|');
  return [Number(id),{words:words.split(',').filter(Boolean).map(hex=>parseInt(hex,16)),status,opcode:Number(opcode)}];
}));
assert.equal(candidates.size,checked.length);
const counts={};
for (const row of checked) {
  const candidate=candidates.get(row.id);
  assert(candidate,row.id);
  row.candidate=candidate;
  row.category = candidate.status!=='Encoded' ? candidate.status :
    candidate.words.length===row.expected.length && candidate.words.every((word,i)=>word===row.expected[i]) ?
    'ExactBytes' : 'DifferentBytes';
  counts[row.category]=(counts[row.category]||0)+1;
}
console.log(JSON.stringify(counts,null,2));
fs.writeFileSync(path.join(stage,'arm-reference-assemble'+(capstoneSpelling?'-capstone':'')+(regressions?'-regressions':'')+'.json'),JSON.stringify({counts,checked,excluded},null,2));

if (regressions) {
  assert.equal(excluded.length,0,'Pinned assembly regressions must remain valid under LLVM17');
  assert.equal(counts.ExactBytes ?? 0, checked.length,'Fixed encoding regression');
}
