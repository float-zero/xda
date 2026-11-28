export function summarize(values: Array<string>): number {
  let copy: Array<string> = [...values, 'end'];
  let lengths: Array<number> = copy.filter((value: string): boolean => value.length > 0)
    .map((value: string): number => value.length);
  let unique: Set<number> = new Set<number>();
  let counts: Map<number, number> = new Map<number, number>();
  for (const length of lengths) {
    unique.add(length);
    const count: number = counts.get(length) ?? 0;
    counts.set(length, count + 1);
  }
  return unique.size + lengths.reduce((sum: number, length: number): number => sum + length, 0);
}

export function encode(word: number): Uint8Array {
  let bytes: Uint8Array = new Uint8Array(2);
  bytes[0] = word & 255;
  bytes[1] = (word >>> 8) & 255;
  return bytes;
}
