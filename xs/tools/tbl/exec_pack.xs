import x86 from "../../xda/gen/x86/features";
import arm from "../../xda/gen/arm/features";
import rv from "../../xda/gen/riscv/features";
import wire from "./exec_wire";
# Build-time only: bounded executable pack reader.
import tables from "../../xda/core/exec";
import syntax from "../../xda/core/syntax";
import operand from "../../xda/core/operand";
import encoding from "../../xda/core/encoding";
class Validated { arch:USize, names:Dsa[Str], registers:Dsa[USize], aliases:Dsa[Str], alias_regs:Dsa[USize], rows:Dsa[tables.Instruction] };
class Reader { data:Dsa[UByte], pos:USize, };
class FeatureModel { count:USize, thumb2:USize, };
enum Truth { Unknown, False, True };
func number(r:Reader):USize {
    let n = 0u; let value = 0u;
    while n < 10u do {
        assert(r.pos < r.data.len, 1); let b = r.data[r.pos] as USize; r.pos = r.pos + 1u;
        assert(n < 9u or b <= 1u, 2); value = value | ((b & 127u) << (n * 7u));
        if b < 128u then { assert(n == 0u or b != 0u, 3); return value; }; n = n + 1u;
    }; assert(false, 4); 0u
};
func string(r:Reader):Str {
    let n = number(r); assert(n <= 4096u and n <= r.data.len - r.pos, 5);
    let i = 0u; while i < n do { let b = r.data[r.pos + i]; assert(b == 9ub or (b >= 32ub and b <= 126ub), 27); i = i + 1u; };
    let s = Str(r.data[r.pos..r.pos + n]); r.pos = r.pos + n; s
};
func u32(d:Dsa[UByte], p:USize):USize {
    d[p] as USize | (d[p + 1u] as USize << 8u) | (d[p + 2u] as USize << 16u) | (d[p + 3u] as USize << 24u)
};
func read_model(r:Reader, arch:USize):FeatureModel {
    let count = number(r);
    let expected = match arch do {
        2u => { x86.FEATURE_COUNT }, 3u => { arm.FEATURE_COUNT }, _ => { rv.FEATURE_COUNT },
    };
    assert(count > 0u and count <= 4096u and count == expected, 96);
    assert(r.data.len - r.pos >= 32u, 97);
    let i = 0u;
    while i < 8u do {
        let word = match arch do {
            2u => { x86.MODEL_SHA256[i] }, 3u => { arm.MODEL_SHA256[i] }, _ => { rv.MODEL_SHA256[i] },
        };
        assert(u32(r.data, r.pos) == word, 98);
        r.pos = r.pos + 4u;
        i = i + 1u;
    };
    i = 1u;
    while i <= count do {
        let record = string(r);
        let expected_record = match arch do {
            2u => { x86.atom_from_id(i).record_name() },
            3u => { arm.atom_from_id(i).record_name() },
            _ => { rv.atom_from_id(i).record_name() },
        };
        assert(record[..] == expected_record[..], 99);
        i = i + 1u;
    };
    let thumb2 = if arch == 3u then { arm.FeatureAtom.FeatureThumb2.id() } else { 0u };
    assert(arch != 3u or (thumb2 > 0u and thumb2 <= count), 100);
    FeatureModel { count = count, thumb2 = thumb2 }
};
func read_predicates(r:Reader, model:FeatureModel):Dsa[Truth] {
    let count = number(r);
    assert(count > 0u and count <= 65536u, 101);
    let values = Dsa[Truth; count];
    let depths = Dsa[USize; count];
    let i = 0u; let total_refs = 0u;
    while i < count do {
        let kind = wire.predicate_from_wire(number(r));
        assert((i == 0u) == (kind == wire.PredicateKind.Always), 102);
        let depth = 0u;
        values[i] = match kind do {
            wire.PredicateKind.Always => { Truth.True },
            wire.PredicateKind.Feature => {
                let id = number(r);
                assert(id > 0u and id <= model.count, 103);
                if id == model.thumb2 then { Truth.False } else { Truth.Unknown }
            },
            wire.PredicateKind.Not => {
                let child = number(r);
                assert(child < i, 104);
                total_refs = total_refs + 1u;
                depth = depths[child] + 1u;
                match values[child] do {
                    Truth.True => { Truth.False }, Truth.False => { Truth.True }, Truth.Unknown => { Truth.Unknown },
                }
            },
            _ => {
                let n = number(r);
                assert(n >= 2u and n <= 64u, 105);
                total_refs = total_refs + n;
                let all = kind == wire.PredicateKind.All;
                let result = if all then { Truth.True } else { Truth.False };
                let absorbing = if all then { Truth.False } else { Truth.True };
                let j = 0u; let previous = 0u;
                while j < n do {
                    let child = number(r);
                    assert(child < i and (j == 0u or child > previous), 106);
                    previous = child;
                    if depths[child] >= depth then { depth = depths[child] + 1u; };
                    if values[child] == absorbing then { result = absorbing; } else {
                        if values[child] == Truth.Unknown and result != absorbing then { result = Truth.Unknown; };
                    };
                    j = j + 1u;
                };
                result
            },
        };
        assert(depth <= 64u, 108);
        assert(total_refs <= 1048576u, 107);
        depths[i] = depth;
        i = i + 1u;
    };
    values
};
func load(data:Dsa[UByte]):Validated {
    assert(data.len >= 48u and data.len <= 16777216u, 6);
    assert(Str(data[0u..8u])[..] == "XDAEXEC2"[..], 7);
    assert(u32(data, 8u) == 2u and u32(data, 12u) == 1u and u32(data, 20u) == 0x110006u and u32(data, 24u) == 8u and u32(data, 28u) == 3u, 8);
    let arch = u32(data, 16u); assert(arch == 2u or arch == 3u or arch == 4u, 9);
    let count = u32(data, 32u); assert(count > 0u and count <= 65536u, 10);
    assert(u32(data, 36u) == data.len - 48u, 11);
    let hash = 2166136261u; let i = 48u;
    while i < data.len do { hash = ((hash ^ data[i] as USize) * 16777619u) & 0xffffffffu; i = i + 1u; };
    assert(hash == u32(data, 40u), 12);
    let r = Reader { data = data, pos = 48u };
    let predicate_values = read_predicates(r, read_model(r, arch));
    let nr = number(r);
    assert(nr > 0u and nr <= 65536u, 13); let names = Dsa[Str; nr]; i = 0u;
    while i < nr do { names[i] = string(r); i = i + 1u; };
    let registers = Dsa[USize; 288u]; i = 0u;
    while i < registers.len do { registers[i] = number(r); assert(registers[i] < nr, 14); i = i + 1u; };
    let alias_count = number(r); assert(alias_count <= 65536u, 63);
    let aliases = Dsa[Str; alias_count]; let alias_regs = Dsa[USize; alias_count]; i = 0u;
    while i < alias_count do { aliases[i] = string(r); alias_regs[i] = number(r); assert(alias_regs[i] < nr, 64); i = i + 1u; };
    let rows = Dsa[tables.Instruction; count]; i = 0u;
    while i < count do {
        let opcode = number(r); let modes = number(r); let predicate = number(r);
        assert(predicate < predicate_values.len, 65);
        let size = number(r); let form = number(r);
        let mask = number(r); let value = number(r); let byte = number(r); let map = number(r);
        let prefix = number(r); let rex = number(r); let opsize = number(r);
        let command_count = number(r); assert(command_count > 0u and command_count <= 64u, 67);
        let commands = Dsa[syntax.Command; command_count]; let ci = 0u;
        while ci < command_count do {
            let tag = number(r); assert(tag <= 1u, 68);
            commands[ci] = if tag == 0u then { syntax.Command.Literal(string(r)) } else { syntax.Command.Operand(number(r)) }; ci = ci + 1u;
        };
        assert(opcode <= 65535u, 28);
        assert(modes > 0u and modes <= 3u and byte <= 255u and map <= 3u, 15);
        assert(rex <= 1u and opsize <= 2u and prefix <= 5u, 16);
        assert((value & mask) == value, 17);
        let code = if arch == 2u then {
            assert(size == 0u and mask == 0u and value == 0u, 43);
            assert(prefix != 5u or (modes == 2u and rex == 1u and opsize == 0u), 109);
            encoding.Encoding.X86(encoding.X86Encoding { form = wire.form_from_wire(form), prefix = wire.prefix_from_wire(prefix), byte = byte,
                map = wire.map_from_wire(map), rex_w = rex == 1u, operand_size = wire.size_from_wire(opsize) })
        } else {
            assert((size == 4u or size == 2u) and mask <= ((1u << (size * 8u)) - 1u) and form == 0u and byte == 0u and map == 0u and rex == 0u and opsize == 0u and prefix == 0u, 18);
            if arch == 3u then {
                assert(modes == 2u or (modes == 1u and size == 4u), 71);
                if modes == 2u and size == 4u then { assert(predicate_values[predicate] == Truth.False, 72); };
            };
            encoding.Encoding.Fixed(encoding.FixedEncoding { size = size, mask = mask, value = value })
        };
        let d = tables.Instruction { opcode = opcode, modes = modes, predicate = predicate, encoding = code, syntax = commands, ops = Dsa[tables.Operand; 0u] };
        let no = number(r); assert(no <= 6u, 19); d.ops = Dsa[tables.Operand; no]; let j = 0u; let bound = mask;
        let wide_prefix_gpr = false;
        while j < no do {
            let source = number(r); let width = number(r); let sign = number(r); let shift = number(r);
            let relative = number(r); let kind = number(r); let bank = number(r); let bias = number(r); let allowed = number(r); let nonzero = number(r); let nb = number(r);
            assert(bank <= 8u and bias < 32u and allowed <= 0xffffffffu and nonzero <= 1u, 66);
            assert(source <= 26u and width <= 128u and sign <= 1u and shift <= (if arch == 3u then { 2u } else { 1u }) and relative <= 1u, 20);
            assert(kind >= 1u and kind <= (if arch == 3u then { 5u } else { 4u }) and nb <= 32u, 21);
            assert(source != 5u or width < no, 22);
            if arch == 2u then {
                assert((source >= 1u and source <= 5u) or source == 7u, 29);
                assert(nb == 0u and shift == 0u, 30);
                assert(source != 7u or (width < 16u and kind == 2u), 31);
                assert(source != 4u or (kind == 2u and (width == 0u or width == 8u or width == 16u or width == 32u or width == 64u)), 32);
                if width == 64u and kind == 1u and bank == 5u then { wide_prefix_gpr = true; };
            } else { if arch == 3u then {
                assert(source == 0u or source == 5u or source == 7u or (source >= 13u and source <= 25u), 73);
                assert(bank == 5u and bias == 0u and relative == 0u and nonzero == 0u, 74);
                if source <= 14u then { assert(shift == 0u and sign == 0u, 74); };
                if source == 0u then {
                    assert(nb > 0u and ((kind == 1u and width == 32u and allowed > 0u and allowed <= 65535u)
                        or (kind == 2u and width > 0u and width <= 32u)), 75);
                };
                if source == 5u then { assert(kind == 4u and nb == 0u, 76); };
                if source == 7u then { assert(kind == 2u and nb == 0u and width <= 14u, 77); };
                if source == 13u or source == 14u then {
                    assert(((source == 13u and modes == 1u) or (source == 14u and modes == 2u))
                        and size == 4u and kind == 2u and width == 32u and nb == 12u, 78);
                };
                if source >= 15u and source <= 18u then {
                    assert(kind == 2u and allowed == 0xffffffffu, 84);
                    match source do {
                        15u => { assert(modes == 1u and size == 4u and width == 26u and sign == 1u and (shift == 1u or shift == 2u), 85); },
                        16u => { assert(modes == 2u and shift == 1u and
                            ((size == 2u and width == 7u and sign == 0u)
                            or (size == 2u and (width == 9u or width == 12u) and sign == 1u)
                            or (size == 4u and width == 21u and sign == 1u)), 86); },
                        _ => { assert(modes == 2u and size == 4u and shift == 1u and width == 25u and sign == 1u, 87); },
                    };
                };
                if source >= 19u and source <= 22u then {
                    assert(kind == 3u and sign == 0u, 89);
                    match source do {
                        19u => { assert(modes == 1u and size == 4u and width == 17u and shift == 0u and nb == 17u and allowed > 0u and allowed <= 65535u, 90); },
                        20u => { assert(modes == 2u and size == 4u and width == 17u and shift == 0u and nb == 16u and allowed > 0u and allowed <= 32767u, 91); },
                        21u => { assert(modes == 2u and size == 2u and width == 8u and nb == 8u and allowed == 255u, 92); },
                        _ => { assert(modes == 2u and size == 2u and width == 8u and shift == 2u and nb == 8u and allowed == (1u << 13u), 93); },
                    };
                };
                if source >= 23u then {
                    assert(kind == 5u and size == 4u and width == 12u and sign == 0u and shift == 0u
                        and allowed > 0u and allowed <= 65535u, 111);
                    assert(modes == (if source == 25u then { 2u } else { 1u })
                        and nb == (if source == 24u then { 10u } else { 11u }), 112);
                };
            } else {
                assert(source == 0u or source == 5u or (source >= 6u and source <= 12u) or source == 26u, 33);
                if source == 26u then {
                    assert(arch == 4u and size == 2u and kind == 2u and width == 20u and sign == 0u
                        and shift == 0u and nonzero == 1u and nb == 6u, 114);
                };
                assert((kind <= 2u or kind == 4u) and (nb > 0u or source == 5u or source == 7u or source == 10u), 34);
            }; };
            let k = 0u; let captured = 0u;
            while k < nb do {
                let from_bit = number(r); let to_bit = number(r);
                assert(from_bit < 32u and to_bit < 64u - shift, 23);
                if arch == 3u then {
                    let binding_width = if source == 13u or source == 14u then { 12u } else {
                        if kind == 1u then { 4u } else {
                            if source >= 19u then { width } else { width - shift }
                        }
                    };
                    assert(from_bit < size * 8u and to_bit < binding_width, 79);
                    assert((bound & (1u << from_bit)) == 0u, 80);
                    bound = bound | (1u << from_bit);
                };
                captured = captured | (1u << to_bit); k = k + 1u;
            };
            if source == 13u or source == 14u then { assert(captured == 4095u, 81); };
            if source >= 15u and source <= 18u then {
                let implicit = if source == 18u then { 1u } else { 0u };
                let binding_mask = ((1u << (width - shift)) - 1u) & ~implicit;
                assert(captured == binding_mask and nb == width - shift - implicit, 88);
            };
            if source >= 19u and source <= 22u then {
                let implicit = if source == 20u then { 1u << 12u } else { 0u };
                assert(captured == (((1u << width) - 1u) & ~implicit), 94);
            };
            if source >= 23u and source <= 25u then {
                assert(captured == (if source == 24u then { 0xf6fu } else { 0xfefu }), 113);
            };
            if source == 26u then { assert(captured == 63u, 115); };
            d.ops[j] = tables.Operand { source = wire.source_from_wire(source), width = width, signed = sign == 1u, shift = shift,
                relative = relative == 1u, kind = wire.kind_from_wire(kind), bank = wire.bank_from_wire(bank), bias = bias,
                allowed = allowed, nonzero = nonzero == 1u, capture_mask = captured };
            j = j + 1u;
        };
        assert(prefix != 5u or wide_prefix_gpr, 110);
        if arch == 3u then { assert(bound == (1u << (size * 8u)) - 1u, 82); };
        let q = 0u;
        while q < no do {
            let o = d.ops[q];
            if o.source == operand.Source.Tied then {
                assert(d.ops[o.width].source != operand.Source.Tied, 35);
                if arch == 3u then { assert(d.ops[o.width].kind == operand.Kind.Register, 83); };
            };
            q = q + 1u;
        };
        ci = 0u;
        while ci < commands.len do {
            match commands[ci] do { syntax.Command.Operand(index) => { assert(index < no, 25); }, syntax.Command.Literal(_) => { } };
            ci = ci + 1u;
        };
        rows[i] = d; i = i + 1u;
    }; assert(r.pos == data.len, 26); Validated { arch = arch, names = names, registers = registers, aliases = aliases, alias_regs = alias_regs, rows = rows }
};
