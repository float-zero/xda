// Compile the ArkTS object corpus and capture the SDK's independent disassembly.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { compareArkSemantics } from './arkts_semantics.mjs';

const repo = fileURLToPath(new URL('../../', import.meta.url));
const corpus = path.join(repo, 'tests/obj/abc/deveco');
const coverage = JSON.parse(fs.readFileSync(path.join(corpus, 'coverage.json'), 'utf8'));
assert.equal(coverage.schemaVersion, 1);
assert.equal(coverage.language, 'ArkTS');
assert(coverage.cases.length > 0, 'No ArkTS cases');

const installedClt = '/data/service/hnp/hmos-clt.org/hmos-clt_1.0.0';
const sdk = path.resolve(process.env.XDA_DEVECO_SDK || path.join(
    process.env.DEVECO_SDK_HOME || path.join(process.env.COMMAND_LINE_TOOL_PATH || installedClt, 'sdk'),
    'default/openharmony'));
const loader = path.join(sdk, 'ets/build-tools/ets-loader');
const executableSuffix = process.platform === 'win32' ? '.exe' : '';
const compiler = path.join(loader, 'bin/ark/build/bin', 'es2abc' + executableSuffix);
const disassembler = path.join(sdk, 'toolchains', 'ark_disasm' + executableSuffix);
for (const tool of [compiler, disassembler]) {
    assert(fs.existsSync(tool), `SDK tool missing (${tool}). Set XDA_DEVECO_SDK to the openharmony SDK directory.`);
}
const sdkInfo = JSON.parse(fs.readFileSync(path.join(sdk, 'ets/oh-uni-package.json'), 'utf8'));
const require = createRequire(import.meta.url);
const ts = require(path.join(loader, 'node_modules/typescript'));
const { processSendableClass } = require(path.join(loader, 'lib/process_sendable.js'));
assert.equal(typeof ts.ArkTSLinter_1_1?.runArkTSLinter, 'function', 'SDK ArkTS 1.1 linter unavailable');

const buildRoot = path.resolve(process.env.XS_OHOS_BUILD || path.join(os.homedir(), 'projs/xda'));
const buildPath = fs.existsSync(buildRoot) ? fs.realpathSync.native(buildRoot) : buildRoot;
const repoPath = fs.realpathSync.native(repo);
assert(buildPath !== repoPath && !buildPath.startsWith(repoPath + path.sep),
    'XS_OHOS_BUILD must be outside the repository');
const resultsRoot = path.join(buildRoot, 'tests');
fs.mkdirSync(resultsRoot, { recursive: true });
const resultsPath = fs.realpathSync.native(resultsRoot);
assert(resultsPath !== repoPath && !resultsPath.startsWith(repoPath + path.sep),
    'Resolved build output directory must be outside the repository');
const reports = fs.mkdtempSync(path.join(resultsRoot, 'arkts-deveco.'));
console.log(reports);

function run(tool, args, cwd, expectedStatus = 0) {
    const result = spawnSync(tool, args, { cwd, encoding: 'utf8', timeout: 120_000, maxBuffer: 8 * 1024 * 1024 });
    if (result.error) throw result.error;
    assert.equal(result.status, expectedStatus, `${path.basename(tool)} ${args.join(' ')}\n${result.stderr}${result.stdout}`);
    return (result.stdout || result.stderr).trim();
}

const caseIds = new Set();
function validateId(id) {
    assert(/^[a-z0-9][a-z0-9-]*$/.test(id) && !caseIds.has(id), `Invalid or duplicate case ID (${id})`);
    caseIds.add(id);
}

function sourcePath(source, category) {
    assert(source.startsWith(category + '/') && /^(?:[a-zA-Z0-9_-]+\/)+[a-zA-Z0-9_-]+\.ets$/.test(source),
        `Invalid source path (${source})`);
    return path.join(corpus, source);
}

const inputFiles = new Set();
for (const { id, entry, sources } of coverage.cases) {
    validateId(id);
    assert(sources.includes(entry) && new Set(sources).size === sources.length, `Invalid sources for ${id}`);
    for (const source of sources) {
        inputFiles.add(sourcePath(source, 'cases'));
    }
}

const options = {
    noEmit: true,
    strict: true,
    skipLibCheck: true,
    experimentalDecorators: true,
    etsAnnotationsEnable: true,
    target: ts.ScriptTarget.ES2022,
    module: ts.ModuleKind.ES2022,
};
const commonDeclarations = path.join(loader, 'declarations/common.d.ts');
const arktsVersion = 'ArkTS_1_1';
function checkArkTS(input, log) {
    const host = ts.createIncrementalCompilerHost(options);
    const builder = ts.createSemanticDiagnosticsBuilderProgram([...input, commonDeclarations], options, host);
    const program = builder.getProgram();
    const types = ts.getPreEmitDiagnostics(program);
    const lint = ts.ArkTSLinter_1_1.runArkTSLinter(builder, undefined, undefined, arktsVersion);
    const diagnostics = ts.formatDiagnostics([...types, ...lint], host);
    fs.writeFileSync(path.join(reports, log), diagnostics);
    assert.equal(types.length, 0, diagnostics);
    return { program, lint, diagnostics };
}

const sha256 = (file) => createHash('sha256').update(fs.readFileSync(file)).digest('hex');
const positive = checkArkTS(inputFiles, 'arkts-check.txt');
assert.equal(positive.lint.length, 0, positive.diagnostics);
const checkOnlyCases = coverage.checkOnlyCases.map(({ id, source, features }) => {
    validateId(id);
    const file = sourcePath(source, 'check_only');
    const checked = checkArkTS([file], `${id}.check.txt`);
    assert.equal(checked.lint.length, 0, checked.diagnostics);
    return { id, source, sha256: sha256(file), features };
});
const negativeCases = coverage.negativeCases.map(({ id, source, diagnostic, rule }) => {
    validateId(id);
    const file = sourcePath(source, 'negative');
    const checked = checkArkTS([file], `${id}.check.txt`);
    assert.equal(checked.lint.length, 1, checked.diagnostics || `Expected an ArkTS error for ${id}`);
    const [actual] = checked.lint;
    assert.equal(actual.category, ts.DiagnosticCategory.Error, checked.diagnostics);
    assert.equal(actual.code, diagnostic, checked.diagnostics);
    assert.equal(actual.file?.fileName, file, checked.diagnostics);
    assert(ts.flattenDiagnosticMessageText(actual.messageText, '\n').includes(rule), checked.diagnostics);
    return { id, source, sha256: sha256(file), diagnostic, rule };
});

const targetApiVersion = '26';
// The SDK release path can emit a line-program index past EOF for dynamic import.
// Keep SDK debug info so the generated sample retains valid debug tables.
const compilerFlags = [
    '--extension=ts', '--merge-abc', '--opt-level=0', '--debug-info', '--enable-annotations',
    `--target-api-version=${targetApiVersion}`,
];
const bytecodeVersion = run(compiler, [`--target-api-version=${targetApiVersion}`, '--target-bc-version'], corpus);
// The SDK disassembler's version action prints the report and exits with status 1.
const disassemblerVersion = run(disassembler, ['--version'], reports, 1);
assert(disassemblerVersion.includes(`Bytecode version ${bytecodeVersion}`), 'SDK disassembler version mismatch');
const compiledSources = path.join(reports, 'sources');
const printer = ts.createPrinter();
const compilerHost = ts.createCompilerHost(options);
const checker = positive.program.getTypeChecker();
const sendableSources = new Set();
const annotationSources = new Set();
for (const file of inputFiles) {
    const source = positive.program.getSourceFile(file);
    const relative = path.relative(corpus, file).split(path.sep).join('/');
    const output = path.join(compiledSources, relative);
    const annotations = ts.getAnnotationTransformer();
    const transformAnnotations = context => {
        const transform = annotations(context);
        return root => {
            const lowered = transform(root);
            if (lowered !== root) annotationSources.add(relative);
            return lowered;
        };
    };
    const transformSendable = context => {
        const visitor = node => {
            if (ts.isClassDeclaration(node) && ts.getDecorators(node)?.some(
                decorator => ts.isIdentifier(decorator.expression) && decorator.expression.text === 'Sendable')) {
                sendableSources.add(relative);
                return processSendableClass(node);
            }
            return ts.visitEachChild(node, visitor, context);
        };
        return root => ts.visitNode(root, visitor);
    };
    // SDK annotation lowering needs the emit resolver for the original checked source.
    const transformed = ts.transformNodes(
        checker.getEmitResolver(source), compilerHost, ts.factory, options, [source],
        [transformAnnotations, transformSendable], false,
    );
    const lowered = transformed.transformed[0];
    fs.mkdirSync(path.dirname(output), { recursive: true });
    fs.writeFileSync(output, lowered === source ? source.text : printer.printFile(lowered));
    transformed.dispose();
}

const results = [];
for (const { id, entry, sources, features, expectedAnnotation } of coverage.cases) {
    const abc = `${id}.abc`;
    const disassembly = `${id}.pa`;
    const sourceList = path.join(reports, `${id}.files.txt`);
    // es2abc's merged-module list records the input, name, mode, source filename and package.
    const rows = sources.map(source => `${source};${source.slice(0, -4)};esm;${source};xda-arkts-fixtures`);
    fs.writeFileSync(sourceList, rows.join('\n') + '\n');
    run(compiler, [...compilerFlags, '--output', path.join(reports, abc), `@${sourceList}`], compiledSources);
    const bytes = fs.readFileSync(path.join(reports, abc));
    assert(bytes.length >= 16 && bytes.subarray(0, 8).equals(Buffer.from('PANDA\0\0\0')),
        `Invalid ABC output for ${id}`);
    assert.equal([...bytes.subarray(12, 16)].join('.'), bytecodeVersion, `ABC version for ${id}`);
    run(disassembler, ['--verbose', abc, disassembly], reports);
    const assembly = fs.readFileSync(path.join(reports, disassembly), 'latin1');
    assert(/^\.function /m.test(assembly), `No functions in SDK disassembly for ${id}`);
    if (sources.some(source => sendableSources.has(source))) {
        assert(/^\s+callruntime\.definesendableclass\b/m.test(assembly),
            `SDK compiler did not lower the Sendable class for ${id}`);
    }
    if (expectedAnnotation) {
        const { name, member, text } = expectedAnnotation;
        const moduleName = entry.slice(0, -4);
        const lines = assembly.split(/\r?\n/);
        assert(annotationSources.has(entry), `SDK did not transform the annotation for ${id}`);
        assert(lines.some(line => line.startsWith(`.record ${moduleName.replaceAll('/', '.')}.${name} {`)),
            `Missing SDK annotation declaration for ${id}`);
        const annotationLine = lines.indexOf(`L${moduleName}.${name}:`);
        assert(annotationLine >= 0, `Missing SDK annotation application for ${id}`);
        assert.equal(lines[annotationLine + 1]?.trim(), `panda.String ${member} { ${JSON.stringify(text)} }`,
            `SDK annotation value for ${id}`);
    }
    results.push({
        id, entry, features, expectedAnnotation,
        sources: sources.map(file => ({
            file,
            sha256: sha256(path.join(corpus, file)),
            compiledSha256: sha256(path.join(compiledSources, file)),
            sdkSendableTransform: sendableSources.has(file),
            sdkAnnotationTransform: annotationSources.has(file),
        })),
        abc, disassembly, abcSha256: sha256(path.join(reports, abc)),
        disassemblySha256: sha256(path.join(reports, disassembly)),
    });
}

fs.writeFileSync(path.join(reports, 'manifest.json'), JSON.stringify({
    schemaVersion: 1,
    sdkVersion: sdkInfo.version,
    targetApiVersion,
    checker: {
        typescriptVersion: ts.version, arktsVersion, etsAnnotationsEnable: options.etsAnnotationsEnable,
        typeDiagnostics: 0, lintDiagnostics: 0,
    },
    bytecodeVersion, compilerFlags, disassemblerVersion, disassemblerFlags: ['--verbose'],
    compilerSha256: sha256(compiler), disassemblerSha256: sha256(disassembler),
    cases: results, checkOnlyCases, negativeCases,
}, null, 2) + '\n');
console.log(`DevEco SDK ${sdkInfo.version}, ABC ${bytecodeVersion}, ${results.length} cases, ${inputFiles.size} ArkTS sources`);
console.log(`SDK checks passed for ${checkOnlyCases.length} check-only and ${negativeCases.length} negative cases`);

const xs = path.resolve(process.env.XS_BIN || path.join(os.homedir(), 'projs/xs/target-xda/release', 'xs' + executableSuffix));
const projection = path.join(repo, 'xs/tests/arkts_semantics.xs');
const observedMnemonics = new Set();
const summary = {
    schemaVersion: 1,
    xsSha256: sha256(xs),
    coverageManifestSha256: sha256(path.join(corpus, 'coverage.json')),
    passed: 0,
    failed: 0,
    totals: { methods: 0, instructions: 0, operands: 0, branches: 0, references: 0, handlers: 0 },
    cases: [],
};
for (const { id, abc, disassembly } of results) {
    const tsv = `${id}.xda.tsv`;
    const result = spawnSync(xs, [projection], {
        cwd: repo,
        input: fs.readFileSync(path.join(reports, abc)),
        encoding: 'utf8',
        timeout: 120_000,
        maxBuffer: 8 * 1024 * 1024,
    });
    fs.writeFileSync(path.join(reports, tsv), result.stdout ?? '');
    fs.writeFileSync(path.join(reports, `${id}.xda.stderr.txt`), result.stderr ?? '');
    try {
        if (result.error) throw result.error;
        assert.equal(result.status, 0, result.stderr || `XS failed (${result.signal ?? result.status})`);
        const stats = compareArkSemantics(fs.readFileSync(path.join(reports, disassembly)), result.stdout);
        for (const [metric, count] of Object.entries(stats)) summary.totals[metric] += count;
        const mnemonics = [...new Set(Array.from(result.stdout.matchAll(/^I\t\d+\t\d+\t([^\t\r\n]+)/gm), row => row[1]))].sort();
        for (const mnemonic of mnemonics) observedMnemonics.add(mnemonic);
        summary.cases.push({ id, tsv, stats, mnemonics });
        summary.passed++;
    } catch (error) {
        summary.cases.push({ id, tsv, error: error.message });
        summary.failed++;
        console.error(`${id}: ${error.message}`);
    }
}
summary.mnemonics = [...observedMnemonics].sort();
fs.writeFileSync(path.join(reports, 'summary.json'), JSON.stringify(summary, null, 2) + '\n');
console.log(`Semantic comparison ${summary.passed}/${results.length}: ${JSON.stringify(summary.totals)}`);
if (summary.failed > 0) process.exitCode = 1;
