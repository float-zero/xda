# X86 decoder register families and their typed selection rules.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import fields from "./decode_fields";
import prefix from "./prefix";

enum Bank {
    Byte, ByteLegacy, ByteRex, Word, DWord, QWord, General,
    MM, XMM, YMM, ZMM, Mask, MaskPair, Tile, Stack, Segment, Debug, Control,
};
class Code { bank:Bank, number:USize, };

func general(width:prefix.Width):Bank {
    match width do {
        prefix.Width.W16 => { Bank.Word }, prefix.Width.W32 => { Bank.DWord }, prefix.Width.W64 => { Bank.QWord },
    }
};

func physical(f:fields.Fields, bank:Bank, number:USize):Code {
    let mode64 = f.mode == prefix.Mode.Long64;
    let has_extension = f.frame.rex != 0u or f.frame.extension.family != prefix.Family.Legacy;
    match bank do {
        Bank.General => { return physical(f, general(f.frame.operand_width), number); },
        Bank.Byte => {
            return Code {
                bank = if has_extension then { Bank.ByteRex } else { Bank.ByteLegacy },
                number = number & (if mode64 then { 15u } else { 7u }),
            };
        },
        Bank.Word => { number = number & 15u; },
        Bank.DWord => { number = number & 15u; },
        Bank.QWord => { number = number & 15u; },
        Bank.MM => { number = number & 7u; },
        Bank.Segment => { number = number & 7u; },
        _ => { },
    };
    Code { bank = bank, number = number }
};

export { Bank, Code, general, physical };
