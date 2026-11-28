// Compiler regressions for nominal method ownership; no external XS patches.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
const build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
const xs=process.env.XS_BIN||path.join(os.homedir(),'projs/xs/target-xda/release/xs');
const dir=fs.mkdtempSync(path.join(build,'tests/compiler-methods-'));
for(const [name,variant,value] of [['a','A',10],['b','B',20]]) {
  fs.writeFileSync(path.join(dir,name+'.xs'),`@repr(USize) enum Op { ${variant} = 1 };
impl Op { func tag(self):USize { ${value}u } };
class Box { value:USize };
impl Box { func read(self):USize { self.value + ${value}u } };
export { Op, Box };
`);
}
fs.writeFileSync(path.join(dir,'main.xs'),`import a from "./a";
import b from "./b";
class First { value:USize };
class Second { value:USize };
impl First { func read(self):USize { self.value + 1u } };
impl Second { func read(self):USize { self.value + 2u } };
func main():USize {
    assert(a.Op.A.tag() == 10u and b.Op.B.tag() == 20u, 1);
    let x = a.Box { value = 3u }; let y = b.Box { value = 3u };
    assert(x.read() == 13u and y.read() == 23u, 2);
    let first = First { value = 10u }; let second = Second { value = 10u };
    assert(first.read() == 11u and second.read() == 12u, 3);
    0u
};
`);
const r=spawnSync(xs,[path.join(dir,'main.xs')],{encoding:'utf8',timeout:120000});
assert(!r.error,String(r.error));assert.equal(r.status,0,r.stderr);
console.log('compiler method ownership: cross-module enums/classes and same-layout classes passed');
