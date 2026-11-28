// Corruption must fail before any generated source is published.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {execPackFixture} from './exec_pack_fixture.mjs';
const root=process.env.XDA_SOURCE_ROOT
 ?path.resolve(process.env.XDA_SOURCE_ROOT)
 :path.resolve(import.meta.dirname,'../..');
const xs=process.env.XS_BIN||path.join(os.homedir(),'projs/xs/target-xda/release/xs');
assert(process.argv[2],'pass an execution target.pack');
const original=fs.readFileSync(process.argv[2]);
const arch=original.readUInt32LE(16);
const target={2:'x86',3:'arm',4:'riscv'}[arch];
assert(target);
function run(input,timeout=30000){return spawnSync(xs,[path.join(root,'xs/tools/validate_exec.xs')],{input,timeout,maxBuffer:4*1024*1024});}
let good=run(original);assert.equal(good.status,0,good.stderr.toString());assert.equal(good.stdout.toString(),`validated execution pack: ${target}\n`);
const tests=[];
for(const n of [0,7,47,original.length-1])tests.push([`truncate-${n}`,original.subarray(0,n)]);
for(const [name,offset,value]of [['magic',0,0],['old-major',8,1],['future-major',8,3],['old-minor',12,0],['future-minor',12,2],['arch',16,99],['llvm',20,0],['abi',24,7],['capability',28,0],['empty-count',32,0],['huge-count',32,65537],['length',36,0],['hash',40,0]]){let b=Buffer.from(original);b.writeUInt32LE(value,offset);tests.push([name,b]);}
let b=Buffer.from(original);b[b.length-1]^=1;tests.push(['payload-bitflip',b]);tests.push(['trailing-byte',Buffer.concat([original,Buffer.from([0])])]);
function repaired(b){b.writeUInt32LE(b.length-48,36);let h=2166136261;for(const x of b.subarray(48))h=Math.imul(h^x,16777619)>>>0;b.writeUInt32LE(h,40);return b;}
// Canonical and overflow checking even when the adversary repairs the checksum.
let end=48;while(original[end++]&128){};
const count=original.subarray(48,end);b=Buffer.concat([original.subarray(0,48),count.subarray(0,-1),Buffer.from([count.at(-1)|128,0]),original.subarray(end)]);tests.push(['noncanonical-varint',repaired(b)]);
b=Buffer.concat([original.subarray(0,48),Buffer.alloc(10,255),original.subarray(end)]);tests.push(['overflow-varint',repaired(b)]);
function encodeVar(value){
 const bytes=[];let v=BigInt(value);do{const byte=Number(v&127n);v>>=7n;bytes.push(byte|(v?128:0));}while(v);
 return Buffer.from(bytes);
}
function replaceVar(field,value){
 return repaired(Buffer.concat([original.subarray(0,field.start),encodeVar(value),original.subarray(field.end)]));
}
const fixture=execPackFixture(original);
const {atomCount,atoms,digest,predicateCount,nodes,nodesEnd,rows}=fixture;
tests.push(['atom-count-mismatch',replaceVar(atomCount,atomCount.value+1)]);
b=Buffer.from(original);b[digest]^=1;tests.push(['feature-model-signature',repaired(b)]);
b=Buffer.from(original);b[atoms[0].start]=atoms[0].value[0]==='A'?66:65;tests.push(['feature-record-identity',repaired(b)]);
tests.push(['empty-predicate-table',replaceVar(predicateCount,0)]);
tests.push(['huge-predicate-table',replaceVar(predicateCount,65537)]);
tests.push(['unknown-predicate-kind',replaceVar(nodes[0].tag,5)]);
tests.push(['non-always-node-zero',replaceVar(nodes[0].tag,1)]);
const atomNode=nodes.find(node=>node.tag.value===1);
assert(atomNode);
tests.push(['predicate-unknown-atom',replaceVar(atomNode.operands[0],0)]);
tests.push(['predicate-atom-out-of-range',replaceVar(atomNode.operands[0],atomCount.value+1)]);
function appendPredicates(count, bytes){
 return repaired(Buffer.concat([
  original.subarray(0,predicateCount.start),encodeVar(predicateCount.value+count),
  original.subarray(predicateCount.end,nodesEnd),bytes,original.subarray(nodesEnd),
 ]));
}
function appendPredicate(...fields){return appendPredicates(1,Buffer.concat(fields.map(encodeVar)));}
const never=run(appendPredicate(2,0));
assert.equal(never.status,0,never.stderr.toString());
tests.push(['duplicate-always-node',appendPredicate(0)]);
tests.push(['predicate-not-cycle',appendPredicate(2,predicateCount.value)]);
tests.push(['predicate-repeat-child',appendPredicate(3,2,0,0)]);
tests.push(['predicate-forward-child',appendPredicate(4,2,0,predicateCount.value)]);
tests.push(['predicate-unordered-child',appendPredicate(4,2,1,0)]);
tests.push(['predicate-small-arity',appendPredicate(3,1,0)]);
tests.push(['predicate-large-arity',appendPredicate(4,65,...Array(65).fill(0))]);
const depth = Buffer.concat(Array.from({length:65},(_,i)=>Buffer.concat([encodeVar(2),encodeVar(i===0?0:predicateCount.value+i-1)])));
tests.push(['predicate-depth',appendPredicates(65,depth),108]);
let referenceBudgetCase;
if(arch===2){
 const seed=Math.max(0,64-predicateCount.value);
 const newNodes=Buffer.concat(Array.from({length:seed},()=>Buffer.from([2,0])));
 const terms=Buffer.from([3,64,...Array.from({length:64},(_,i)=>i)]);
 const refs=Buffer.alloc(terms.length*16385);refs.fill(terms);
 referenceBudgetCase=['predicate-reference-budget',appendPredicates(seed+16385,Buffer.concat([newNodes,refs])),107];
}
// Typed syntax and operand tests repair the checksum so failures reach the reader.
let operandReference;
let armThumb16=false, armThumb32=false;
let x86WordFamily=false;
const armModified=new Set();
const armBranches=new Set();
const armMemory=new Set();
const armShift=new Set();
for(const [row,{fields,commands,operands}] of rows.entries()){
 if(row===0){
  tests.push(['row-predicate-out-of-range',replaceVar(fields[2],predicateCount.value)]);
  tests.push(['unknown-opcode-map',replaceVar(fields[8],4)]);
  tests.push(['unknown-prefix',replaceVar(fields[9],6)]);
  if(arch===3) {
   tests.push(['arm-mixed-modes',replaceVar(fields[1],3)]);
   tests.push(['arm-x86-prefix',replaceVar(fields[9],1)]);
  }
 }
 if(arch===2&&fields[9].value===5&&!x86WordFamily){
  tests.push(['x86-66-family-invalid-mode',replaceVar(fields[1],1),109]);
  tests.push(['x86-66-family-requires-rex-w',replaceVar(fields[10],0),109]);
  tests.push(['x86-66-family-fixed-operand-size',replaceVar(fields[11],1),109]);
  const widthFields=operands.flatMap(({fields:op})=>op[1].value===64?[op[1]]:[]);
  assert(widthFields.length>0);
  const b=Buffer.from(original);
  for(const field of widthFields)b[field.start]=32;
  tests.push(['x86-66-family-requires-wide-operand',repaired(b),110]);
  const nonGpr=Buffer.from(original);
  for(const {fields:op} of operands)if(op[5].value===1)nonGpr[op[6].start]=8;
  tests.push(['x86-66-family-requires-gpr',repaired(nonGpr),110]);
  x86WordFamily=true;
 }
 if(arch===3&&fields[1].value===2){
  if(fields[3].value===2&&!armThumb16){
   tests.push(['arm-a32-short-row',replaceVar(fields[1],1)]);armThumb16=true;
  }
  if(fields[3].value===4&&!armThumb32){
   tests.push(['arm-thumb-wide-feature',replaceVar(fields[2],0)]);armThumb32=true;
  }
 }
 for(const [i,{tag,arg}] of commands.entries()){
  if(row===0&&i===0){const corrupt=Buffer.from(original);corrupt[tag.start]=2;tests.push(['unknown-syntax-tag',repaired(corrupt)]);}
  if(tag.value===1&&!operandReference)operandReference=arg;
 }
 for(const [i,{fields:op,bindings}] of operands.entries()){
  const source=op[0].value;
  if(arch===3){
   if(row===0&&i===0) {
    tests.push(['arm-x86-source',replaceVar(op[0],1)]);
    tests.push(['arm-rv-source',replaceVar(op[0],6)]);
    tests.push(['arm-invalid-register-bank',replaceVar(op[6],6)]);
    assert(bindings.length>0);
    tests.push(['arm-instruction-bit-outside-row',replaceVar(bindings[0][0],32)]);
   }
   if((source===13||source===14)&&!armModified.has(source)){
    const other=source===13?14:13;
    tests.push([`arm-modified-${source}-mode`,replaceVar(op[0],other)]);
    tests.push([`arm-modified-${source}-width`,replaceVar(op[1],12)]);
    tests.push([`arm-modified-${source}-bit-width`,replaceVar(bindings[0][1],12)]);
    tests.push([`arm-modified-${source}-incomplete-coverage`,replaceVar(bindings[0][1],bindings[1][1].value)]);
    armModified.add(source);
   }
   if(source>=15&&source<=18&&!armBranches.has(source)){
    tests.push([`arm-branch-${source}-mode`,replaceVar(fields[1],fields[1].value===1?2:1)]);
    tests.push([`arm-branch-${source}-sign`,replaceVar(op[2],1-op[2].value)]);
    tests.push([`arm-branch-${source}-scale`,replaceVar(op[3],0)]);
    tests.push([`arm-branch-${source}-binding`,replaceVar(bindings[0][1],source===18?0:bindings[1][1].value)]);
    armBranches.add(source);
   }
   if(source>=19&&source<=22&&!armMemory.has(source)){
    tests.push([`arm-memory-${source}-mode`,replaceVar(fields[1],fields[1].value===1?2:1)]);
    tests.push([`arm-memory-${source}-kind`,replaceVar(op[5],2)]);
    tests.push([`arm-memory-${source}-allowed`,replaceVar(op[8],0)]);
    tests.push([`arm-memory-${source}-scale`,replaceVar(op[3],source===21?3:1)]);
    tests.push([`arm-memory-${source}-binding`,replaceVar(bindings[0][1],source===20?12:bindings[1][1].value)]);
    armMemory.add(source);
   }
   if(source>=23&&source<=25&&!armShift.has(source)){
    tests.push([`arm-shift-${source}-mode`,replaceVar(op[0],source===25?23:25),112]);
    tests.push([`arm-shift-${source}-kind`,replaceVar(op[5],1),111]);
    tests.push([`arm-shift-${source}-width`,replaceVar(op[1],11),111]);
    tests.push([`arm-shift-${source}-register-mask`,replaceVar(op[8],65536),111]);
    tests.push([`arm-shift-${source}-binding`,replaceVar(bindings[0][1],4),113]);
    armShift.add(source);
   }
  }
 }
}
if(arch===3){assert(armThumb16&&armThumb32);assert.equal(armModified.size,2);assert.equal(armBranches.size,4);assert.equal(armMemory.size,4);assert.equal(armShift.size,3);}
if(arch===2)assert(x86WordFamily);
assert(operandReference);b=Buffer.from(original);b[operandReference.start]=127;tests.push(['out-of-range-syntax-operand',repaired(b)]);
if(referenceBudgetCase)tests.push(referenceBudgetCase);
for(const [name,input,code]of tests){
 const r=run(input,code===107?180000:30000);
 assert(!r.error,`${name}: ${r.error}`);
 assert.notEqual(r.status,0,`${name}: accepted corruption`);
 assert.equal(r.stdout.length,0,`${name}: emitted partial XS source`);
 if(code!==undefined)assert.match(r.stderr.toString(),new RegExp(`assertion failed with code ${code}\\b`),name);
}
console.log(`execution pack: valid roundtrip + ${tests.length} corruption cases OK`);
