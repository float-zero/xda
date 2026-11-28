# instruction/common — 两套字节码解码器共享的结果模型与文本格式化。

import { NUM_BYTE_OF_SIZE } from "builtins";

class DecodedInstruction {
    valid: Bool,
    offset: USize,
    opcode: USize,
    length: USize,
    mnemonic: Str,
    operands: Str,
};

class InstructionStream {
    valid: Bool,
    instructions: Dsa[DecodedInstruction],
}

func invalid_instruction(offset: USize, opcode: USize): DecodedInstruction {
    DecodedInstruction {
        valid = false, offset = offset, opcode = opcode, length = 0u,
        mnemonic = Str("invalid"), operands = Str(""),
    }
}

func invalid_instruction_stream(): InstructionStream {
    InstructionStream {
        valid = false, instructions = Dsa[DecodedInstruction; 0],
    }
}

# 控制流目标必须指向一条已完整解码指令的首字节；只落在 code
# 字节范围内还不够，否则可能跳进另一条指令的 operand。
func instruction_boundary(instructions: Dsa[DecodedInstruction], target: ISize): Bool {
    if target < 0i then { return false; } else { };
    let offset = target as USize; let low = 0u; let high = instructions.len;
    while low < high do {
        let mid = low + (high - low) / 2u;
        if instructions[mid].offset == offset then { return true; }
        else if instructions[mid].offset < offset then { low = mid + 1u; }
        else { high = mid; };
    };
    false
}

# Escape untrusted string constants without losing embedded NUL/control bytes.
func dis_quote(value: Str): Str {
    let result = Str("\""); let i = 0u; let hex = Str("0123456789abcdef");
    while i < value.len do {
        let b: USize = value[i];
        if b == 34u then { result = result + Str("\\\""); }
        else if b == 92u then { result = result + Str("\\\\"); }
        else if b < 32u or b == 127u then {
            let hi = b / 16u; let lo = b % 16u;
            result = result + Str("\\x") + Str(hex[hi..hi + 1u]) + Str(hex[lo..lo + 1u]);
        } else { result = result + Str(value[i..i + 1u]); };
        i = i + 1u;
    }; result + Str("\"")
}

func dis_u2s(value: USize): Str {
    let digits = Dsa[UByte; 10];
    digits[0] = c"0"; digits[1] = c"1"; digits[2] = c"2";
    digits[3] = c"3"; digits[4] = c"4"; digits[5] = c"5";
    digits[6] = c"6"; digits[7] = c"7"; digits[8] = c"8"; digits[9] = c"9";
    let buffer = Dsa[UByte; 24]; let pos = 24u; let rest = value;
    if rest == 0u then { pos = 23u; buffer[pos] = c"0"; }
    else {
        while rest > 0u do {
            pos = pos - 1u; buffer[pos] = digits[rest % 10u]; rest = rest / 10u;
        };
    };
    Str(buffer[pos..24u])
}

func dis_i2s(value: ISize): Str {
    let min_magnitude = 1u << (NUM_BYTE_OF_SIZE * 8u - 1u);
    let minimum = 0i - (min_magnitude - 1u) as ISize - 1i;
    if value == minimum then { Str("-") + dis_u2s(min_magnitude) }
    else if value < 0i then { Str("-") + dis_u2s((0i - value) as USize) }
    else { dis_u2s(value as USize) }
}

func dis_signed(value: USize, width: USize): ISize {
    if width == 0u or width >= NUM_BYTE_OF_SIZE * 8u then { dis_twos_to_isize(value) }
    else {
        let sign = 1u << (width - 1u);
        if (value & sign) != 0u then {
            (value as ISize) - ((1u << width) as ISize)
        } else { value as ISize }
    }
}

func dis_twos_to_isize(value: USize): ISize {
    let max_positive = (1u << (NUM_BYTE_OF_SIZE * 8u - 1u)) - 1u;
    if value <= max_positive then { value as ISize }
    else {
        let magnitude = (value ^ ~0u) + 1u;
        if magnitude > max_positive then { 0i - (max_positive as ISize) - 1i }
        else { 0i - (magnitude as ISize) }
    }
}

func instruction_text(value: DecodedInstruction): Str {
    let line = dis_u2s(value.offset) + Str(": ") + value.mnemonic;
    if value.operands.len > 0u then { line + Str(" ") + value.operands }
    else { line }
}

enum AssemblyStatus { Ok, Syntax, Operand, Range, Reference, Version };
class AssembleResult { status:AssemblyStatus, bytes:Dsa[UByte] };
func assembly_failure(status:AssemblyStatus):AssembleResult {
    AssembleResult { status = status, bytes = Dsa[UByte; 0u] }
};
