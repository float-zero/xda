import './setup';
import DefaultFormatter, { FORMAT_VERSION as sourceVersion } from './constants';
import type { FormatInput } from './constants';
import * as facade from './facade';
import { generation } from './setup';

export function display(value: number): string {
  let source: DefaultFormatter = new DefaultFormatter();
  let alternative: facade.Formatter = new facade.Formatter();
  const input: FormatInput = { value: value };
  return source.format(sourceVersion) + ':' + alternative.format(input.value + facade.version + generation);
}

export { version } from './facade';

export async function loadFormatter(value: number): Promise<string> {
  const module = await import('./constants');
  const formatter = new module.default();
  return formatter.format(value);
}

export { count } from './cycle_left';
