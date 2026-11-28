// Guard the generated-source boundary: no runtime serialized program strings.
import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
const root = process.env.XDA_SOURCE_ROOT
  ? path.resolve(process.env.XDA_SOURCE_ROOT)
  : path.resolve(import.meta.dirname, '../..');
function walk(dir) {
  return fs
    .readdirSync(dir, { withFileTypes: true })
    .flatMap((e) => (e.isDirectory() ? walk(path.join(dir, e.name)) : [path.join(dir, e.name)]));
}
let count = 0;
for (const file of walk(path.join(root, 'xs/xda/gen')).filter((p) => p.endsWith('.xs'))) {
  const text = fs.readFileSync(file, 'utf8');
  assert(
    !/b64_decode|pack\.rd|native\.(?:slist|strings)|tables\.load|import .*from ".*\/pack"/.test(text),
    path.relative(root, file)
  );
  for (const literal of text.matchAll(/"(?:\\.|[^"\\])*"/g))
    assert(literal[0].length <= 4096, 'opaque literal in ' + path.relative(root, file));
  // Fixed matchers receive the lexer's token list as an argument.
  const declarations =
    path.basename(file) === 'fixed_matcher.xs' ? text.replaceAll('tokens:Dsa[Str]', 'tokens') : text;
  assert(
    !/(?:Dsa|Array)\[Str|SList|\bslist\b|func register_name\d|func instructions\d/.test(declarations),
    'name-array adapter in ' + path.relative(root, file)
  );
  for (const line of text.split('\n')) {
    assert(!/\t/.test(line.slice(0, line.search(/\S/))), 'tab indentation in ' + path.relative(root, file));
    const indent = line.match(/^ */)[0].length;
    assert(indent % 4 === 0, 'unaligned source in ' + path.relative(root, file));
  }
  // The feature ABI exposes a numeric ID; display methods still match named variants.
  const display =
    path.basename(file) === 'features.xs'
      ? text.replace(/^ +func id\(self\):USize \{\n +self as USize\n +\};$/m, '')
      : text;
  assert(!/self as USize/.test(display), 'enum display cast in ' + path.relative(root, file));
  count++;
}
for (const arch of ['aarch64', 'arm', 'riscv', 'x86']) {
  const names = fs.readFileSync(path.join(root, 'xs/xda/gen', arch, 'opcode_catalog.xs'), 'utf8');
  const identities = fs.readFileSync(path.join(root, 'xs/xda/gen', arch, 'opcode.xs'), 'utf8');
  assert(identities.includes('@repr(USize) enum Opcode') && names.includes('func to_str(self):Str'));
  assert(
    !/(?:Dsa|Array)\[Str|regs\.SList|func instructions|class Names/.test(names),
    arch + ' still materializes instruction strings'
  );
}
const decoder = fs.readFileSync(path.join(root, 'xs/xda/gen/aarch64/dis.xs'), 'utf8');
assert(!/engine\.(?:walk|eval_pred|decode_to_mc)/.test(decoder));
assert(decoder.includes('func decode(ctx:engine.Ctx'));
for (const arch of ['arm', 'riscv', 'x86']) {
  const source = fs.readFileSync(
    path.join(root, 'xs/xda/gen', arch, arch === 'x86' ? 'predicates.xs' : 'fixed_native.xs'),
    'utf8'
  );
  assert(source.includes('func predicate_cache('), arch + ' is missing direct predicate cache generation');
}
assert(
  !/func (?:load|number|string)\(/.test(fs.readFileSync(path.join(root, 'xs/xda/core/exec.xs'), 'utf8'))
);
console.log(`direct generated source: ${count} modules, no embedded execution strings`);

// These parsers keep user-supplied tokens in a per-call string buffer.
const tokenParsers = new Set([
  'isa/arm/matcher_scalar.xs',
  'isa/arm/matcher_reglist.xs',
  'isa/arm/matcher_system.xs',
  'isa/arm/matcher_tokens.xs',
  'isa/riscv/lexer.xs',
  'isa/riscv/matcher_tokens.xs',
  'core/fixed_lexer.xs',
  'xasm/ark.xs',
]);
for (const file of walk(path.join(root, 'xs/xda')).filter((p) => p.endsWith('.xs') && !p.includes('/gen/'))) {
  const source = fs.readFileSync(file, 'utf8');
  const relative = path.relative(path.join(root, 'xs/xda'), file);
  // Resource arrays come from the input index and contain application data.
  if (!tokenParsers.has(relative) && relative !== 'tools/ark/resources.xs') {
    // The public batch parameter contains the caller's assembly statements.
    const checked =
      relative === 'api.xs'
        ? source.replace(
            'func assemble_object(self, statements:Dsa[Str],',
            'func assemble_object(self, statements,'
          )
        : source;
    assert(!/(?:Dsa|Array)\[Str/.test(checked), 'runtime string table: ' + path.relative(root, file));
  }
  assert(
    !/SList|\bslist\b|blob_name_at|blob_str|parse_envelope/.test(source),
    'runtime string interpreter: ' + path.relative(root, file)
  );
}
for (const old of [
  'xs/tools/tbl2xs.xs',
  'xs/tools/pack2xs.xs',
  'xs/tools/exec2xs.xs',
  'xs/tools/legacy',
  'xs/xda/xdis/distabs.xs',
])
  assert(!fs.existsSync(path.join(root, old)), 'legacy compatibility retained: ' + old);

// Target interfaces belong to classes; retired global adapters must not return.
for (const [file, type] of [
  ['xs/xda/api.xs', 'Context'],
  ['xs/xda/isa/aarch64/context.xs', 'AArch64'],
  ['xs/xda/isa/arm/context.xs', 'Arm'],
  ['xs/xda/isa/x86/canonical.xs', 'X86'],
  ['xs/xda/isa/riscv/context.xs', 'RiscV'],
]) {
  const source = fs.readFileSync(path.join(root, file), 'utf8');
  assert(source.includes(`class ${type} {`) && source.includes(`impl ${type} {`), file);
  assert(
    !/^func (?:create|decode_one|assemble_one|format)\(/m.test(source),
    'global architecture entry: ' + file
  );
  for (const method of ['decode_one', 'assemble_one', 'format']) {
    assert(source.includes(`func ${method}(self,`), 'missing instance method: ' + file);
  }
  assert(/func create\((?!self[,)]).*\):/.test(source), 'missing static factory: ' + file);
}
for (const old of [
  'isa/aarch64/bytes.xs',
  'isa/x86/decode.xs',
  'isa/x86/encode.xs',
  'isa/riscv/decode.xs',
  'isa/riscv/encode.xs',
]) {
  assert(!fs.existsSync(path.join(root, 'xs/xda', old)), 'retired target adapter: ' + old);
}
console.log('target classes: instance entry points and static factories, no global adapters');

for (const old of ['xs/xda/xdis/mod.xs', 'xs/xda/xasm/mod.xs', 'tools/gen_native.sh']) {
  assert(!fs.existsSync(path.join(root, old)), 'retired compatibility entry: ' + old);
}
const entry = fs.readFileSync(path.join(root, 'xs/xda/mod.xs'), 'utf8');
assert(!/import (?:xasm|xdis) |export.*(?:xasm|xdis)/.test(entry), 'old root exports');
