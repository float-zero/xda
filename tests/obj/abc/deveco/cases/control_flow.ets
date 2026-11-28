export function classify(value: number): string {
  switch (value) {
    case 0:
      return 'zero';
    case 1:
    case 2:
      return 'small';
    default:
      return value < 0 ? 'negative' : 'positive';
  }
}

export function scan(values: number[]): number {
  let sum: number = 0;
  for (let index: number = 0; index < values.length; index++) {
    let value: number = values[index];
    if (value < 0) {
      continue;
    }
    if (value === 0) {
      break;
    }
    sum += value;
  }
  let remaining: number = 3;
  while (remaining > 1) {
    sum += remaining--;
  }
  do {
    sum += remaining--;
  } while (remaining > 0);
  return sum;
}
