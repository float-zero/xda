# Internal instruction representation for target-local LLVM table indexes.
import { U64 } from "builtins";
import operand from "./operand";
enum X86Repeat { None, Equal, NotEqual, Acquire, Release, Bounds };
enum X86AddressOverride { None, Word, DWord };
enum X86VectorEncoding { Natural, Vex, Vex2, Vex3, Evex };
enum X86OperandOverride { Natural, Word, DWord };
enum X86DisplacementEncoding { Natural, Byte, DWord };
class X86Attributes {
    repeat:X86Repeat, locked:Bool, no_track:Bool, address_override:X86AddressOverride,
    operand_override:X86OperandOverride, vector:X86VectorEncoding, displacement:X86DisplacementEncoding,
};
enum FixedMode { ArmA32, ArmThumb, Rv32, Rv64 };
union Attributes { Plain, X86(X86Attributes), Fixed(FixedMode) };
class Mc { opcode:USize, operands:Dsa[operand.Value], used:USize, attributes:Attributes, };
func mc():Mc { Mc { opcode = 0u, operands = Dsa[operand.Value; 16u], used = 0u, attributes = Attributes.Plain } };
impl Mc {
    func clear(self) { self.opcode = 0u; self.used = 0u; self.attributes = Attributes.Plain; };
    func ensure(self, need:USize) {
        if need <= self.operands.len then { return; };
        let next = Dsa[operand.Value; need * 2u]; let i = 0u;
        while i < self.used do { next[i] = self.operands[i]; i = i + 1u; };
        self.operands = next;
    };
    func push(self, value:operand.Value) {
        self.ensure(self.used + 1u); self.operands[self.used] = value; self.used = self.used + 1u;
    };
    func push_imm(self, value:U64) { self.push(operand.immediate(value)); };
    # The decoder has already extracted an unsigned instruction field.
    func push_unsigned_field(self, value:USize) { self.push_imm(value as U64); };
    func push_reg(self, value:USize) { self.push(operand.Value.Register(value)); };
    func n(self):USize { self.used };
    func is_reg(self, i:USize):Bool {
        if i >= self.used then { return false; };
        match self.operands[i] do { operand.Value.Register(_) => { true }, _ => { false } }
    };
    func is_imm(self, i:USize):Bool {
        if i >= self.used then { return false; };
        match self.operands[i] do { operand.Value.Immediate(_) => { true }, _ => { false } }
    };
    func reg(self, i:USize):USize {
        assert(i < self.used, 39);
        operand.register_id(self.operands[i])
    };
    # Immediate bits and numeric register projection.
    func val(self, i:USize):U64 { assert(i < self.used, 39); operand.scalar(self.operands[i]) };
};
export { X86Repeat, X86AddressOverride, X86OperandOverride, X86VectorEncoding, X86DisplacementEncoding, FixedMode,
    X86Attributes, Attributes, Mc, mc };
