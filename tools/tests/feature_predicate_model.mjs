// Exercise normalized LLVM predicates and AArch64 feature closure.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {spawnSync} from 'node:child_process';

const root = path.resolve(import.meta.dirname, '../..');
const build = process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda');
const llvm = process.env.LLVM_SRC || path.join(build, 'llvm-src/llvm');
const tblgen = process.env.TBLGEN || path.join(build, 'build-tblgen/llvm-tblgen');
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const libs = process.env.XS_LIB_ROOT || path.join(root, '../xs/libs');
const stage = fs.mkdtempSync(path.join(build, 'tests/feature-predicate-'));
const xsDir = path.join(stage, 'xs');
const rvDir = path.join(xsDir, 'xda/gen/riscv');
const a64Dir = path.join(xsDir, 'xda/gen/aarch64');
const apps = path.join(xsDir, 'apps');
for (const dir of [rvDir, a64Dir, apps]) fs.mkdirSync(dir, {recursive: true});
fs.cpSync(path.join(root, 'xs/xda/core'), path.join(xsDir, 'xda/core'), {recursive: true});
fs.writeFileSync(path.join(xsDir, 'xs.toml'), `[dependencies]
core = { path = "${libs}/xs_core" }
std = { path = "${libs}/xs_std" }
`);

function run(exe, args) {
    const r = spawnSync(exe, args, {encoding: 'utf8', timeout: 1_200_000, maxBuffer: 4 * 1024 * 1024});
    assert(!r.error && r.status === 0, `${exe}: ${r.error || r.stderr}`);
    return r.stdout;
}

function generate(target, action, td, out) {
    run(tblgen, [`-gen-xda-${action}`, '-I', path.join(llvm, 'include'),
        '-I', path.join(llvm, 'lib/Target', target), td, '-o', out]);
}

const td = path.join(stage, 'predicates.td');
fs.writeFileSync(td, `
include "RISCV.td"
def XdaKnownMixed : Predicate<"true">,
  AssemblerPredicate<(all_of FeatureStdExtM, (not (any_of FeatureStdExtA, FeatureStdExtD))), "xda test">;
def XdaUnknownNot : Predicate<"true">,
  AssemblerPredicate<(all_of (not FeatureStdExtZmmul)), "xda test">;
def XdaKnownOrUnknownNot : Predicate<"true">,
  AssemblerPredicate<(any_of FeatureStdExtM, (not FeatureStdExtZmmul)), "xda test">;
let Predicates = [XdaKnownMixed] in
  def XDA_PREDICATE_MIXED : ALU_ri<0b000, "xda_mixed">;
let Predicates = [XdaUnknownNot] in
  def XDA_PREDICATE_UNKNOWN : ALU_ri<0b000, "xda_unknown">;
let Predicates = [XdaKnownOrUnknownNot] in
  def XDA_PREDICATE_PARTIAL : ALU_ri<0b000, "xda_partial">;
`);
const inventory = path.join(stage, 'coverage.json');
generate('RISCV', 'coverage', td, inventory);
const entries = JSON.parse(fs.readFileSync(inventory, 'utf8')).instructions;
const find = name => {
    const row = entries.find(x => x.name === name);
    assert(row, name);
    return row;
};
const mixed = find('XDA_PREDICATE_MIXED');
const unknown = find('XDA_PREDICATE_UNKNOWN');
const partial = find('XDA_PREDICATE_PARTIAL');
assert(mixed.rows > 0 && partial.rows > 0);
assert.equal(unknown.rows, 0);
assert.deepEqual(unknown.unknown_predicates, ['XdaUnknownNot']);
generate('RISCV', 'features-xs', td, path.join(rvDir, 'features.xs'));
generate('RISCV', 'exec-xs', td, path.join(rvDir, 'decode.xs'));
generate('AArch64', 'features-xs', path.join(llvm, 'lib/Target/AArch64/AArch64.td'), path.join(a64Dir, 'features.xs'));

const check = path.join(apps, 'check.xs');
fs.writeFileSync(check, `import rv from "../xda/gen/riscv/features";
import a64 from "../xda/gen/aarch64/features";
import generated from "../xda/gen/riscv/decode";
func main():USize {
    let empty = Dsa[rv.Feature; 0u];
    let baseline = generated.predicate_cache(rv.initialize(empty, rv.Profile.RV64I, false));
    let requested = Dsa[rv.Feature; 2u];
    requested[0u] = rv.Feature.M; requested[1u] = rv.Feature.M;
    let just_m = generated.predicate_cache(rv.initialize(requested, rv.Profile.RV64I, false));
    requested[1u] = rv.Feature.A;
    let with_a = generated.predicate_cache(rv.initialize(requested, rv.Profile.RV64I, false));
    requested[1u] = rv.Feature.D;
    let with_d = generated.predicate_cache(rv.initialize(requested, rv.Profile.RV64I, false));
    assert(rv.FEATURE_COUNT > 64u and a64.FEATURE_COUNT > 64u, 1);
    assert(rv.atom_from_id(65u).id() == 65u and rv.atom_from_id(65u).record_name().len > 0u, 2);
    let rows = generated.build().rows; let i = 0u; let matched = 0u;
    while i < rows.len do {
        let row = rows[i];
        if row.opcode == ${mixed.id}u then {
            assert(not baseline.enabled(row.predicate) and just_m.enabled(row.predicate), 3);
            assert(not with_a.enabled(row.predicate) and not with_d.enabled(row.predicate), 4);
            matched = matched + 1u;
        };
        if row.opcode == ${partial.id}u then {
            assert(not baseline.enabled(row.predicate) and just_m.enabled(row.predicate), 5);
            assert(with_a.enabled(row.predicate) and with_d.enabled(row.predicate), 6);
            matched = matched + 1u;
        };
        assert(row.opcode != ${unknown.id}u, 7);
        i = i + 1u;
    };
    assert(matched == ${mixed.rows + partial.rows}u, 8);
    let a64_empty = Dsa[a64.Feature; 0u];
    let a64_default = a64.initialize(a64_empty, a64.Profile.Baseline, false).legacy_bits();
    let a64_enabled = a64.initialize(a64_empty, a64.Profile.Baseline, true).legacy_bits();
    let all_id = (a64.FeatureAtom.FeatureAll as USize) - 1u;
    let sve = (a64.FeatureAtom.FeatureSVE2p1 as USize) - 1u;
    let arch = (a64.FeatureAtom.HasV8_0aOps as USize) - 1u;
    let version = (a64.FeatureAtom.HasV9_4aOps as USize) - 1u;
    let arm_r = (a64.FeatureAtom.HasV8_0rOps as USize) - 1u;
    let tuning = (a64.FeatureAtom.FeatureUseScalarIncVL as USize) - 1u;
    assert(a64_default[all_id] == 0ub and a64_enabled[all_id] == 1ub, 9);
    assert(a64_default[sve] == 0ub and a64_enabled[sve] == 1ub, 10);
    assert(a64_enabled[arm_r] == 0ub and a64_enabled[tuning] == 0ub, 11);
    assert(a64_default[arch] == 1ub and a64_default[version] == 0ub and a64_enabled[version] == 1ub, 12);
    write_str("target-local predicate graph and AArch64 profile closure: OK\\n"); 0u
};
`);
console.log(run(xs, [check]).trim());
console.log(stage);
