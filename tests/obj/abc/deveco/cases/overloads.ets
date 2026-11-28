export function lengthOf(value: string): number;
export function lengthOf(value: number[]): number;
export function lengthOf(value: string | number[]): number {
  return value.length;
}

export class Resolver {
  resolve(): string;
  resolve(value: number): string;
  resolve(value?: number): string {
    return value === undefined ? 'missing' : value.toString();
  }
}

export function label(text: string, values: number[]): string {
  const resolver = new Resolver();
  return resolver.resolve(lengthOf(text) + lengthOf(values));
}

export class Size {
  value: number;

  constructor();
  constructor(value: number);
  constructor(value?: number) {
    this.value = value ?? 0;
  }
}

export function makeSizes(value: number): number {
  return new Size().value + new Size(value).value;
}
