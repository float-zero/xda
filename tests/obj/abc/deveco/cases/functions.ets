export function makeAccumulator(start: number): (delta: number) => number {
  let total: number = start;
  return (delta: number): number => {
    total += delta;
    return total;
  };
}

export function add(offset: number = 0, ...terms: number[]): number {
  for (const term of terms) {
    offset += term;
  }
  return offset;
}

export function invoke(callback: (value: number) => number, value: number): number {
  const twice = (input: number): number => {
    return callback(input) + callback(input);
  };
  return twice(value);
}
