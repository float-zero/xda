export function pending(input: number): Promise<number> {
  return new Promise<number>((resolve): void => {
    resolve(input + 1);
  });
}

export async function collect(input: number): Promise<string> {
  try {
    const amount = await pending(input);
    const label = await Promise.resolve<string>('value');
    return `${label}=${amount}`;
  } catch (error) {
    if (error instanceof Error) {
      return error.message;
    }
    throw new Error('unexpected rejection');
  }
}
