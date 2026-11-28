// Test-only LLVM input mutations: unknown printer semantics must not be exported.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
const root=path.resolve(import.meta.dirname,'../..');
const build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
assert(path.resolve(build)!==root&&!path.resolve(build).startsWith(root+path.sep));
const llvm=process.env.LLVM_SRC||path.join(build,'llvm-src/llvm');
const backend=process.env.TBLGEN||path.join(build,'build-tblgen/llvm-tblgen');
const stage=fs.mkdtempSync(path.join(build,'tests/exec-printer-'));
const opcodes=s=>new Set([...s.matchAll(/opcode = (\d+)u/g)].map(m=>m[1]));
for(const [target,arch,method] of [['X86','x86','printdwordmem'],['RISCV','riscv','printFenceArg']]) {
  const dir=path.join(stage,target);fs.mkdirSync(dir);
  const source=path.join(llvm,'lib/Target',target);
  const published=path.join(root,'xs/xda/gen',arch,'decode.xs');
  const before=fs.readFileSync(published,'utf8');
  function generate(entry,action='gen-xda-exec-xs') {
    const r=spawnSync(backend,['-'+action,'-I',dir,'-I',path.join(llvm,'include'),'-I',source,entry],
      {encoding:'utf8',timeout:60000,maxBuffer:32*1024*1024});
    assert(!r.error,String(r.error));assert.equal(r.status,0,r.stderr);return r.stdout;
  }
  const good=generate(path.join(source,target+'.td'));
  assert.equal(good,before,'published code differs from current backend');
  fs.copyFileSync(path.join(source,target+'.td'),path.join(dir,target+'.td'));
  const info=target+'InstrInfo.td';const original=fs.readFileSync(path.join(source,info),'utf8');
  assert(original.includes('"'+method+'"'));
  fs.writeFileSync(path.join(dir,info),original.replaceAll('"'+method+'"','"printXdaUnsupported"'));
  const bad=generate(path.join(dir,target+'.td'));fs.writeFileSync(path.join(dir,'unsupported.xs'),bad);
  const originalIds=opcodes(good),badIds=opcodes(bad);
  assert(badIds.size>0&&badIds.size<originalIds.size,'unknown helper was ignored or unrelated rows lost');
  for(const id of badIds)assert(originalIds.has(id),'mutation introduced an instruction');
  const audit=JSON.parse(generate(path.join(dir,target+'.td'),'gen-xda-coverage'));
  for(const id of originalIds)if(!badIds.has(id))assert.equal(audit.instructions[Number(id)].stage,'printer','unknown helper reported at wrong lowering stage');
  if(arch==='riscv') {
    assert(good.includes('Str("fence ")'));assert(!bad.includes('Str("fence ")'));
    assert(bad.includes('Str("fence.i")'),'unrelated printer was removed');
  } else {
    const names=fs.readFileSync(path.join(root,'xs/xda/gen/x86/names.xs'),'utf8');
    const id=name=>names.match(new RegExp('    '+name+' = (\\d+),'))[1];
    assert(originalIds.has(id('MOV32rm'))&&!badIds.has(id('MOV32rm')));
    assert(badIds.has(id('MOV32rr')),'register-only binding was removed');
  }
  assert.equal(fs.readFileSync(published,'utf8'),before);
  console.log(`${target}: ${originalIds.size} instruction IDs; unknown helper rejected ${originalIds.size-badIds.size} IDs; unrelated bindings retained`);
}
