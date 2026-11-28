export function readNumbers(values: ReadonlyArray<number>): number {
  let sum: number = 0;
  for (const value of values) {
    sum += value;
  }
  return sum;
}

export function makePair(label: string, count: number): [string, number] {
  return [label, count];
}

export function readPair(pair: readonly [string, number]): string {
  return pair[0] + pair[1].toString();
}
