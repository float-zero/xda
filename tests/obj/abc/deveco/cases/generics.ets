export class Box<T> {
  private payload: T;

  constructor(payload: T) {
    this.payload = payload;
  }

  get(): T {
    return this.payload;
  }
}

export interface Labeled {
  label: string;
}

export class Tag implements Labeled {
  label: string;

  constructor(label: string) {
    this.label = label;
  }
}

export function first<T>(values: Array<T>, fallback: T): T {
  return values.length === 0 ? fallback : values[0];
}

export function labelOf<T extends Labeled>(value: T): string {
  return value.label;
}

export function chooseLabel(tags: Tag[]): string {
  let fallback: Box<Tag> = new Box<Tag>(new Tag('unknown'));
  return labelOf<Tag>(first<Tag>(tags, fallback.get()));
}

export function inferredLabel(tags: Tag[]): string {
  return first(tags, new Tag('unknown')).label;
}

export interface Factory<T = Tag> {
  make(): T;
}

export function buildDefault(factory: Factory): string {
  return factory.make().label;
}
