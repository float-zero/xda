export class Counter {
  static value: number;

  static {
    Counter.value = 1;
  }

  static {
    Counter.value += 1;
  }
}
