import { U64 } from "builtins";
import diagnostic from "../../core/diagnostic";
import result from "../../core/result";
import target from "../../core/target";

# ELF psABI numbers from LLVM 17.0.6 BinaryFormat/ELFRelocs/{AArch64,RISCV}.def.
@repr(USize) enum RelocationKind {
    R_RISCV_CALL_PLT = 19,
    R_RISCV_GOT_HI20 = 20,
    R_RISCV_TLS_GOT_HI20 = 21,
    R_RISCV_TLS_GD_HI20 = 22,
    R_RISCV_PCREL_HI20 = 23,
    R_RISCV_PCREL_LO12_I = 24,
    R_RISCV_PCREL_LO12_S = 25,
    R_RISCV_TPREL_ADD = 32,
    R_AARCH64_TLSDESC_CALL = 569,
};

union Symbol { External(Str), Anchor(USize) };
# Offsets refer to the .text section. Addends preserve the signed ELF64
# representation in a fixed-width two's-complement field on both host sizes.
class Relocation { offset:USize, kind:RelocationKind, symbol:Symbol, addend:U64 };
class Fragment {
    status:USize, diagnostic:diagnostic.Diagnostic,
    data:Dsa[UByte], relocations:Dsa[Relocation],
};
class Assembly {
    status:USize, diagnostic:diagnostic.Diagnostic, statement_index:USize,
    data:Dsa[UByte], relocations:Dsa[Relocation],
};

func from_encoded(encoded:result.Encoded):Fragment {
    let data = encoded.data;
    if encoded.used != data.len then {
        data = Dsa[UByte; encoded.used];
        let i = 0u;
        while i < data.len do { data[i] = encoded.data[i]; i = i + 1u; };
    };
    Fragment { status = encoded.status, diagnostic = encoded.diagnostic,
        data = data, relocations = Dsa[Relocation; 0u] }
};

func failed(status:USize, detail:diagnostic.Diagnostic):Fragment {
    Fragment { status = status, diagnostic = detail, data = Dsa[UByte; 0u], relocations = Dsa[Relocation; 0u] }
};

func failure(index:USize, status:USize, detail:diagnostic.Diagnostic):Assembly {
    Assembly { status = status, diagnostic = detail, statement_index = index,
        data = Dsa[UByte; 0u], relocations = Dsa[Relocation; 0u] }
};

func join(parts:Dsa[Fragment], size:USize, count:USize):Assembly {
    let data = Dsa[UByte; size];
    let relocs = Dsa[Relocation; count];
    let base = 0u;
    let next = 0u;
    let i = 0u;
    while i < parts.len do {
        let part = parts[i];
        let j = 0u;
        while j < part.data.len do {
            data[base + j] = part.data[j];
            j = j + 1u;
        };
        j = 0u;
        while j < part.relocations.len do {
            let relocation = part.relocations[j];
            let symbol = match relocation.symbol do {
                Symbol.External(name) => { Symbol.External(name) },
                Symbol.Anchor(offset) => { Symbol.Anchor(base + offset) },
            };
            relocs[next] = Relocation { offset = base + relocation.offset, kind = relocation.kind,
                symbol = symbol, addend = relocation.addend };
            next = next + 1u;
            j = j + 1u;
        };
        base = base + part.data.len;
        i = i + 1u;
    };
    Assembly { status = target.OK, diagnostic = diagnostic.Diagnostic.None,
        statement_index = parts.len, data = data, relocations = relocs }
};

export { join, Symbol, RelocationKind, Relocation, Fragment, Assembly, from_encoded, failed, failure };
