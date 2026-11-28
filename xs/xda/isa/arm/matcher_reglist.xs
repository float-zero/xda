# Register-list syntax from ARMAsmParser::parseRegisterList.
import model from "../../core/mc";
import asm from "../../core/asm";
import tables from "../../core/exec";

class RegisterList { ok:Bool, regs:Dsa[USize], mask:USize };

func index(bank:Slc[USize], reg:USize):USize {
    let i = 0u;
    while i < bank.len do {
        if bank[i] == reg then { return i; };
        i = i + 1u;
    };
    bank.len
};

func parse(t:tables.Tables, token:StrView, bank:Slc[USize], quad:Slc[USize],
           status:USize, status_required:Bool, contiguous:Bool, allowed:USize):RegisterList {
    let result = RegisterList { ok = false, regs = Dsa[USize; 0u], mask = 0u };
    let text = asm.trim(token);
    if text.len < 3u or text[0u] != 123ub or text[text.len - 1u] != 125ub then { return result; };
    let end = text.len - 1u;
    let start = 1u;
    let first = bank.len;
    let previous = 0u;
    let previous_separator = 0ub;
    let have_status = false;
    while start < end do {
        let stop = start;
        while stop < end and text[stop] != 44ub and text[stop] != 45ub do { stop = stop + 1u; };
        let term = asm.trim(text[start..stop]);
        let reg = asm.register(t,term[..]);
        if reg == 0u then { return result; };
        if status != 0u and reg == status then {
            if stop != end or previous_separator == 45ub then { return result; };
            have_status = true;
        } else {
            let initial = index(bank,reg);
            let last = initial;
            if initial == bank.len then {
                let pair = index(quad,reg);
                if pair == quad.len then { return result; };
                initial = pair;
                last = initial + 1u;
            };
            let range_at = initial;
            if first == bank.len then { first = initial; }
            else {
                if previous_separator == 45ub then {
                    if last < previous then { return result; };
                    range_at = previous;
                } else if contiguous and initial != previous + 1u then { return result; };
            };
            while range_at <= last do {
                result.mask = result.mask | (1u << range_at);
                range_at = range_at + 1u;
            };
            previous = last;
        };
        if stop == end then { break; };
        previous_separator = text[stop];
        start = stop + 1u;
        if start == end then { return result; };
    };
    if status_required and (not have_status or result.mask == 0u) then { return result; };
    if (result.mask & ~allowed) != 0u or (not have_status and result.mask == 0u) then { return result; };
    let i = 0u;
    let count = if have_status then { 1u } else { 0u };
    while i < bank.len do {
        if (result.mask & (1u << i)) != 0u then { count = count + 1u; };
        i = i + 1u;
    };
    result.regs = Dsa[USize; count];
    i = 0u;
    let cursor = 0u;
    while i < bank.len do {
        if (result.mask & (1u << i)) != 0u then {
            result.regs[cursor] = bank[i];
            cursor = cursor + 1u;
        };
        i = i + 1u;
    };
    if have_status then { result.regs[cursor] = status; };
    result.ok = true;
    result
};

func separate_suffix(tokens:Dsa[Str], slot:USize, expected:USize, suffix:UByte):Dsa[Str] {
    if tokens.len + 1u != expected or slot == 0u or slot > tokens.len then { return tokens; };
    let token = tokens[slot - 1u];
    if token.len == 0u or token[token.len - 1u] != suffix then { return tokens; };
    let result = Dsa[Str; expected];
    let i = 0u;
    while i + 1u < slot do { result[i] = tokens[i]; i = i + 1u; };
    result[slot - 1u] = asm.trim(token[0u..token.len - 1u]);
    result[slot] = Str(token[token.len - 1u..token.len]);
    i = slot + 1u;
    while i < expected do { result[i] = tokens[i - 1u]; i = i + 1u; };
    result
};

func contains(inst:model.Mc, first:USize, reg:USize):Bool {
    let i = first;
    while i < inst.used do {
        if inst.is_reg(i) and inst.reg(i) == reg then { return true; };
        i = i + 1u;
    };
    false
};

export { RegisterList, parse, separate_suffix, contains };
