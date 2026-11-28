# Closed encoding-helper semantics. Parameters and register IDs come from LLVM.
union Operation {
    Unsupported, Machine, Identity,
    RegisterOffset(USize), RegisterMultiple(USize),
    VectorShiftLeft(USize), VectorShiftRight(USize),
    AddSubImmediate, FixedPointScale, MoveWideImmediate, Increment,
    MoveVectorShift, VectorShift, StridedRegister(USize), MemoryExtend, OptionalShift8,
};
export { Operation };
