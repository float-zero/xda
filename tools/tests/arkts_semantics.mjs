import assert from 'node:assert/strict';
import { closeSync, openSync, readSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

const utf8 = new TextDecoder('utf-8', { fatal: true, ignoreBOM: true });

// ark_disasm prints Panda's modified UTF-8 bytes directly, including CESU-8
// surrogate pairs. Reconstruct those code units before tokenizing its output.
export function decodeDisassembly(buffer, { modifiedNull = true } = {}) {
    const bytes = Buffer.isBuffer(buffer) ? buffer : Buffer.from(buffer);
    const out = [];
    for (let start = 0, i = 0; i < bytes.length; i++) {
        const first = bytes[i], second = bytes[i + 1], third = bytes[i + 2];
        const nul = modifiedNull && first === 0xc0 && second === 0x80;
        const surrogate = first === 0xed && second >= 0xa0 && second <= 0xbf
            && third >= 0x80 && third <= 0xbf;
        if (nul || surrogate) {
            out.push(utf8.decode(bytes.subarray(start, i)));
            out.push(nul ? '\0' : String.fromCharCode(0xd000 | (second & 0x3f) << 6 | (third & 0x3f)));
            i += nul ? 1 : 2;
            start = i + 1;
        }
        if (i === bytes.length - 1) {
            out.push(utf8.decode(bytes.subarray(start)));
        }
    }
    return out.join('');
}

const chunkSize = 8 * 1024 * 1024;

function* fileChunks(path) {
    const fd = openSync(path, 'r');
    try {
        const chunk = Buffer.allocUnsafe(chunkSize);
        for (let size; (size = readSync(fd, chunk, 0, chunk.length, null)) !== 0;) {
            yield chunk.subarray(0, size);
        }
    } finally {
        closeSync(fd);
    }
}

function* bufferChunks(buffer) {
    const bytes = Buffer.isBuffer(buffer) ? buffer : Buffer.from(buffer);
    for (let offset = 0; offset < bytes.length; offset += chunkSize) {
        yield bytes.subarray(offset, offset + chunkSize);
    }
}

export function* disassemblyLines(input) {
    const chunks = typeof input?.path === 'string' ? fileChunks(input.path) : bufferChunks(input);
    let pending;
    for (const chunk of chunks) {
        const end = chunk.lastIndexOf(0x0a);
        const complete = end < 0 ? chunk : chunk.subarray(0, end);
        const bytes = pending ? Buffer.concat([pending, complete]) : complete;
        if (end < 0) {
            pending = pending ? bytes : Buffer.from(bytes);
            continue;
        }
        yield* decodeDisassembly(bytes).split('\n');
        pending = end === chunk.length - 1 ? undefined : Buffer.from(chunk.subarray(end + 1));
    }
    if (pending) yield decodeDisassembly(pending);
}

export function uint(text) {
    assert.match(text, /^(?:[0-9]+|0x[\da-f]+)$/i);
    const value = Number(text);
    assert(Number.isSafeInteger(value), `invalid integer ${text}`);
    return value;
}

export function hexText(text) {
    assert.match(text, /^(?:[\da-f]{2})*$/);
    return decodeDisassembly(Buffer.from(text, 'hex'), { modifiedNull: false });
}

export function typeName(name) {
    if (/^L.*;$/.test(name)) return name.slice(1, -1).replaceAll('/', '.');
    return name;
}

export function methodName(owner, name) {
    const record = typeName(owner);
    return record === '_GLOBAL' || record.includes('[') ? name : `${record}.${name}`;
}

function referenceName(text) {
    const split = text.indexOf(';.');
    return split >= 0 ? methodName(text.slice(0, split + 1), text.slice(split + 2)) : text;
}

export function parameterList(text) {
    return text.trim() ? text.split(',').map(part => part.trim()) : [];
}

// Commas inside method signatures, strings and inline literal arrays do not
// delimit instruction operands. Record separators outside their nesting only.
export function operands(text) {
    if (!text) return [];
    if (text.startsWith('"') && text.endsWith('"') && !text.includes('",')) return [text];
    const pieces = [];
    let start = 0, depth = 0, quote = false;
    for (let i = 0; i < text.length; i++) {
        const char = text[i];
        if (quote) {
            if (char === '"' && /^(?:\s+"|\s*(?:[,}\]]|$))/.test(text.slice(i + 1))) quote = false;
        } else if (char === '"') {
            quote = true;
        } else if (char === '{' && /^\{\s*\w+\s*\[/.test(text.slice(i))) {
            // Ark emits at most one inline literal array per instruction.
            // Its unescaped string values may contain arbitrary delimiters.
            const close = [...text.slice(i).matchAll(/\]\s*\}/g)].at(-1);
            assert(close, `unclosed literal operand: ${text}`);
            i += close.index + close[0].length - 1;
        } else if ('{(['.includes(char)) {
            depth++;
        } else if ('})]'.includes(char)) {
            depth--;
            assert(depth >= 0, `unbalanced operand: ${text}`);
        } else if (char === ',' && depth === 0) {
            pieces.push(text.slice(start, i).trim());
            start = i + 1;
        }
    }
    assert(!quote && depth === 0, `unclosed operand: ${text}`);
    pieces.push(text.slice(start).trim());
    return pieces;
}

export function unquote(text) {
    assert.match(text, /^".*"$/s);
    return text.slice(1, -1);
}

export function literalText(text) {
    // Preserve contents of quoted strings while ignoring external whitespace.
    return JSON.stringify(text.match(/".*?"(?=\s+"|\s*[,\]])|[{}\[\],:]|[^"{}\[\],:\s]+/gs) ?? []);
}

const verboseInstruction = /^(.*?)\s+#\s*offset:\s*(0x[\da-f]+),\s*\[([\w]+)\]\.*\s*\[((?:0x[\da-f]{2}\s*)+)\]\s*$/is;

function encodedFields(format, raw) {
    const fields = format.split('_');
    let offset = 8;
    if (fields[0] === 'PREF') {
        fields.shift();
        offset += 8;
    }
    if (fields[0] === 'NONE') fields.shift();
    const result = fields.map(field => {
        const match = /^(V|IMM|ID)(4|8|16|32|64)$/.exec(field);
        assert(match, `unknown Ark instruction format ${format}`);
        const width = Number(match[2]);
        assert(offset + width <= raw.length * 8, `truncated Ark instruction format ${format}`);
        let bits = 0n;
        for (let i = 0; i < width; i++, offset++) {
            bits |= BigInt((raw[offset >> 3] >> (offset & 7)) & 1) << BigInt(i);
        }
        return { kind: match[1], width, bits };
    });
    assert.equal(offset, raw.length * 8, `byte coverage of Ark instruction format ${format}`);
    return result;
}

export function parseArkDisassembly(input, {
    requireCode = true, retainInstructions = true, indexOnly = false, visitMethod, visitMethodComment,
} = {}) {
    const methods = new Map();
    const declarations = new Map();
    const literals = new Map();
    let current;
    let codeMethods = 0;
    const lines = disassemblyLines(input);
    for (const firstLine of lines) {
        let text = firstLine.trim();
        if (!current) {
            if (/^\d+\s+0x[\da-f]+\s+\{/.test(text)) {
                text = firstLine.trimStart();
                while (!/\]\s*\}\s*$/.test(text)) {
                    const next = lines.next();
                    assert(!next.done, `unclosed Ark literal declaration: ${text}`);
                    text += `\n${next.value}`;
                }
            }
            const literal = /^(?:\d+)\s+(0x[\da-f]+)\s*(\{.*\})?\s*$/is.exec(text);
            if (literal) {
                const offset = uint(literal[1]);
                assert(!literals.has(offset), `duplicate Ark literal offset ${offset}`);
                literals.set(offset, literalText(literal[2] ?? ''));
            }
            if (!text.startsWith('.function ')) continue;
            const header = /^\.function\s+\S+\s+([^\s(]+)\(([^)]*)\).*?\{\s*#\s*offset:\s*(0x[\da-f]+),\s*(?:code offset:\s*(0x[\da-f]+)|<no code>)$/i.exec(text);
            assert(header, `expected verbose Ark function header: ${text}`);
            const args = parameterList(header[2]);
            args.forEach((arg, index) => assert.match(arg, new RegExp(`\\s+a${index}$`)));
            const key = `${header[1]}/${args.length}`;
            assert(!declarations.has(key), `duplicate Ark method ${key}`);
            const declaration = {
                key, name: header[1], args: args.length, offset: uint(header[3]), codeOffset: header[4] ? uint(header[4]) : 0,
                isStatic: /<[^>]*\bstatic\b[^>]*>/.test(text.slice(text.indexOf(')') + 1, text.lastIndexOf('{'))),
                foreign: /<[^>]*\bexternal\b[^>]*>/.test(text.slice(text.indexOf(')') + 1, text.lastIndexOf('{'))),
            };
            declarations.set(key, declaration);
            current = { ...declaration, instructions: [], catches: [], labels: new Map(), size: 0 };
            continue;
        }
        if (!text || text.startsWith('#')) {
            if (text && current.codeOffset) visitMethodComment?.(current, firstLine);
            continue;
        }
        if (text === '}') {
            assert(current.codeOffset || current.instructions.length === 0, `unexpected code in ${current.key}`);
            if (current.codeOffset) {
                codeMethods++;
                if (!indexOnly) {
                    assert(current.instructions.length > 0, `empty Ark method ${current.key}`);
                    visitMethod?.(current, literals);
                    if (retainInstructions) methods.set(current.key, current);
                }
            }
            current = undefined;
            continue;
        }
        const label = /^(\S*):$/.exec(text);
        if (label) {
            assert(!current.labels.has(label[1]), `duplicate label in ${current.key}: ${text}`);
            current.labels.set(label[1], current.size);
            continue;
        }
        const handler = /^\.(catchall|catch)\s+(.+)$/.exec(text);
        if (handler) {
            const fields = operands(handler[2]);
            const type = handler[1] === 'catch' ? fields.shift() : '';
            assert(fields.length === 3 || fields.length === 4, `invalid handler in ${current.key}: ${text}`);
            current.catches.push({ type, labels: fields });
            continue;
        }
        if (/^\S+\s/.test(text) && text.includes('"')) {
            text = firstLine.trimStart();
            while (!verboseInstruction.test(text)) {
                const next = lines.next();
                assert(!next.done, `unclosed Ark instruction in ${current.key}: ${text}`);
                text += `\n${next.value}`;
            }
        }
        if (indexOnly) continue;
        const entry = verboseInstruction.exec(text);
        assert(entry, `unrecognized Ark instruction in ${current.key}: ${text}`);
        const [, assembly, offset, format, hexBytes] = entry;
        const raw = Buffer.from(hexBytes.trim().split(/\s+/).map(uint));
        const absolute = uint(offset);
        current.base ??= absolute;
        const pc = absolute - current.base;
        assert.equal(pc, current.size, `noncontiguous Ark instruction bytes in ${current.key}`);
        const [, mnemonic, argumentsText] = /^(\S+)(?:\s+(.*))?$/s.exec(assembly.trim());
        const args = mnemonic === 'lda.str' && argumentsText?.startsWith('"') ? [argumentsText] : operands(argumentsText);
        const fields = encodedFields(format, raw);
        assert.equal(args.length, fields.length, `instruction format and operand count disagree in ${current.key} at ${offset}`);
        current.instructions.push({ pc, size: raw.length, mnemonic, operands: args, fields });
        current.size += raw.length;
    }
    assert(!current, `unclosed Ark method ${current?.key}`);
    if (requireCode) assert(codeMethods > 0, 'official disassembly contains no code methods');
    return { methods, declarations, literals };
}

export function parseXdaSemantics(input) {
    const methods = new Map();
    let current;
    for (const line of String(input).trimEnd().split(/\r?\n/)) {
        const [kind, ...fields] = line.split('\t');
        if (kind === 'M') {
            assert(!current && fields.length === 5, `invalid XDA method: ${line}`);
            const [owner, name, vregs, args, size] = fields;
            const key = `${methodName(hexText(owner), hexText(name))}/${uint(args)}`;
            assert(!methods.has(key), `duplicate XDA method ${key}`);
            current = { key, vregs: uint(vregs), args: uint(args), size: uint(size), instructions: [], catches: [], end: 0 };
        } else if (kind === 'I') {
            assert(current && fields.length >= 3 && current.catches.length === 0, `invalid XDA instruction: ${line}`);
            const [offset, size, mnemonic, ...args] = fields;
            const pc = uint(offset), length = uint(size);
            assert(length && pc === current.end, `noncontiguous XDA instruction bytes in ${current.key}`);
            current.instructions.push({ pc, size: length, mnemonic, operands: args });
            current.end += length;
        } else if (kind === 'E') {
            assert(current && fields.length === 5, `invalid XDA exception handler: ${line}`);
            const [start, end, handler, handlerEnd, type] = fields;
            assert(type === '0' || type.startsWith('t:'), `invalid XDA exception type: ${line}`);
            current.catches.push([uint(start), uint(end), uint(handler), uint(handlerEnd), type === '0' ? '' : typeName(hexText(type.slice(2)))]);
        } else if (kind === 'Z') {
            assert(current && fields.length === 0 && current.instructions.length > 0, `invalid XDA method end: ${line}`);
            assert.equal(current.end, current.size, `XDA byte coverage for ${current.key}`);
            methods.set(current.key, current);
            current = undefined;
        } else {
            assert.fail(`unrecognized XDA row: ${line}`);
        }
    }
    assert(!current, `unclosed XDA method ${current?.key}`);
    assert(methods.size > 0, 'XDA projection contains no code methods');
    return methods;
}

function* projectionLines(text) {
    for (let start = 0; start < text.length;) {
        const end = text.indexOf('\n', start);
        if (end < 0) {
            yield text.slice(start);
            return;
        }
        yield text.slice(start, end);
        start = end + 1;
    }
}

function projectionRanges(lines) {
    const ranges = new Map();
    let start = 0, position = 0, key;
    for (const line of lines) {
        if (line.startsWith('M\t')) {
            assert(key === undefined, `unclosed XDA method ${key}`);
            const [, owner, name, , args, size, extra] = line.split('\t');
            assert(size !== undefined && extra === undefined, `invalid XDA method: ${line}`);
            key = `${methodName(hexText(owner), hexText(name))}/${uint(args)}`;
            assert(!ranges.has(key), `duplicate XDA method ${key}`);
            start = position;
        } else if (line === 'Z' || line === 'Z\r') {
            assert(key !== undefined, `unexpected XDA method end: ${line}`);
            ranges.set(key, { start, size: position + line.length - start });
            key = undefined;
        } else {
            assert(key !== undefined && /^[IE]\t/.test(line), `unrecognized XDA row: ${line}`);
        }
        position += line.length + 1;
    }
    assert(key === undefined, `unclosed XDA method ${key}`);
    assert(ranges.size > 0, 'XDA projection contains no code methods');
    return ranges;
}

function readProjectionRange(fd, { start, size }) {
    const bytes = Buffer.allocUnsafe(size);
    for (let read = 0; read < bytes.length;) {
        const count = readSync(fd, bytes, read, bytes.length - read, start + read);
        assert(count > 0, 'truncated XDA projection range');
        read += count;
    }
    return utf8.decode(bytes);
}

function resolveLabel(method, label, terminal = false) {
    if (method.labels.has(label)) return method.labels.get(label);
    // Some releases serialize an end-of-code label as a bare colon.
    if (terminal && /^(?:try|handler)_end_label_/.test(label) && method.labels.get('') === method.size) {
        return method.size;
    }
    assert.fail(`unknown label ${label} in ${method.key}`);
}

function integer(text) {
    const match = /^([+-]?)(0x[\da-f]+|\d+)$/i.exec(text);
    assert(match, `invalid Ark integer ${text}`);
    return (match[1] === '-' ? -1n : 1n) * BigInt(match[2]);
}

function immediateBits(parts) {
    assert(parts.length === 4 && /^[01]$/.test(parts[2]), `invalid XDA immediate ${parts.join(':')}`);
    const hi = uint(parts[0]), lo = uint(parts[1]), width = uint(parts[3]);
    assert(hi <= 0xffffffff && lo <= 0xffffffff && width > 0 && width <= 64);
    return { bits: (BigInt(hi) << 32n) | BigInt(lo), signed: parts[2] === '1', width };
}

function floatingTextMatches(text, bits) {
    const value = Buffer.alloc(8);
    value.writeBigUInt64LE(bits);
    const decoded = value.readDoubleLE();
    const print = text.toLowerCase();
    if (/^[+-]?nan$/.test(print)) return Number.isNaN(decoded);
    if (/^[+-]?inf$/.test(print)) return decoded === (print[0] === '-' ? -Infinity : Infinity);
    assert.match(print, /^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:e[+-]?\d+)?$/);
    if (Object.is(Number(print), decoded)) return true;
    if (!Number.isFinite(decoded) || decoded === 0) return false;

    // Ark emits six fractional digits in scientific notation and rounds
    // exact halfway cases to even. Keep the binary significand exact while
    // scaling it to those seven significant decimal digits.
    const binaryExponent = Number((bits >> 52n) & 0x7ffn);
    const shift = (binaryExponent || 1) - 1023 - 52;
    const hiddenBit = 1n << 52n;
    const fraction = bits & (hiddenBit - 1n);
    const significand = binaryExponent === 0 ? fraction : fraction | hiddenBit;
    const decimalPlaces = 6 - Number(decoded.toExponential().split('e')[1]);
    let numerator = significand << BigInt(Math.max(shift, 0));
    let denominator = 1n << BigInt(Math.max(-shift, 0));
    if (decimalPlaces > 0) numerator *= 10n ** BigInt(decimalPlaces);
    else denominator *= 10n ** BigInt(-decimalPlaces);
    const digits = numerator / denominator;
    const twiceRemainder = 2n * (numerator % denominator);
    const roundUp = twiceRemainder > denominator || (twiceRemainder === denominator && digits % 2n === 1n);
    const rounded = Number(`${decoded < 0 ? '-' : ''}${digits + BigInt(roundUp)}e${-decimalPlaces}`);
    return Object.is(Number(print), rounded);
}

function compareOperand(xda, ark, method, xdaMethod, instruction, field, literals, methodReferences, context) {
    const [kind, ...parts] = xda.split(':');
    const value = parts[0];
    const reference = /^[smtfl]$/.test(kind);
    assert(parts.length === (kind === 'i' ? 4 : reference ? 2 : 1), `${context}: invalid operand ${xda}`);
    assert.equal(field.kind, reference ? 'ID' : kind === 'r' ? 'V' : 'IMM', `${context}: operand field type`);
    if (reference) assert.equal(BigInt(uint(parts[1])), field.bits, `${context}: encoded reference index`);
    switch (kind) {
        case 'r': {
            const match = /^([av])(\d+)$/.exec(ark);
            assert(match, `${context}: invalid register ${ark}`);
            const index = uint(match[2]);
            if (match[1] === 'a') assert(index < xdaMethod.args, `${context}: invalid argument ${ark}`);
            else assert(index < xdaMethod.vregs, `${context}: invalid local ${ark}`);
            assert.equal(uint(value), match[1] === 'a' ? xdaMethod.vregs + index : index, context);
            assert.equal(BigInt(uint(value)), field.bits, `${context}: encoded register index`);
            break;
        }
        case 'b':
            assert.equal(uint(value), resolveLabel(method, ark), context);
            assert.equal(BigInt(uint(value) - instruction.pc), BigInt.asIntN(field.width, field.bits), `${context}: encoded branch displacement`);
            break;
        case 's':
            assert.equal(hexText(value), unquote(ark), context);
            break;
        case 'm': {
            const signature = /^(\S+):\((.*)\)$/.exec(ark);
            assert(signature, `${context}: invalid method reference ${ark}`);
            const target = `${signature[1]}/${parameterList(signature[2]).length}`;
            methodReferences.add(target);
            assert.equal(referenceName(hexText(value)), signature[1], context);
            break;
        }
        case 'f':
            assert.equal(referenceName(hexText(value)), ark, context);
            break;
        case 't':
            assert.equal(typeName(hexText(value)), ark, context);
            break;
        case 'l': {
            const offset = uint(value);
            assert(literals.has(offset), `${context}: missing literal at 0x${offset.toString(16)}`);
            assert.equal(literals.get(offset), literalText(ark), context);
            break;
        }
        case 'i': {
            const { bits, signed, width } = immediateBits(parts);
            assert.equal(width, field.width, `${context}: immediate width`);
            assert.equal(BigInt.asUintN(width, bits), field.bits, `${context}: encoded immediate`);
            if (instruction.mnemonic === 'fldai') {
                assert.equal(width, 64, context);
                // Printed doubles have limited precision. The same official
                // instruction row supplies all eight immediate bytes.
                assert(floatingTextMatches(ark, field.bits), `${context}: floating operand ${ark}`);
            } else {
                assert.equal(signed ? BigInt.asIntN(width, bits) : BigInt.asUintN(width, bits), integer(ark), context);
            }
            break;
        }
        default:
            assert.fail(`${context}: unknown XDA operand ${xda}`);
    }
    return kind;
}

export function compareArkSemantics(arkInput, xdaInput) {
    const file = typeof xdaInput?.path === 'string';
    const xda = projectionRanges(file ? disassemblyLines(xdaInput) : projectionLines(xdaInput));
    const fd = file ? openSync(xdaInput.path, 'r') : undefined;
    const stats = { methods: 0, instructions: 0, operands: 0, branches: 0, references: 0, handlers: 0 };
    const methodReferences = new Set();

    function compareMethod(method, literals) {
        const { key } = method;
        const range = xda.get(key);
        assert(range, `code method identities and arities: XDA is missing ${key}`);
        const text = file ? readProjectionRange(fd, range) : xdaInput.slice(range.start, range.start + range.size);
        const actual = parseXdaSemantics(text).get(key);
        assert(actual, `invalid XDA method range for ${key}`);
        assert.equal(actual.size, method.size, `code size of ${key}`);
        assert.equal(actual.instructions.length, method.instructions.length, `instruction count of ${key}`);
        for (const [index, expected] of method.instructions.entries()) {
            const got = actual.instructions[index];
            const context = `${key} instruction ${index} (pc 0x${expected.pc.toString(16)})`;
            assert.equal(got.pc, expected.pc, `${context}: PC`);
            assert.equal(got.size, expected.size, `${context}: length`);
            assert.equal(got.mnemonic, expected.mnemonic, `${context}: mnemonic`);
            assert.equal(got.operands.length, expected.operands.length, `${context}: operand count`);
            for (const [slot, operand] of got.operands.entries()) {
                const kind = compareOperand(operand, expected.operands[slot], method, actual, expected,
                    expected.fields[slot], literals, methodReferences, `${context}: operand ${slot + 1}`);
                if (kind === 'b') stats.branches++;
                if ('smtfl'.includes(kind)) stats.references++;
                stats.operands++;
            }
            stats.instructions++;
        }
        const expectedCatches = method.catches.map(({ type, labels }) => {
            const [start, end, handler] = labels.slice(0, 3).map((name, index) => resolveLabel(method, name, index === 1));
            const handlerEnd = labels.length === 4 ? resolveLabel(method, labels[3], true) : handler;
            return [start, end, handler, handlerEnd, type];
        });
        assert.deepEqual(actual.catches, expectedCatches, `exception handlers of ${key}`);
        stats.handlers += expectedCatches.length;
        stats.methods++;
        xda.delete(key);
    }

    try {
        const official = parseArkDisassembly(arkInput, { retainInstructions: false, visitMethod: compareMethod });
        assert.equal(xda.size, 0, `code method identities and arities: extra XDA methods ${[...xda.keys()].slice(0, 10).join(', ')}`);
        for (const key of methodReferences) {
            assert(official.declarations.has(key), `missing method declaration ${key}`);
        }
        return stats;
    } finally {
        if (file) closeSync(fd);
    }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
    const [disassembly, projection] = process.argv.slice(2);
    assert(disassembly && projection && process.argv.length === 4, 'usage: node tools/tests/arkts_semantics.mjs official.pa xda.tsv');
    const result = compareArkSemantics({ path: disassembly }, { path: projection });
    console.log(JSON.stringify(result));
}
