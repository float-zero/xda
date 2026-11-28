export interface Scorable {
  score(): number;
}

export abstract class Measurement implements Scorable {
  protected base: number;

  constructor(base: number) {
    this.base = base;
  }

  abstract score(): number;
}

export class Adjusted extends Measurement {
  static readonly kind: string = 'adjusted';
  private adjustment: number;

  constructor(base: number, adjustment: number) {
    super(base);
    this.adjustment = adjustment;
  }

  get offset(): number {
    return this.adjustment;
  }

  set offset(value: number) {
    this.adjustment = value;
  }

  score(): number {
    return this.base + this.adjustment;
  }
}

export function readScore(value: Scorable): number {
  return value.score();
}

export function scoreOf(value: Measurement): number {
  if (value instanceof Adjusted) {
    value.offset += 1;
  }
  return readScore(value);
}
