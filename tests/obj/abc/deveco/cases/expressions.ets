export class Reading {
  label: string;
  amount: number;

  constructor(label: string, amount: number) {
    this.label = label;
    this.amount = amount;
  }
}

export function describe(reading: Reading | undefined): string {
  let amount: number = reading?.amount ?? 0;
  let label: string = reading?.label ?? 'unknown';
  let bits: number = ((amount & 255) << 2) ^ (amount >>> 1);
  let flag: boolean = amount > 0 && (bits !== 0 || label === 'fixed');
  return `${label}:${flag ? bits : ~bits}`;
}

export function numericLiterals(): number {
  return 0b1010 + 0o17 + 0xff + 1_000 + 1.25e2;
}

export function edgeLiterals(value: number): string {
  const zero: number = -0;
  const limit: number = 1.7976931348623157e308;
  const tiny: number = 5e-324;
  const missing: number = NaN;
  const saturated: number = Infinity;
  const escaped: string = '\u0041\u{1f680}\x42\n\t\\\'';
  return `${escaped}${(1 / value === 1 / zero)}:${Number.isNaN(missing)}:${limit - tiny < saturated}`;
}
