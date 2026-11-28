import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import {
    disassemblyLines, hexText, literalText, methodName, operands, parameterList,
    parseArkDisassembly, typeName, uint, unquote,
} from './arkts_semantics.mjs';

const stable = rows => rows.map(row => JSON.stringify(row)).sort();
const roleNames = new Set([
    'constructor', 'instance', 'static', 'instance-getter', 'instance-setter', 'static-getter', 'static-setter',
]);
const bindingColumns = new Map([
    ['REGULAR_IMPORT', ['local_name', 'import_name', 'module_request']],
    ['NAMESPACE_IMPORT', ['local_name', 'module_request']],
    ['LOCAL_EXPORT', ['local_name', 'export_name']],
    ['INDIRECT_EXPORT', ['export_name', 'import_name', 'module_request']],
    ['STAR_EXPORT', ['module_request']],
]);

function includeRecord(name) {
    return name !== '_GLOBAL' && !name.includes('[');
}

function register(token) {
    assert.match(token ?? '', /^[av]\d+$/);
    return token;
}

function methodReference(declarations, text) {
    const parts = /^(\S+):\((.*)\)$/.exec(text);
    assert(parts, `invalid Ark method reference ${text}`);
    const key = `${parts[1]}/${parameterList(parts[2]).length}`;
    const method = declarations.get(key);
    assert(method, `unknown Ark method reference ${key}`);
    return method;
}

function literalMembers(text, constructor, methodsByName, kind) {
    const content = /^\{\s*\d+\s*\[\s*(.*?)\s*\]\s*\}$/s.exec(text);
    assert(content, `invalid class literal for ${constructor.name}`);
    const tokens = operands(content[1].replace(/,\s*$/, ''));
    if (kind === 'sendable') {
        assert.match(tokens.pop() ?? '', /^lit_offset:0x[\da-f]+$/i);
    }
    const separator = /^i32:(\d+)$/.exec(tokens.pop());
    assert(separator, `invalid class method table for ${constructor.name}`);
    const instanceCount = uint(separator[1]);
    // ark_disasm prints a short method name in a literal and the qualified
    // constructor in the instruction. Their record prefix identifies the owner.
    const ownerPrefix = constructor.name.slice(0, constructor.name.lastIndexOf('.') + 1);
    const members = [];
    let entry = 0;
    for (let i = 0; i < tokens.length; i += 2, entry++) {
        const property = /^string:(.*)$/s.exec(tokens[i]);
        const value = tokens[i + 1] ?? '';
        const method = /^(method|generator_method|async_generator_method|getter|setter):(.+)$/s.exec(value);
        assert(property, `invalid class literal property for ${constructor.name}: ${tokens[i]}`);
        if (!method) {
            assert(/^(u1|i32|f64|string|accessor|lit_offset|null_value):/s.test(value),
                `invalid class literal value for ${constructor.name}: ${value}`);
            continue;
        }
        assert(/^method_affiliate:\d+$/.test(tokens[i + 2]), `missing class method affiliate for ${constructor.name}`);
        i++;
        const name = ownerPrefix + method[2];
        const entries = methodsByName.get(name) ?? [];
        assert.equal(entries.length, 1, `ambiguous or missing literal method ${name}`);
        const scope = entry < instanceCount ? 'instance' : 'static';
        const role = ['getter', 'setter'].includes(method[1]) ? `${scope}-${method[1]}` : scope;
        members.push([constructor.offset, entries[0].offset, role, unquote(property[1])]);
    }
    assert(instanceCount <= entry, `invalid instance member count for ${constructor.name}`);
    return members;
}

function classRoles(method, { declarations, methodsByName, literalOffsets }, { classes, members }) {
    if (!method.instructions.some(({ mnemonic }) => mnemonic === 'defineclasswithbuffer'
        || mnemonic === 'callruntime.definesendableclass')) return;
    let accumulator;
    const registers = new Map();
    // Preserve associations only within an unambiguous straight-line region.
    const entryPoints = new Set(method.catches.flatMap(handler => handler.labels.map(label => method.labels.get(label))));
    for (const instruction of method.instructions) {
        if (/^j/.test(instruction.mnemonic)) entryPoints.add(method.labels.get(instruction.operands.at(-1)));
    }
    for (const { pc, mnemonic, operands: args } of method.instructions) {
        if (entryPoints.has(pc)) {
            accumulator = undefined;
            registers.clear();
        }
        switch (mnemonic) {
            case 'defineclasswithbuffer':
            case 'callruntime.definesendableclass': {
                const kind = mnemonic === 'defineclasswithbuffer' ? 'normal' : 'sendable';
                const constructor = methodReference(declarations, args[1]);
                const literal = literalText(args[2]);
                const offsets = literalOffsets.get(literal) ?? [];
                assert(offsets.length > 0, `official definition has undeclared class literal for ${constructor.name}`);
                classes.set(`${method.offset}/${pc}`, { kind, constructor: constructor.offset, offsets });
                const name = constructor.name.slice(constructor.name.lastIndexOf('.') + 1);
                members.push([constructor.offset, constructor.offset, 'constructor', name]);
                members.push(...literalMembers(args[2], constructor, methodsByName, kind));
                accumulator = { constructor: constructor.offset, scope: 'static' };
                break;
            }
            case 'sta':
                registers.set(register(args[0]), accumulator);
                break;
            case 'lda':
                accumulator = registers.get(register(args[0]));
                break;
            case 'mov':
                registers.set(register(args[0]), registers.get(register(args[1])));
                break;
            case 'ldobjbyname':
                accumulator = accumulator?.scope === 'static' && args[1] === '"prototype"'
                    ? { constructor: accumulator.constructor, scope: 'instance' } : undefined;
                break;
            case 'lda.str':
                accumulator = { property: unquote(args[0]) };
                break;
            case 'definemethod':
                accumulator = { method: methodReference(declarations, args[1]).offset };
                break;
            case 'stownbyname':
            case 'stownbynamewithnameset':
            case 'definepropertybyname':
            case 'definefieldbyname': {
                const receiver = registers.get(register(args[2]));
                if (accumulator?.method && receiver?.scope) {
                    members.push([receiver.constructor, accumulator.method, receiver.scope, unquote(args[1])]);
                }
                break;
            }
            case 'stownbyvalue':
            case 'stownbyvaluewithnameset':
            case 'callruntime.definefieldbyvalue': {
                const receiver = registers.get(register(args.at(-2)));
                const key = registers.get(register(args.at(-1)));
                if (accumulator?.method && receiver?.scope && key?.property !== undefined) {
                    members.push([receiver.constructor, accumulator.method, receiver.scope, key.property]);
                }
                break;
            }
            case 'definegettersetterbyvalue': {
                const receiver = registers.get(register(args[0]));
                const key = registers.get(register(args[1]));
                if (receiver?.scope && key?.property !== undefined) {
                    for (const [index, kind] of [[2, 'getter'], [3, 'setter']]) {
                        const target = registers.get(register(args[index]));
                        if (target?.method) members.push([receiver.constructor, target.method, `${receiver.scope}-${kind}`, key.property]);
                    }
                }
                accumulator = undefined;
                break;
            }
            case 'jmp':
            case 'return':
            case 'returnundefined':
            case 'throw':
            case 'throw.notexists':
            case 'throw.patternnoncoercible':
            case 'throw.deletesuperproperty':
            case 'throw.constassignment':
                registers.clear();
                accumulator = undefined;
                break;
            default:
                accumulator = undefined;
        }
    }
}

function bindingValues(text, names) {
    const tail = names.map((name, i) => `${i === 0 ? '' : ',\\s*'}${name}:\\s*(.*?)`).join('');
    const parsed = new RegExp(`^${tail};$`).exec(text);
    assert(parsed, `invalid Ark module binding ${text}`);
    return Object.fromEntries(names.map((name, i) => [name, parsed[i + 1]]));
}

function parseModuleArrays(lines) {
    const arrays = new Map();
    for (let i = 0; i < lines.length; i++) {
        const header = /^\d+\s+(0x[\da-f]+)\s+\{\s*(\d+)\s*\[$/.exec(lines[i]);
        if (!header || lines[i + 1] !== 'MODULE_REQUEST_ARRAY: {') continue;
        const offset = uint(header[1]), bindingCount = uint(header[2]);
        assert(!arrays.has(offset), `duplicate Ark module array offset ${offset}`);
        i += 2;
        const requests = [];
        while (lines[i] !== '};') {
            const entry = /^(\d+)\s*:\s*(.*?)(?:,)?$/.exec(lines[i++] ?? '');
            assert(entry && uint(entry[1]) === requests.length, `invalid module request at ${offset}`);
            requests.push(entry[2]);
        }
        const bindings = [], kindCount = new Map();
        let local, exportSlot = -1;
        for (i++; lines[i] !== ']}'; i++) {
            const entry = /^ModuleTag:\s*(\w+),\s*(.+)$/.exec(lines[i] ?? '');
            assert(entry && bindingColumns.has(entry[1]), `invalid module tag at ${offset}: ${lines[i]}`);
            const kind = entry[1];
            const names = bindingValues(entry[2], bindingColumns.get(kind));
            const index = kindCount.get(kind) ?? 0;
            kindCount.set(kind, index + 1);
            let slot = null;
            if (kind === 'LOCAL_EXPORT') {
                if (local !== names.local_name) exportSlot++;
                local = names.local_name;
                slot = exportSlot;
            }
            if (kind === 'REGULAR_IMPORT') slot = index;
            const request = names.module_request ?? '';
            const candidates = Object.hasOwn(names, 'module_request')
                ? requests.flatMap((value, idx) => value === request ? [idx] : []) : [null];
            assert(candidates.length > 0, `module binding refers to missing request at ${offset}: ${request}`);
            bindings.push({ kind, index, candidates, request, local: names.local_name ?? '',
                imported: names.import_name ?? '', exported: names.export_name ?? '', slot });
        }
        assert.equal(bindings.length, bindingCount, `Ark module binding count at ${offset}`);
        arrays.set(offset, { requests, bindings });
    }
    return arrays;
}

function recordMetadata(lines) {
    const records = new Map(), modules = new Map(), fields = [];
    const fieldOffset = /\s+#\s*offset:\s*(0x[\da-f]+)$/i;
    let owner;
    for (let index = 0; index < lines.length; index++) {
        let line = lines[index];
        if (line === '}') owner = undefined;
        if (line.startsWith('.record ')) {
            const header = /^\.record\s+(\S+)\s+(.+)$/.exec(line);
            assert(header, `invalid record declaration ${line}`);
            const [, name, attrs] = header;
            const foreign = /<[^>]*\bexternal\b[^>]*>/.test(attrs);
            const offsetText = /\{\s*#\s*offset:\s*(0x[\da-f]+)\b/i.exec(attrs);
            assert(foreign || offsetText, `expected verbose Ark record offset for ${name}`);
            assert(!records.has(name), `duplicate Ark record ${name}`);
            records.set(name, [offsetText ? uint(offsetText[1]) : null, foreign]);
            owner = foreign ? undefined : name;
            continue;
        }
        if (!owner || !line || line.startsWith('#')) continue;
        while (!fieldOffset.test(line) && index + 1 < lines.length && !/^\}|^\.record\s/.test(lines[index + 1])) {
            line += `\n${lines[++index]}`;
        }
        const field = /^(\S+)\s+(.+?)(?:\s*=.*?|\s+<.*?)?\s+#\s*offset:\s*(0x[\da-f]+)$/is.exec(line);
        assert(field, `expected verbose Ark field in ${owner}: ${line}`);
        fields.push([owner, field[2], uint(field[3]), field[1]]);
        const module = /^u32\s+moduleRecordIdx\s*=\s*(0x[\da-f]+)\b/i.exec(line);
        if (owner && module) {
            assert(!modules.has(owner), `duplicate module record index for ${owner}`);
            modules.set(owner, uint(module[1]));
        }
    }
    return { records, fields, modules };
}

const optionalNumber = value => value === '-' ? null : uint(value);
const baseName = value => value.split(/[/\\]/).at(-1);

function readProjection(text) {
    const records = new Map(), methods = new Map(), classes = new Map(), declaredFields = [], members = [];
    const modules = new Map(), requests = [], bindings = [];
    for (const line of text.replace(/\r?\n$/, '').split(/\r?\n/)) {
        const [kind, ...fields] = line.split('\t');
        switch (kind) {
            case 'R': {
                assert.equal(fields.length, 3, line);
                const name = typeName(hexText(fields[0])), foreign = fields[2];
                assert(/^[01]$/.test(foreign), line);
                if (!includeRecord(name)) break;
                assert(!records.has(name), line);
                records.set(name, [uint(fields[1]), foreign === '1']);
                break;
            }
            case 'F': {
                assert.equal(fields.length, 7, line);
                const [owner, method, id, code, args, isStatic, foreign] = fields;
                const offset = uint(id);
                assert(!methods.has(offset), line);
                assert(/^[01]$/.test(isStatic) && /^[01]$/.test(foreign), line);
                methods.set(offset, { name: methodName(hexText(owner), hexText(method)), codeOffset: uint(code), args: uint(args),
                    isStatic: isStatic === '1', foreign: foreign === '1' });
                break;
            }
            case 'P': {
                assert.equal(fields.length, 4, line);
                const [owner, name, offset, type] = fields;
                const record = typeName(hexText(owner));
                if (includeRecord(record)) declaredFields.push([record, baseName(hexText(name)), uint(offset), typeName(hexText(type))]);
                break;
            }
            case 'C': {
                assert.equal(fields.length, 5, line);
                const [enclosing, pc, classKind, constructor, literal] = fields;
                const key = `${uint(enclosing)}/${uint(pc)}`;
                assert(!classes.has(key) && ['normal', 'sendable'].includes(classKind), line);
                classes.set(key, { kind: classKind, constructor: uint(constructor), literal: uint(literal) });
                break;
            }
            case 'B':
                assert(fields.length === 4 && roleNames.has(fields[2]), line);
                members.push([uint(fields[0]), uint(fields[1]), fields[2], hexText(fields[3])]);
                break;
            case 'MODULE': {
                assert.equal(fields.length, 2, line);
                const name = typeName(hexText(fields[0]));
                assert(!modules.has(name), line);
                modules.set(name, uint(fields[1]));
                break;
            }
            case 'REQUEST':
                assert.equal(fields.length, 3, line);
                requests.push([typeName(hexText(fields[0])), uint(fields[1]), hexText(fields[2])]);
                break;
            case 'BINDING': {
                assert(fields.length === 9 && bindingColumns.has(fields[1]), line);
                const [owner, tag, index, requestIndex, request, local, imported, exported, slot] = fields;
                bindings.push({ owner: typeName(hexText(owner)), kind: tag, index: uint(index), requestIndex: optionalNumber(requestIndex),
                    request: hexText(request), local: hexText(local), imported: hexText(imported), exported: hexText(exported), slot: optionalNumber(slot) });
                break;
            }
            default:
                assert.fail(`unrecognized XDA metadata row: ${line}`);
        }
    }
    return { records, methods, classes, fields: declaredFields, members, modules, requests, bindings };
}

function compareModules(modules, arrays, xda) {
    assert.deepEqual(stable([...xda.modules]), stable([...modules]), 'module owners and literal offsets');
    assert.deepEqual([...new Set(modules.values())].sort(), [...arrays.keys()].sort(), 'module array ownership');
    const requestRows = [], bindingRows = [];
    const bindings = new Map();
    for (const { requestIndex, ...binding } of xda.bindings) {
        const key = JSON.stringify([binding.owner, binding.kind, binding.index]);
        assert(!bindings.has(key), `duplicate XDA module binding ${key}`);
        bindings.set(key, requestIndex);
        bindingRows.push(Object.values(binding));
    }
    const expectedRows = [];
    for (const [owner, offset] of modules) {
        const { requests, bindings: entries } = arrays.get(offset);
        requests.forEach((specifier, index) => requestRows.push([owner, index, specifier]));
        for (const { candidates, ...entry } of entries) {
            const key = JSON.stringify([owner, entry.kind, entry.index]);
            assert(candidates.includes(bindings.get(key)), `module request index mismatch for ${key}`);
            expectedRows.push([owner, ...Object.values(entry)]);
        }
    }
    assert.deepEqual(stable(xda.requests), stable(requestRows), 'module requests');
    assert.deepEqual(stable(bindingRows), stable(expectedRows), 'module imports and exports');
}

export function compareArkMetadata(input, xdaText) {
    const { declarations, literals } = parseArkDisassembly(input, { requireCode: false, indexOnly: true });
    const methodsByName = new Map();
    for (const method of declarations.values()) {
        const entries = methodsByName.get(method.name) ?? [];
        entries.push(method);
        methodsByName.set(method.name, entries);
    }
    const literalOffsets = new Map();
    for (const [offset, text] of literals) {
        const entries = literalOffsets.get(text) ?? [];
        entries.push(offset);
        literalOffsets.set(text, entries);
    }
    const expected = { classes: new Map(), members: [] };
    const index = { declarations, methodsByName, literalOffsets };
    const literalLines = [], recordLines = [];
    let section = 'header';
    for (const raw of disassemblyLines(input)) {
        const line = raw.trim();
        if (line === '# LITERALS' && section === 'header') section = 'literals';
        else if (line === '# RECORDS' && section === 'literals') section = 'records';
        else if (line === '# METHODS' && section === 'records') {
            section = 'methods';
            break;
        } else if (section === 'literals') literalLines.push(line);
        else if (section === 'records') recordLines.push(line);
    }
    assert.equal(section, 'methods', 'expected Ark literal, record and method sections');
    const { records, fields, modules } = recordMetadata(recordLines);
    assert(records.size > 0 || declarations.size > 0, 'official disassembly contains no record or method metadata');
    const actual = readProjection(xdaText);

    assert.deepEqual([...actual.records.keys()].sort(), [...records.keys()].sort(), 'record identities');
    for (const [name, [offset, foreign]] of records) {
        const [actualOffset, actualForeign] = actual.records.get(name);
        assert.equal(actualForeign, foreign, `record linkage for ${name}`);
        if (offset !== null) assert.equal(actualOffset, offset, `record offset for ${name}`);
    }
    assert.deepEqual(stable(actual.fields), stable(fields), 'record field identities, offsets and types');

    const methods = new Map([...declarations.values()].map(method => [method.offset, method]));
    assert.equal(methods.size, declarations.size, 'unique Ark method offsets');
    assert.deepEqual([...actual.methods.keys()].sort(), [...methods.keys()].sort(), 'method offsets');
    for (const [offset, method] of methods) {
        const got = actual.methods.get(offset);
        assert.equal(got.name, method.name, `method identity at ${offset}`);
        assert.equal(got.codeOffset, method.codeOffset, `code offset for ${method.name}`);
        assert.equal(got.args + Number(!got.isStatic), method.args, `argument count for ${method.name}`);
        assert.equal(got.isStatic, method.isStatic, `static flag of ${method.name}`);
        assert.equal(got.foreign, method.foreign, `foreign flag of ${method.name}`);
    }

    parseArkDisassembly(input, {
        requireCode: false, retainInstructions: false,
        visitMethod: method => classRoles(method, index, expected),
    });
    assert.deepEqual([...actual.classes.keys()].sort(), [...expected.classes.keys()].sort(), 'class definition sites');
    for (const [key, classification] of expected.classes) {
        const got = actual.classes.get(key);
        assert.equal(got.kind, classification.kind, `class definition kind at ${key}`);
        assert.equal(got.constructor, classification.constructor, `class constructor at ${key}`);
        assert(classification.offsets.includes(got.literal), `class literal at ${key} does not match offset ${got.literal}`);
    }
    assert.deepEqual(stable(actual.members), stable(expected.members), 'class constructor and member roles');
    compareModules(modules, parseModuleArrays(literalLines), actual);
    return { records: records.size, fields: fields.length, methods: methods.size, classes: expected.classes.size, members: expected.members.length,
        modules: modules.size, requests: actual.requests.length, bindings: actual.bindings.length };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
    const [disassembly, projection] = process.argv.slice(2);
    assert(disassembly && projection && process.argv.length === 4, 'usage: node tools/tests/arkts_metadata.mjs official.pa xda.tsv');
    console.log(JSON.stringify(compareArkMetadata({ path: disassembly }, readFileSync(projection, 'utf8'))));
}
