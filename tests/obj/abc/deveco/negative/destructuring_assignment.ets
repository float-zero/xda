export function first(values: [number]): number {
  let value: number = 0;
  [value] = values;
  return value;
}
