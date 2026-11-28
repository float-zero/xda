# Build-only validation for the canonical X86 execution bundle.
import r from "./exec_pack";
import file from "./packv1";

class Section { count:USize, start:USize, end:USize };
class Records {
    role:Dsa[UByte], logical:Dsa[USize], flat:Dsa[USize], parts:Dsa[USize],
    map:Dsa[USize], opcode:Dsa[USize], form:Dsa[USize], encoding:Dsa[USize],
    predicates:Dsa[USize], shape_start:Dsa[USize], shape_end:Dsa[USize],
    byte_immediate:Dsa[UByte], contextual:Dsa[UByte],
};
enum Choice { Constant, Mode, RegMemMisc, RegMemGroup, Full };
enum OperandPart { Whole, Base, Scale, Index, Displacement, Segment };
enum Render { Input, Tied, Immediate, Register };
enum WriterCommand { Text, Operand };
func decision(value:USize):Choice {
    match value do {
        0u => { Choice.Constant }, 1u => { Choice.Mode }, 2u => { Choice.RegMemMisc },
        3u => { Choice.RegMemGroup }, 4u => { Choice.Full },
        _ => { assert(false, 310); Choice.Constant },
    }
};
func part(value:USize):OperandPart {
    match value do {
        0u => { OperandPart.Whole }, 1u => { OperandPart.Base }, 2u => { OperandPart.Scale },
        3u => { OperandPart.Index }, 4u => { OperandPart.Displacement }, 5u => { OperandPart.Segment },
        _ => { assert(false, 311); OperandPart.Whole },
    }
};
func conversion(value:USize):Render {
    match value do {
        0u => { Render.Input }, 1u => { Render.Tied }, 2u => { Render.Immediate }, 3u => { Render.Register },
        _ => { assert(false, 312); Render.Input },
    }
};
func command(value:USize):WriterCommand {
    match value do {
        0u => { WriterCommand.Text }, 1u => { WriterCommand.Operand },
        _ => { assert(false, 313); WriterCommand.Text },
    }
};
func count(reader:r.Reader, limit:USize):USize {
    let n = r.number(reader); assert(n <= limit, 314); n
};
func finish(reader:r.Reader, section:Section) { assert(reader.pos == section.end, 315); };
func text(reader:r.Reader):Str { let value = r.string(reader); assert(value.len != 0u, 316); value };
func logical_source(enc:Dsa[USize], types:Dsa[USize], slot:USize):USize {
    let hops = 0u;
    while enc[slot] == 33u do {
        let id = types[slot];
        assert(id >= 30u and id < 30u + enc.len and hops < enc.len, 368);
        slot = id - 30u;
        hops = hops + 1u;
    };
    types[slot]
};
func projection_count(kind:USize):USize {
    if kind >= 8u and kind <= 12u then { return 5u; };
    if kind == 13u or kind == 15u then { return 2u; };
    1u
};
func expected_projection(kind:USize, index:USize):OperandPart {
    if kind >= 8u and kind <= 12u then { return part(index + 1u); };
    if kind == 13u then { if index == 0u then { return OperandPart.Base; }; return OperandPart.Segment; };
    if kind == 14u then { return OperandPart.Base; };
    if kind == 15u then { if index == 0u then { return OperandPart.Displacement; }; return OperandPart.Segment; };
    OperandPart.Whole
};
func source_matches(encoding:USize, kind:USize):Bool {
    if kind == 8u then { return encoding >= 2u and encoding <= 8u; };
    if kind == 9u then { return encoding == 9u; };
    if kind >= 10u and kind <= 12u then { return encoding >= 10u and encoding <= 16u; };
    if kind == 13u then { return encoding == 34u; };
    if kind == 14u then { return encoding == 35u; };
    if kind == 15u then { return encoding == 29u; };
    if kind == 16u then { return encoding == 27u; };
    if kind >= 30u then { return encoding == 33u; };
    if encoding == 18u then { return kind == 21u; };
    if encoding == 30u or encoding == 32u then { return kind == 6u; };
    encoding != 9u and (encoding < 10u or encoding > 16u) and encoding != 27u and
        encoding != 29u and encoding < 33u
};
func decode_directory(data:Dsa[UByte]):Dsa[Section] {
    assert(r.u32(data, 48u) == 12u, 317);
    let sec = Dsa[Section; 12u];
    let previous_end = 296u;
    let i = 0u;
    while i < sec.len do {
        let at = 56u + i * 20u;
        let id = r.u32(data, at);
        let entries = r.u32(data, at + 4u);
        let start = r.u32(data, at + 8u) + 48u;
        let bytes = r.u32(data, at + 12u);
        let checksum = r.u32(data, at + 16u);
        assert(id == i + 1u and start == previous_end and start <= data.len, 318);
        assert(bytes <= data.len - start and (entries > 0u or i >= 10u) and entries <= 1048576u, 319);
        assert(checksum == file.checksum(data, start, bytes), 320);
        previous_end = start + bytes;
        sec[i] = Section { count = entries, start = start, end = previous_end };
        i = i + 1u;
    };
    assert(previous_end == data.len, 321);
    sec
};
func records(data:Dsa[UByte], sec:Section, max_records:USize, predicates:USize):Records {
    let out = Records { role = Dsa[UByte; max_records], logical = Dsa[USize; max_records],
        flat = Dsa[USize; max_records], parts = Dsa[USize; max_records * 6u],
        map = Dsa[USize; max_records], opcode = Dsa[USize; max_records], form = Dsa[USize; max_records],
        encoding = Dsa[USize; max_records],
        predicates = Dsa[USize; max_records], shape_start = Dsa[USize; max_records],
        shape_end = Dsa[USize; max_records], byte_immediate = Dsa[UByte; max_records],
        contextual = Dsa[UByte; max_records] };
    let rd = r.Reader { data = data, pos = sec.start };
    let fields = Dsa[USize; 20u];
    let last = 0u; let i = 0u;
    while i < sec.count do {
        let uid = count(rd, max_records - 1u);
        assert(uid > last, 322); last = uid;
        text(rd);
        let role = count(rd, 3u);
        assert(role == 2u or role == 3u, 323);
        out.role[uid] = role as UByte;
        out.predicates[uid] = count(rd, predicates);
        out.shape_start[uid] = rd.pos;
        let j = 0u;
        while j < fields.len do { fields[j] = r.number(rd); j = j + 1u; };
        let encoding = fields[0u]; let map = fields[1u]; let opcode = fields[2u];
        let form = fields[3u]; let prefix = fields[4u];
        assert(encoding <= 3u and map <= 9u and opcode <= 255u and prefix <= 4u and
            fields[5u] <= 2u and fields[6u] <= 3u, 314);
        assert((form >= 1u and form <= 10u) or (form >= 20u and form <= 127u and form != 29u and form != 45u), 324);
        out.map[uid] = map; out.opcode[uid] = opcode; out.form[uid] = form; out.encoding[uid] = encoding;
        j = 7u;
        while j < fields.len do {
            if j != 15u then { assert(fields[j] <= 1u, 314); };
            j = j + 1u;
        };
        let mask = fields[10u]; let zero = fields[11u]; let broadcast = fields[12u];
        let ll2 = fields[13u]; let rc = fields[14u]; let cd8 = fields[15u];
        assert(encoding == 3u or (mask == 0u and zero == 0u and broadcast == 0u and ll2 == 0u and rc == 0u and cd8 == 0u), 325);
        assert(zero <= mask and (rc == 0u or broadcast == 1u), 326);
        assert(cd8 <= 64u and (cd8 == 0u or (cd8 & (cd8 - 1u)) == 0u), 327);
        assert(encoding != 2u or (map >= 4u and map <= 6u), 328);
        assert(encoding == 0u or prefix != 0u, 329);
        let slots = count(rd, 6u);
        out.logical[uid] = slots;
        let enc = Dsa[USize; slots]; let types = Dsa[USize; slots];
        j = 0u;
        while j < slots do {
            enc[j] = count(rd, 35u);
            types[j] = count(rd, 34u);
            assert(enc[j] != 0u and types[j] != 0u, 330);
            assert(source_matches(enc[j], types[j]), 369);
            j = j + 1u;
        };
        let flat = count(rd, 30u);
        out.flat[uid] = flat;
        let seen = 0u; j = 0u;
        let logical = 0u; let projected = 0u;
        while j < flat do {
            let n = count(rd, slots);
            assert(n < slots and (j == 0u or n >= logical) and (n == logical or (n == logical + 1u and projected > 0u)), 331);
            if n != logical then { logical = n; projected = 0u; };
            let value = count(rd, 5u);
            let kind = logical_source(enc, types, n);
            assert(projected < projection_count(kind) and part(value) == expected_projection(kind, projected), 370);
            if projected == 0u then { seen = seen | (1u << n); };
            out.parts[uid * 6u + n] = out.parts[uid * 6u + n] + 1u;
            projected = projected + 1u;
            assert(projected <= 5u, 332);
            j = j + 1u;
        };
        assert(seen == ((1u << slots) - 1u), 333);
        if slots == 1u and enc[0u] == 19u and (types[0u] == 6u or types[0u] == 7u) then {
            out.byte_immediate[uid] = 1ub;
        };
        j = 0u;
        while j < slots do {
            assert(out.parts[uid * 6u + j] == projection_count(logical_source(enc, types, j)), 371);
            j = j + 1u;
        };
        out.shape_end[uid] = rd.pos;
        i = i + 1u;
    };
    finish(rd, sec);
    out
};
func selectors(data:Dsa[UByte], sec:Section, instructions:Records) {
    let rd = r.Reader { data = data, pos = sec.start };
    let prior = 0u; let i = 0u;
    while i < sec.count do {
        let map = count(rd, 9u); let ctx = count(rd, 184u); let opcode = count(rd, 255u);
        let key = (map * 185u + ctx) * 256u + opcode;
        assert(i == 0u or prior < key, 334); prior = key;
        let shape = decision(r.number(rd));
        let n = match shape do {
            Choice.Constant => { 1u }, Choice.Mode => { 2u }, Choice.RegMemMisc => { 72u },
            Choice.RegMemGroup => { 16u }, Choice.Full => { 256u },
        };
        assert(r.number(rd) == n, 335);
        let j = 0u; let any = false;
        while j < n do {
            let uid = count(rd, instructions.role.len - 1u);
            if uid != 0u then {
                assert(instructions.role[uid] == 3ub, 336);
                assert(instructions.map[uid] == map, 372);
                let base = instructions.opcode[uid];
                let form = instructions.form[uid];
                if form == 2u then { assert(opcode >= base and opcode - base < 8u, 373); }
                else {
                    if form == 9u or form == 20u or form == 28u or form == 30u or form == 44u or form == 46u then {
                        assert(opcode >= base and opcode - base < 16u, 373);
                    } else { assert(opcode == base, 373); };
                };
                any = true;
            };
            j = j + 1u;
        };
        assert(any, 337);
        i = i + 1u;
    };
    finish(rd, sec);
};
func class_graph(data:Dsa[UByte], sec:Section, register_count:USize):Dsa[USize] {
    assert(sec.count <= 4096u, 338);
    let rd = r.Reader { data = data, pos = sec.start };
    let count_parents = Dsa[USize; sec.count];
    let parents = Dsa[USize; sec.count * 32u];
    let roles = Dsa[USize; sec.count];
    let i = 0u;
    while i < sec.count do {
        let kind = count(rd, 2u); let render = count(rd, 11u);
        assert((kind == 0u and render == 0u) or (kind != 0u and render != 0u), 339);
        roles[i] = render;
        text(rd);
        let n = count(rd, 32u);
        count_parents[i] = n;
        let j = 0u;
        while j < n do {
            let id = count(rd, sec.count - 1u);
            assert(id != i, 340);
            parents[i * 32u + j] = id;
            j = j + 1u;
        };
        let regs = count(rd, register_count);
        assert(kind == 1u or regs == 0u, 341);
        j = 0u;
        while j < regs do { assert(count(rd, register_count) != 0u, 342); j = j + 1u; };
        i = i + 1u;
    };
    finish(rd, sec);
    let depths = Dsa[UByte; sec.count]; let remaining = sec.count;
    let depth = 1u;
    while remaining != 0u do {
        assert(depth <= 64u, 343);
        let before = remaining;
        i = 0u;
        while i < sec.count do {
            if depths[i] == 0ub then {
                let valid = true; let j = 0u;
                while j < count_parents[i] do {
                    let parent_depth = depths[parents[i * 32u + j]] as USize;
                    valid = valid and parent_depth > 0u and parent_depth < depth;
                    j = j + 1u;
                };
                if valid then { depths[i] = depth as UByte; remaining = remaining - 1u; };
            };
            i = i + 1u;
        };
        assert(remaining < before, 344);
        depth = depth + 1u;
    };
    roles
};
func modes(reader:r.Reader) {
    let n = count(reader, 5u); let i = 0u;
    while i < n do { count(reader, 4u); i = i + 1u; };
};
func matcher(data:Dsa[UByte], sec:Section, instructions:Records, classes:Dsa[USize], register_count:USize) {
    let reader = r.Reader { data = data, pos = sec.start }; let i = 0u;
    let policy = Dsa[USize; 4u];
    while i < sec.count do {
        let uid = count(reader, instructions.role.len - 1u);
        assert(instructions.role[uid] != 0ub, 345);
        policy[0u] = count(reader, 1u); text(reader); text(reader); modes(reader);
        policy[1u] = count(reader, 3u);
        policy[2u] = count(reader, 1u);
        policy[3u] = count(reader, 2u);
        let variant = policy[0u]; let width = policy[1u];
        let immediate = policy[2u]; let commute = policy[3u];
        assert((width == 0u and immediate == 0u) or
               (width != 0u and variant == 1u and instructions.logical[uid] == 1u), 375);
        assert(commute == 0u or (instructions.encoding[uid] == 1u and instructions.map[uid] == 1u and
            instructions.form[uid] == 41u and instructions.logical[uid] == commute + 2u), 376);
        let input_count = count(reader, 32u);
        let input = Dsa[USize; input_count]; let j = 0u;
        while j < input_count do { input[j] = count(reader, classes.len - 1u); j = j + 1u; };
        let steps = count(reader, instructions.logical[uid]); let projected = 0u;
        j = 0u;
        while j < steps do {
            let kind = conversion(r.number(reader));
            let width = count(reader, 5u);
            assert(width > 0u and width == instructions.parts[uid * 6u + j], 346);
            match kind do {
                Render.Input => {
                    let idx = count(reader, input_count);
                    assert(idx < input_count and classes[input[idx]] != 0u, 347);
                },
                Render.Tied => { assert(r.number(reader) < projected and r.number(reader) < input_count and r.number(reader) < input_count, 348); },
                Render.Immediate => { r.number(reader); },
                Render.Register => { assert(count(reader, register_count) != 0u, 349); },
            };
            projected = projected + width;
            j = j + 1u;
        };
        assert(projected == instructions.flat[uid] and steps == instructions.logical[uid], 350);
        i = i + 1u;
    };
    finish(reader, sec);
};
func writer(data:Dsa[UByte], sec:Section, records:Records) {
    let reader = r.Reader { data = data, pos = sec.start }; let i = 0u;
    while i < sec.count do {
        count(reader, 1u);
        let uid = count(reader, records.role.len - 1u);
        assert(records.role[uid] == 3ub or records.contextual[uid] == 1ub, 351);
        if count(reader, 1u) == 1u then {
            let conditions = count(reader, 32u); let j = 0u;
            while j < conditions do {
                assert(r.number(reader) < records.flat[uid], 352);
                r.number(reader); j = j + 1u;
            };
        };
        let commands = count(reader, 128u); let j = 0u;
        assert(commands > 0u, 353);
        while j < commands do {
            match command(r.number(reader)) do {
                WriterCommand.Text => { r.string(reader); },
                WriterCommand.Operand => {
                    count(reader, 27u);
                    assert(r.number(reader) < records.flat[uid], 354);
                },
            };
            j = j + 1u;
        };
        i = i + 1u;
    };
    finish(reader, sec);
};
func decoder_siblings(data:Dsa[UByte], sec:Section, inst:Records) {
    let seen = Dsa[UByte; inst.role.len];
    let rd = r.Reader { data = data, pos = sec.start };
    let index = 0u; let prior = 0u;
    assert(sec.count < inst.role.len, 373);
    while index < sec.count do {
        let canonical = count(rd, inst.role.len - 1u);
        let alias = count(rd, inst.role.len - 1u);
        let contextual = inst.form[canonical] == 10u;
        assert(canonical > prior and inst.role[canonical] == 3ub and inst.role[alias] == 2ub and
            seen[alias] == 0ub and inst.predicates[alias] != 0u and inst.predicates[canonical] != 0u and
            (inst.predicates[alias] == inst.predicates[canonical]) == contextual, 373);
        prior = canonical;
        seen[alias] = 1ub;
        let first = inst.shape_start[canonical]; let second = inst.shape_start[alias];
        let bytes = inst.shape_end[canonical] - first;
        let family = if contextual then { 0ub } else { 1ub };
        assert(bytes == inst.shape_end[alias] - second and data[first] == family, 374);
        if contextual then {
            assert(inst.map[canonical] == 0u and inst.logical[canonical] == 0u, 374);
            inst.contextual[alias] = 1ub;
        };
        let step = 0u;
        while step < bytes do {
            assert(data[first + step] == data[second + step], 374);
            step = step + 1u;
        };
        index = index + 1u;
    };
    finish(rd, sec);
};
func implicit_shift_alias(data:Dsa[UByte], inst:Records, source:USize, destination:USize, immediate:USize):Bool {
    let form = inst.form[source];
    let opcode = inst.opcode[source];
    if immediate != 1u or (opcode != 0xc0u and opcode != 0xc1u) or
       inst.opcode[destination] != opcode + 16u or form != inst.form[destination] or
       not ((form >= 32u and form <= 39u) or (form >= 48u and form <= 55u)) then { return false; };
    if inst.logical[source] != inst.logical[destination] + 1u or
       inst.flat[source] != inst.flat[destination] + 1u then { return false; };
    let source_wire = r.Reader { data = data, pos = inst.shape_start[source] };
    let destination_wire = r.Reader { data = data, pos = inst.shape_start[destination] };
    let index = 0u;
    while index < 20u do {
        let a = r.number(source_wire); let b = r.number(destination_wire);
        if index != 2u and a != b then { return false; };
        index = index + 1u;
    };
    let source_slots = r.number(source_wire); let destination_slots = r.number(destination_wire);
    index = 0u;
    while index < destination_slots * 2u do {
        if r.number(source_wire) != r.number(destination_wire) then { return false; };
        index = index + 1u;
    };
    let encoding = r.number(source_wire); let kind = r.number(source_wire);
    if encoding != 19u or kind != 7u then { return false; };
    r.number(source_wire);
    let destination_parts = r.number(destination_wire);
    index = 0u;
    while index < destination_parts * 2u do {
        if r.number(source_wire) != r.number(destination_wire) then { return false; };
        index = index + 1u;
    };
    r.number(source_wire) == source_slots - 1u and r.number(source_wire) == 0u
};
func immediate_aliases(data:Dsa[UByte], sec:Section, inst:Records) {
    let rd = r.Reader { data = data, pos = sec.start };
    let link = Dsa[USize; 3u];
    let index = 0u; let prior = 0u;
    while index < sec.count do {
        link[0u] = count(rd, inst.role.len - 1u);
        link[1u] = count(rd, inst.role.len - 1u);
        link[2u] = count(rd, 255u);
        let source = link[0u]; let destination = link[1u]; let immediate = link[2u];
        let order = source * 256u + immediate;
        assert(order > prior and inst.role[source] == 3ub and inst.role[destination] == 3ub and
            inst.encoding[source] == 0u and inst.encoding[destination] == 0u and
            inst.map[source] == 0u and inst.map[destination] == 0u and
            ((inst.form[source] == 1u and inst.form[destination] == 1u and
              inst.byte_immediate[source] == 1ub and inst.logical[destination] == 0u) or
             implicit_shift_alias(data, inst, source, destination, immediate)) and
            inst.predicates[source] != 0u and inst.predicates[source] == inst.predicates[destination], 377);
        prior = order;
        index = index + 1u;
    };
    finish(rd, sec);
};
func validate(data:Dsa[UByte]) {
    assert(data.len >= 296u and data.len <= 16777216u, 355);
    assert(Str(data[0u..8u])[..] == "XDAEXEC2"[..], 356);
    assert(r.u32(data, 8u) == 2u and r.u32(data, 12u) == 3u and r.u32(data, 16u) == 2u and
        r.u32(data, 20u) == 0x110006u and r.u32(data, 24u) == 9u and r.u32(data, 28u) == 7u, 357);
    assert(r.u32(data, 36u) == data.len - 48u and r.u32(data, 40u) == file.checksum(data, 48u, data.len - 48u), 358);
    let record_count = r.u32(data, 52u);
    assert(record_count > 0u and record_count <= 65536u, 359);
    let sec = decode_directory(data);
    assert(sec[0u].count == 7u and sec[0u].end - sec[0u].start == 224u, 360);
    let reader = r.Reader { data = data, pos = sec[1u].start };
    assert(sec[1u].count == 1u, 361);
    let model = r.read_model(reader, 2u);
    let predicates = r.read_predicates(reader, model);
    finish(reader, sec[1u]);
    reader.pos = sec[2u].start;
    let register_count = sec[2u].count;
    assert(register_count <= 4096u, 362);
    let i = 1u; while i <= register_count do {
        assert(r.number(reader) == i, 363); r.string(reader); count(reader, 65535u); i = i + 1u;
    };
    finish(reader, sec[2u]);
    reader.pos = sec[3u].start;
    assert(sec[3u].count == 8192u, 364);
    i = 0u; while i < sec[3u].count do { count(reader, 184u); i = i + 1u; };
    finish(reader, sec[3u]);
    assert(sec[5u].count == r.u32(data, 32u) and sec[5u].count < record_count, 365);
    let instructions = records(data, sec[5u], record_count, predicates.len);
    selectors(data, sec[4u], instructions);
    let classes = class_graph(data, sec[6u], register_count);
    matcher(data, sec[7u], instructions, classes, register_count);
    reader.pos = sec[8u].start;
    i = 0u; while i < sec[8u].count do {
        count(reader, 2u); text(reader); text(reader); modes(reader);
        let policy = count(reader, 2u);
        if policy != 0u then {
            let alias = count(reader, record_count - 1u);
            assert(instructions.role[alias] == 3ub and instructions.encoding[alias] == 0u, 378);
            if policy == 2u then {
                let wait = count(reader, record_count - 1u);
                assert(instructions.role[wait] == 3ub and instructions.encoding[wait] == 0u and
                    instructions.map[wait] == 0u and instructions.form[wait] == 1u and
                    instructions.logical[wait] == 0u, 378);
            };
        };
        i = i + 1u;
    };
    finish(reader, sec[8u]);
    decoder_siblings(data, sec[10u], instructions);
    writer(data, sec[9u], instructions);
    immediate_aliases(data, sec[11u], instructions);
};
export { validate };
