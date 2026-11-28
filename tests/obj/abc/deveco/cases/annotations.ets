@interface FixtureLabel {
  value: string;
}

@FixtureLabel({ value: 'arkts' })
export class MetadataTarget {
  size: number = 1;
}

export function metadataSize(): number {
  return new MetadataTarget().size;
}
