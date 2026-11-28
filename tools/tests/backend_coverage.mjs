// Exercise the actual lowering path, not a parallel approximation of support.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {parseArgs} from 'node:util';
import {findRegressions, reviewRegressions} from './coverage_regression.mjs';
const {values: options}=parseArgs({options:{baseline:{type:'string'},allow:{type:'string'}}});
assert(!options.allow||options.baseline,'--allow requires --baseline');
const allowances=options.allow?JSON.parse(fs.readFileSync(options.allow,'utf8')):[];
const root=path.resolve(import.meta.dirname,'../..');
const build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
assert(path.resolve(build)!==root&&!path.resolve(build).startsWith(root+path.sep));
const llvm=process.env.LLVM_SRC||path.join(build,'llvm-src/llvm');
const backend=process.env.TBLGEN||path.join(build,'build-tblgen/llvm-tblgen');
fs.mkdirSync(path.join(build,'tests'),{recursive:true});
const stage=fs.mkdtempSync(path.join(build,'tests/backend-coverage-'));
const summaries=[];
const regressions=[];
const targets=[['AArch64','aarch64'],['X86','x86'],['ARM','arm'],['RISCV','riscv']];
for(const [target,arch] of targets) {
  const args=['-I',path.join(llvm,'include'),'-I',path.join(llvm,'lib/Target',target),path.join(llvm,'lib/Target',target,target+'.td')];
  function run(action) {
    const r=spawnSync(backend,['-'+action,...args],{encoding:'utf8',timeout:120000,maxBuffer:64*1024*1024});
    assert(!r.error,String(r.error));assert.equal(r.status,0,r.stderr);return r.stdout;
  }
  const text=run('gen-xda-coverage');assert(run('gen-xda-coverage')===text,`${target}: nondeterministic inventory`);
  const report=JSON.parse(text);assert.equal(report.schema,1);assert.equal(report.target,target);assert.equal(report.llvm,'17.0.6');
  assert(report.meaning.includes('not decode/format/assemble validation'));
  const counts={},names=new Set(),exported=new Map();
  for(const [id,row] of report.instructions.entries()) {
    assert.equal(row.id,id);assert(!names.has(row.name));names.add(row.name);
    counts[row.stage]=(counts[row.stage]||0)+1;
    assert(Array.isArray(row.predicates)&&Array.isArray(row.operands));
    assert(Array.isArray(row.unknown_predicates));
    for(const name of row.unknown_predicates)assert(row.predicates.includes(name));
    if(row.stage==='predicate')assert(row.unknown_predicates.length>0);
    if(row.stage==='exported-unverified') {assert(row.rows>0);exported.set(id,row.rows);}
    else assert.equal(row.rows,0);
  }
  assert(Array.isArray(report.aliases));
  for(const alias of report.aliases) {
    assert(names.has(alias.instruction),'unknown alias instruction');
    assert.equal(alias.stage,'alias-unverified');
  }
  if(arch!=='aarch64') {
    const xs=run('gen-xda-exec-xs');
    assert(xs===fs.readFileSync(path.join(root,'xs/xda/gen',arch,'decode.xs'),'utf8'),`${target}: generated decode.xs differs from the published module`);
    assert(run('gen-xda-native')===fs.readFileSync(path.join(root,'xs/xda/gen',arch,'native.xs'),'utf8'),`${target}: generated native.xs differs from the published module`);
    const emitted=new Map();for(const m of xs.matchAll(/opcode = (\d+)u/g)) {const id=Number(m[1]);emitted.set(id,(emitted.get(id)||0)+1);}
    const differences=[];
    for(const id of new Set([...exported.keys(),...emitted.keys()])){
      const reported=exported.get(id)||0, generated=emitted.get(id)||0;
      if(reported!==generated)differences.push(`${report.instructions[id]?.name||id}: reported ${reported}, emitted ${generated}`);
    }
    assert(differences.length===0,
      `${target}: coverage differs from execution output for ${differences.length} records\n${differences.slice(0,20).join('\n')}`);
  } else {
    assert.equal(exported.size,0);
    assert(counts['legacy-bridge-unverified']>0);
  }
  fs.writeFileSync(path.join(stage,target+'.json'),text);
  if(options.baseline){
    const baseline=JSON.parse(fs.readFileSync(path.join(options.baseline,target+'.json'),'utf8'));
    regressions.push(...findRegressions(baseline,report));
  }
  const summary={target,total:report.instructions.length,aliases:report.aliases.length,stages:counts};summaries.push(summary);console.log(summary);
}
fs.writeFileSync(path.join(stage,'summary.json'),JSON.stringify(summaries,null,2)+'\n');
console.log('Coverage report: '+stage);
if(options.baseline){
  const {approved,failures}=reviewRegressions(regressions,allowances,targets.map(([target])=>target));
  for(const detail of approved)console.log(detail);
  assert.equal(failures.length,0,'coverage regressions:\n'+failures.join('\n'));
  console.log('Coverage baseline comparison passed');
}
