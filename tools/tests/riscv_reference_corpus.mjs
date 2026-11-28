// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Decode the pinned Capstone RV corpus with LLVM 17 and the staged XS backend.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {verifySource} from './fixed_reference_support.mjs';

const home = process.env.HOME;
assert(process.argv[2], 'Pass the staged XS graph root');
const stage = fs.realpathSync(process.argv[2]);
const generated = fs.realpathSync(path.join(home, 'projs/xda/generated'));
assert(stage.startsWith(generated + path.sep), 'Use an external staged XS graph');
const capstone = process.env.XDA_REFERENCE_CAPSTONE || path.join(home,'projs/xda/reference-backends/capstone');
const corpus = path.join(capstone,'suite/MC/RISCV');
const mc = process.env.XDA_ORACLE_LLVM_MC || path.join(home,'projs/xda/oracle-llvm17-build/bin/llvm-mc');
const xs = process.env.XS_BIN || path.join(home,'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT || path.resolve(import.meta.dirname, '../../../xs/libs');
const names = fs.readFileSync(path.join(stage,'xs/xda/gen/riscv/features.xs'),'utf8');
function run(bin, args, input) {
  const result = spawnSync(bin, args, {encoding:'utf8', env:{...process.env,XS_LIB_ROOT:libs},
    input, timeout:1_200_000, maxBuffer:64*1024*1024});
  assert.ifError(result.error);
  return result;
}
assert.match(run(mc,['--version']).stdout,/LLVM version 17\.0\.6\b/);
verifySource('capstone',capstone,dir=>run('git',['-C',dir,'rev-parse','HEAD']).stdout.trim());
const probeFeatures = run(mc,['-triple=riscv64','-mattr=help']);
const llvmFeatures = new Set([...probeFeatures.stderr.matchAll(/^  ([\w.-]+)\s+- /gm)].map(row=>row[1]));
assert(llvmFeatures.has('64bit') && llvmFeatures.has('c'),'LLVM17 RISC-V feature inventory absent');
function resolveFeature(input) {
  const basic = input.toLowerCase().replaceAll('_','-');
  if (llvmFeatures.has(basic)) return basic;
  if (llvmFeatures.has('experimental-' + basic)) return 'experimental-' + basic;
  return null;
}
function symbol(feature) {
  const identity = feature.toUpperCase().replaceAll('-','_x2D_').replaceAll('.','_x2E_');
  if (names.includes('Feature.'+identity+' =>')) return identity;
  assert.equal(feature.startsWith('experimental-'), true, feature + ' missing from staged features');
  const short = identity.slice('EXPERIMENTAL_x2D_'.length);
  assert(names.includes('Feature.'+short+' =>'), feature + ' missing from staged features');
  return short;
}
const cache = path.join(stage,'riscv-reference-corpus.json');
let cases = [], excluded = [];
const unique = new Set();
if (process.argv[3]==='--reuse') {
  ({cases,excluded} = JSON.parse(fs.readFileSync(cache,'utf8')));
} else {
  for (const file of fs.readdirSync(corpus).sort()) {
    if (!file.endsWith('.cs')) continue;
    const lines = fs.readFileSync(path.join(corpus,file),'utf8').split(/\r?\n/);
    const header = lines[0];
    if (!header.startsWith('# CS_ARCH_RISCV')) continue;
    const profile = /MODE_RISCV32\b/.test(header) ? 'RV32I' : 'RV64I';
    const extensions = [...new Set([...header.matchAll(/CS_MODE_RISCV_([A-Z0-9_]+)/g)].map(r=>r[1]))];
    const resolved = extensions.map(resolveFeature);
    const unknown = extensions.filter((_,index)=>!resolved[index]);
    const bits = profile === 'RV32I' ? 32 : 64;
    const features = resolved.filter(Boolean).sort();
    for (const [line,text] of lines.entries()) {
      const raw = text.match(/^\s*((?:0x[0-9a-f]{2}\s*,\s*)*(?:0x[0-9a-f]{2}))\s*={1,2}\s*(.+)$/i);
      if (!raw) continue;
      const bytes = Buffer.from(raw[1].split(',').map(value=>Number(value.trim())));
      const location = {file,line:line+1,capstoneText:raw[2],bytes:[...bytes],profile,features};
      if (unknown.length || ![2,4].includes(bytes.length)) {
        excluded.push({...location,reason:unknown.length?'Unknown LLVM17 feature '+unknown.join(', '):'Unsupported instruction length'});
        continue;
      }
      const key = profile+'/'+features.join(',')+'/'+bytes.toString('hex');
      if (unique.has(key)) continue;
      unique.add(key);
      const result = run(mc,['-triple=riscv'+bits,'-mattr='+features.map(name=>'+'+name).join(','),
        '-disassemble','-show-inst'],[...bytes].map(value=>'0x'+value.toString(16)).join(' ')+'\n');
      const match = [...result.stdout.matchAll(/^\s*(.*?)\s*#\s*<MCInst #(\d+) (\w+)/gm)];
      if (result.status!==0 || match.length!==1 || /invalid instruction encoding/.test(result.stderr)) {
        excluded.push({...location,reason:'LLVM17 does not decode this record in its declared profile',oracle:result.stderr.trim()});
        continue;
      }
      cases.push({...location,id:cases.length+1,word:bytes.length===2?bytes.readUInt16LE():bytes.readUInt32LE(),
        opcode:Number(match[0][2]),recordName:match[0][3],oracleText:match[0][1].trim(),
        softFail:/potentially undefined/.test(result.stderr)});
    }
  }
  fs.writeFileSync(cache,JSON.stringify({cases,excluded},null,2));
}
const rows = new Map();
for (const record of cases) {
  const key = record.profile+'/'+record.features.join(',');
  if (!rows.has(key)) rows.set(key,[]);
  rows.get(key).push(record);
}
let source = `import native from "../xda/gen/riscv/fixed_native";
import writer from "../xda/gen/riscv/fixed_writer";
import features from "../xda/gen/riscv/features";
import defaults from "../xda/gen/riscv/fixed_catalog";
import tables from "../xda/core/exec";
import model from "../xda/core/mc";
import strbuf from "std/strbuf";
func test(t:tables.Tables, active:features.Active, word:USize, length:USize, id:USize) {
    let mi = model.mc();
    let status = native.decode(mi, word, length, false, active);
    let out = strbuf.StrBuf.create(64u);
    out.push_usize(id); out.push_str("|");
    out.push_str((match status do {
        native.Outcome.Success => { "Success" }, native.Outcome.SoftFail => { "SoftFail" },
        native.Outcome.Incomplete => { "Incomplete" }, native.Outcome.Failure => { "Failure" },
        native.Outcome.Unimplemented => { "Unimplemented" },
    })[..]);
    out.push_str("|"); out.push_usize(mi.opcode); out.push_str("|");
    if status == native.Outcome.Success or status == native.Outcome.SoftFail then {
        out.push_str(writer.format_canonical(t,mi,active,false)[..]); out.push_str("|");
        out.push_str(writer.format_default(t,mi,active)[..]);
    };
    out.push_str("\\n"); write_str(out.to_str()[..]);
};
`;
let count = 0;
for (const records of rows.values()) {
  const {profile: baseProfile, features: targetFeatures} = records[0];
  const profile = targetFeatures.includes('e') ? baseProfile.replace(/I$/,'E') : baseProfile;
  const features = targetFeatures.filter(feature => feature !== 'e');
  for (let start=0; start<records.length; start+=48) {
    source += `func page${count++}(t:tables.Tables) {\n    let chosen = Dsa[features.Feature;${features.length}u];\n`;
    for (const [index,name] of features.entries())
      source += `    chosen[${index}u] = features.Feature.${symbol(name)};\n`;
    source += `    let active = features.initialize(chosen,features.Profile.${profile},false);\n`;
    for (const row of records.slice(start,start+48))
      source += `    test(t,active,${row.word}u,${row.bytes.length}u,${row.id}u);\n`;
    source += '};\n';
  }
}
source += 'func main():USize {\n    let t = defaults.build();\n';
for (let page=0;page<count;++page) source += `    page${page}(t);\n`;
source += '    0u\n};\n';
const entry = path.join(stage,'xs/tests/fixed_rv_capstone_corpus.xs');
fs.writeFileSync(entry,source);
console.log('LLVM17 decoded RISC-V corpus inputs',cases.length,'retained exclusions',excluded.length);
const output = run(xs,[entry]);
assert.equal(output.status,0,output.stderr);
const results = new Map(output.stdout.trim().split('\n').map(line=>{
  const [id,status,opcode,canonical,preferred] = line.split('|');
  return [Number(id),{status,opcode:Number(opcode),canonical,preferred}];
}));
assert.equal(results.size,cases.length);
const groups = {};
const normalize = text => text.trim().replace(/\s+/g,' ').replace(/\s*,\s*/g,', ')
  .replace(/(?<![\w])(-?)0x([a-f0-9]+)/gi,(_,neg,hex)=>neg+BigInt('0x'+hex).toString());
for (const row of cases) {
  const candidate = results.get(row.id);
  assert(candidate,row.id);
  let category;
  if (!['Success','SoftFail'].includes(candidate.status)) category=candidate.status;
  else if (row.softFail !== (candidate.status==='SoftFail')) category='DifferentStatus';
  else if (candidate.opcode !== row.opcode) category='DifferentRecord';
  else if (!candidate.canonical && !candidate.preferred) category='MissingText';
  else if (normalize(candidate.preferred || '')===normalize(row.oracleText)) category='ExactText';
  else category='DifferentText';
  row.candidate = candidate;
  row.category = category;
  groups[category] = (groups[category] || 0) + 1;
}
console.log(JSON.stringify(groups,null,2));
fs.writeFileSync(path.join(stage,'riscv-reference-result.json'),JSON.stringify({groups,cases,excluded},null,2));
