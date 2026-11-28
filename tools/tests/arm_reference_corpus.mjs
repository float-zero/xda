// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import fs from 'node:fs';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {verifySource} from './fixed_reference_support.mjs';
import assert from 'node:assert/strict';
const home=process.env.HOME;
assert(process.argv[2], 'usage: node tools/tests/arm_reference_corpus.mjs <external staged XS graph> [--reuse]');
const stage=fs.realpathSync(process.argv[2]);
const programWitnesses = process.argv.includes('--decoder-programs');
const artifact = name => path.join(stage,programWitnesses ? 'arm-decoder-programs-'+name : 'arm-reference-'+name);
const generatedRoot=fs.realpathSync(path.join(home,'projs/xda/generated'));
assert(stage.startsWith(generatedRoot+path.sep),'stage must be under the external generated directory');
const capstone=process.env.XDA_REFERENCE_CAPSTONE || path.join(home,'projs/xda/reference-backends/capstone');
const corpus=path.join(capstone,'suite/MC/ARM');
const mc=process.env.XDA_ORACLE_LLVM_MC || path.join(home,'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const version=spawnSync(mc,['--version'],{encoding:'utf8'});
assert.ifError(version.error);
assert.equal(version.status,0,version.stderr);
assert.match(version.stdout,/LLVM version 17\.0\.6\b/);
const xs=process.env.XS_BIN||path.join(home,'projs/xs/target-xda/release/xs');
const libs=process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname,'../../../xs/libs');
const features=fs.readFileSync(path.join(stage,'xs/xda/gen/arm/features.xs'),'utf8');
const fullExt=['vfp3','neon','hwdiv','hwdiv-arm','mp','trustzone','virtualization'];
const v8Ext=['fp-armv8','neon','hwdiv','hwdiv-arm','mp','trustzone','virtualization','crypto','crc'];
const group=[
  {triple:'armv7a',thumb:false,profile:'V7A',extensions:fullExt},
  {triple:'thumbv7a',thumb:true,profile:'V7A',extensions:fullExt},
  {triple:'armv8a',thumb:false,profile:'V8A',extensions:v8Ext},
  {triple:'thumbv8a',thumb:true,profile:'V8A',extensions:v8Ext},
  {triple:'thumbv7em',thumb:true,profile:'V7EM',extensions:['vfp4d16sp','hwdiv']},
  {triple:'thumbv8.1m.main',thumb:true,profile:'V81MMAINLINE',extensions:['mve','mve.fp','fullfp16','hwdiv','pacbti']},
];
let cases=[];
let ignored=[];
const dedup=new Set();
const revision=spawnSync('git',['-C',capstone,'rev-parse','HEAD'],{encoding:'utf8'});
assert.ifError(revision.error);
assert.equal(revision.status,0,revision.stderr);
verifySource('capstone',capstone,()=>revision.stdout.trim());
if (programWitnesses) {
 const groups = [
  {triple:'armv8.4a',thumb:false,profile:'V84A',extensions:[],forms:['tsb csync']},
  {triple:'thumbv8.4a',thumb:true,profile:'V84A',extensions:[],forms:['tsb csync']},
  {triple:'armv8.3a',thumb:false,profile:'V83A',extensions:['neon'],
   forms:['vcmla.f32 q0, q1, d3[0], #90','vcmla.f32 d0, d1, d2[0], #270']},
  {triple:'thumbv8.1m.main',thumb:true,profile:'V81MMAINLINE',extensions:['mve.fp'],
   forms:['vcvt.f32.s32 q0, q1, #7','vcvt.s16.f16 q5, q1, #16',
          'vscclrm {d0, d1, vpr}', 'vscclrm {s0, s1, vpr}',
          'bf #2, #16','bfl #12, #-2','bfx #8, r3','bflx #8, r4','bfcsel #8, #16, #10, eq']},
 ];
 for (const g of groups) {
  const selector=group.length;
  group.push(g);
  const args=['-triple='+g.triple+'-none-eabi','-mattr='+g.extensions.map(s=>'+'+s).join(',')];
  for (const source of g.forms) {
   const encoding=spawnSync(mc,[...args,'-show-encoding'],{input:source+'\n',encoding:'utf8'});
   assert.ifError(encoding.error);
   assert.equal(encoding.status,0,encoding.stderr);
   const bytes=[...encoding.stdout.matchAll(/0x[0-9a-f]{2}/gi)].map(n=>Number(n[0]));
   assert.equal(bytes.length,4,encoding.stdout);
   const decoded=spawnSync(mc,[...args,'-disassemble','-show-inst'],{
    input:bytes.map(byte=>'0x'+byte.toString(16)).join(' ')+'\n',encoding:'utf8'});
   assert.ifError(decoded.error);
   assert.equal(decoded.status,0,decoded.stderr);
   const row=decoded.stdout.match(/^\s*(.*?)\s*@\s*<MCInst #(\d+) (\w+)/m);
   assert(row,decoded.stdout+decoded.stderr);
   const b=Buffer.from(bytes);
   const word=g.thumb?b.readUInt16LE()*65536+b.readUInt16LE(2):b.readUInt32LE();
   cases.push({source,selector,id:cases.length+1,bytes,word,oracle:row[1].trim(),
    record:Number(row[2]),recordName:row[3],llvmSoftFail:/potentially undefined/.test(decoded.stderr)});
  }
 }
} else if (process.argv.includes('--reuse')) { ({cases,ignored}=JSON.parse(fs.readFileSync(artifact('corpus.json'),"utf8"))); }
else for(const file of fs.readdirSync(corpus).sort()) {
 if(!file.endsWith('.cs')) continue;
 const lines=fs.readFileSync(path.join(corpus,file),'utf8').split(/\r?\n/);
 const mode=lines[0];const thumb=mode.includes('THUMB'),v8=mode.includes('MODE_V8'),m=mode.includes('MCLASS');
 if (!mode.startsWith('# CS_ARCH_ARM')) continue;
 const selector=m?(v8?5:4):v8?(thumb?3:2):(thumb?1:0);
 const g=group[selector];
 for (const [i,line] of lines.entries()){
  const input=line.match(/^\s*((?:0x[0-9a-f]{2}\s*,\s*)*(?:0x[0-9a-f]{2}))\s*=\s*(.+)$/i);
  if(!input) continue;
  const bytes=input[1].split(',').map(n=>Number(n.trim()));
  if (![2,4].includes(bytes.length) || !thumb && bytes.length!==4) {
    ignored.push({file,line:i+1,bytes,reason:'corpus is outside single 16/32-bit input'});
    continue;
  }
  const key=selector+'/'+bytes.join(',');
  if(dedup.has(key)) continue;
  dedup.add(key);
  const expected=input[2].trim();
  const r=spawnSync(mc,['-triple='+g.triple+'-none-eabi','-mattr='+g.extensions.map(s=>'+'+s).join(','),'-disassemble','-show-inst'],{
   input:bytes.map(b=>'0x'+b.toString(16)).join(' ')+'\n',encoding:'utf8'});
  assert.ifError(r.error);
  const decoded=[...r.stdout.matchAll(/^\s*(.*?)\s*@\s*<MCInst #(\d+) (\w+)/gm)];
  const row={file,line:i+1,bytes,expected,selector};
  if(r.status!==0 || decoded.length!==1 || /invalid instruction encoding/.test(r.stderr)) {
    ignored.push({...row,reason:'LLVM17 unavailable in this profile',oracle:r.stderr.trim()});
    continue;
  }
  const b=Buffer.from(bytes);
  const word=thumb?b.readUInt16LE()* (bytes.length===4?65536:1)+(bytes.length===4?b.readUInt16LE(2):0):b.readUInt32LE();
  cases.push({...row,id:cases.length+1,word,oracle:decoded[0][1].trim(),record:Number(decoded[0][2]),recordName:decoded[0][3],llvmSoftFail:/potentially undefined/.test(r.stderr)});
 }
}
function symbol(name) {
 const direct=name.toUpperCase().replaceAll('-','_x2D_').replaceAll('.','_x2E_');
 assert(features.includes('Feature.'+direct+' =>'),name);
 return direct;
}
const prefix=`import arm from "../xda/gen/arm/fixed_native";
import features from "../xda/gen/arm/features";
import defaults from "../xda/gen/arm/fixed_catalog";
import writer from "../xda/gen/arm/fixed_writer";
import tables from "../xda/core/exec";
import model from "../xda/core/mc";
import strbuf from "std/strbuf";
func test(t:tables.Tables, active:features.Active, word:USize, length:USize, thumb:Bool, id:USize) {
    let mi=model.mc();
    let result=arm.decode(mi,word,length,thumb,active);
    let out=strbuf.StrBuf.create(64u);
    out.push_usize(id); out.push_str("|"); out.push_str((match result do {
        arm.Outcome.Success => { "OK" }, arm.Outcome.SoftFail => { "SoftFail" },
        arm.Outcome.Incomplete => { "Incomplete" }, arm.Outcome.Failure => { "Failure" },
        arm.Outcome.Unimplemented => { "Unimplemented" },
    })[..]); out.push_str("|"); out.push_usize(mi.opcode); out.push_str("|");
    if result==arm.Outcome.Success or result==arm.Outcome.SoftFail then {
        out.push_str(writer.format_canonical(t,mi,active,thumb)[..]); out.push_str("|");
        out.push_str(writer.format_alias(t,mi,active,thumb)[..]);
    };
    out.push_str("\\n");write_str(out.to_str()[..]);
};
`;
let pages=[];
for (const [id,g] of group.entries()){
 const rows=cases.filter(c=>c.selector===id);
 for(let start=0;start<rows.length;start+=48){
  const selected=g.extensions.map((name,i)=>'    selected['+i+'u]=features.Feature.'+symbol(name)+';').join('\n');
  const calls=rows.slice(start,start+48).map(r=>'    test(t,active,'+r.word+'u,'+r.bytes.length+'u,'+g.thumb+','+r.id+'u);').join('\n');
  pages.push('func page'+pages.length+'(t:tables.Tables) {\n    let selected=Dsa[features.Feature;'+g.extensions.length+'u];\n'+selected+'\n    let active=features.initialize(selected,features.Profile.'+g.profile+',false);\n'+calls+'\n};\n');
 }
}
const entry=path.join(stage,'xs/tests',programWitnesses?'fixed_arm_decoder_programs.xs':'fixed_arm_capstone_corpus.xs');
fs.writeFileSync(entry,prefix+pages.join('\n')+'\nfunc main():USize {\n    let t=defaults.build();\n'+pages.map((_,i)=>'    page'+i+'(t);').join('\n')+'\n    0u\n};\n');
fs.writeFileSync(artifact('corpus.json'),JSON.stringify({cases,ignored},null,2));
console.log('LLVM17 decoded reference inputs',cases.length,'retained source exclusions',ignored.length);
const run=spawnSync(xs,[entry],{env:{...process.env,XS_LIB_ROOT:libs},encoding:'utf8',maxBuffer:64*1024*1024,timeout:1_200_000});
fs.writeFileSync(artifact('xs-output.log'),run.stdout||'');
assert.ifError(run.error);
assert.equal(run.status,0,run.stderr);
const normalized=s=>s.trim().replace(/\s+/g,' ').replace(/\s*,\s*/g,', ').replace(/#(-?)0x([a-f0-9]+)/gi,(_,neg,hex)=>'#'+neg+BigInt('0x'+hex).toString());
const results=new Map(run.stdout.trim().split('\n').map(line=>{
 const [id,status,oc,canonical,alias]=line.split('|');
 return [Number(id),{status,opcode:Number(oc),canonical,alias}];
}));
assert.equal(results.size,cases.length,'number of distinct results');
const groups={};
const statusComparisons={matches:0,mismatches:0};
for(const row of cases){
 const xs=results.get(row.id);
 assert(xs,row.id);
 const stageStatus=xs.status;
 let category;
 if(stageStatus!=='OK' && stageStatus!=='SoftFail') category=stageStatus;
 else if(xs.opcode!==row.record) category='DifferentRecord';
 else if(!xs.canonical && !xs.alias) category='MissingText';
 else if([xs.canonical,xs.alias].filter(Boolean).some(text=>normalized(text)===normalized(row.oracle))) category='ExactText';
 else category='DifferentText';
 if(stageStatus==='OK' || stageStatus==='SoftFail') {
  if(row.llvmSoftFail === (stageStatus==='SoftFail')) statusComparisons.matches++;
  else statusComparisons.mismatches++;
 }
 row.xs=xs;row.category=category;
 groups[category]=(groups[category]||0)+1;
}
console.log(JSON.stringify({groups,statusComparisons},null,2));
fs.writeFileSync(artifact('result.json'),JSON.stringify({groups,statusComparisons,cases,ignored},null,2));

if (programWitnesses) {
 assert.equal(groups.ExactText ?? 0,cases.length,'ARM decoder-program witness text');
 assert.equal(statusComparisons.matches,cases.length,'ARM decoder-program witness status');
}
