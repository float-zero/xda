// Negative tests only; production parsing and generation remain entirely XS.
import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
const [fixture, xs, root] = process.argv.slice(2);
assert(fixture && xs && root, 'usage: node pack_validation.mjs fixture xs repo');
const good = fs.readFileSync(fixture);
function hash(b) { let h=2166136261; for(const x of b) h=Math.imul(h^x,16777619)>>>0; return h; }
function dir(i) { return 48+24*i; }
function span(b,i) { const p=dir(i); return [b.readUInt32LE(p+12),b.readUInt32LE(p+16)]; }
function rehash(b) {
  for(let i=0;i<23;i++) { const [s,n]=span(b,i); b.writeUInt32LE(hash(b.subarray(s,s+n)),dir(i)+20); }
  b.writeUInt32LE(hash(b.subarray(600)),40);
}
let count=0;
function reject(name, mutate, code) {
  let b=Buffer.from(good); b=mutate(b)||b;
  const r=spawnSync(xs,[path.join(root,'xs/tools/validate_pack.xs')],{input:b,maxBuffer:64*1024*1024});
  assert.equal(r.error,undefined,name);
  assert.notEqual(r.status,0,`${name}: accepted invalid pack`);
  assert.equal(r.stdout.length,0,`${name}: emitted partial modules`);
  if(code) assert.match(r.stderr.toString(),new RegExp(`code ${code}\\b`),name);
  count++;
}
reject('empty',()=>Buffer.alloc(0),1);
reject('truncated header',b=>b.subarray(0,47),1);
reject('magic',b=>{b[0]^=1;},1);
for(const [name,at,v] of [['major',8,2],['minor',12,1],['arch',16,99],['abi',20,2],['LLVM',24,18],['capabilities',28,255]]) {
  reject(name,b=>{b.writeUInt32LE(v,at);},2);
}
reject('directory count',b=>{b.writeUInt32LE(22,32);},3);
reject('truncated payload',b=>b.subarray(0,-1),3);
reject('trailing bytes',b=>Buffer.concat([b,Buffer.from([0])]),3);
reject('checksum',b=>{b[b.length-1]^=1;},3);
reject('duplicate field ID',b=>{b.writeUInt32LE(1,dir(1));},4);
reject('wrong type',b=>{b.writeUInt32LE(2,dir(0)+4);},4);
reject('overlapping fields',b=>{b.writeUInt32LE(600,dir(1)+12);},4);
reject('oversized element count',b=>{b.writeUInt32LE(0xffffffff,dir(0)+8);},4);
reject('section checksum',b=>{b[dir(0)+20]^=1;},4);
reject('embedded NUL',b=>{let [s]=span(b,0); b[s+1]=0; rehash(b);},5);
reject('invalid UTF8',b=>{let [s]=span(b,0); b[s+1]=255; rehash(b);},5);
reject('bad string length',b=>{let [s]=span(b,0); b.fill(255,s,s+10); rehash(b);},5);
reject('noncanonical varint',b=>{let [s]=span(b,0); b[s]=128; b[s+1]=0; rehash(b);},5);
reject('inconsistent register count',b=>{let [s]=span(b,5); b[s]=127; b.writeUInt32LE(2,dir(2)+8); rehash(b);});
reject('unknown bit kind',b=>{let [s]=span(b,20); b[s]=7; rehash(b);},6);
reject('unbounded input',()=>Buffer.alloc(33554433),1);
console.log(`pack validation: ${count} malformed inputs rejected without output`);
