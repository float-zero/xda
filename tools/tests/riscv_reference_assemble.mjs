// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Reassemble the LLVM text from the pinned RV reference corpus independently.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {assemblyDiagnostics} from './fixed_reference_support.mjs';

const home = process.env.HOME;
const capstoneSpelling = process.argv.includes('--capstone-spelling');
const regressions = process.argv.includes('--regressions');
assert(process.argv[2], 'Pass the staged XS graph with a RISC-V reference corpus');
const stage = fs.realpathSync(process.argv[2]);
const generated = fs.realpathSync(path.join(home,'projs/xda/generated'));
assert(stage.startsWith(generated + path.sep), 'Use an external staged graph');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(home,'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(home,'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname,'../../../xs/libs');
function run(binary,args,input) {
  const result = spawnSync(binary,args,{input,encoding:'utf8',maxBuffer:64*1024*1024,timeout:1_200_000,
    env:{...process.env,XS_LIB_ROOT:libs}});
  assert.ifError(result.error);
  return result;
}
assert.match(run(mc,['--version']).stdout,/LLVM version 17\.0\.6\b/);
const corpus = JSON.parse(fs.readFileSync(path.join(stage,'riscv-reference-corpus.json'),'utf8'));
const featuresXS = fs.readFileSync(path.join(stage,'xs/xda/gen/riscv/features.xs'),'utf8');

function featureSymbol(name) {
  const raw = name.toUpperCase().replaceAll('-','_x2D_').replaceAll('.','_x2E_');
  if (featuresXS.includes('Feature.'+raw+' =>')) return raw;
  const alternative = raw.replace(/^EXPERIMENTAL_x2D_/, '');
  assert(featuresXS.includes('Feature.'+alternative+' =>'),name);
  return alternative;
}

const group = new Map();
assert(!regressions, 'ARM owns the fixed encoding regression selection');
const cases = corpus.cases;
for (const original of cases) {
  const row = {...original,sourceText:capstoneSpelling ? original.capstoneText : original.oracleText};
  const key = row.profile+'/'+row.features.join(',');
  if (!group.has(key)) group.set(key,[]);
  group.get(key).push(row);
}

const input = [], checked = [], excluded = [];
for (const rows of group.values()) {
  const {profile,features} = rows[0];
  const triple = profile === 'RV32I' ? 'riscv32' : 'riscv64';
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
    if (![2,4].includes(bytes.length)) continue;
    words.get(token).push(bytes.length===2?bytes.readUInt16LE():bytes.readUInt32LE());
  }
  const usable=[];
  for (const row of rows) {
    const expected=words.get(row.id);
    if (expected?.length) usable.push({...row,expected});
    else excluded.push({...row,reason:diagnostics.get(row.id)?.join(' | ') ||
      'LLVM17 did not emit resolved numeric bytes for this text'});
  }
  checked.push(...usable);
  const selected = features.filter(name=>name!=='e');
  const targetProfile = features.includes('e') ? profile.replace(/I$/,'E') : profile;
  const names=selected.map(featureSymbol).map(name=>name.replaceAll('_x2D_','-').replaceAll('_x2E_','.').toLowerCase());
  for (const row of usable)
    input.push([targetProfile.toLowerCase(),names.join(','),row.id,row.sourceText.replace(/\s+/g,' ')].join('\t'));
}
const entry=path.join(stage,'xs/tools/fixed_rv_reference_assemble.xs');
fs.mkdirSync(path.dirname(entry),{recursive:true});
fs.copyFileSync(path.join(import.meta.dirname,'../../xs/tools/fixed_rv_reference_assemble.xs'),entry);
console.log('LLVM17 reassembled RISC-V references',checked.length,'text assembly exclusions',excluded.length);
const result=run(xs,[entry],input.join('\n')+'\n');
assert.equal(result.status,0,result.stderr);
const candidates=new Map(result.stdout.trim().split('\n').map(line=>{
  const [id,words,status]=line.split('|');
  return [Number(id),{words:words.split(',').filter(Boolean).map(hex=>parseInt(hex,16)),status}];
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
fs.writeFileSync(path.join(stage,'riscv-reference-assemble'+(capstoneSpelling?'-capstone':'')+(regressions?'-regressions':'')+'.json'),JSON.stringify({counts,checked,excluded},null,2));
