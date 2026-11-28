export namespace Units {
  export enum Scale {
    One = 1,
    Thousand = 1000
  }

  export function convert(value: number, scale: Scale): number {
    return value * scale;
  }
}

export function toBase(value: number): number {
  return Units.convert(value, Units.Scale.Thousand);
}

export namespace Units {
  export function fromBase(value: number): number {
    return value / Scale.Thousand;
  }
}

export function roundtrip(value: number): number {
  return Units.fromBase(toBase(value));
}
