// G2: publication component failure injection (mid-copy rollback, locks).
// Drives tools/publish.sh directly in a sandbox; never touches real modules.
import fs from 'node:fs';import path from 'node:path';import os from 'node:os';import assert from 'node:assert/strict';import {spawnSync} from 'node:child_process';
const root=path.resolve(import.meta.dirname,'../..'),build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
assert(!path.resolve(build).startsWith(root+path.sep)&&path.resolve(build)!==root);
fs.mkdirSync(path.join(build,'tests'),{recursive:true});
const dir=fs.mkdtempSync(path.join(build,'tests/publication-'));
const repo=fs.mkdtempSync(path.join(build,'tests/pubrepo-'));
fs.mkdirSync(path.join(repo,'.tmp'),{recursive:true});
// Sandbox layout: stage holds three new files; dest has old f1/f2 and no f3.
function fresh(){
  const box=fs.mkdtempSync(path.join(dir,'box-'));
  const stage=path.join(box,'stage'),dest=path.join(box,'dest');
  fs.mkdirSync(stage);fs.mkdirSync(dest);
  for(let i=1;i<=3;i++)fs.writeFileSync(path.join(stage,`f${i}`),`new-${i}\n`);
  fs.writeFileSync(path.join(dest,'f1'),'old-1\n');
  fs.writeFileSync(path.join(dest,'f2'),'old-2\n');
  return {box,stage,dest};
}
const driver=path.join(dir,'driver.sh');
fs.writeFileSync(driver,`#!/bin/sh
set -eu
. "$ROOT/tools/publish.sh"
publish_lock "$REPO" || exit 1
publish_begin "$BOX/publish-backup" "$DEST" || { publish_unlock; exit 1; }
publish_file "$STAGE/f1" "$DEST/f1"
publish_file "$STAGE/f2" "$DEST/f2"
publish_file "$STAGE/f3" "$DEST/f3"
publish_commit
`);
function run(box,env){
  const r=spawnSync('sh',[driver],{encoding:'utf8',env:{...process.env,ROOT:root,REPO:repo,BOX:box.box,STAGE:box.stage,DEST:box.dest,XDA_PUBLISH_TEST:'1',...env}});
  fs.writeFileSync(path.join(box.box,'log'),`${r.stdout||''}\n${r.stderr||''}`);
  return r;
}
function assertPreserved(box){
  assert.equal(fs.readFileSync(path.join(box.dest,'f1'),'utf8'),'old-1\n','f1 changed');
  assert.equal(fs.readFileSync(path.join(box.dest,'f2'),'utf8'),'old-2\n','f2 changed');
  assert.equal(fs.existsSync(path.join(box.dest,'f3')),false,'f3 leaked');
}
function assertPublished(box){
  for(let i=1;i<=3;i++)assert.equal(fs.readFileSync(path.join(box.dest,`f${i}`),'utf8'),`new-${i}\n`,`f${i} not published`);
  assert.match(fs.readFileSync(path.join(box.box,'publish-backup/journal'),'utf8'),/committed/);
}
let n=0;
// 1. normal publish commits all files and releases the lock
{const b=fresh();const r=run(b,{});assert.equal(r.status,0,`normal: ${r.stderr}`);assertPublished(b);assert.equal(fs.existsSync(path.join(repo,'.tmp/publish.lock')),false,'lock not released');n++;}
// 2. copy failure at each point rolls the whole unit back
for(const at of [1,2,3]){
  const b=fresh();const r=run(b,{XDA_PUBLISH_FAIL_COPY_AT:String(at)});
  assert.notEqual(r.status,0,`copy@${at}: unexpected success`);
  assert.match(r.stderr,new RegExp(`copy failed.*f${at}`),`copy@${at}: missing diagnostic`);
  assertPreserved(b);assert.equal(fs.existsSync(path.join(repo,'.tmp/publish.lock')),false,`copy@${at}: lock leaked`);
  n++;
}
// 3. backup failure before any replacement preserves everything
{const b=fresh();const r=run(b,{XDA_PUBLISH_FAIL_BACKUP:'1'});assert.notEqual(r.status,0,'backup: unexpected success');assert.match(r.stderr,/backup failed/);assertPreserved(b);n++;}
// 4. restore failure keeps the journal and reports it
{const b=fresh();const r=run(b,{XDA_PUBLISH_FAIL_COPY_AT:'3',XDA_PUBLISH_FAIL_RESTORE:'2'});
 assert.notEqual(r.status,0,'restore: unexpected success');
 assert.match(r.stderr,/RESTORE FAILED/,'restore failure not reported');
 const j=fs.readFileSync(path.join(b.box,'publish-backup/journal'),'utf8');
 assert(!/committed/.test(j),'restore-failure journal claims committed');n++;}
// 5. live lock holder blocks a second publish; a dead-pid stale lock is
// refused; a lock of unknown origin (no pid file) is refused, never removed.
{const b=fresh();
 const lock=path.join(repo,'.tmp/publish.lock');fs.mkdirSync(lock);fs.writeFileSync(path.join(lock,'pid'),String(process.pid));
 const r=run(b,{});assert.notEqual(r.status,0,'live lock not honored');
 assert.match(r.stderr,/lock held/);assertPreserved(b);
 fs.writeFileSync(path.join(lock,'pid'),'99999999'); // numeric dead pid
 const r2=run(b,{});assert.notEqual(r2.status,0,`stale lock accepted: ${r2.stderr}`);assert.match(r2.stderr,/stale lock/);assertPreserved(b);assert(fs.existsSync(lock));fs.rmSync(lock,{recursive:true});n++;
 // Unknown-origin lock: no pid file at all -> refuse, keep the lock on disk.
 const b2=fresh();
 const lock2=path.join(repo,'.tmp/publish.lock');fs.mkdirSync(lock2);
 const r3=run(b2,{});assert.notEqual(r3.status,0,'unknown-origin lock auto-removed');
 assert.match(r3.stderr,/unknown origin/);
 assert(fs.existsSync(lock2),'unknown-origin lock deleted');
 assertPreserved(b2);n++;
 fs.rmSync(lock2,{recursive:true}); // test artifact only; the component never removes it
}
// 6. destinations outside the allowed prefix are refused and rolled back
{const b=fresh();const outside=path.join(b.box,'outside');fs.mkdirSync(outside);
 const r=spawnSync('sh',['-c',`set -eu; . '${root}/tools/publish.sh'; publish_lock '${repo}'||exit 1; publish_begin '${b.box}/pb2' '${b.dest}'||{ publish_unlock; exit 1; }; publish_file '${b.stage}/f1' '${b.dest}/f1'; publish_file '${b.stage}/f1' '${outside}/evil'; publish_commit`],{encoding:'utf8',env:{...process.env,XDA_PUBLISH_TEST:'1'}});
 assert.notEqual(r.status,0,'prefix escape accepted');assert.match(r.stderr,/outside/);
 assert.equal(fs.existsSync(outside+'/evil'),false,'escape file created');assertPreserved(b);n++;}
// Retire a reviewed predecessor artifact in the same journal as its replacement.
for (const fail of [true,false]) {
  const b = fresh();
  const r=spawnSync('sh',['-c',
    'set -eu; . "$1"; publish_lock "$2"; publish_begin "$3" "$4"; publish_remove "$4/f1"; publish_file "$5/f3" "$4/f3"; publish_commit',
    'retirement', path.join(root,'tools/publish.sh'),repo,path.join(b.box,'retirement'),b.dest,b.stage],
    {encoding:'utf8',env:{...process.env,XDA_PUBLISH_TEST:'1',XDA_PUBLISH_FAIL_COPY_AT:fail?'1':'0'}});
  assert.equal(fs.existsSync(path.join(repo,'.tmp/publish.lock')),false);
  if (fail) {
    assert.notEqual(r.status,0);
    assert.match(r.stderr,/copy failed.*f3/);
    assertPreserved(b);
  } else {
    assert.equal(r.status,0,r.stderr);
    assert(!fs.existsSync(path.join(b.dest,'f1')));
    assert.equal(fs.readFileSync(path.join(b.dest,'f2'),'utf8'),'old-2\n');
    assert.equal(fs.readFileSync(path.join(b.dest,'f3'),'utf8'),'new-3\n');
  }
  n++;
}
if (process.argv.includes('--component-only')) {
  console.log('publication failure injection: '+n+'/'+n+' component scenarios OK');
  process.exit(0);
}
// 7. script-level mid-copy failure: the real gen_exec.sh installs decode.xs then
//    native.xs; failing the second copy must roll the unit back to the old pair.
for(const arch of process.argv.includes('--combined-only')?[]:['riscv','arm']){
  const dest=path.join(root,`xs/xda/gen/${arch}`);
  const snap={};for(const f of ['decode.xs','native.xs','coverage.json'])snap[f]=fs.readFileSync(path.join(dest,f));
  const guard=()=>{let changed=false;for(const f in snap){if(!fs.readFileSync(path.join(dest,f)).equals(snap[f])){fs.writeFileSync(path.join(dest,f),snap[f]);changed=true;}}return changed;};
  const env={...process.env,XDA_PUBLISH_TEST:'1',XDA_PUBLISH_FAIL_COPY_AT:'2'};
  const r=spawnSync('sh',[path.join(root,'tools/gen_exec.sh'),arch,'--install'],{encoding:'utf8',env,cwd:root,timeout:300000});
  fs.writeFileSync(path.join(dir,`script-${arch}-midcopy.log`),`${r.stdout||''}\n${r.stderr||''}`);
  const polluted=guard();
  assert(!polluted,'mid-copy failure changed published modules (restored from snapshot)');
  assert(!r.error,'mid-copy: infrastructure error');
  assert.notEqual(r.status,0,'mid-copy failure was accepted as success');
  assert.match(r.stderr,/copy failed.*native\.xs/,'mid-copy: missing diagnostic');
  assert.equal(fs.existsSync(path.join(root,'.tmp/publish.lock')),false,'lock leaked after mid-copy failure');
  // Normal install with the same inputs must reproduce identical modules.
  const ok=spawnSync('sh',[path.join(root,'tools/gen_exec.sh'),arch,'--install'],{encoding:'utf8',env:{...process.env},cwd:root,timeout:300000});
  fs.writeFileSync(path.join(dir,`script-${arch}-install.log`),`${ok.stdout||''}\n${ok.stderr||''}`);
  const bad=guard();
  assert(!bad,'deterministic reinstall changed modules (restored from snapshot)');
  assert.equal(ok.status,0,`normal install failed: ${ok.stderr}`);
  n++;
}
// Fail the last file in a feature-model update after publishing its other targets.
{
  const relative=['aarch64','x86','riscv','arm'].map(arch=>`xs/xda/gen/${arch}/features.xs`);
  for(const arch of ['x86','riscv','arm'])for(const file of ['decode.xs','native.xs','coverage.json'])relative.push(`xs/xda/gen/${arch}/${file}`);
  const before=relative.map(file=>fs.readFileSync(path.join(root,file)));
  const env={...process.env,XDA_PUBLISH_TEST:'1',XDA_PUBLISH_FAIL_COPY_AT:String(relative.length)};
  const r=spawnSync('sh',[path.join(root,'tools/gen_features.sh'),'--install'],{encoding:'utf8',env,cwd:root,timeout:600000});
  fs.writeFileSync(path.join(dir,'script-batch-midcopy.log'),`${r.stdout||''}\n${r.stderr||''}`);
  assert(!r.error,'combined install: infrastructure error');
  assert.notEqual(r.status,0,'combined install accepted a failed copy');
  assert.match(r.stderr,/copy failed.*arm\/coverage\.json/);
  if(process.argv.includes('--combined-only')){
    const x86Stage=r.stdout.match(/^validated execution pack: (.+\/exec-x86)$/m)?.[1];
    assert(x86Stage,'combined update did not stage X86');
    const baseline=relative.indexOf('xs/xda/gen/x86/coverage.json');
    assert(!fs.readFileSync(path.join(x86Stage,'coverage-baseline.json')).equals(before[baseline]),
      'combined migration test requires a changed X86 baseline');
  }
  for(const [i,file]of relative.entries()) assert.deepEqual(fs.readFileSync(path.join(root,file)),before[i],file);
  assert.equal(fs.existsSync(path.join(root,'.tmp/publish.lock')),false,'combined install leaked the publication lock');
  n++;
}
console.log(`publication failure injection: ${n}/${n} scenarios OK`);
