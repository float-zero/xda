# Only literal assembly text and typed operand references; no placeholder language.
union Command { Literal(Str), Operand(USize) };
export { Command };
