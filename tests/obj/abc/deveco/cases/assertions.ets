export class Marker {
  readonly label: string;

  constructor(label: string) {
    this.label = label;
  }

  static named(label: string) {
    return new Marker(label);
  }
}

export function read(value: Marker | string): string {
  if (typeof value === 'string') {
    return Marker.named(value).label;
  }
  const marker = value as Marker;
  return marker.label;
}

export function dereference(value: Marker | undefined): string {
  if (value === undefined) {
    return 'absent';
  }
  return value!.label;
}

export function callOptional(callback: ((value: number) => number) | undefined,
                             values: number[] | undefined): number {
  return callback?.(values?.[0] ?? 0) ?? 0;
}
