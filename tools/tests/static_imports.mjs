// Compile direct target entry points with the other targets' execution tables absent.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, mkdtempSync, realpathSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, relative, resolve, sep } from 'node:path';

const root = resolve(import.meta.dirname, '../..');
const build = resolve(process.env.XS_OHOS_BUILD || join(homedir(), 'projs/xda'));
const libs = realpathSync(process.env.XS_LIB_ROOT || join(root, '../xs/libs'));
const xs = process.env.XS_BIN || join(homedir(), 'projs/xs/target-xda/release/xs');
assert(build !== root && !build.startsWith(root + sep), 'static import probes need an external build root');
mkdirSync(join(build, 'tests'), { recursive: true });
const workspace = mkdtempSync(join(build, 'tests/static-imports-'));

const cases = {
  aarch64: [
    'context',
    'AArch64.create(active, false)',
    'Baseline',
    [0x1f, 0x20, 0x03, 0xd5],
    'ctx.format(decoded.inst, 0u64)',
  ],
  arm: ['context', 'Arm.create(false, active)', 'V7A', [1, 0, 0xa0, 0xe1], 'ctx.format(decoded.inst, 0u64)'],
  riscv: [
    'context',
    'RiscV.create(64u, active)',
    'RV64I',
    [0x93, 0, 0x10, 0],
    'ctx.format(decoded.inst, 0u64)',
  ],
  x86: [
    'canonical',
    'X86.create(prefix.Mode.Long64, printing.Flavor.Intel, active)',
    'Baseline64',
    [0x90],
    'ctx.format(decoded.inst)',
  ],
};

const chosen = process.argv.slice(2);
assert(
  chosen.every((target) => Object.hasOwn(cases, target)),
  'unknown target in static import probe'
);
for (const arch of chosen.length ? chosen : Object.keys(cases)) {
  const [module, ctor, profile, bytes, format] = cases[arch];
  const project = join(workspace, arch);
  const source = join(root, 'xs/xda');
  const gen = join(source, 'gen');
  cpSync(source, join(project, 'xda'), {
    recursive: true,
    filter(path) {
      if (path === join(source, 'api.xs') || path === join(source, 'mod.xs')) return false;
      const [target, file] = relative(gen, path).split(sep);
      if (!Object.hasOwn(cases, target) || target === arch || !file) return true;
      return file === 'features.xs' || file === 'opcode.xs';
    },
  });
  for (const other of Object.keys(cases)) {
    if (other !== arch) assert(!existsSync(join(project, 'xda/gen', other, 'opcode_catalog.xs')));
  }
  writeFileSync(
    join(project, 'xs.toml'),
    `[dependencies]\ncore = { path = ${JSON.stringify(join(libs, 'xs_core'))} }\nstd = { path = ${JSON.stringify(join(libs, 'xs_std'))} }\n`
  );
  const extras =
    arch === 'x86'
      ? `
import prefix from "./xda/isa/x86/prefix";
import printing from "./xda/isa/x86/printing";
`
      : '';
  writeFileSync(
    join(project, 'probe.xs'),
    `
import backend from "./xda/isa/${arch}/${module}";
import features from "./xda/gen/${arch}/features";
import target from "./xda/core/target";${extras}
func main():USize {
    let active = features.initialize(Dsa[features.Feature; 0u], features.Profile.${profile}, false);
    let ctx = backend.${ctor};
    let bytes = Dsa[UByte; ${bytes.length}u];
${bytes.map((byte, i) => `    bytes[${i}u] = ${byte}ub;`).join('\n')}
    let decoded = ctx.decode_one(bytes, 0u, 0u64);
    assert(decoded.status == target.OK and decoded.consumed == bytes.len, 1);
    assert(${format}.len > 0u and not decoded.inst.opcode.is_unknown(), 2);
    0u
};
`
  );
  const result = spawnSync(xs, [join(project, 'probe.xs')], { encoding: 'utf8', timeout: 600000 });
  assert.ifError(result.error);
  writeFileSync(join(project, 'compiler.log'), (result.stdout || '') + (result.stderr || ''));
  assert.equal(result.status, 0, arch + ': ' + result.stderr);
  console.log(arch + ' compiled without other opcode catalogs or execution tables');
}
console.log(workspace);
