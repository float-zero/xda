import input from "../xda/stream";
import { AbcFile } from "../xda/obj/abc/parser";
import { AbcDebugInfo } from "../xda/obj/abc/debug";
import { dis_u2s } from "../xda/isa/common/instruction";
import { text_column } from "./arkts_modules";
func num(n: USize) { write_str("\t"); write_str(dis_u2s(n)[..]); }
func signed(n: ISize) {
    if n < 0i then { write_str("\t-"); write_str(dis_u2s((0i - n) as USize)[..]); } else { num(n as USize); };
}
func main(): USize {
    let raw = input.read_all(); let file = AbcFile.parse(Str(raw.data[..raw.used])); assert(file.valid, 95);
    let i = 0u;
    while i < file.classes.len do {
        let id = file.classes[i]; i = i + 1u;
        if not file.is_foreign(id) then {
            let body = file.class_body(id); assert(body.valid, 96); let j = 0u;
            while j < body.methods.len do {
                let m = body.methods[j]; j = j + 1u;
                if m.code_offset != 0u then {
                    let d = AbcDebugInfo.for_method(file, body, m); assert(d.valid, 97);
                    write_str("M"); num(m.offset); write_str("\n"); let k = 0u;
                    while k < d.lines.len do {
                        let v = d.lines[k]; write_str("L"); num(m.offset); num(v.pc); signed(v.line); write_str("\n"); k = k + 1u;
                    };
                    k = 0u;
                    while k < d.columns.len do {
                        let v = d.columns[k]; write_str("C"); num(m.offset); num(v.pc); signed(v.column); write_str("\n"); k = k + 1u;
                    };
                    k = 0u;
                    while k < d.locals.len do {
                        let v = d.locals[k]; write_str("V"); num(m.offset); num(v.start_pc); num(v.end_pc); signed(v.reg);
                        let name = v.name.resolve(file); let declared = v.type_name.resolve(file); let generic = v.signature.resolve(file);
                        assert(name.valid and declared.valid and generic.valid, 98);
                        text_column(name.text); let ty = declared.text; let sig = generic.text;
                        text_column(if sig.len > 0u and sig != ty then { ty + Str(" (") + sig + Str(")") } else { ty });
                        write_str("\n"); k = k + 1u;
                    };
                } else { };
            };
        } else { };
    };
    0u
}
