# Common single-instruction argument scan for fixed encoding architectures.
import asm from "./asm";

enum TargetSyntax { Arm, RiscV };

class Lexed {
    ok:Bool,
    mnemonic:Str,
    operands:Dsa[Str],
};

func exact(data:Dsa[Str], count:USize):Dsa[Str] {
    let out = Dsa[Str; count];
    let at = 0u;
    while at < count do { out[at] = data[at]; at = at + 1u; };
    out
};

func comment(byte:UByte, syntax:TargetSyntax):Bool {
    match syntax do {
        TargetSyntax.Arm => { byte == 64ub },
        TargetSyntax.RiscV => { byte == 35ub },
    }
};

func append(parts:Dsa[Str], used:USize, value:Str, syntax:TargetSyntax):USize {
    if used == parts.len or value.len == 0u then { return 0u; };
    if syntax == TargetSyntax.Arm and value[value.len - 1u] == 33ub then {
        let before = asm.trim(value[0u..value.len - 1u]);
        if before.len == 0u or used + 1u == parts.len then { return 0u; };
        parts[used] = before;
        parts[used + 1u] = Str("!");
        return used + 2u;
    };
    parts[used] = value;
    used + 1u
};

func split(text:StrView, limit:USize, syntax:TargetSyntax):Lexed {
    let result = Lexed { ok = false, mnemonic = Str(""), operands = Dsa[Str; 0u] };
    let start = 0u;
    while start < text.len and asm.space(text[start]) do { start = start + 1u; };
    let at = start;
    while at < text.len and not asm.space(text[at]) and not comment(text[at],syntax) do { at = at + 1u; };
    if at == start then { return result; };
    result.mnemonic = Str(text[start..at]);
    while at < text.len and asm.space(text[at]) do { at = at + 1u; };
    if at == text.len or comment(text[at],syntax) then { result.ok = true; return result; };
    let temporary = Dsa[Str; limit];
    let count = 0u;
    let nesting = Dsa[UByte; text.len];
    let depth = 0u;
    start = at;
    while at < text.len and not comment(text[at],syntax) do {
        let byte = text[at];
        if byte == 10ub or byte == 13ub or byte == 59ub then { return result; };
        let close = match byte do {
            40ub => { 41ub }, 123ub => { 125ub },
            91ub => { if syntax == TargetSyntax.Arm then { 93ub } else { 0ub } },
            _ => { 0ub },
        };
        if close != 0ub then {
            nesting[depth] = close;
            depth = depth + 1u;
        } else if byte == 41ub or byte == 125ub or byte == 93ub then {
            if depth == 0u or nesting[depth - 1u] != byte then { return result; };
            depth = depth - 1u;
        } else if byte == 44ub and depth == 0u then {
            let value = asm.trim(text[start..at]);
            count = append(temporary, count, value, syntax);
            if count == 0u then { return result; };
            start = at + 1u;
        };
        at = at + 1u;
    };
    let tail = asm.trim(text[start..at]);
    if depth != 0u then { return result; };
    count = append(temporary, count, tail, syntax);
    if count == 0u then { return result; };
    result.operands = exact(temporary, count);
    result.ok = true;
    result
};

export { Lexed, TargetSyntax, split, exact };
