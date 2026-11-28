// Build pinned real HarmonyOS applications and compare every packaged ABC with ark_disasm.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { compareArkMetadata } from './arkts_metadata.mjs';
import { compareArkSemantics } from './arkts_semantics.mjs';

const repo = fileURLToPath(new URL('../../', import.meta.url));
const manifest = JSON.parse(fs.readFileSync(path.join(repo, 'tests/obj/abc/apps/manifest.json'), 'utf8'));
assert.equal(manifest.schemaVersion, 1);
const selected = new Set(process.argv.slice(2));
for (const id of selected) assert(manifest.projects.some(project => project.id === id), `Unknown application (${id})`);
const projects = manifest.projects.filter(project => selected.size === 0 || selected.has(project.id));
const buildRoot = path.resolve(process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda'));
const realRepo = fs.realpathSync(repo);
const resolvedBuildRoot = fs.existsSync(buildRoot) ? fs.realpathSync(buildRoot) : buildRoot;
assert(resolvedBuildRoot !== realRepo && !resolvedBuildRoot.startsWith(realRepo + path.sep),
    'XS_OHOS_BUILD must point outside the repository');
const testRoot = path.join(resolvedBuildRoot, 'tests');
fs.mkdirSync(testRoot, { recursive: true });
const realTestRoot = fs.realpathSync(testRoot);
assert(realTestRoot !== realRepo && !realTestRoot.startsWith(realRepo + path.sep),
    'Resolved test directory must be outside the repository');
const report = fs.mkdtempSync(path.join(realTestRoot, 'arkts-applications.'));
console.log(report);

const deveco = process.env.XDA_DEVECO_CLI || 'devecocli';
const clt = process.env.COMMAND_LINE_TOOL_PATH || '/data/service/hnp/hmos-clt.org/hmos-clt_1.0.0';
const sdk = path.resolve(process.env.XDA_DEVECO_SDK || path.join(
    process.env.DEVECO_SDK_HOME || path.join(clt, 'sdk'), 'default/openharmony'));
const disassembler = path.join(sdk, 'toolchains/ark_disasm');
const json5 = createRequire(import.meta.url)(path.join(sdk, 'ets/build-tools/ets-loader/node_modules/json5'));
const xs = process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release/xs');
const xsEntry = path.join(repo, 'xs/tests/arkts_semantics.xs');
const xsMetadata = path.join(repo, 'xs/tests/arkts_metadata.xs');

function run(command, args, cwd, { log, expected = 0 } = {}) {
    const result = spawnSync(command, args, { cwd, timeout: 600_000, maxBuffer: 64 * 1024 * 1024 });
    if (log) {
        fs.writeFileSync(log, Buffer.concat([result.stdout ?? Buffer.alloc(0), result.stderr ?? Buffer.alloc(0)]));
    }
    if (result.error) throw result.error;
    assert.equal(result.status, expected,
        `${command} ${args.join(' ')} failed. ${log || result.stderr.toString('utf8')}`);
    return result.stdout;
}

function projectAbc(entry, abc, destination, diagnostics) {
    const stdout = fs.openSync(destination, 'w');
    const stderr = fs.openSync(diagnostics, 'w');
    try {
        const result = spawnSync(xs, [entry], {
            cwd: repo,
            input: abc,
            stdio: ['pipe', stdout, stderr],
            timeout: 1_800_000,
        });
        if (result.error) throw result.error;
        assert.equal(result.status, 0, `XS projection failed. ${diagnostics}`);
    } finally {
        fs.closeSync(stdout);
        fs.closeSync(stderr);
    }
}

const sha256 = data => createHash('sha256').update(data).digest('hex');
async function fileSha256(file) {
    const hash = createHash('sha256');
    for await (const chunk of fs.createReadStream(file)) hash.update(chunk);
    return hash.digest('hex');
}
const targetSdkVersion = '6.1.1(24)';
const sdkInfo = JSON.parse(fs.readFileSync(path.join(sdk, 'ets/oh-uni-package.json'), 'utf8'));
const disassemblerVersion = run(disassembler, ['--version'], report, { expected: 1 }).toString('utf8').trim();
assert.match(disassemblerVersion, /Bytecode version \d+\.\d+\.\d+\.\d+/);
const summary = {
    schemaVersion: 1,
    devecoCliVersion: run(deveco, ['--version'], report).toString('utf8').trim(),
    sdkVersion: sdkInfo.version,
    disassemblerVersion,
    disassemblerSha256: sha256(fs.readFileSync(disassembler)),
    buildMode: manifest.buildMode,
    product: manifest.product,
    retargetedSdkVersion: targetSdkVersion,
    passed: 0,
    failed: 0,
    totals: { methods: 0, instructions: 0, operands: 0, branches: 0, references: 0, handlers: 0 },
    metadataTotals: { records: 0, fields: 0, methods: 0, classes: 0, members: 0, modules: 0, requests: 0, bindings: 0 },
    projects: [],
};

for (const project of projects) {
    const result = { ...project, outputs: [] };
    summary.projects.push(result);
    try {
        const { id, repository, commit, modules, sourceFiles, licenseFile,
            profileSdkVersions, projectDirectory, profileTemplate, unsignedProfile,
            omitUnsupportedProfileCapabilities } = project;
        assert.match(id, /^[a-z0-9][a-z0-9-]*$/);
        assert.match(commit, /^[a-f0-9]{40}$/);
        const work = path.join(report, id);
        const checkout = path.join(work, 'source');
        fs.mkdirSync(checkout, { recursive: true });
        run('git', ['init', '--quiet'], checkout);
        run('git', ['fetch', '--quiet', '--depth=1', repository, commit], checkout, { log: path.join(work, 'fetch.log') });
        run('git', ['checkout', '--quiet', '--detach', 'FETCH_HEAD'], checkout);
        assert.equal(run('git', ['rev-parse', 'HEAD'], checkout).toString('ascii').trim(), commit);
        result.licenseSha256 = sha256(fs.readFileSync(path.join(checkout, licenseFile)));
        const source = path.join(checkout, projectDirectory ?? '.');
        const files = run('git', ['ls-files', '-z'], source).toString('utf8').split('\0');
        const arkSources = files.filter(file => /(?:^|\/)src\/main\/.*\.(?:ets|ts)$/.test(file)
            && !/(?:^|\/)(?:oh_modules|node_modules)\//.test(file));
        assert.equal(arkSources.length, sourceFiles, id);
        const profile = path.join(source, 'build-profile.json5');
        if (profileTemplate) fs.copyFileSync(path.join(source, profileTemplate), profile, fs.constants.COPYFILE_EXCL);
        const config = json5.parse(fs.readFileSync(profile, 'utf8'));
        const mode = manifest.buildMode;
        const product = manifest.product;
        if (profileSdkVersions || unsignedProfile || omitUnsupportedProfileCapabilities) {
            const productConfig = config.app.products.find(candidate => candidate.name === product);
            assert(productConfig, `Missing DevEco product (${product})`);
            // Keep the source intact and request the ABC version supported by the XDA ISA.
            for (const [field, original] of Object.entries(profileSdkVersions ?? {})) {
                assert(field === 'compatibleSdkVersion' || field === 'targetSdkVersion');
                assert.equal(productConfig[field], original, field);
                productConfig[field] = targetSdkVersion;
            }
            if (unsignedProfile) {
                config.app.signingConfigs = [];
                for (const candidate of config.app.products) delete candidate.signingConfig;
            }
            if (omitUnsupportedProfileCapabilities) delete config.app.capabilities;
            fs.writeFileSync(profile, JSON.stringify(config, null, 2) + '\n');
        }
        console.log(`Building ${id} (${arkSources.length} ArkTS files)`);
        for (const module of modules) assert.match(module, /^[a-zA-Z0-9_-]+$/);
        run(deveco, ['build', '--product', product, '--build-mode', mode, '--modules',
            ...modules.map(module => `${module}@default`)], source, { log: path.join(work, 'deveco-build.log') });
        run('git', ['diff', '--exit-code', 'HEAD', '--', ...arkSources], source);
        for (const module of modules) {
            const moduleConfig = config.modules.find(candidate => candidate.name === module);
            assert(moduleConfig?.srcPath, `Missing source path for module ${module}`);
            const moduleBuild = path.join(source, moduleConfig.srcPath, 'build', 'default');
            const packaged = path.join(moduleBuild, 'outputs', 'default');
            const haps = fs.readdirSync(packaged).filter(filename => filename.endsWith('.hap'));
            assert.equal(haps.length, 1, `Expected one packaged HAP for ${id}/${module}`);
            const hap = path.join(packaged, haps[0]);
            if (project.nativeHapEntries) {
                const entries = run('unzip', ['-Z1', hap], work).toString('utf8').split(/\r?\n/);
                for (const entry of project.nativeHapEntries) assert(entries.includes(entry), `Missing HAP entry ${entry}`);
            }
            const abc = run('unzip', ['-p', hap, 'ets/modules.abc'], work);
            const loaderAbc = path.join(moduleBuild, 'intermediates/loader_out/default/ets/modules.abc');
            assert(abc.equals(fs.readFileSync(loaderAbc)), `Packaged ABC differs from loader ABC for ${id}/${module}`);
            assert(abc.length >= 16 && abc.subarray(0, 8).equals(Buffer.from('PANDA\0\0\0')),
                `Invalid packaged ABC for ${id}/${module}`);

            const abcFile = `${module}.abc`;
            const paFile = `${module}.pa`;
            const tsvFile = `${module}.xda.tsv`;
            const paPath = path.join(work, paFile);
            const projectionPath = path.join(work, tsvFile);
            fs.writeFileSync(path.join(work, abcFile), abc);
            run(disassembler, ['--verbose', abcFile, paFile], work, { log: path.join(work, `${module}.ark_disasm.log`) });
            projectAbc(xsEntry, abc, projectionPath, path.join(work, `${module}.xda.log`));
            if (project.linkedModuleRecordPrefixes) {
                const disassembly = fs.readFileSync(paPath);
                for (const prefix of project.linkedModuleRecordPrefixes) {
                    assert(disassembly.includes(Buffer.from(`.record ${prefix}`)), `Missing linked module ${prefix}`);
                }
            }
            const stats = compareArkSemantics({ path: paPath }, { path: projectionPath });
            assert(stats.methods > 0 && stats.instructions > 0, `Empty oracle comparison for ${id}/${module}`);
            for (const [metric, count] of Object.entries(stats)) summary.totals[metric] += count;
            const evidence = {
                module, abc: abcFile, disassembly: paFile, projection: tsvFile,
                packagedHap: path.relative(work, hap),
                hapSha256: await fileSha256(hap),
                abcSha256: sha256(abc), abcBytes: abc.length, abcVersion: [...abc.subarray(12, 16)].join('.'),
                disassemblySha256: await fileSha256(paPath), stats,
            };
            result.outputs.push(evidence);
            const metadataFile = `${module}.metadata.tsv`;
            const metaPath = path.join(work, metadataFile);
            projectAbc(xsMetadata, abc, metaPath, path.join(work, `${module}.metadata.log`));
            const metadata = compareArkMetadata({ path: paPath }, fs.readFileSync(metaPath, 'utf8'));
            for (const [metric, count] of Object.entries(metadata)) summary.metadataTotals[metric] += count;
            evidence.metadataProjection = metadataFile;
            evidence.metadata = metadata;
            console.log(`${id}/${module}: ${stats.methods} methods, ${stats.instructions} instructions`);
        }
        summary.passed++;
    } catch (error) {
        result.error = error.message;
        summary.failed++;
        console.error(`${project.id}: ${error.message}`);
    }
}
fs.writeFileSync(path.join(report, 'summary.json'), JSON.stringify(summary, null, 2) + '\n');
console.log(`Application comparison ${summary.passed}/${projects.length}: ${JSON.stringify(summary.totals)}`);
console.log(`Application metadata: ${JSON.stringify(summary.metadataTotals)}`);
if (summary.failed > 0) process.exitCode = 1;
