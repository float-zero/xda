// Regression tests for the upstream compiler; no instruction-table generation.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
const build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
const xs=process.env.XS_BIN||path.join(os.homedir(),'projs/xs/target-xda/release/xs');
const dir=fs.mkdtempSync(path.join(build,'tests/compiler-enums-'));
const prefix='@repr(USize) enum E { A = 1, B = 7, C = 99 };\n';
let count=0;
function test(name, source, error) {
  const file=path.join(dir,name+'.xs');fs.writeFileSync(file,source);
  const result=spawnSync(xs,[file],{encoding:'utf8',timeout:Number(process.env.XDA_COMPILER_TEST_TIMEOUT_MS||120000),maxBuffer:1024*1024});
  assert(!result.error,`${name}: ${result.error}`);
  if(error) { assert.notEqual(result.status,0,name);assert(result.stderr.includes(error),`${name}: ${result.stderr}`); }
  else assert.equal(result.status,0,`${name}: ${result.stderr}`);
  count++;
}
test('direct',prefix+'func f(e:E):USize { match e do { E.A => { 1u }, E.B => { 2u }, E.C => { 3u } } };\nfunc main():USize { assert(f(E.C)==3u,1); 0u };');
test('guard',prefix+'func f(e:E, flag:Bool):USize { match e do { E.A if flag => { 1u }, E.A => { 2u }, E.B | E.C => { 3u } } };\nfunc main():USize { assert(f(E.A,false)==2u and f(E.A,true)==1u and f(E.B,false)==3u,1); 0u };');
test('wildcard-or',prefix+'func f(e:E):USize { match e do { E.A | _ => { 9u } } };\nfunc main():USize { assert(f(E.C)==9u,1); 0u };');
test('aliases','@repr(USize) enum E { A = 1, Alias = 1, B = 7 };\nfunc f(e:E):USize { match e do { E.A => { 1u }, E.B => { 7u } } };\nfunc main():USize { assert(f(E.Alias)==1u,1); 0u };');
const bad=[
 ['missing','E.A => { 1u }','non-exhaustive enum match'],
 ['duplicate','E.A => { 1u }, E.A => { 2u }, _ => { 3u }','unreachable match arm'],
 ['after-wildcard','_ => { 1u }, E.A => { 2u }','wildcard arm must be the last arm'],
 ['guard-not-covering','E.A if false => { 1u }, E.B | E.C => { 2u }','non-exhaustive enum match'],
 ['fields','E.A(n) => { 1u }, _ => { 2u }','enum pattern'],
 ['unknown','E.Missing => { 1u }, _ => { 2u }','unknown enum variant'],
 ['numeric','1u => { 1u }, _ => { 2u }','integer pattern requires an integer value'],
 ['boolean','true => { 1u }, _ => { 2u }','boolean pattern requires Bool'],
];
for(const [name,arms,error] of bad) test(name,prefix+`func f(e:E):USize { match e do { ${arms} } };\nfunc main():USize { f(E.A) };`,error);
const n=4096, chunk=128;
let large='@repr(USize) enum Large {\n'+Array.from({length:n},(_,i)=>`V${i} = ${i},`).join('\n')+'\nUnknown = 2147483647,\n};\nimpl Large {\n';
for(let start=0;start<n;start+=chunk) {
  large+=`func ${start?'page'+start/chunk:'name'}(self):Str { match self do {\n`;
  for(let i=start;i<Math.min(start+chunk,n);i++) large+=`Large.V${i} => { Str("v${i}") },\n`;
  large+=`_ => { ${start+chunk<n?'self.page'+(start/chunk+1)+'()':'Str("?")'} },\n} };\n`;
}
large+='};\nfunc main():USize { assert(Large.V4095.name()[..]=="v4095"[..],1); assert(Large.Unknown.name()[..]=="?"[..],2); 0u };\n';
test('large',large);
console.log(`enum pattern coverage: ${count} cases, including 4096 named variants, OK`);
