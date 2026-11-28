// ARMv7 independent assembler oracle: A32 and mixed-width Thumb share the public API.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {spawnSync} from 'node:child_process';
import {oracleToolchain} from './oracle_toolchain.mjs';
const root=path.resolve(import.meta.dirname,'../..');
const build=process.env.XS_OHOS_BUILD||path.join(os.homedir(),'projs/xda');
const xs=process.env.XS_BIN||path.join(os.homedir(),'projs/xs/target-xda/release/xs');
const dir=fs.mkdtempSync(path.join(build,'tests/arm-oracle-'));
function run(exe,args,extra={}){const r=spawnSync(exe,args,{encoding:'utf8',timeout:1200000,maxBuffer:64*1024*1024,...extra});assert(!r.error&&r.status===0,`${exe}: ${r.error||r.stderr}`);return r.stdout;}
const oracle=oracleToolchain(run);
function generatedHashes(){
 return Object.fromEntries(['decode.xs','native.xs','features.xs'].map(file=>[
  file,createHash('sha256').update(fs.readFileSync(path.join(root,'xs/xda/gen/arm',file))).digest('hex'),
 ]));
}
const generated=generatedHashes();
const cases=[];
for(const bits of [32,16]) {
 const forms=[];
 if(bits===32){
  for(const op of ['add','adc','sub','sbc','rsb','and','orr','eor','bic'])for(const cond of ['', 'eq','ne','hs','lo','mi','pl','vs','vc','hi','ls','ge','lt','gt','le'])for(const s of ['','s'])forms.push(`${op}${s}${cond} r0, r1, r2`);
  for(const op of ['mov','mvn'])for(const s of ['','s'])forms.push(`${op}${s} r0, r2`);
  for(const op of ['cmp','cmn','tst','teq'])forms.push(`${op} r1, r2`);
  for(const op of ['clz','rev','rev16','revsh','rbit'])forms.push(`${op} r0, r2`);
  forms.push('adds r0, r1, #255','adds r0, r1, #1, #2','add r0, r1, #4, #2',
   'add r0, r1, #4, #4','mov r0, #-2147483648','add r0, r1, #2147483648',
   'movw r0, #65535','movt r0, #65535');
  forms.push({
   asm:'movw r15, #65535',
   softFail:'LLVM 17.0.6 DecodeArmMOVTWInstruction propagates DecodeGPRnopcRegisterClass SoftFail for R15',
  });
  forms.push('mov r13, r14','mov r0, r15','bx r14','adds r8, r12, r1');
  forms.push('ldr r0, [r1]','ldr r0, [r1, #0]','ldr r8, [r9, #-4095]','ldr r0, [r1, #-0]',
   'ldrbne r5, [sp, #48]','str r8, [sp, #4095]','strb r0, [r1, #24]');
 } else {
  forms.push('adds r0, r1, r2','subs r0, r1, r2','adds r0, r1, #7','subs r0, r1, #7','movs r0, #255','cmp r0, #255');
  for(const op of ['ands','eors','orrs','bics','adcs','sbcs'])forms.push(`${op} r0, r2`);
  for(const op of ['rev','rev16','revsh'])forms.push(`${op} r0, r2`);
  for(const op of ['add','adc','sub','sbc','and','orr','eor','bic'])for(const s of ['','s'])forms.push(`${op}${s}.w r0, r1, r2`);
  forms.push('add.w r0, r1, #255','add.w r0, r1, #4278255360','add.w r0, r1, #2147483648',
   'addw r0, r1, #4095','movw r0, #65535','movt r0, #65535');
  forms.push('cmn r12, #0x80000000','tst r0, #0x80000000','mov r8, r14','mov r8, r15','bx r14');
  forms.push('ldr r0, [r1]','ldr r0, [r1, #124]','str r2, [r3, #124]',
   'ldrb r1, [r2, #31]','strb r1, [r2, #31]','ldrh r1, [r2, #62]','strh r1, [r2, #62]',
   'ldr r5, [r13, #1020]','str r6, [sp, #1020]','ldr.w r8, [r9, #4095]','ldr.w r15, [r1, #4]',
   'str.w r8, [sp, #4095]','ldrb.w r9, [r10, #4095]','ldrh.w r8, [sp, #4094]');
 }
 const branches=bits===32
   ? ['b #12','beq #-12','bl #-20','blge #16','blx #14']
   : ['b.n .LbranchesEnd','b.w .LbranchesEnd','beq.n .LbranchesEnd',
      'beq.w .LbranchesStart','cbz r0, .LbranchesEnd','cbnz r1, .LbranchesEnd',
      'bl .LbranchesStart','blx #12'];
 const source=path.join(dir,`arm-${bits}.s`),object=source+'.o';
 fs.writeFileSync(source,'.syntax unified\n.arch armv7-a\n.text\n'+(bits===32?'.arm\n':'.thumb\n')
  +forms.map(form=>typeof form==='string'?form:form.asm).join('\n')
  +'\n.LbranchesStart:\n'+branches.join('\n')+'\n.LbranchesEnd:\n');
 oracle.assemble(source,object,{triple:'armv7-none-eabi'});
 const dump=oracle.disassemble(object,{options:['-r','--print-imm-hex=false']});fs.writeFileSync(source+'.dump',dump);
 assert(!/\bR_ARM_/.test(dump),'ARM oracle cases must have no unresolved relocations');
 const rows=[...dump.matchAll(/^\s*([0-9a-f]+):[ \t]+((?:[0-9a-f]{2}(?: [0-9a-f]{2})*)|[0-9a-f]{4}(?: [0-9a-f]{4})?|[0-9a-f]{8})[ \t]+([^\n]+)$/gm)];
 assert.equal(rows.length,forms.length+branches.length,dump);
 rows.forEach((m,i)=>{
  const address=Number.parseInt(m[1],16);
  const hex=m[2].split(' ').flatMap(word=>word.match(/../g).reverse()).join('');
  const expectedText=m[3].trim().replace(/\s+<[^>]*>/,'').replace(/\s+@.*$/,'').replace(/\t+/g,' ');
  const branch=i>=forms.length;
  const form=branch?{asm:expectedText}:typeof forms[i]==='string'?{asm:forms[i]}:forms[i];
  cases.push({arch:'arm',bits,profile:'armv7-a',features:'',address,...form,
   oracleAsm:branch?branches[i-forms.length]:form.asm,expectedText,hex});
 });
}
const input=cases.map(c=>`arm\t${c.bits}\t${c.features}\t${c.address}\t${c.hex}\t${c.asm}\n`).join('');fs.writeFileSync(path.join(dir,'input.tsv'),input);
const output=run(xs,[path.join(root,'xs/tests/extensions_batch.xs')],{input});fs.writeFileSync(path.join(dir,'actual.tsv'),output);
assert.deepEqual(generatedHashes(),generated,'published ARM modules changed during oracle evaluation');
const rows=output.trimEnd().split('\n');assert.equal(rows.length,cases.length);
const norm=s=>s.toLowerCase().replace(/\s+/g,'');
const results=cases.map((c,i)=>{
 const [status,length,text,encoded,hex,opcode]=rows[i].split('\t');
 if(c.softFail){
  const softFailPolicyPass=status==='3'&&length==='0'&&text===''&&encoded==='4'&&hex===''&&opcode==='0';
  return {...c,opcode:+opcode,status,length,text,encoded,actualHex:hex,softFailPolicyPass,pass:softFailPolicyPass};
 }
 const decodePass=status==='0'&&+length===c.hex.length/2&&+opcode>0;
 const printPass=decodePass&&norm(text)===norm(c.expectedText);
 const assemblePass=encoded==='0'&&hex===c.hex;
 return {...c,opcode:+opcode,status,length,text,encoded,actualHex:hex,decodePass,printPass,assemblePass,pass:printPass&&assemblePass};
});
fs.writeFileSync(path.join(dir,'results.json'),JSON.stringify(results,null,2)+'\n');
const verifiedOpcodes=Object.fromEntries([32,16].map(bits=>[
 bits,[...new Set(results.filter(row=>row.bits===bits&&row.pass&&row.decodePass).map(row=>row.opcode))].sort((a,b)=>a-b),
]));
fs.writeFileSync(path.join(dir,'verified-opcodes.json'),JSON.stringify({generated,verifiedOpcodes},null,2)+'\n');
const summary={
 assembler:oracle.assemblerVersion,
 disassembler:oracle.disassemblerVersion,
 total:results.length,
 decoded:results.filter(row=>row.decodePass).length,
 printed:results.filter(row=>row.printPass).length,
 assembled:results.filter(row=>row.assemblePass).length,
 rejectedSoftFail:results.filter(row=>row.softFailPolicyPass).length,
 passed:results.filter(row=>row.pass).length,
 a32Opcodes:verifiedOpcodes[32].length,
 thumbOpcodes:verifiedOpcodes[16].length,
};
console.log(summary);
for(const r of results.filter(row=>!row.pass).slice(0,40))console.log(r);
console.log('Report: '+dir);
assert.equal(summary.passed,summary.total);
