export const FORMAT_VERSION: number = 2;

export default class Formatter {
  format(value: number): string {
    return `v${FORMAT_VERSION}/${value}`;
  }
}

export interface FormatInput {
  value: number;
}
