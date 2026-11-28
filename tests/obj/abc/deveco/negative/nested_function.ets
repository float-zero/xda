export function example(value: number): number {
  function nested(): number {
    return value + 1;
  }
  return nested();
}
