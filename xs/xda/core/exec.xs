import { U64 } from "builtins";
import names from "./names";
# Runtime types only. Wire formats are validated in xs/tools/tbl/exec_pack.xs.
import syntax from "./syntax";
import operand from "./operand";
import encoding from "./encoding";
class Operand { source:operand.Source, width:USize, signed:Bool, shift:USize, relative:Bool, kind:operand.Kind, bank:operand.Bank, bias:USize, allowed:USize, nonzero:Bool, capture_mask:USize, };
class Instruction { opcode:USize, modes:USize, predicate:USize, encoding:encoding.Encoding, syntax:Dsa[syntax.Command], ops:Dsa[Operand], };
class Tables { arch:USize, names:names.Catalog, registers:Dsa[USize], aliases:names.Catalog, alias_regs:Dsa[USize], rows:Dsa[Instruction], };
func sign(value:U64, width:USize):U64 {
    if width == 0u or width >= 64u then { return value; };
    let bit = 1u64 << ((width - 1u) as U64); (value ^ bit) - bit
};

# MSAM supports double-word division on 32-bit targets.
func remainder(value:U64, divisor:U64):U64 {
    value - (value / divisor) * divisor
};
