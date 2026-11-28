# Build-time wire tags. Runtime code constructs enums and unions directly.
import operand from "../../xda/core/operand";
import encoding from "../../xda/core/encoding";
enum PredicateKind { Always, Feature, Not, All, Any };
func predicate_from_wire(value:USize):PredicateKind {
    match value do {
        0u => { PredicateKind.Always }, 1u => { PredicateKind.Feature }, 2u => { PredicateKind.Not },
        3u => { PredicateKind.All }, 4u => { PredicateKind.Any },
        _ => { assert(false, 95); PredicateKind.Always },
    }
};
func source_from_wire(value:USize):operand.Source {
    match value do {
        0u => { operand.Source.FixedBits }, 1u => { operand.Source.ModRMReg }, 2u => { operand.Source.ModRMRM },
        3u => { operand.Source.OpcodeRegister }, 4u => { operand.Source.Immediate }, 5u => { operand.Source.Tied },
        6u => { operand.Source.XLenImmediate }, 7u => { operand.Source.Condition }, 8u => { operand.Source.Fence }, 9u => { operand.Source.Rounding }, 10u => { operand.Source.Constant }, 11u => { operand.Source.CompressedLui }, 12u => { operand.Source.IndirectRegister },
        13u => { operand.Source.ArmModifiedImmediate }, 14u => { operand.Source.ThumbModifiedImmediate },
        15u => { operand.Source.ArmBranch }, 16u => { operand.Source.ThumbBranch },
        17u => { operand.Source.ThumbLongBranch }, 18u => { operand.Source.ThumbExchangeBranch },
        19u => { operand.Source.ArmMemoryImmediate }, 20u => { operand.Source.ThumbMemoryImmediate },
        21u => { operand.Source.ThumbMemoryScaled }, 22u => { operand.Source.ThumbMemoryStack },
        23u => { operand.Source.ArmShiftImmediate }, 24u => { operand.Source.ArmShiftRegister },
        25u => { operand.Source.ThumbShiftImmediate }, 26u => { operand.Source.CompressedLuiHint },
        _ => { assert(false, 36); operand.Source.FixedBits },
    }
};
func kind_from_wire(value:USize):operand.Kind {
    match value do {
        1u => { operand.Kind.Register }, 2u => { operand.Kind.Immediate }, 3u => { operand.Kind.Memory }, 4u => { operand.Kind.Tied },
        5u => { operand.Kind.ShiftedRegister },
        _ => { assert(false, 37); operand.Kind.Immediate },
    }
};
func bank_from_wire(value:USize):operand.Bank {
    match value do { 0u => { operand.Bank.ByteLegacy }, 1u => { operand.Bank.ByteRex }, 2u => { operand.Bank.Word }, 3u => { operand.Bank.DWord },
        4u => { operand.Bank.QWord }, 5u => { operand.Bank.Integer }, 6u => { operand.Bank.Float }, 7u => { operand.Bank.Double }, 8u => { operand.Bank.Vector128 },
        _ => { assert(false, 61); operand.Bank.Integer },
    }
};
func form_from_wire(value:USize):encoding.X86Form {
    match value do {
        1u => { encoding.X86Form.Raw }, 2u => { encoding.X86Form.OpcodeRegister },
        24u => { encoding.X86Form.Memory }, 25u => { encoding.X86Form.Memory }, 31u => { encoding.X86Form.Memory },
        40u => { encoding.X86Form.Register }, 41u => { encoding.X86Form.Register }, 47u => { encoding.X86Form.Register },
        _ => {
            if value >= 32u and value <= 39u then { return encoding.X86Form.MemoryExtension(value - 32u); };
            if value >= 48u and value <= 55u then { return encoding.X86Form.RegisterExtension(value - 48u); };
            assert(value >= 64u and value <= 127u, 40); encoding.X86Form.ExactModRM(value + 128u)
        },
    }
};
func map_from_wire(value:USize):encoding.OpcodeMap {
    match value do { 0u => { encoding.OpcodeMap.Primary }, 1u => { encoding.OpcodeMap.Escape0F }, 2u => { encoding.OpcodeMap.Escape0F38 }, 3u => { encoding.OpcodeMap.Escape0F3A }, _ => { assert(false, 41); encoding.OpcodeMap.Primary } }
};
func size_from_wire(value:USize):encoding.OperandSize {
    match value do { 0u => { encoding.OperandSize.Fixed }, 1u => { encoding.OperandSize.Word }, 2u => { encoding.OperandSize.DWord }, _ => { assert(false, 42); encoding.OperandSize.Fixed } }
};
func prefix_from_wire(value:USize):encoding.Prefix { match value do {
    0u => { encoding.Prefix.None }, 1u => { encoding.Prefix.Operand }, 2u => { encoding.Prefix.Repeat }, 3u => { encoding.Prefix.RepeatNotEqual },
    4u => { encoding.Prefix.NoMandatory },
    5u => { encoding.Prefix.NoMandatoryWordFamily },
    _ => { assert(false, 62); encoding.Prefix.None },
} };
