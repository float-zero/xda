import { AbcFile, AbcMethodInfo, AbcClassBody } from "./parser";
import { AbcDetails } from "./details";
import { ByteReader, signed32, add_i32 } from "../common/reader";

# Offsets identify Panda string entities, with zero denoting absent metadata.
# Source text is resolved on demand because many methods reference the same source.
class AbcDebugText { valid: Bool, present: Bool, text: Str };
class AbcDebugString { offset: USize };
impl AbcDebugString {
    func resolve(self, file: AbcFile): AbcDebugText {
        if self.offset == 0u then {
            return AbcDebugText { valid = file.valid, present = false, text = Str("") };
        } else { };
        let node = AbcDetails.string(file, self.offset);
        AbcDebugText { valid = file.valid and node.valid, present = true, text = node.text }
    }
}
class AbcLineEntry { pc: USize, line: ISize, file: AbcDebugString };
class AbcColumnEntry { pc: USize, column: ISize };
class AbcLocalVariable {
    reg: ISize, start_pc: USize, end_pc: USize, name: AbcDebugString,
    type_name: AbcDebugString, signature: AbcDebugString,
};
enum AbcSourceEventKind { File, SourceCode, PrologueEnd, EpilogueBegin };
class AbcSourceEvent { pc: USize, kind: AbcSourceEventKind, source: AbcDebugString };
class AbcDebugInfo {
    valid: Bool, present: Bool, source_file: AbcDebugString, source_code: AbcDebugString,
    parameters: Dsa[AbcDebugString], lines: Dsa[AbcLineEntry], columns: Dsa[AbcColumnEntry],
    locals: Dsa[AbcLocalVariable], source_events: Dsa[AbcSourceEvent],
};
impl AbcDebugInfo {
    func string_ref(file: AbcFile, ref: USize, r: ByteReader): AbcDebugString {
        if ref != 0u and (ref < 60u or ref >= file.file_size) then { r.fail(); } else { };
        AbcDebugString { offset = ref }
    }
    func for_method(file: AbcFile, body: AbcClassBody, method: AbcMethodInfo): AbcDebugInfo {
        let nil = AbcDebugString { offset = 0u };
        let out = AbcDebugInfo { valid = false, present = method.debug_offset != 0u,
            source_file = AbcDebugString { offset = body.source_file_offset }, source_code = nil,
            parameters = Dsa[AbcDebugString; 0], lines = Dsa[AbcLineEntry; 0], columns = Dsa[AbcColumnEntry; 0],
            locals = Dsa[AbcLocalVariable; 0], source_events = Dsa[AbcSourceEvent; 0] };
        if not file.valid or not body.valid or not method.valid then { return out; } else { };
        if not out.present then { out.valid = true; return out; } else { };
        let head = AbcDetails.reader(file, method.debug_offset);
        let line = signed32(head.uleb128()); let params = head.uleb128();
        if not head.valid() or params > head.remaining() then { return out; } else { };
        out.parameters = Dsa[AbcDebugString; params]; let i = 0u;
        while i < params and head.valid() do {
            out.parameters[i] = AbcDebugInfo.string_ref(file, head.uleb128(), head); i = i + 1u;
        };
        let size = head.uleb128(); let start = head.position(); head.skip(size); let index = head.uleb128();
        if not head.valid() or index >= file.line_programs.len then { return out; } else { };
        let cp = ByteReader.region(file.bytes, start, size, true);
        let ops = AbcDetails.reader(file, file.line_programs[index]);
        let begin = ops.position(); let line_count = 1u; let col_count = 0u; let local_count = 0u; let event_count = 0u;
        while ops.valid() do {
            let op = ops.u1(); if op == 0u then { break; } else { };
            if op == 6u then { return out; } else { }; # Reserved RESTART_LOCAL in the Ark ABI.
            if op >= 3u and op <= 5u then { ops.sleb128(); } else { };
            if op == 3u or op == 4u then { local_count = local_count + 1u; }
            else if op >= 7u and op <= 10u then { event_count = event_count + 1u; }
            else if op == 11u then { col_count = col_count + 1u; }
            else if op >= 12u then { line_count = line_count + 1u; } else { };
        };
        if not ops.valid() then { return out; } else { };
        ops.seek(begin); let pc = 0u; let limit = 0u;
        if method.code_offset != 0u then {
            let code = file.parse_code(method.code_offset); if not code.valid then { return out; } else { };
            limit = code.code_size;
        } else { };
        out.lines = Dsa[AbcLineEntry; line_count]; out.columns = Dsa[AbcColumnEntry; col_count];
        out.locals = Dsa[AbcLocalVariable; local_count]; out.source_events = Dsa[AbcSourceEvent; event_count];
        out.lines[0] = AbcLineEntry { pc = 0u, line = line, file = out.source_file };
        let li = 1u; let ci = 0u; let vi = 0u; let si = 0u;
        while ops.valid() and cp.valid() do {
            let op = ops.u1();
            if op == 0u then { break; }
            else if op == 1u or op >= 12u then {
                let delta = if op == 1u then { cp.uleb128() } else { (op - 12u) / 15u };
                if delta > limit - pc then { return out; } else { pc = pc + delta; };
                if op >= 12u then {
                    line = add_i32(line, (((op - 12u) % 15u) as ISize) - 4i);
                    out.lines[li] = AbcLineEntry { pc = pc, line = line, file = out.source_file }; li = li + 1u;
                } else { };
            } else if op == 2u then { line = add_i32(line, cp.sleb128()); }
            else if op == 3u or op == 4u then {
                let reg = ops.sleb128();
                let name = AbcDebugInfo.string_ref(file, cp.uleb128(), cp);
                let ty = AbcDebugInfo.string_ref(file, cp.uleb128(), cp);
                let sig = if op == 4u then { AbcDebugInfo.string_ref(file, cp.uleb128(), cp) } else { ty };
                out.locals[vi] = AbcLocalVariable { reg = reg, start_pc = pc, end_pc = 0xffffffffu,
                    name = name, type_name = ty, signature = sig }; vi = vi + 1u;
            } else if op == 5u then {
                let reg = ops.sleb128(); let j = vi; let found = false;
                while j > 0u and not found do {
                    j = j - 1u; let v = out.locals[j];
                    if v.reg == reg then {
                        if v.end_pc != 0xffffffffu then { return out; } else { v.end_pc = pc; };
                        found = true;
                    } else { };
                };
                if not found then { return out; } else { };
            } else if op == 11u then {
                out.columns[ci] = AbcColumnEntry { pc = pc, column = signed32(cp.uleb128()) }; ci = ci + 1u;
            } else {
                let source = nil;
                let kind = if op == 7u then { AbcSourceEventKind.PrologueEnd }
                    else if op == 8u then { AbcSourceEventKind.EpilogueBegin }
                    else if op == 9u then {
                        source = AbcDebugInfo.string_ref(file, cp.uleb128(), cp); out.source_file = source; AbcSourceEventKind.File
                    } else {
                        source = AbcDebugInfo.string_ref(file, cp.uleb128(), cp); out.source_code = source; AbcSourceEventKind.SourceCode
                    };
                out.source_events[si] = AbcSourceEvent { pc = pc, kind = kind, source = source }; si = si + 1u;
            };
        };
        i = 0u;
        while i < vi do {
            if out.locals[i].end_pc == 0xffffffffu then { out.locals[i].end_pc = pc; } else { }; i = i + 1u;
        };
        out.valid = ops.valid() and cp.valid() and cp.remaining() == 0u; out
    }
}
