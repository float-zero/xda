# Semantic operations are typed; numeric values exist only in the pack adapter.
import { U64 } from "builtins";
import { ArmShiftKind } from "../gen/arm/features";
enum Source { FixedBits, ModRMReg, ModRMRM, OpcodeRegister, Immediate, Tied, XLenImmediate, Condition, Fence, Rounding, Constant, CompressedLui, IndirectRegister, ArmModifiedImmediate, ThumbModifiedImmediate, ArmBranch, ThumbBranch, ThumbLongBranch, ThumbExchangeBranch, ArmMemoryImmediate, ThumbMemoryImmediate, ThumbMemoryScaled, ThumbMemoryStack, ArmShiftImmediate, ArmShiftRegister, ThumbShiftImmediate, CompressedLuiHint };
enum Kind { Register, Immediate, Memory, Tied, ShiftedRegister };
# Variant storage uses one VM word. The class keeps all 64 bits on 32-bit hosts.
class Bits64 { bits:U64, };
func bits64(value:U64):Bits64 { Bits64 { bits = value } };
class Memory { base:USize, scale:USize, index:USize, displacement:U64, segment:USize, };
union ArmDisplacement { Add(Bits64), Subtract(Bits64) };
class ArmMemory { base:USize, displacement:ArmDisplacement, };
class ArmImmediateShift { kind:ArmShiftKind, amount:U64, };
class ArmRegisterShift { kind:ArmShiftKind, register:USize, };
union ArmShift { Unshifted, Immediate(ArmImmediateShift), ByRegister(ArmRegisterShift), RotateThroughCarry };
class ArmShiftedRegister { register:USize, shift:ArmShift, };
union Value { Register(USize), Immediate(Bits64), Memory(Memory), ArmMemory(ArmMemory), ArmShiftedRegister(ArmShiftedRegister), ArmDisplacement(ArmDisplacement) };


func immediate(value:U64):Value { Value.Immediate(bits64(value)) };
func arm_add(magnitude:U64):ArmDisplacement { ArmDisplacement.Add(bits64(magnitude)) };
func arm_subtract(magnitude:U64):ArmDisplacement { ArmDisplacement.Subtract(bits64(magnitude)) };

func scalar(value:Value):U64 {
    match value do {
        Value.Register(reg) => { reg as U64 }, Value.Immediate(imm) => { imm.bits },
        Value.Memory(_) => { assert(false, 38); 0u64 },
        Value.ArmMemory(_) => { assert(false, 38); 0u64 },
        Value.ArmShiftedRegister(_) => { assert(false, 38); 0u64 },
        Value.ArmDisplacement(_) => { assert(false, 38); 0u64 },
    }
};
export { Source, Kind, Memory, ArmDisplacement, ArmMemory, ArmShiftKind, ArmImmediateShift,
    ArmRegisterShift, ArmShift, ArmShiftedRegister, Value, Bits64, bits64, immediate, arm_add, arm_subtract, scalar };

func register_id(value:Value):USize {
    match value do {
        Value.Register(reg) => { reg },
        _ => { assert(false, 38); 0u },
    }
};
export { register_id };

enum Bank { ByteLegacy, ByteRex, Word, DWord, QWord, Integer, Float, Double, Vector128 };

func bank_offset(bank:Bank):USize {
    match bank do { Bank.ByteLegacy => { 0u }, Bank.ByteRex => { 32u }, Bank.Word => { 64u }, Bank.DWord => { 96u },
        Bank.QWord => { 128u }, Bank.Integer => { 160u }, Bank.Float => { 192u }, Bank.Double => { 224u }, Bank.Vector128 => { 256u },
    }
};
export { Bank, bank_offset };
