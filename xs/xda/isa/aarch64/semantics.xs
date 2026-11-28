import { U64 } from "builtins";
# Closed matcher helper ABI; all template arguments are resolved at build time.
class Range { low:U64, high:U64, };
class VectorList { count:USize, elements:USize, width:USize, };
enum RegisterSyntax { Scalar, Neon, SVEData, SVEPredicate, SVECounter };
enum RegisterShift { LSL, UXTW, SXTW };
enum MatrixShape { Array, Tile, Row, Column };
enum BitfieldAliasKind { Signed, Unsigned, Insert };
enum BitfieldPrintCase { None, Insert, Extract, Clear, LeftShift, RightShift, ExtendByte, ExtendHalf, ExtendWord };
enum ArithmeticExtendKind { Any, WSource, XSource };
enum MoveAliasKind { Zero, Ones, Logical };
enum ListConstraint { Exact, ImplicitType, Aligned, Strided };
class RegisterRule { syntax:RegisterSyntax, width:USize, register_class:USize };
class VectorShiftRule { vector:RegisterRule, shift:RegisterShift, amount:USize };
class ListRule {
    syntax:RegisterSyntax,
    constraint:ListConstraint,
    count:USize,
    elements:USize,
    width:USize,
    stride:USize,
};
class MatrixRule { shape:MatrixShape, width:USize, register_class:USize };
class ScaledRange { bits:USize, scale:USize, offset:USize };
class RegisterTransform { source:USize, destination:USize };
class ExactFloats { zero:USize, one:USize };
class MoveAlias { width:USize, shift:USize, inverted:Bool };
class ShiftedConversion { width:USize, negate:Bool };
enum SystemDirection { Read, Write };
union SystemEncoding { Invalid, Value(USize) };
enum PrefetchDomain { Unknown, Scalar, SVE, Range };
union PrefetchEncoding { Invalid, Value(USize) };
enum NamedDomain { DataBarrier, InstructionBarrier, TraceBarrier, BarrierXS, BTI, PSB, SVCR, VectorLength };
enum RegisterEquality { Exact, SubRegister, SuperRegister };
class VectorParse { shift:Bool, suffix:Bool };
union ParserRule {
    Generic, Unknown, NumericAddress, Floating, FloatingZero, Named(NamedDomain), SystemRegister,
    SystemCR, ImmediateRange, ShiftedImmediate, MatrixRegister, MatrixList,
    Predicate(RegisterSyntax), Vector(VectorParse), VectorList(RegisterSyntax),
    RegisterPair(USize), ZeroRegisterPair(USize), RegisterGroup(USize),
    NoIndexBase, ShiftedScalar, RelatedScalar(RegisterEquality),
    ScalarAlias(RegisterTransform),
    Condition(Bool),
};
union Predicate {
    Unsupported,
    Imm,
    ImmInRange(Range),
    AddSubImm,
    AddSubImmNeg,
    AdrLabel,
    CondCode,
    FPImm,
    Barrier,
    PSBHint,
    BTIHint,
    SysCR,
    SystemRegister(SystemDirection),
    SVCR,
    SVEPattern,
    SVEPredicateVector(USize, USize),
    SignedScaledImmediate(USize, USize),
    Shifter,
    Extend,
    ArithmeticExtend(ArithmeticExtendKind),
    Reg,
    UImm12Offset(USize),
    BranchTarget,
    LogicalImm64,
    LogicalImm32,
    MOVZMovAlias,
    MOVNMovAlias,
    MoveWideAlias(MoveAlias),
    GPR64as32,
    VectorIndex(Range),
    NeonVectorReg,
    NeonVectorRegLo(USize, USize),
    TypedVectorList(VectorList),
    GPR64WithShiftExtend(USize),
    GPR64(USize),
    FPRasZPR(USize),
    ArithmeticShifter(USize),
    LogicalShifter(USize),
    MovImm32Shifter,
    MovImm64Shifter,
    Prefetch,
    SImm9OffsetFB(USize),
    SImm7Offset(USize),
    SImm9Offset,
    GPR64sp0,
    RegisterRule(RegisterRule),
    ShiftedVectorRegister(VectorShiftRule),
    RelatedVectorList(ListRule),
    MatrixRule(MatrixRule),
    SignedImmediate(USize),
    UnsignedScaledImmediate(USize, USize),
    UnsignedScaledRange(ScaledRange),
    LogicalImmediate(USize),
    SVELogicalPreferred(USize),
    SVECopyImmediate(USize),
    SVEAddSubImmediate(USize),
    MemExtend(USize, Bool),
    LogicalVectorShift(USize),
    MoveVectorShift,
    ComplexRotation(USize, USize),
    SIMDBitMask,
    ExactRegister(USize),
    VectorLengthSpecifier,
    MatrixTileList,
    ExactFloat(ExactFloats),
    ProcessorState(Bool),
};
union Conversion {
    Unsupported,
    RegOperands,
    SysCROperands,
    SystemRegister(SystemDirection),
    VectorReg64Operands,
    ImmOperands,
    ImmScaledOperands(USize),
    ImmScaledRangeOperands(USize),
    CondCodeOperands,
    BarrierOperands,
    FPImmOperands,
    PSBHintOperands,
    BTIHintOperands,
    SVCROperands,
    PrefetchOperands,
    VectorIndexOperands,
    BranchTarget26Operands(USize),
    BranchTarget14Operands(USize),
    PCRelLabel19Operands(USize),
    UImm12OffsetOperands(USize),
    AdrLabelOperands(USize),
    AdrpLabelOperands(USize),
    ShifterOperands,
    ExtendOperands,
    Extend64Operands,
    MemExtendOperands,
    VectorListOperands,
    StridedVectorListOperands,
    MOVZMovAliasOperands(USize),
    MOVNMovAliasOperands(USize),
    ImmWithOptionalShiftOperands,
    LogicalImmOperands64,
    LogicalImmOperands32,
    ImmNegWithOptionalShiftOperands,
    ShiftedImmediateOperands(ShiftedConversion),
    MOVZMovAliasOperandsNoOp,
    LogicalImmediateOperands(USize, Bool),
    MappedRegisterOperands(RegisterTransform),
    VectorTupleOperands(USize),
    MatrixOperand,
    MatrixTileListOperand,
    ComplexRotationOperands(USize, USize),
    SIMDBitMaskOperand,
    MemExtendExplicitZero,
    ExactFloatOperand(ExactFloats),
    ProcessorStateOperand(Bool),
};
enum LabelKind { Unsupported, ByteOffset, WordOffset, PageOffset };
export {
    Range, VectorList, Predicate, Conversion, LabelKind, SystemDirection, SystemEncoding,
    PrefetchDomain, PrefetchEncoding,
    RegisterSyntax, RegisterShift, MatrixShape, ListConstraint, RegisterRule,
    VectorShiftRule, ListRule, MatrixRule, ScaledRange, RegisterTransform, ExactFloats,
    NamedDomain, RegisterEquality, VectorParse, ParserRule,
    BitfieldAliasKind, BitfieldPrintCase, ArithmeticExtendKind, MoveAliasKind, MoveAlias, ShiftedConversion,
};
