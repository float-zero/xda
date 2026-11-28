// Build-time audit reader for genuine TableGen fixtures and their field offsets.
import assert from 'node:assert/strict';

export function execPackFixture(data) {
  assert.equal(data.subarray(0, 8).toString(), 'XDAEXEC2');
  assert.equal(data.readUInt32LE(8), 2);
  assert.equal(data.readUInt32LE(12), 1);
  assert.equal(data.readUInt32LE(24), 8);
  let cursor = 48;

  function field() {
    const start = cursor;
    let value = 0n;
    let shift = 0n;
    let byte;
    do {
      assert(cursor < data.length && shift < 70n);
      byte = data[cursor++];
      value |= BigInt(byte & 127) << shift;
      shift += 7n;
    } while (byte & 128);
    return {start, end: cursor, value: Number(value)};
  }

  function string() {
    const length = field();
    const start = cursor;
    cursor += length.value;
    assert(cursor <= data.length);
    return {start, end: cursor, value: data.toString('ascii', start, cursor)};
  }

  const atomCount = field();
  const digest = cursor;
  cursor += 32;
  const atoms = Array.from({length: atomCount.value}, string);
  const predicateCount = field();
  const nodes = Array.from({length: predicateCount.value}, () => {
    const tag = field();
    const operands = tag.value === 0 ? [] : tag.value < 3 ? [field()] : Array.from({length: field().value}, field);
    return {tag, operands};
  });
  const nodesEnd = cursor;
  const nameCount = field();
  for (let i = 0; i < nameCount.value; i++) string();
  for (let i = 0; i < 288; i++) field();
  const aliasCount = field();
  for (let i = 0; i < aliasCount.value; i++) {
    string();
    field();
  }

  const rows = Array.from({length: data.readUInt32LE(32)}, () => {
    const fields = Array.from({length: 12}, field);
    const commands = Array.from({length: field().value}, () => {
      const tag = field();
      return {tag, arg: tag.value === 0 ? string() : field()};
    });
    const operands = Array.from({length: field().value}, () => {
      const fields = Array.from({length: 11}, field);
      const bindings = Array.from({length: fields[10].value}, () => [field(), field()]);
      return {fields, bindings};
    });
    return {fields, commands, operands};
  });
  assert.equal(cursor, data.length);
  return {atomCount, atoms, digest, predicateCount, nodes, nodesEnd, rows};
}
