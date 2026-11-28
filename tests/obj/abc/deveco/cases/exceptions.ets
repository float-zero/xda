class Ledger {
  attempts: number = 0;
}

function reciprocal(value: number): number {
  if (value === 0) {
    throw new Error('division by zero');
  }
  return 1 / value;
}

export function compute(value: number): number {
  let ledger: Ledger = new Ledger();
  let result: number = 0;
  try {
    result = reciprocal(value);
  } catch (error) {
    if (error instanceof Error && error.message === 'division by zero') {
      result = -1;
    } else if (error instanceof Error) {
      throw error;
    } else {
      throw new Error('unexpected failure');
    }
  } finally {
    ledger.attempts++;
  }
  return result + ledger.attempts;
}

export function returnThroughFinally(value: number, ledger: number[]): number {
  try {
    try {
      if (value < 0) {
        throw new Error('negative');
      }
      return value;
    } finally {
      ledger.push(value);
    }
  } finally {
    ledger.push(0);
  }
}
