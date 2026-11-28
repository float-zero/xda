@Sendable
export class SharedCounter {
  private count: number = 0;

  increment(delta: number): number {
    this.count += delta;
    return this.count;
  }
}

export function countOnce(): number {
  let counter: SharedCounter = new SharedCounter();
  return counter.increment(1);
}
