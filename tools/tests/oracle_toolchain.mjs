import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';

export function oracleToolchain(run, env = process.env) {
  const sdk = env.XS_OHOS_NATIVE || path.join(os.homedir(), '.harmonybrew/opt/ohos-sdk-native');
  const mc = env.XDA_ORACLE_LLVM_MC || env.XDA_ORACLE_MC;
  const assembler = mc || env.XDA_ORACLE_CLANG || path.join(sdk, 'llvm/bin/clang');
  const objdump = env.XDA_ORACLE_OBJDUMP || (mc ? path.join(path.dirname(mc), 'llvm-objdump') : path.join(sdk, 'llvm/bin/llvm-objdump'));
  const assemblerVersion = run(assembler, ['--version']).match(/(?:clang|LLVM) version [\d.]+/)?.[0];
  const disassemblerVersion = run(objdump, ['--version']).match(/LLVM version [\d.]+/)?.[0];
  assert(assemblerVersion && disassemblerVersion, 'unrecognized LLVM oracle tool versions');
  if (mc) {
    assert.match(assemblerVersion, /^LLVM version /, 'expected llvm-mc version');
    assert.equal(disassemblerVersion, assemblerVersion, 'llvm-mc and llvm-objdump versions must match');
  }

  function assembleArgs(source, object, {triple, march, attributes = []}) {
    if (mc) {
      return ['-triple=' + triple, ...attributeArgs(attributes), '-filetype=obj', source, '-o', object];
    }
    return ['--target=' + triple, ...(march ? ['-march=' + march] : []), '-c', source, '-o', object];
  }

  function attributeArgs(attributes) {
    return attributes.length ? ['-mattr=' + attributes.join(',')] : [];
  }

  function assemble(source, object, options) {
    return run(assembler, assembleArgs(source, object, options));
  }

  function disassemble(object, {options = [], attributes = []} = {}) {
    const enabled = mc && attributes.length ? ['--mattr=' + attributes.join(',')] : [];
    return run(objdump, ['-d', ...options, ...enabled, object]);
  }

  return {assembler, objdump, assemblerVersion, disassemblerVersion, assembleArgs, assemble, disassemble};
}
