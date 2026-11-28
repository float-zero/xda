import { decrement } from './cycle_right';

export function count(value: number): number {
  return value <= 0 ? 0 : decrement(value - 1) + 1;
}
