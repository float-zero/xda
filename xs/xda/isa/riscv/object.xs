import { U64 } from "builtins";
import diagnostic from "../../core/diagnostic";
import mc from "../../core/mc";
import obj from "../../obj/elf/object";
import target from "../../core/target";
import encoder from "../../gen/riscv/fixed_encoder";

func unsupported():obj.Fragment {
    obj.failed(target.UNSUPPORTED, diagnostic.Diagnostic.None)
};

# LLVM's symbolic high and low operands use zero bit placeholders in the
# emitted object. Keeping these instructions fixed-width preserves fixup offsets.
func words(first:mc.Mc, second:mc.Mc, size:USize, relocations:Dsa[obj.Relocation]):obj.Fragment {
    let data = Dsa[UByte; size];
    let offset = 0u;
    while offset < size do {
        let inst = if offset == 0u then { first } else { second };
        if encoder.encoded_size(inst.opcode) != 4u then { return unsupported(); };
        match encoder.encode(inst, false) do {
            encoder.Word.Invalid => { return unsupported(); },
            encoder.Word.Encoded(word) => {
                let byte = 0u;
                while byte < 4u do {
                    data[offset + byte] = ((word >> (8u * byte)) & 255u) as UByte;
                    byte = byte + 1u;
                };
            },
        };
        offset = offset + 4u;
    };
    obj.Fragment { status = target.OK, diagnostic = diagnostic.Diagnostic.None, data = data, relocations = relocations }
};

func external(kind:obj.RelocationKind, symbol:Str, addend:U64):obj.Relocation {
    obj.Relocation { offset = 0u, kind = kind, symbol = obj.Symbol.External(symbol), addend = addend }
};

func pair(high:USize, low:USize, dest:USize, scratch:USize, relocations:Dsa[obj.Relocation]):obj.Fragment {
    let upper = mc.mc();
    upper.opcode = high;
    upper.push_reg(scratch);
    upper.push_imm(0u64);
    let lower = mc.mc();
    lower.opcode = low;
    lower.push_reg(dest);
    lower.push_reg(scratch);
    lower.push_imm(0u64);
    words(upper, lower, 8u, relocations)
};

func address_pair(high:USize, low:USize, dest:USize, scratch:USize, high_kind:obj.RelocationKind,
    low_kind:obj.RelocationKind, symbol:Str, addend:U64):obj.Fragment {
    let relocations = Dsa[obj.Relocation; 2u];
    relocations[0u] = external(high_kind, symbol, addend);
    relocations[1u] = obj.Relocation { offset = 4u, kind = low_kind, symbol = obj.Symbol.Anchor(0u), addend = 0u64 };
    pair(high, low, dest, scratch, relocations)
};

func call_pair(high:USize, low:USize, scratch:USize, link:USize, symbol:Str, addend:U64):obj.Fragment {
    let relocations = Dsa[obj.Relocation; 1u];
    relocations[0u] = external(obj.RelocationKind.R_RISCV_CALL_PLT, symbol, addend);
    pair(high, low, link, scratch, relocations)
};

func thread_add(opcode:USize, source:mc.Mc, symbol:Str, addend:U64):obj.Fragment {
    let inst = mc.mc();
    inst.opcode = opcode;
    inst.push_reg(source.reg(0u));
    inst.push_reg(source.reg(1u));
    inst.push_reg(source.reg(2u));
    let relocations = Dsa[obj.Relocation; 1u];
    relocations[0u] = external(obj.RelocationKind.R_RISCV_TPREL_ADD, symbol, addend);
    words(inst, inst, 4u, relocations)
};

export { unsupported, address_pair, call_pair, thread_add };
