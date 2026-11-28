# Public instruction identity. Each payload is a nominal LLVM opcode enum.
import { U64 } from "builtins";
import aarch64 from "../gen/aarch64/opcode";
import arm from "../gen/arm/opcode";
import riscv from "../gen/riscv/opcode";
import x86 from "../gen/x86/opcode";
import machine from "./mc";
import operand from "./operand";

union Opcode {
    Unknown,
    AArch64(aarch64.Opcode),
    Arm(arm.Opcode),
    RiscV(riscv.Opcode),
    X86(x86.Opcode),
};

impl Opcode {
    func aarch64(self):aarch64.Opcode {
        match self do { Opcode.AArch64(code) => { code }, _ => { aarch64.Opcode.Unknown } }
    };
    func arm(self):arm.Opcode {
        match self do { Opcode.Arm(code) => { code }, _ => { arm.Opcode.Unknown } }
    };
    func riscv(self):riscv.Opcode {
        match self do { Opcode.RiscV(code) => { code }, _ => { riscv.Opcode.Unknown } }
    };
    func x86(self):x86.Opcode {
        match self do { Opcode.X86(code) => { code }, _ => { x86.Opcode.Unknown } }
    };
    func is_unknown(self):Bool {
        match self do {
            Opcode.Unknown => { true },
            Opcode.AArch64(code) => { code == aarch64.Opcode.Unknown },
            Opcode.Arm(code) => { code == arm.Opcode.Unknown },
            Opcode.RiscV(code) => { code == riscv.Opcode.Unknown },
            Opcode.X86(code) => { code == x86.Opcode.Unknown },
        }
    };
    func same(self, other:Opcode):Bool {
        if self.is_unknown() then { return other.is_unknown(); };
        match self do {
            Opcode.Unknown => { false },
            Opcode.AArch64(code) => { code == other.aarch64() },
            Opcode.Arm(code) => { code == other.arm() },
            Opcode.RiscV(code) => { code == other.riscv() },
            Opcode.X86(code) => { code == other.x86() },
        }
    };
};

class Mc { opcode:Opcode, operands:Dsa[operand.Value], used:USize, attributes:machine.Attributes, };
func mc():Mc {
    Mc { opcode = Opcode.Unknown, operands = Dsa[operand.Value; 16u], used = 0u, attributes = machine.Attributes.Plain }
};
func from_machine(value:machine.Mc, opcode:Opcode):Mc {
    Mc { opcode = opcode, operands = value.operands, used = value.used, attributes = value.attributes }
};
# Lowering callers first project and validate their target's nominal enum.
func lower(value:Mc, id:USize):machine.Mc {
    machine.Mc { opcode = id, operands = value.operands, used = value.used, attributes = value.attributes }
};

impl Mc {
    func clear(self) {
        self.opcode = Opcode.Unknown;
        self.used = 0u;
        self.attributes = machine.Attributes.Plain;
    };
    func ensure(self, need:USize) {
        if need <= self.operands.len then { return; };
        let next = Dsa[operand.Value; need * 2u];
        let i = 0u;
        while i < self.used do {
            next[i] = self.operands[i];
            i = i + 1u;
        };
        self.operands = next;
    };
    func push(self, value:operand.Value) {
        self.ensure(self.used + 1u);
        self.operands[self.used] = value;
        self.used = self.used + 1u;
    };
    func push_imm(self, value:U64) { self.push(operand.immediate(value)); };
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
    func val(self, i:USize):U64 {
        assert(i < self.used, 39);
        operand.scalar(self.operands[i])
    };
};

export { Opcode, Mc, mc, from_machine, lower };
