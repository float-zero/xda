# Target-specific encoding alternatives. Numeric tags are confined to wire conversion.
enum OpcodeMap { Primary, Escape0F, Escape0F38, Escape0F3A };
enum Prefix { None, Operand, Repeat, RepeatNotEqual, NoMandatory, NoMandatoryWordFamily };
enum OperandSize { Fixed, Word, DWord };
union X86Form {
    Raw, OpcodeRegister, Memory, Register,
    MemoryExtension(USize), RegisterExtension(USize), ExactModRM(USize),
};
class X86Encoding { form:X86Form, prefix:Prefix, byte:USize, map:OpcodeMap, rex_w:Bool, operand_size:OperandSize, };
class FixedEncoding { size:USize, mask:USize, value:USize, };
union Encoding { X86(X86Encoding), Fixed(FixedEncoding) };



func opcode_register(form:X86Form):Bool {
    match form do { X86Form.OpcodeRegister => { true }, _ => { false } }
};
func has_modrm(form:X86Form):Bool {
    match form do { X86Form.Raw => { false }, X86Form.OpcodeRegister => { false }, _ => { true } }
};
export { OpcodeMap, OperandSize, X86Form, X86Encoding, FixedEncoding, Encoding, opcode_register, has_modrm };
func x86(value:Encoding):X86Encoding {
    match value do {
        Encoding.X86(code) => { code },
        Encoding.Fixed(_) => { assert(false, 44); X86Encoding { form = X86Form.Raw, prefix = Prefix.None, byte = 0u, map = OpcodeMap.Primary, rex_w = false, operand_size = OperandSize.Fixed } },
    }
};
func fixed(value:Encoding):FixedEncoding {
    match value do {
        Encoding.Fixed(code) => { code },
        Encoding.X86(_) => { assert(false, 45); FixedEncoding { size = 0u, mask = 0u, value = 0u } },
    }
};
export { x86, fixed };


export { Prefix };
