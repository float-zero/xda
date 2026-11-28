// Independent assembler bytes exercise generated decode and encode paths.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {oracleToolchain} from './oracle_toolchain.mjs';
const root=path.resolve(import.meta.dirname,'../..');
const build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
assert(!path.resolve(build).startsWith(root+path.sep)&&path.resolve(build)!==root);
const xs=process.env.XS_BIN||path.join(os.homedir(),'projs/xs/target-xda/release/xs');
const dir=fs.mkdtempSync(path.join(build,'tests/extensions-'));
function run(exe,args,extra={}) {const r=spawnSync(exe,args,{encoding:'utf8',maxBuffer:16*1024*1024,timeout:Number(process.env.XDA_ORACLE_TIMEOUT_MS || 600000),...extra});assert(!r.error&&r.status===0,`${path.basename(exe)}: ${r.error||r.stderr}`);return r.stdout;}
const oracle=oracleToolchain(run);
const cases=[];
for(const bits of [32,64]) for(const arch of ['x86','riscv']) {
 const asm=[];
 if(arch==='riscv') {
  for(const op of ['mul','mulh','mulhsu','mulhu','div','divu','rem','remu',...(bits===64?['mulw','divw','divuw','remw','remuw']:[])]) asm.push(`${op} x5, x6, x7`);
  for(const width of ['w',...(bits===64?['d']:[])]) for(const suffix of ['','.aq','.rl','.aqrl']) {
   asm.push(`lr.${width}${suffix} x5, (x6)`);
   for(const op of ['sc','amoswap','amoadd','amoxor','amoand','amoor','amomin','amomax','amominu','amomaxu']) asm.push(`${op}.${width}${suffix} x5, x7, (x6)`);
  }
  for(const width of ['s','d']) {
   for(const op of ['fadd','fsub','fmul','fdiv']) for(const rm of ['rne','rtz','rdn','rup','rmm','dyn']) asm.push(`${op}.${width} f1, f2, f3, ${rm}`);
   for(const op of ['fsgnj','fsgnjn','fsgnjx','fmin','fmax']) asm.push(`${op}.${width} f1, f2, f3`);
   for(const op of ['feq','flt','fle']) asm.push(`${op}.${width} x5, f2, f3`);
  }
  asm.push('c.addi x9, 1','c.li x9, -1','c.lui x9, 1','c.add x9, x10','c.mv x9, x10','c.lw x9, 4(x10)','c.sw x9, 4(x10)','c.addi16sp sp, 16','c.addi4spn x9, sp, 16');
 } else {
  for(const cc of ['o','no','b','ae','e','ne','be','a','s','ns','p','np','l','ge','le','g']) asm.push(`cmov${cc} eax, ecx`);
  for(const op of ['add','sub','mul','div','min','max'])for(const suffix of ['ps','pd','ss','sd'])asm.push(`${op}${suffix} xmm1, xmm2`);
  for(const op of ['add','sub','mul','div','min','max']) for(const [suffix,width] of [['ss','dword'],['sd','qword']]) asm.push(`${op}${suffix} xmm1, ${width} ptr [eax + 16]`);
  for(const op of ['movaps','movups','movapd','movupd'])asm.push(`${op} xmm1, xmmword ptr [eax + 16]`);
 }
 const source=path.join(dir,`${arch}-${bits}.s`),object=source+'.o';
 fs.writeFileSync(source,(arch==='x86'?'.intel_syntax noprefix\n':'.option norelax\n')+'.text\n'+asm.join('\n')+'\n');
 const triple=arch==='x86'?(bits===64?'x86_64':'i386')+'-unknown-linux-gnu':`riscv${bits}-unknown-elf`;
 const attributes=arch==='riscv'?['+m','+a','+f','+d','+c']:['+cmov','+sse2'];
 const march=arch==='riscv'?`rv${bits}imafdc`:undefined;
 oracle.assemble(source,object,{triple,march,attributes});
 const dump=oracle.disassemble(object,{options:arch==='x86'?['--x86-asm-syntax=intel']:[],attributes});fs.writeFileSync(source+'.dump',dump);
 const rows=[...dump.matchAll(/^\s*[0-9a-f]+:\s+((?:[0-9a-f]{2} )*[0-9a-f]{2})\s+[^\n]+$/gm)];assert.equal(rows.length,asm.length);
 rows.forEach((m,i)=>cases.push({arch,bits,features:arch==='x86'?'cmov,sse,sse2':'m,a,f,d,c',asm:asm[i],hex:m[1].replaceAll(' ','')}));
}
const input=cases.map(c=>`${c.arch}\t${c.bits}\t${c.features}\t0\t${c.hex}\t${c.asm}\n`).join('');fs.writeFileSync(path.join(dir,'input.tsv'),input);
const output=run(xs,[path.join(root,'xs/tests/extensions_batch.xs')],{input});fs.writeFileSync(path.join(dir,'actual.tsv'),output);
const rows=output.trimEnd().split('\n');assert.equal(rows.length,cases.length);
const norm=s=>s.toLowerCase().replace(/\bsp\b/g,'x2').replace(/\s+/g,'');
const results=cases.map((c,i)=>{const [status,length,text,encoded,hex]=rows[i].split('\t');return {...c,status,length,text,encoded,actualHex:hex,pass:status==='0'&&+length===c.hex.length/2&&norm(text)===norm(c.asm)&&encoded==='0'&&hex===c.hex};});
const summary={oracle:oracle.assemblerVersion,disassembler:oracle.disassemblerVersion,total:results.length,passed:results.filter(c=>c.pass).length};
fs.writeFileSync(path.join(dir,'results.json'),JSON.stringify(results,null,2)+'\n');console.log(summary);
for(const r of results.filter(c=>!c.pass).slice(0,30))console.log(r);
console.log('Report: '+path.relative(build,dir));assert.equal(summary.passed,summary.total);
