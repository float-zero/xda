export function findTarget(rows: number[][], target: number): number {
  let result: number = -1;
  search: for (let row: number = 0; row < rows.length; row++) {
    const entries: number[] = rows[row];
    for (let index: number = 0; index < entries.length; index++) {
      const entry: number = entries[index];
      if (entry < 0) {
        continue search;
      }
      if (entry === target) {
        result = row;
        break search;
      }
    }
  }
  return result;
}
