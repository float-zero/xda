// Pinned, explicit base-integer Capstone subset; never silently skip failing cases.
import fs from 'node:fs';import path from 'node:path';import os from 'node:os';import crypto from 'node:crypto';import assert from 'node:assert/strict';import {spawnSync} from 'node:child_process';
const root=path.resolve(import.meta.dirname,'../..'),build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
assert(!path.resolve(build).startsWith(root+path.sep)&&path.resolve(build)!==root);
const spec=JSON.parse(fs.readFileSync(path.join(root,'tests/upstream/multiarch.json'))),pin=JSON.parse(fs.readFileSync(path.join(root,'tests/upstream/sources.json'))).sources.find(s=>s.name==='capstone');
const cache=path.join(build,'upstream-tests'),archive=path.join(cache,'capstone.tar.gz'),dir=path.join(cache,'capstone');
const hash=b=>crypto.createHash('sha256').update(b).digest('hex');assert.equal(hash(fs.readFileSync(archive)),pin.archiveSha256,'archive integrity (prepare with upstream_a64.mjs first)');
const tar=spawnSync('tar',['xzf',archive,'-C',dir,'--strip-components=1',...spec.files.map(f=>`capstone-${pin.version}/${f.file}`)],{encoding:'utf8'});assert.equal(tar.status,0,tar.stderr);
const cases=[];
for(const f of spec.files){let content=fs.readFileSync(path.join(dir,f.file));assert.equal(hash(content),f.sha256);let lines=content.toString().split(/\r?\n/);for(const line of f.lines){let m=lines[line-1].match(/^((?:0x[0-9a-f]{2},?)+)\s*=\s*(.+)$/i);assert(m);cases.push({...f,line,hex:m[1].replaceAll('0x','').replaceAll(',',''),expected:m[2].trim()});}}
const xs=process.env.XS_BIN||path.join(os.homedir(),'projs/xs/target-xda/release/xs');
const input=cases.map(c=>`${c.arch}\t${c.bits}\t0\t${c.hex}\n`).join('');
const r=spawnSync(xs,[path.join(root,'xs/tests/multiarch_batch.xs')],{input,encoding:'utf8',timeout:Number(process.env.XDA_ORACLE_TIMEOUT_MS || 600000)});assert(!r.error&&r.status===0,r.stderr||r.error);
// Explicit, semantics-preserving test normalization: ABI names -> numbered integer
// registers, numeric hex -> decimal, case and punctuation whitespace. No aliases dropped.
const abi=['zero','ra','sp','gp','tp','t0','t1','t2','s0','s1','a0','a1','a2','a3','a4','a5','a6','a7','s2','s3','s4','s5','s6','s7','s8','s9','s10','s11','t3','t4','t5','t6'];
function norm(s,arch){s=s.toLowerCase();if(arch==='riscv')s=s.replace(/\b[a-z][a-z0-9]*\b/g,w=>abi.includes(w)?`x${abi.indexOf(w)}`:w);return s.replace(/0x[\da-f]+/g,n=>BigInt(n).toString()).replace(/\s+/g,' ').replace(/\s*([,+*()\[\]-])\s*/g,'$1').trim();}
const rows=r.stdout.trimEnd().split('\n');assert.equal(rows.length,cases.length);
const results=cases.map((c,i)=>{const [status,consumed,text]=rows[i].split('\t');return {...c,status:Number(status),consumed:Number(consumed),actual:text,pass:status==='0'&&Number(consumed)===c.hex.length/2&&norm(text,c.arch)===norm(c.expected,c.arch)}});
fs.mkdirSync(path.join(build,'tests'),{recursive:true});const report=path.join(build,'tests/multiarch-capstone.json');fs.writeFileSync(report,JSON.stringify({upstream:spec.upstream,total:results.length,passed:results.filter(c=>c.pass).length,results},null,2)+'\n');
for(const c of results.filter(c=>!c.pass))console.log(`${c.file}:${c.line}: expected=${c.expected} actual=${c.actual} status=${c.status}`);
assert(results.every(c=>c.pass),'Capstone subset failed');console.log(`Capstone base-integer subset: ${results.length}/${results.length} OK`);
