// Perturb genuine LLVM records and inspect the compiled feature contract.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {execPackFixture} from './exec_pack_fixture.mjs';

const root = process.env.XDA_SOURCE_ROOT
  ? path.resolve(process.env.XDA_SOURCE_ROOT)
  : path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const llvm = process.env.LLVM_SRC || path.join(build, 'llvm-src/llvm');
const backend = process.env.TBLGEN || path.join(build, 'build-tblgen/llvm-tblgen');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
fs.mkdirSync(path.join(build, 'tests'), {recursive: true});
const stage = fs.mkdtempSync(path.join(build, 'tests/feature-generation-'));
const target = path.join(llvm, 'lib/Target/RISCV');
const source = path.join(stage, 'RISCV.td');
fs.copyFileSync(path.join(target, 'RISCV.td'), source);
const original = fs.readFileSync(path.join(target, 'RISCVFeatures.td'), 'utf8');

function tablegen(action, input = original) {
  fs.writeFileSync(path.join(stage, 'RISCVFeatures.td'), input);
  const args = ['-' + action, '-I', stage, '-I', path.join(llvm, 'include'), '-I', target, source];
  const r = spawnSync(backend, args, {timeout: 60000, maxBuffer: 32 * 1024 * 1024});
  assert(!r.error && r.status === 0, String(r.error || r.stderr));
  return r.stdout;
}

const baseline = tablegen('gen-xda-exec-xs').toString();
assert(baseline === fs.readFileSync(path.join(root, 'xs/xda/gen/riscv/decode.xs'), 'utf8'));
const originalFeatures = tablegen('gen-xda-features-xs').toString();
assert(originalFeatures === fs.readFileSync(path.join(root, 'xs/xda/gen/riscv/features.xs'), 'utf8'));
const report = JSON.parse(tablegen('gen-xda-coverage').toString());
const example = report.instructions.find(row => row.name === 'CLZ');
assert(example?.rows > 0 && example.predicates.includes('HasStdExtZbb'));

function enabledFor(pack, atomNames) {
  const names = new Set(atomNames);
  const selected = [false, ...pack.atoms.map(atom => names.has(atom.value))];
  const values = [];
  for (const {tag, operands} of pack.nodes) {
    const ids = operands.map(operand => operand.value);
    switch (tag.value) {
      case 0: values.push(true); break;
      case 1: values.push(selected[ids[0]]); break;
      case 2: values.push(!values[ids[0]]); break;
      case 3: values.push(ids.every(id => values[id])); break;
      case 4: values.push(ids.some(id => values[id])); break;
      default: assert.fail('unexpected predicate kind ' + tag.value);
    }
  }
  return pack.rows.some(({fields}) => fields[0].value === example.id && values[fields[2].value]);
}

const baselineBytes = tablegen('gen-xda-exec-pack');
const baselinePack = execPackFixture(baselineBytes);
const atom = '(all_of FeatureStdExtZbb)';
assert.equal(original.split(atom).length, 2);
const zbb = 'FeatureStdExtZbb', zba = 'FeatureStdExtZba';
const unknown = 'XdaUnresolvedPredicateAtom';

function variant(dag, declareUnknown = false) {
  const mutated = original.replace(atom, dag);
  return execPackFixture(tablegen('gen-xda-exec-pack', declareUnknown ? `def ${unknown};\n${mutated}` : mutated));
}

assert(enabledFor(baselinePack, [zbb]));
assert(!enabledFor(baselinePack, [zba]));
const either = variant(`(any_of ${zbb}, ${zba})`);
assert.equal(either.rows.filter(({fields}) => fields[0].value === example.id).length, example.rows);
assert(enabledFor(either, [zbb]) && enabledFor(either, [zba]) && !enabledFor(either, []));
const neither = variant(`(all_of (not ${zbb}))`);
assert(enabledFor(neither, []) && !enabledFor(neither, [zbb]));
const partial = variant(`(any_of ${zbb}, ${unknown})`, true);
assert(enabledFor(partial, [zbb]) && !enabledFor(partial, []) && !enabledFor(partial, [zba]));
for (const dag of [`(all_of ${zbb}, ${unknown})`, `(all_of (not ${unknown}))`]) {
  const pack = variant(dag, true);
  assert(!pack.rows.some(({fields}) => fields[0].value === example.id), 'unresolved predicate was accepted');
}

const changedImplies = original.replace(/(def FeatureStdExtD[\s\S]*?\[)FeatureStdExtF(\]>;)/, '$1FeatureStdExtF, FeatureStdExtM$2');
assert.notEqual(changedImplies, original);
const changedBytes = tablegen('gen-xda-exec-pack', changedImplies);
const changedPack = execPackFixture(changedBytes);
assert.deepEqual(changedPack.atoms.map(atom => atom.value), baselinePack.atoms.map(atom => atom.value));
assert(!changedBytes.subarray(changedPack.digest, changedPack.digest + 32)
  .equals(baselineBytes.subarray(baselinePack.digest, baselinePack.digest + 32)), 'Implies change did not update the signature');

const validator = path.join(root, 'xs/tools/validate_exec.xs');
const validation = spawnSync(xs, [validator], {input: changedBytes, encoding: 'utf8', timeout: 60000});
assert(!validation.error && validation.status !== 0);
assert.match(validation.stderr, /assertion failed with code 98\b/, 'validator did not reject the stale generated feature model');

fs.writeFileSync(path.join(stage, 'generated.xs'), tablegen('gen-xda-features-xs', changedImplies));
const check = path.join(stage, 'check.xs');
fs.writeFileSync(check, `import feat from "./generated";
func main():USize {
    let selected = Dsa[feat.Feature; 1u]; selected[0u] = feat.Feature.D;
    let active = feat.initialize(selected, feat.Profile.RV64I, false);
    assert(active.has(feat.Feature.F) and active.has(feat.Feature.M), 1);
    0u
};
`);
const compiled = spawnSync(xs, [check], {encoding: 'utf8', timeout: 60000});
assert(!compiled.error && compiled.status === 0, String(compiled.error || compiled.stderr));
console.log('LLVM feature model: OR factors one row, known negation gates, unresolved predicates fail closed, implied features bind snapshots');
