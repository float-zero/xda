import assert from 'node:assert/strict';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { compareArkSemantics, parseArkDisassembly } from './arkts_semantics.mjs';

const hex = text => Buffer.from(text).toString('hex');
const actual = [
    ['M', hex('L_GLOBAL;'), hex('main'), 2, 1, 20],
    ['I', 0, 2, 'lda', 'r:2'],
    ['I', 2, 2, 'jmp', 'b:0'],
    ['I', 4, 3, 'lda.str', `s:${hex('a"b, 🌞\\  \n')}:${4}`],
    ['I', 7, 5, 'definefunc', 'i:0:1:0:8', `m:${hex('L_GLOBAL;.target')}:5`, 'i:0:0:0:8'],
    ['I', 12, 4, 'createarraywithbuffer', 'i:0:0:0:8', 'l:128:6'],
    ['I', 16, 2, 'ldlexvar', 'i:0:1:0:4', 'i:0:12:0:4'],
    ['I', 18, 1, 'return'],
    ['I', 19, 1, 'returnundefined'],
    ['E', 0, 18, 19, 20, `t:${hex('Lstd/core/Error;')}`],
    ['Z'],
    ['M', hex('L_GLOBAL;'), hex('target'), 0, 0, 1],
    ['I', 0, 1, 'returnundefined'],
    ['Z'],
].map(row => row.join('\t')).join('\n');

const listing = `
0 0x80 { u82 [ 1 23 ]}
1 0x90 { u82 [ 12 3 ]}
.function any target() <static> { # offset: 0xc8, code offset: 0x1c0
 returnundefined # offset: 0x1c4, [NONE]...[0x65]
}
.function any main(any a0) <static> { # offset: 0xc0, code offset: 0x100
first:
 lda a0 # offset: 0x104, [V8].....[0x60 0x02]
 jmp first # offset: 0x106, [IMM8].....[0x4d 0xfe]
 lda.str "a"b, SUN\\${'  '}
" # offset: 0x108, [ID16].....[0x3e 0x04 0x00]
 definefunc 1, target:(), 0x0 # offset: 0x10b, [IMM8_ID16_IMM8]...[0x33 0x01 0x05 0x00 0x00]
 createarraywithbuffer 0x0, {u82[ 1  23 ]} # offset: 0x110, [IMM8_ID16]...[0x06 0x00 0x06 0x00]
 ldlexvar 0x1, 0xc # offset: 0x114, [IMM4_IMM4]...[0x3c 0xc1]
stop:
 return # offset: 0x116, [NONE]...[0x64]
handler:
 returnundefined # offset: 0x117, [NONE]...[0x65]
:
 .catch std.core.Error, first, stop, handler, handler_end_label_0_0
}
`;
const oracle = (text, cesu8 = Buffer.from([0xed, 0xa0, 0xbc, 0xed, 0xbc, 0x9e])) => {
    const [before, after] = text.split('SUN');
    return Buffer.concat([Buffer.from(before), cesu8, Buffer.from(after)]);
};
const expected = { methods: 2, instructions: 9, operands: 10, branches: 1, references: 3, handlers: 1 };
assert.deepEqual(compareArkSemantics(oracle(listing), actual), expected);
assert.deepEqual(compareArkSemantics(oracle(listing.replaceAll('first', 'replacement')), actual), expected);
const loneSurrogate = oracle(listing, Buffer.from([0xed, 0xa0, 0x80]));
const loneProjection = actual.replace(hex('🌞'), 'eda080');
assert.deepEqual(compareArkSemantics(loneSurrogate, loneProjection), expected);
assert.throws(() => compareArkSemantics(loneSurrogate, loneProjection.replace('eda080', 'eda081')), /operand 1/);
const scratch = mkdtempSync(join(tmpdir(), 'arkts-semantics-'));
try {
    const official = { path: join(scratch, 'official.pa') };
    const projection = { path: join(scratch, 'xda.tsv') };
    const original = oracle(listing);
    const surrogate = original.indexOf(Buffer.from([0xed, 0xa0, 0xbc]));
    const padding = Buffer.alloc(8 * 1024 * 1024 - surrogate - 2, 0x20);
    padding[0] = 0x23;
    padding[padding.length - 1] = 0x0a;
    writeFileSync(official.path, Buffer.concat([padding, original]));
    writeFileSync(projection.path, actual);
    assert.deepEqual(compareArkSemantics(official, projection), expected);
    const index = parseArkDisassembly(official, { indexOnly: true, retainInstructions: false });
    assert.deepEqual([...index.declarations.keys()], ['target/0', 'main/1']);
    assert.equal(index.methods.size, 0);
} finally {
    rmSync(scratch, { recursive: true, force: true });
}
const quotes = listing.replace('{ u82 [ 1 23 ]}', '{ 2 [ string:"quot", string:""", ]}')
    .replace('{u82[ 1  23 ]}', '{2[ string:"quot", string:""", ]}');
assert.deepEqual(compareArkSemantics(oracle(quotes), actual), expected);
assert.throws(() => compareArkSemantics(oracle(quotes.replace('string:""", ]} #', 'string:"-", ]} #')), actual), /operand 2/);
const grammar = 'gestureConfig:{tapLayout:"four"|"nine", item:"]}", more:([}';
const opaque = listing.replace('{ u82 [ 1 23 ]}', `{ 1 [ string:"${grammar}", ]}`)
    .replace('{u82[ 1  23 ]}', `{ 1 [ string:"${grammar}", ]}`);
assert.deepEqual(compareArkSemantics(oracle(opaque), actual), expected);
assert.throws(() => compareArkSemantics(oracle(opaque.replace('item:"]}", more:([}", ]} #', 'item:"]}", more:((}", ]} #')), actual), /operand 2/);

for (const [before, after, diagnostic] of [
    ['r:2', 'r:1', /operand 1/],
    ['b:0', 'b:18', /operand 1/],
    [hex('a"b, 🌞\\  \n'), hex('a"b, 🌛\\  \n'), /operand 1/],
    [hex('a"b, 🌞\\  \n'), hex('a"b, 🌞\\\n'), /operand 1/],
    [':4\nI\t7', ':5\nI\t7', /encoded reference index/],
    [hex('L_GLOBAL;.target'), hex('L_GLOBAL;.other'), /operand 2/],
    ['l:128:6', 'l:144:6', /operand 2/],
    ['i:0:12:0:4', 'i:0:13:0:4', /encoded immediate/],
    ['\t19\t20\tt:', '\t19\t19\tt:', /exception handlers/],
    ['I\t18\t1\treturn\n', '', /noncontiguous XDA/],
]) {
    assert.notEqual(actual.replace(before, after), actual);
    assert.throws(() => compareArkSemantics(oracle(listing), actual.replace(before, after)), diagnostic);
}
assert.throws(() => compareArkSemantics(oracle(listing.replace('jmp first', 'jmp stop')), actual), /operand 1/);
assert.throws(() => compareArkSemantics(oracle(listing.replace('1  23', '12  3')), actual), /operand 2/);
assert.throws(() => compareArkSemantics(oracle(listing.replace(' return # offset: 0x116, [NONE]...[0x64]\n', '')), actual), /noncontiguous Ark/);
assert.throws(() => compareArkSemantics(oracle(listing.replace(/\.function any target\(\)[\s\S]*?\n}\n/, '')), actual), /code method identities/);

const floatListing = `.function any floating() { # offset: 0x0010, code offset: 0x0020
 fldai 1.312500e+01 # offset: 0x0024, [IMM64]...[0x63 0x00 0x00 0x00 0x00 0x00 0x40 0x2a 0x40]
}`;
const floatActual = `M\t${hex('L_GLOBAL;')}\t${hex('floating')}\t0\t0\t9\nI\t0\t9\tfldai\ti:${0x402a4000}:0:0:64\nZ\n`;
assert.equal(compareArkSemantics(Buffer.from(floatListing), floatActual).instructions, 1);
assert.throws(() => compareArkSemantics(Buffer.from(floatListing.replace('1.312500', '1.312501')), floatActual), /floating operand/);
assert.throws(() => compareArkSemantics(Buffer.from(floatListing), floatActual.replace(':0:0:64', ':1:0:64')), /encoded immediate/);

const halfway = floatListing.replace('1.312500e+01', '3.227112e+04').replace('0x00 0x00 0x40 0x2a 0x40', '0x00 0xc8 0x83 0xdf 0x40');
const halfwayActual = floatActual.replace(String(0x402a4000), String(0x40df83c8));
assert.equal(compareArkSemantics(Buffer.from(halfway), halfwayActual).instructions, 1);
assert.throws(() => compareArkSemantics(Buffer.from(halfway.replace('3.227112', '3.227113')), halfwayActual), /floating operand/);
console.log('Ark semantic comparison checks passed');
