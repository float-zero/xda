export function integerOps(value: number): number {
  let result: number = +value;
  result *= -3;
  result /= 2;
  result %= 7;
  result |= 2;
  result &= 31;
  result ^= 1;
  result <<= 2;
  result >>= 1;
  result >>>= 1;
  let previous: number = result++;
  return previous + --result + 2 ** (value & 3);
}

export function bigDistance(left: bigint, right: bigint): bigint {
  const difference: bigint = left - right;
  return difference < 0n ? -difference : difference;
}

export function containsDigit(text: string): boolean {
  const pattern: RegExp = /[0-9]+/u;
  return pattern.test(text);
}

export function compare(left: number, right: number): number {
  return (left < right ? 1 : 0) | (left <= right ? 2 : 0) |
    (left > right ? 4 : 0) | (left >= right ? 8 : 0) |
    (left === right ? 16 : 0) | (left !== right ? 32 : 0);
}
