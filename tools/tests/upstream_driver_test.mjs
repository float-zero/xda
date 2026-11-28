// Test the test driver: a synthetic worker hangs in the first case, then later
// cases must still run. This is not an instruction-engine correctness test.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import { fileURLToPath } from 'node:url';
import { spawnSync } from 'node:child_process';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
fs.mkdirSync(path.join(build, 'tests'), { recursive: true });
const stage = fs.mkdtempSync(path.join(build, 'tests/upstream-driver-'));
fs.mkdirSync(path.join(stage, 'upstream-tests'));
for (const name of ['capstone', 'keystone', 'capstone.tar.gz', 'keystone.tar.gz'])
  fs.symlinkSync(path.join(build, 'upstream-tests', name), path.join(stage, 'upstream-tests', name));
const mock = path.join(stage, 'mock-xs.mjs');
fs.writeFileSync(
  mock,
  `#!/usr/bin/env node
let input='';for await(const b of process.stdin)input+=b;
const lines=input.trim().split('\\n');
if(lines[0].split('\\t')[0]==='4400'){
  process.stdout.write('#case\\t4400\\n');setInterval(()=>{},1000);
}else for(const line of lines){
  const [id,address,word,text]=line.split('\\t');
  const value=BigInt('0x'+word).toString();
  process.stdout.write('#case\\t'+id+'\\n'+[id,0,4,value,2,0,value,text,0].join('\\t')+'\\n');
}
`,
  { mode: 0o755 }
);
const result = spawnSync(
  process.execPath,
  [path.join(root, 'tools/tests/upstream_a64.mjs'), '--offline', '--keystone', '--report-only'],
  {
    cwd: root,
    env: { ...process.env, XS_OHOS_BUILD: stage, XS_BIN: mock },
    encoding: 'utf8',
    timeout: 45000,
    maxBuffer: 4 * 1024 * 1024,
  }
);
assert.equal(result.error, undefined);
assert.equal(result.status, 1, 'timeout must fail even report-only');
const location = result.stdout.match(/Full details: (upstream-tests\/[^\r\n]+)/)?.[1];
assert(location, result.stderr);
const summary = JSON.parse(fs.readFileSync(path.join(stage, location, 'summary.json'), 'utf8'));
assert.equal(summary.selected, 3);
assert.equal(summary.groups.keystone.runtime_timeout, 1);
assert.equal(summary.groups.keystone.asm_bytes_equal, 2, 'later vectors must run');
const findings = JSON.parse(fs.readFileSync(path.join(stage, location, 'findings.json'), 'utf8'));
assert.equal(findings.length, 1);
assert.equal(findings[0].id, 4400);
console.log('upstream driver timeout/resume/failure status: OK (synthetic worker)');
