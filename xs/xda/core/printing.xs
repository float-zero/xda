# Build-time lowered printer actions. Text is output, never a program.
class Custom { method:USize, operand:USize, parameter:USize };
class Parameterized { operand:USize, parameter:USize };
union Command {
    Text(Str),
    Operand(USize),
    Custom(Custom),
    SVERegister(Parameterized),
    SVESingleton(Parameterized),
    SVEPattern(USize),
    ScaledImmediate(Parameterized),
};
class Program { commands:Dsa[Command] };
export { Custom, Parameterized, Command, Program };
