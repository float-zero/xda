// Verify that changing LLVM parser helper input changes the generated lowering.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const [tool, llvm, reference] = process.argv.slice(2);
assert(
  reference,
  'Usage: riscv_object_source_generation.mjs <tblgen> <llvm source> <reference fixed_pseudo.xs>'
);
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
fs.mkdirSync(path.join(build, 'generated'), { recursive: true });
const temporary = fs.mkdtempSync(path.join(build, 'generated/riscv-object-source-test-'));
const target = path.join(temporary, 'RISCV');
fs.cpSync(path.join(llvm, 'lib/Target/RISCV'), target, { recursive: true });
const parser = path.join(target, 'AsmParser/RISCVAsmParser.cpp');
const encoder = path.join(target, 'MCTargetDesc/RISCVMCCodeEmitter.cpp');
const elf = path.join(target, 'MCTargetDesc/RISCVELFObjectWriter.cpp');
const original = fs.readFileSync(parser, 'utf8');
const originalEncoder = fs.readFileSync(encoder, 'utf8');
const originalELF = fs.readFileSync(elf, 'utf8');

function generate(name) {
  const output = path.join(temporary, name + '.xs');
  const process = spawnSync(
    tool,
    [
      '-gen-xda-riscv-numeric-pseudos',
      '-I',
      path.join(llvm, 'include'),
      '-I',
      target,
      path.join(target, 'RISCV.td'),
      '-o',
      output,
    ],
    { encoding: 'utf8' }
  );
  assert.ifError(process.error);
  return { process, output };
}

for (const name of ['baseline', 'repeat']) {
  const { process, output } = generate(name);
  assert.equal(process.status, 0, process.stderr);
  assert.deepEqual(fs.readFileSync(output), fs.readFileSync(reference), name);
}

function replaceOnce(text, fragment, replacement) {
  assert.equal(text.split(fragment).length, 2, fragment);
  return text.replace(fragment, replacement);
}
const local = 'emitAuipcInstPair(DestReg, DestReg, Symbol, RISCVMCExpr::VK_RISCV_PCREL_HI,';
const mutatedHigh = replaceOnce(
  original,
  local,
  'emitAuipcInstPair(DestReg, DestReg, Symbol, RISCVMCExpr::VK_RISCV_GOT_HI,'
);
fs.writeFileSync(parser, mutatedHigh);
const changed = generate('changed-high-fixup');
assert.equal(changed.process.status, 0, changed.process.stderr);
const baseline = fs.readFileSync(reference, 'utf8');
const variant = fs.readFileSync(changed.output, 'utf8');
const before = baseline.split('\n');
const after = variant.split('\n');
assert.equal(before.length, after.length);
const differences = before.flatMap((line, i) => (line === after[i] ? [] : [[line, after[i]]]));
// Both non-PIC LA and LLA reach the changed upstream helper through its switch.
assert.equal(differences.length, 2);
for (const [oldLine, newLine] of differences) {
  assert.match(oldLine, /rvobj\.address_pair\(.*R_RISCV_PCREL_HI20/);
  assert.equal(newLine, oldLine.replace('R_RISCV_PCREL_HI20', 'R_RISCV_GOT_HI20'));
}

const sourceRule = 'emitLoadStoreSymbol(Inst, RISCV::LB, IDLoc, Out, /*HasTmpReg=*/false);';
fs.writeFileSync(
  parser,
  replaceOnce(original, sourceRule, 'emitLoadStoreSymbol(Inst, RISCV::LBU, IDLoc, Out, /*HasTmpReg=*/false);')
);
const physical = generate('changed-physical-opcode');
assert.equal(physical.process.status, 0, physical.process.stderr);
const physicalLines = fs.readFileSync(physical.output, 'utf8').split('\n');
assert.equal(physicalLines.length, before.length);
const changedPhysical = before.flatMap((line, i) => (line === physicalLines[i] ? [] : [physicalLines[i]]));
assert.equal(changedPhysical.length, 1);
assert.match(changedPhysical[0], /rvobj\.address_pair\(/);
assert(before.includes(changedPhysical[0]), 'the source-selected LBU encoding has an existing lowering');

fs.writeFileSync(
  parser,
  replaceOnce(original, sourceRule, 'emitLoadStoreSymbol(Inst, RISCV::LB, IDLoc, Out, /*HasTmpReg=*/true);')
);
const rejected = generate('invalid-operand-binding');
assert.notEqual(rejected.process.status, 0);
assert.match(rejected.process.stderr, /unsupported upstream helper structure: PseudoLB/);

function rejectMutation(name, source, mutation, diagnostic) {
  fs.writeFileSync(parser, source === parser ? mutation : original);
  fs.writeFileSync(encoder, source === encoder ? mutation : originalEncoder);
  fs.writeFileSync(elf, source === elf ? mutation : originalELF);
  const { process } = generate(name);
  assert.notEqual(process.status, 0, name);
  assert.match(process.stderr, diagnostic);
}

rejectMutation(
  'reassigned-address-destination',
  parser,
  replaceOnce(original, local, 'DestReg = MCOperand::createReg(RISCV::X0);\n  ' + local),
  /unsupported upstream helper structure: emitLoadLocalAddress/
);

rejectMutation(
  'replaced-high-variant',
  parser,
  replaceOnce(
    original,
    'const RISCVMCExpr *SymbolHi = RISCVMCExpr::create(Symbol, VKHi, Ctx);',
    'const RISCVMCExpr *SymbolHi = RISCVMCExpr::create(Symbol, RISCVMCExpr::VK_RISCV_GOT_HI, Ctx);'
  ),
  /unsupported upstream helper structure: emitAuipcInstPair anchor or operand binding/
);

const conditionalJalr = 'TmpInst = MCInstBuilder(RISCV::JALR).addReg(RISCV::X0).addReg(Ra).addImm(0);';
const alternativeJalr = 'TmpInst = MCInstBuilder(RISCV::JALR).addReg(Ra).addReg(Ra).addImm(0);';
const jalrBranches = conditionalJalr + '\n  else\n    // Emit JALR Ra, Ra, 0\n    ' + alternativeJalr;
rejectMutation(
  'swapped-jalr-branches',
  encoder,
  replaceOnce(originalEncoder, jalrBranches, alternativeJalr + '\n  else\n    ' + conditionalJalr),
  /unsupported upstream helper structure: expandFunctionCall instruction or link branch binding/
);

const symbolPair = 'emitAuipcInstPair(DestReg, TmpReg, Symbol, RISCVMCExpr::VK_RISCV_PCREL_HI,';
rejectMutation(
  'reassigned-load-store-scratch',
  parser,
  replaceOnce(original, symbolPair, 'TmpReg = MCOperand::createReg(RISCV::X5);\n  ' + symbolPair),
  /unsupported upstream helper structure: emitLoadStoreSymbol operand binding/
);

const threadFixup = '// Emit the correct tprel_add relocation for the symbol.';
rejectMutation(
  'conditional-thread-fixup',
  encoder,
  replaceOnce(originalEncoder, threadFixup, 'if (STI.hasFeature(RISCV::FeatureRelax))\n  ' + threadFixup),
  /unsupported upstream helper structure: expandAddTPRel relocation or operand encoding/
);

const expandCall = 'expandFunctionCall(MI, CB, Fixups, STI);';
rejectMutation(
  'duplicate-call-expansion',
  encoder,
  replaceOnce(originalEncoder, expandCall, expandCall + '\n    ' + expandCall),
  /unsupported upstream helper structure: encodeInstruction pseudo expansion for Pseudo/
);

const pcRelFixup = 'FixupKind = RISCV::fixup_riscv_pcrel_hi20;';
rejectMutation(
  'overridden-high-fixup',
  encoder,
  replaceOnce(
    originalEncoder,
    pcRelFixup,
    pcRelFixup +
      '\n      if (MIFrm == RISCVII::InstFormatU)\n        FixupKind = RISCV::fixup_riscv_got_hi20;'
  ),
  /unsupported upstream helper structure: VK_RISCV_PCREL_HI/
);

const processDispatch = 'Inst.setLoc(IDLoc);\n\n  switch (Inst.getOpcode()) {\n  default:\n    break;';
rejectMutation(
  'call-parser-default-return',
  parser,
  replaceOnce(original, processDispatch, processDispatch.replace('break;', 'return false;')),
  /unsupported upstream helper structure: processInstruction call dispatch for Pseudo/
);
rejectMutation(
  'call-parser-explicit-return',
  parser,
  replaceOnce(
    original,
    processDispatch,
    processDispatch.replace('default:', 'case RISCV::PseudoCALL: return false;\n  default:')
  ),
  /unsupported upstream helper structure: processInstruction call dispatch for PseudoCALL/
);
const threadDispatch =
  'case RISCV::PseudoAddTPRel:\n    if (checkPseudoAddTPRel(Inst, Operands))\n      return true;\n    break;';
rejectMutation(
  'thread-add-parser-return',
  parser,
  replaceOnce(
    original,
    threadDispatch,
    threadDispatch.replace('checkPseudoAddTPRel(Inst, Operands)', 'true')
  ),
  /unsupported upstream helper structure: processInstruction thread-add dispatch for PseudoAddTPRel/
);

const relocDispatch = 'if (IsPCRel) {\n    switch (Kind) {';
rejectMutation(
  'elf-before-reloc-dispatch-return',
  elf,
  replaceOnce(
    originalELF,
    relocDispatch,
    'if (IsPCRel && Kind == RISCV::fixup_riscv_pcrel_hi20)\n' +
      '    return ELF::R_RISCV_GOT_HI20;\n  ' +
      relocDispatch
  ),
  /unsupported upstream helper structure: getRelocType fixup dispatch/
);
rejectMutation(
  'elf-inside-pcrel-dispatch-return',
  elf,
  replaceOnce(
    originalELF,
    relocDispatch,
    relocDispatch.replace('switch', 'return ELF::R_RISCV_NONE;\n    switch')
  ),
  /unsupported upstream helper structure: switch\(Kind\)/
);

fs.writeFileSync(elf, originalELF);
fs.writeFileSync(
  parser,
  replaceOnce(
    original,
    processDispatch,
    processDispatch.replace('default:', 'case RISCV::PseudoCALL: break;\n  default:')
  )
);
const explicitCall = generate('call-parser-explicit-break');
assert.equal(explicitCall.process.status, 0, explicitCall.process.stderr);
assert.deepEqual(fs.readFileSync(explicitCall.output), fs.readFileSync(reference));

fs.writeFileSync(parser, original);
fs.writeFileSync(
  elf,
  replaceOnce(
    originalELF,
    'case RISCV::fixup_riscv_pcrel_hi20:\n      return ELF::R_RISCV_PCREL_HI20;',
    'case RISCV::fixup_riscv_pcrel_hi20:\n      return ELF::R_RISCV_GOT_HI20;'
  )
);
const changedRelocation = generate('changed-pcrel-relocation');
assert.equal(changedRelocation.process.status, 0, changedRelocation.process.stderr);
const changedRelocationLines = fs.readFileSync(changedRelocation.output, 'utf8').split('\n');
assert.deepEqual(
  changedRelocationLines,
  before.map((line) =>
    line.includes('rvobj.address_pair(') ? line.replace('R_RISCV_PCREL_HI20', 'R_RISCV_GOT_HI20') : line
  )
);

process.stdout.write(
  'RISC-V object lowering follows supported LLVM source changes and rejects unsupported operand, branch, and fixup changes\n' +
    temporary +
    '\n'
);
