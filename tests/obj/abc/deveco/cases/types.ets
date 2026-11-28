export enum Direction {
  North,
  East,
  South,
  West
}

export enum Phase {
  Ready = 'ready',
  Done = 'done'
}

export type CountOrLabel = number | string;

export interface Options {
  direction: Direction;
  phase: Phase;
  label?: string;
}

export function makeOptions(direction: Direction): Options {
  return { direction: direction, phase: Phase.Ready };
}

export function labelOf(value: CountOrLabel, options: Options): string {
  if (typeof value === 'string') {
    return value;
  }
  return (options.label ?? options.phase) + value.toString();
}

export class Failure {
  reason: string = 'failed';
}

export type Status = Options | Failure | undefined;

export function statusLabel(status: Status): string {
  if (status === undefined) {
    return 'unavailable';
  }
  if (status instanceof Failure) {
    return status.reason;
  }
  return status.label ?? status.phase;
}
