# Each target generates its predicate evaluation during context creation.
class PredicateCache { values:Dsa[UByte], };
impl PredicateCache {
    func enabled(self, predicate:USize):Bool {
        predicate < self.values.len and self.values[predicate] != 0ub
    };
};
export { PredicateCache };
