# Read-only display interface. Values are produced by generated enum methods.
class Catalog {
    used:USize,
    lookup:Callable[USize,Str],
};
impl Catalog {
    func get(self, index:USize):Str {
        if index >= self.used then { return Str("?"); };
        self.lookup(index)
    };
};
