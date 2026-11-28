# Explicit Thumb IT and MVE VPT stream state. The normalized masks use the
# LLVM 17 ARMDisassembler.cpp convention, where a set bit chooses Else.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
enum VectorPredicate { Then, Else };
union Predicate { Unconditional, Scalar(USize), Vector(VectorPredicate) };
class ThumbStream {
    scalar:Dsa[USize],
    vector:Dsa[VectorPredicate],
    scalar_left:USize,
    vector_left:USize,
};
func create():ThumbStream {
    ThumbStream { scalar = Dsa[USize; 4u], vector = Dsa[VectorPredicate; 4u],
                  scalar_left = 0u, vector_left = 0u }
};
impl ThumbStream {
    func current(self):Predicate {
        if self.scalar_left != 0u then { return Predicate.Scalar(self.scalar[self.scalar_left - 1u]); };
        if self.vector_left != 0u then { return Predicate.Vector(self.vector[self.vector_left - 1u]); };
        Predicate.Unconditional
    };
    func copy_from(self, source:ThumbStream) {
        self.scalar_left = source.scalar_left;
        self.vector_left = source.vector_left;
        let i = 0u;
        while i < source.scalar_left do { self.scalar[i] = source.scalar[i]; i = i + 1u; };
        i = 0u;
        while i < source.vector_left do { self.vector[i] = source.vector[i]; i = i + 1u; };
    };
    func next(self):Predicate {
        let current = self.current();
        match current do {
            Predicate.Scalar(_) => { self.scalar_left = self.scalar_left - 1u; },
            Predicate.Vector(_) => { self.vector_left = self.vector_left - 1u; },
            Predicate.Unconditional => { },
        };
        current
    };
    func start_scalar(self, base:USize, mask:USize) {
        self.scalar_left = 0u;
        if mask == 0u or mask > 15u then { return; };
        let bit = 1u;
        while (mask & bit) == 0u do { bit = bit << 1u; };
        bit = bit << 1u;
        while bit < 16u do {
            self.scalar[self.scalar_left] = base ^ (if (mask & bit) != 0u then { 1u } else { 0u });
            self.scalar_left = self.scalar_left + 1u;
            bit = bit << 1u;
        };
        self.scalar[self.scalar_left] = base;
        self.scalar_left = self.scalar_left + 1u;
    };
    func start_vector(self, mask:USize) {
        self.vector_left = 0u;
        if mask == 0u or mask > 15u then { return; };
        let bit = 1u;
        while (mask & bit) == 0u do { bit = bit << 1u; };
        bit = bit << 1u;
        while bit < 16u do {
            self.vector[self.vector_left] = if (mask & bit) != 0u then { VectorPredicate.Else } else { VectorPredicate.Then };
            self.vector_left = self.vector_left + 1u;
            bit = bit << 1u;
        };
        self.vector[self.vector_left] = VectorPredicate.Then;
        self.vector_left = self.vector_left + 1u;
    };
};
export { VectorPredicate, Predicate, ThumbStream, create };
