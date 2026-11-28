# LLVM/RISC-V floating-point rounding helper, independent of instruction opcodes.
enum Mode { NearestEven, TowardZero, Down, Up, NearestMaxMagnitude, Dynamic };
func text(value:USize):Str {
    match value do { 0u => { Str("rne") }, 1u => { Str("rtz") }, 2u => { Str("rdn") }, 3u => { Str("rup") }, 4u => { Str("rmm") }, 7u => { Str("dyn") }, _ => { Str("") } }
};
func valid(value:USize):Bool { value <= 4u or value == 7u };
export { Mode, text, valid };
