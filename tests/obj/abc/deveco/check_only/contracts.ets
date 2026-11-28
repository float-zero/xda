export interface Keyed {
  readonly key: string;
}

export interface Entry extends Keyed {
  description?: string;
}

export interface Store<T extends Keyed> {
  get(key: string): T | undefined;
  put(value: T): void;
}

export type EntryStore = Store<Entry>;
export type ChangeListener = (previous: Entry | undefined, current: Entry) => void;
export type EntryPair = readonly [Entry, Entry];

export type EntryPatch = Partial<Entry>;
export type CompleteEntry = Required<Entry>;
export type EntryIndex = Record<string, Entry>;

export declare function openStore(name: string): EntryStore;
