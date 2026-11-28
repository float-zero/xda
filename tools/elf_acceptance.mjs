import assert from 'node:assert/strict';

// Read the .text model used by the public object assembler from an LLVM
// relocatable ELF file. The comparison uses ELF relocation numbers directly.
export function readElfObject(bytes, triple) {
  assert(
    Buffer.isBuffer(bytes) &&
      bytes.length >= 52 &&
      bytes.subarray(0, 4).equals(Buffer.from([0x7f, 0x45, 0x4c, 0x46])),
    'oracle artifact is not ELF'
  );
  const elfClass = bytes[4];
  const wide = elfClass === 2;
  const machine = bytes.readUInt16LE(18);
  const arch = triple.split('-')[0];
  assert(
    (arch === 'aarch64' && machine === 183 && wide) ||
      (arch === 'riscv32' && machine === 243 && elfClass === 1) ||
      (arch === 'riscv64' && machine === 243 && wide),
    'LLVM ELF class or target differs from the witness'
  );
  assert(
    bytes[5] === 1 && bytes[6] === 1 && bytes.readUInt16LE(16) === 1 && bytes.readUInt32LE(20) === 1,
    'expected a little-endian relocatable ELF file'
  );
  assert(!wide || bytes.length >= 64, 'truncated ELF64 header');
  const number = (value) => {
    assert(value <= BigInt(Number.MAX_SAFE_INTEGER), 'ELF offset or size exceeds the comparison range');
    return Number(value);
  };
  const uint = (offset, narrow, long) =>
    wide ? bytes.readBigUInt64LE(offset + long) : BigInt(bytes.readUInt32LE(offset + narrow));
  const range = (offset, size) => {
    assert(offset <= bytes.length && size <= bytes.length - offset, 'ELF section exceeds the file');
    return bytes.subarray(offset, offset + size);
  };
  const tableOffset = number(uint(0, 32, 40));
  const sectionSize = bytes.readUInt16LE(wide ? 58 : 46);
  const sectionCount = bytes.readUInt16LE(wide ? 60 : 48);
  const sectionStrings = bytes.readUInt16LE(wide ? 62 : 50);
  assert(
    sectionSize === (wide ? 64 : 40) && sectionCount > 0 && sectionStrings < sectionCount,
    'invalid ELF section table'
  );
  range(tableOffset, sectionSize * sectionCount);
  const sections = Array.from({ length: sectionCount }, (_, index) => {
    const begin = tableOffset + sectionSize * index;
    return {
      index,
      nameIndex: bytes.readUInt32LE(begin),
      type: bytes.readUInt32LE(begin + 4),
      begin: number(uint(begin, 16, 24)),
      size: number(uint(begin, 20, 32)),
      link: bytes.readUInt32LE(begin + (wide ? 40 : 24)),
      info: bytes.readUInt32LE(begin + (wide ? 44 : 28)),
      entrySize: number(uint(begin, 36, 56)),
    };
  });
  const stringTable = (index) => {
    const section = sections[index];
    assert(section?.type === 3, 'ELF section has no string table');
    return range(section.begin, section.size);
  };
  const string = (table, index) => {
    assert(index < table.length, 'ELF string offset is out of range');
    const end = table.indexOf(0, index);
    assert(end !== -1, 'unterminated ELF string');
    return table.toString('utf8', index, end);
  };
  const names = stringTable(sectionStrings);
  const textSections = sections.filter((section) => string(names, section.nameIndex) === '.text');
  assert(textSections.length === 1 && textSections[0].type === 1, 'expected one ELF .text section');
  const text = textSections[0];
  const output = { bytes: range(text.begin, text.size).toString('hex'), relocations: [] };
  for (const section of sections) {
    if (section.info !== text.index || ![4, 9].includes(section.type)) continue;
    assert(
      section.type === 4 && section.entrySize === (wide ? 24 : 12) && section.size % section.entrySize === 0,
      'invalid ELF RELA table'
    );
    range(section.begin, section.size);
    const symbols = sections[section.link];
    assert(
      symbols?.type === 2 && symbols.entrySize === (wide ? 24 : 16) && symbols.size % symbols.entrySize === 0,
      'invalid ELF symbol table'
    );
    range(symbols.begin, symbols.size);
    const symbolNames = stringTable(symbols.link);
    for (let begin = section.begin; begin < section.begin + section.size; begin += section.entrySize) {
      const offset = number(uint(begin, 0, 0));
      const info = uint(begin, 4, 8);
      const kind = Number(info & (wide ? 0xffffffffn : 0xffn));
      const symbolIndex = number(info >> (wide ? 32n : 8n));
      assert(
        offset <= text.size && symbolIndex < symbols.size / symbols.entrySize,
        'ELF relocation points outside the compared section or symbol table'
      );
      const symbol = symbols.begin + symbolIndex * symbols.entrySize;
      const location = bytes.readUInt16LE(symbol + (wide ? 6 : 14));
      const symbolName = string(symbolNames, bytes.readUInt32LE(symbol));
      const addend = wide ? bytes.readBigInt64LE(begin + 16) : BigInt(bytes.readInt32LE(begin + 8));
      let target;
      if (location === text.index) {
        const anchor = number(uint(symbol, 4, 8));
        assert(anchor <= text.size, 'ELF relocation anchor is outside .text');
        target = { anchor };
      } else {
        assert(location === 0 && symbolName, 'ELF relocation does not reference .text or an external symbol');
        target = { external: symbolName };
      }
      output.relocations.push({ offset, kind, target, addend: addend.toString() });
    }
  }
  return output;
}
