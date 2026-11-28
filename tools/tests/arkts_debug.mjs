// Compare source positions and local variable lifetimes with the SDK ark_disasm.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { pathToFileURL } from 'node:url';
import { hexText, parseArkDisassembly, uint } from './arkts_semantics.mjs';

function position(text, sdk = false) {
    assert.match(text, /^-?\d+$/);
    const value = BigInt(text);
    let signed = value;
    if (sdk && value >= 0n && value <= 0xffffffffffffffffn) {
        // ark_disasm serializes its int32 source position through size_t.
        signed = BigInt.asIntN(value <= 0xffffffffn ? 32 : 64, value);
    }
    assert(signed >= -0x80000000n && signed <= 0x7fffffffn, `invalid source position ${text}`);
    return Number(signed);
}

function localRow(text) {
    const row = /^#\s+(\d+)\s+(\d+)\s+(-?\d+)\((?:[av]\d+|acc)\) (.*)$/.exec(text);
    assert(row, `unrecognized Ark local variable row ${text}`);
    const [, start, end, register, columns] = row;
    const nameType = columns.startsWith(' '.repeat(17))
        ? ['', columns.slice(17)]
        : /^(.*?) {3}(.*)$/.exec(columns.trimStart())?.slice(1);
    assert(nameType, `unrecognized Ark local name and type ${text}`);
    return [uint(start), uint(end), Number(register), ...nameType];
}

export function parseOfficialDebug(input) {
    const methods = new Map();
    let current;
    let section;
    const { declarations } = parseArkDisassembly(input, {
        indexOnly: true,
        visitMethodComment(method, text) {
            if (current?.offset !== method.offset) {
                current = { offset: method.offset, order: method.key, L: [], C: [], V: [] };
                methods.set(method.offset, current);
                section = '';
            }
            const stripped = text.trim();
            if (stripped === '#   LINE_NUMBER_TABLE:') section = 'L';
            else if (stripped === '#   COLUMN_NUMBER_TABLE:') section = 'C';
            else if (stripped === '#   LOCAL_VARIABLE_TABLE:') section = 'V';
            else if (section === 'L' || section === 'C') {
                const row = /^#\s+(line|column) (-?\d+): (\d+)$/.exec(stripped);
                assert(row && row[1] === (section === 'L' ? 'line' : 'column'),
                    `unrecognized Ark source position at ${method.key}: ${text}`);
                current[section].push([uint(row[3]), position(row[2], true)]);
            } else if (section === 'V' && stripped !== '#\t Start   End  Register           Name   Signature') {
                current.V.push(localRow(text));
            }
        },
    });
    for (const method of declarations.values()) {
        if (method.codeOffset && !methods.has(method.offset)) {
            methods.set(method.offset, { offset: method.offset, order: method.key, L: [], C: [], V: [] });
        }
    }
    return methods;
}

function parseProjection(text) {
    const methods = new Map();
    for (const line of text.split('\n')) {
        if (!line) continue;
        const [kind, offsetText, ...fields] = line.split('\t');
        const offset = uint(offsetText);
        if (kind === 'M') {
            assert.equal(fields.length, 0, line);
            assert(!methods.has(offset), `duplicate xda method offset ${offset}`);
            methods.set(offset, { L: [], C: [], V: [] });
            continue;
        }
        const method = methods.get(offset);
        assert(method, `debug record before method ${offset}`);
        if (kind === 'L' || kind === 'C') {
            assert.equal(fields.length, 2, line);
            method[kind].push([uint(fields[0]), position(fields[1])]);
        } else {
            assert.equal(kind, 'V', line);
            assert.equal(fields.length, 5, line);
            assert.match(fields[2], /^-?\d+$/);
            method.V.push([uint(fields[0]), uint(fields[1]), Number(fields[2]), hexText(fields[3]), hexText(fields[4])]);
        }
    }
    return methods;
}

export function compareArkDebug(input, projection) {
    const expected = parseOfficialDebug(input);
    const actual = parseProjection(projection);
    const counts = { methods: expected.size, lines: 0, columns: 0, locals: 0 };
    for (const [offset, method] of expected) {
        const candidate = actual.get(offset);
        const context = `${method.order} (0x${offset.toString(16)})`;
        assert(candidate, `missing xda method ${context}`);
        assert.deepEqual(candidate.L, method.L, `line table: ${context}`);
        assert.deepEqual(candidate.C, method.C, `column table: ${context}`);
        assert.deepEqual(candidate.V, method.V, `local variable table: ${context}`);
        counts.lines += method.L.length;
        counts.columns += method.C.length;
        counts.locals += method.V.length;
        actual.delete(offset);
    }
    assert.equal(actual.size, 0, `unexpected xda method offsets: ${[...actual.keys()].slice(0, 10)}`);
    return counts;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
    const [, , official, projection] = process.argv;
    assert(official && projection, 'usage: node tools/tests/arkts_debug.mjs official.pa xda.debug.tsv');
    console.log(JSON.stringify(compareArkDebug({ path: official }, fs.readFileSync(projection, 'utf8'))));
}
