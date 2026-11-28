import assert from 'node:assert/strict';
import { compareArkMetadata } from './arkts_metadata.mjs';

const hex = text => Buffer.from(text).toString('hex');
const owner = hex('Lfixture/Entry;');
const external = hex('Lpanda/String;');
const readMethod = (name, offset, code, args, isStatic = 1, foreign = 0, record = owner) =>
    ['F', record, hex(name), offset, code, args, isStatic, foreign];

const literal = '{ 7 [ string:"read", method:#~@0>#read, method_affiliate:0, string:"make", method:#~@0<#make, method_affiliate:1, i32:1, ]}';
const moduleEntries = [
    ['REGULAR_IMPORT', { local_name: 'fixture', import_name: 'default', module_request: './support' }, 0, 0],
    ['NAMESPACE_IMPORT', { local_name: 'namespace', module_request: './package' }, 1, '-'],
    ['LOCAL_EXPORT', { local_name: 'fixture', export_name: 'fixture' }, '-', 0],
    ['LOCAL_EXPORT', { local_name: 'fixture', export_name: 'renamed' }, '-', 0],
    ['INDIRECT_EXPORT', { export_name: 'again', import_name: 'value', module_request: './support' }, 0, '-'],
    ['STAR_EXPORT', { module_request: './package' }, 1, '-'],
];
let offset = 0x104;
const program = [
    ['defineclasswithbuffer 0x0, fixture.Entry.#~@0=#Item:(), ' + literal + ', 0x0, v9',
        'IMM8_ID16_ID16_IMM16_V8', [0x35, 0, 1, 0, 2, 0, 0, 0, 9]],
    ['sta v0', 'V8', [0x61, 0]],
    ['ldobjbyname 0x0, "prototype"', 'IMM8_ID16', [0x42, 0, 3, 0]],
    ['sta v1', 'V8', [0x61, 1]],
    ['lda.str "name"', 'ID16', [0x3e, 4, 0]],
    ['sta v2', 'V8', [0x61, 2]],
    ['lda v1', 'V8', [0x60, 1]],
    ['definemethod 0x0, fixture.Entry.#~@0>#name:(), 0x0', 'IMM8_ID16_IMM8', [0x34, 0, 5, 0, 0]],
    ['sta v3', 'V8', [0x61, 3]],
    ['definegettersetterbyvalue v1, v2, v3, v4', 'V8_V8_V8_V8', [0xbc, 1, 2, 3, 4]],
    ['returnundefined', 'NONE', [0x65]],
].map(([text, format, bytes]) => {
    const line = ` ${text} # offset: 0x${offset.toString(16)}, [${format}]...[0x${bytes.map(b => b.toString(16).padStart(2, '0')).join(' 0x')}]`;
    offset += bytes.length;
    return line;
}).join('\n');

function methodListing(name, offset, code, args = '', programBody = '') {
    const metadata = code ? `<static> { # offset: 0x${offset.toString(16)}, code offset: 0x${code.toString(16)}`
        : `<external> { # offset: 0x${offset.toString(16)}, <no code>`;
    const body = programBody || (code ? ` returnundefined # offset: 0x${(code + 4).toString(16)}, [NONE]...[0x65]` : '');
    return `.function any ${name}(${args}) ${metadata}\n${body}\n}`;
}

const listing = `# LITERALS
0 0x80 ${literal}
1 0x90 { 6 [
 MODULE_REQUEST_ARRAY: {
  0 : ./support,
  1 : ./package,
 };
 ${moduleEntries.map(([kind, names]) => `ModuleTag: ${kind}, ${Object.entries(names).map(([key, value]) => `${key}: ${value}`).join(', ')};`).join('\n ')}
]}
# RECORDS
.record fixture.Entry { # offset: 0x50, size: 0x30 (48)
 u32 moduleRecordIdx = 0x90 # offset: 0x60
}
.record panda.String <external>
# METHODS
${methodListing('fixture.Entry.main', 0xa0, 0x100, '', program)}
${methodListing('fixture.Entry.#~@0=#Item', 0xa4, 0x200)}
${methodListing('fixture.Entry.#~@0>#read', 0xa8, 0x210)}
${methodListing('fixture.Entry.#~@0<#make', 0xac, 0x220, 'any a0')}
${methodListing('fixture.Entry.#~@0>#name', 0xb0, 0x230)}
${methodListing('panda.String.external', 0xb4, 0, 'panda.String a0')}
`;

const bindingOrdinals = new Map();
const rows = [
    ['R', owner, 0x50, 0],
    ['R', external, 0x70, 1],
    ['P', owner, hex('moduleRecordIdx'), 0x60, hex('u32')],
    readMethod('main', 0xa0, 0x100, 0),
    readMethod('#~@0=#Item', 0xa4, 0x200, 0),
    readMethod('#~@0>#read', 0xa8, 0x210, 0),
    readMethod('#~@0<#make', 0xac, 0x220, 1),
    readMethod('#~@0>#name', 0xb0, 0x230, 0),
    readMethod('external', 0xb4, 0, 0, 0, 1, external),
    ['C', 0xa0, 0, 'normal', 0xa4, 0x80],
    ['B', 0xa4, 0xa4, 'constructor', hex('#~@0=#Item')],
    ['B', 0xa4, 0xa8, 'instance', hex('read')],
    ['B', 0xa4, 0xac, 'static', hex('make')],
    ['B', 0xa4, 0xb0, 'instance-getter', hex('name')],
    ['MODULE', owner, 0x90],
    ['REQUEST', owner, 0, hex('./support')],
    ['REQUEST', owner, 1, hex('./package')],
    ...moduleEntries.map(([kind, names, requestIndex, slot]) => {
        const ordinal = bindingOrdinals.get(kind) ?? 0;
        bindingOrdinals.set(kind, ordinal + 1);
        return ['BINDING', owner, kind, ordinal, requestIndex, hex(names.module_request ?? ''),
            hex(names.local_name ?? ''), hex(names.import_name ?? ''), hex(names.export_name ?? ''), slot];
    }),
];

const projection = list => list.map(row => row.join('\t')).join('\n');
const compare = (ref, list) => compareArkMetadata(Buffer.from(ref), projection(list));
const stats = { records: 2, fields: 1, methods: 6, classes: 1, members: 4, modules: 1, requests: 2, bindings: 6 };
assert.deepEqual(compare(listing, rows), stats);
assert.deepEqual(compare(listing, [...rows].reverse()), stats);

const getterListing = listing.replaceAll('method:#~@0>#read', 'getter:#~@0>#read');
const getterRows = rows.map(row => row[0] === 'B' && row[2] === 0xa8
    ? [row[0], row[1], row[2], 'instance-getter', row[4]] : row);
assert.deepEqual(compare(getterListing, getterRows), stats);
assert.throws(() => compare(getterListing, rows), /member roles/);

function mutate(test, column, value, error) {
    const changed = rows.map(row => test(row) ? row.map((item, index) => index === column ? value : item) : row);
    assert.notEqual(projection(changed), projection(rows));
    assert.throws(() => compare(listing, changed), error);
}

mutate(row => row[0] === 'R' && row[1] === owner, 2, 0x51, /record offset/);
mutate(row => row[0] === 'R' && row[1] === external, 3, 0, /record linkage/);
mutate(row => row[0] === 'P', 4, hex('u8'), /record field identities, offsets and types/);
mutate(row => row[0] === 'F' && row[5] === 1, 4, 0x221, /code offset/);
mutate(row => row[0] === 'F' && row[5] === 1, 5, 2, /argument count/);
mutate(row => row[0] === 'C', 3, 'sendable', /class definition kind/);
mutate(row => row[0] === 'C', 5, 0x90, /class literal/);
mutate(row => row[0] === 'B' && row[3] === 'instance-getter', 3, 'instance-setter', /member roles/);
mutate(row => row[0] === 'MODULE', 2, 0x80, /module owners/);
mutate(row => row[0] === 'REQUEST' && row[2] === 1, 3, hex('./other'), /module requests/);
mutate(row => row[0] === 'BINDING' && row[2] === 'NAMESPACE_IMPORT', 4, 0, /request index/);
mutate(row => row[0] === 'BINDING' && row[2] === 'LOCAL_EXPORT' && row[3] === 1, 9, 1, /imports and exports/);
assert.throws(() => compare(listing.replace('export_name: again', 'export_name: missing'), rows), /imports and exports/);
assert.throws(() => compare(listing, rows.filter(row => row[0] !== 'B')), /member roles/);
assert.throws(() => compare(listing, rows.filter(row => row[0] !== 'F')), /method offsets/);
console.log('Ark metadata comparison checks passed');
