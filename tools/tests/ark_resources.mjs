import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { parseResourceIndex } from '../ark/resources.mjs';
import { readArkResources } from '../ark/inspect.mjs';

const join = parts => Buffer.concat(parts.map(x => typeof x === 'string' ? Buffer.from(x) : x));
const u16 = v => { const b = Buffer.alloc(2); b.writeUInt16LE(v); return b; };
const u32 = v => { const b = Buffer.alloc(4); b.writeUInt32LE(v); return b; };
const name = 'greeting', text = '你好\n"Ark"';
function example(modern) {
    const id = 0x01000001;
    const header = Buffer.alloc(128);
    header.write(modern ? 'RestoolV2 test' : 'Restool test');
    let chunks;
    if (modern) {
        const groupSize = 24 + name.length;
        const data = 152 + 16 + groupSize;
        const info = data + 12, values = info + 20;
        chunks = [u32(1), u32(data), 'KEYS', u32(7), u32(0), 'IDSS', u32(16 + groupSize),
            u32(1), u32(1), u32(9), u32(groupSize), u32(1), u32(id), u32(info), u32(name.length), name,
            'DATA', u32(32), u32(1), u32(id), u32(20), u32(1), u32(7), u32(values),
            u16(Buffer.byteLength(text)), text];
    } else {
        const item = join([u32(9), u32(id), u16(Buffer.byteLength(text) + 1), text, '\0', u16(name.length + 1), name, '\0']);
        chunks = [u32(1), 'KEYS', u32(148), u32(0), 'IDSS', u32(1), u32(id), u32(164), u32(item.length), item];
    }
    const file = join([header, u32(0), ...chunks]);
    file.writeUInt32LE(file.length, 128);
    return file;
}

for (const modern of [false, true]) {
    const bytes = example(modern);
    const catalog = parseResourceIndex(bytes);
    assert.equal(catalog.format, modern ? 2 : 1);
    assert.deepEqual(catalog.resources, [{ id: 0x01000001, name, type: 'string', variants: [
        { configId: modern ? 7 : 0, value: { kind: 'scalar', value: text } },
    ] }]);
    assert.throws(() => parseResourceIndex(bytes.subarray(0, -1)));
    const corrupt = Buffer.from(bytes);
    corrupt.writeUInt32LE(0xffffffff, modern ? bytes.indexOf('DATA') + 28 : 160);
    assert.throws(() => parseResourceIndex(corrupt));
}

if (process.env.ARK_RESOURCE_UPSTREAM) {
    const src = process.env.ARK_RESOURCE_UPSTREAM;
    const dir = path.join(src, 'test/resource/data/all/assets/entry');
    const source = JSON.parse(readFileSync(path.join(src, 'test/resource/src/all/resources/base/element/plural.json')));
    const plural = source.plural.find(r => r.name === 'eat_apple');
    for (const file of ['resources.index', 'resourcesV2.index']) {
        const catalog = readArkResources(path.join(dir, file));
        assert.equal(catalog.resources.length, 132);
        assert.equal(catalog.configurations.length, 54);
        assert.equal(catalog.resources.reduce((n, e) => n + e.variants.length, 0), 216);
        const base = catalog.configurations.find(c => c.qualifiers.length === 0);
        const entry = catalog.resources.find(e => e.name === plural.name && e.type === 'plural');
        assert.deepEqual(entry.variants.find(v => v.configId === base.id).value,
            { kind: 'array', values: plural.value.flatMap(({ quantity, value }) => [quantity, value]) });
    }
}
console.log('Ark resource index checks passed');
