function keep(target: ClassDecorator): ClassDecorator {
  return target;
}

function identity(target: Function): void {
  if (target.name.length === 0) {
    throw new Error('unnamed class');
  }
}

@keep(identity)
export class Published {
  value: number = 5;
}

export function readPublished(): number {
  return new Published().value;
}

function methodIdentity(_target: Object, _name: string, descriptor: PropertyDescriptor): PropertyDescriptor {
  return descriptor;
}

function parameterIndex(_target: Object, _name: string, index: number): void {
  if (index < 0) {
    throw new Error('invalid parameter position');
  }
}

export class Decoder {
  @methodIdentity
  decode(@parameterIndex input: string): number {
    return input.length;
  }
}
