export class Limits {
  static low: number;
  static high: number;

  static {
    Limits.low = 3;
    Limits.high = Limits.low * 4;
  }

  private value: number = Limits.low;

  initialize(value: number | null | undefined): number {
    if (value !== null && value !== undefined) {
      this.value = value;
    }
    return this.value;
  }
}

export function sumAt(limit: number): number {
  return limit <= 0 ? 0 : limit + sumAt(limit - 1);
}
