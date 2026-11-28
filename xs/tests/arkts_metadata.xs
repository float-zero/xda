# Machine-readable projection for SDK metadata comparisons.
import input from "../xda/stream";
import { AbcFile, AbcMethodInfo } from "../xda/obj/abc/parser";
import { AbcRuntimeClasses, AbcRuntimeMemberKind } from "../xda/obj/abc/classes";
import { AbcCatalog } from "../xda/obj/abc/catalog";
import { ordinal, text_column, project_modules } from "./arkts_modules";

func method_row(file:AbcFile, owner:Str, member:AbcMethodInfo) {
    write_str("F"); text_column(owner); text_column(member.name); ordinal(member.offset);
    ordinal(member.code_offset);
    if member.code_offset == 0u then { ordinal(0u); } else {
        let code = file.parse_code(member.code_offset); assert(code.valid, 704);
        ordinal(code.num_args);
    };
    ordinal(if (member.access_flags & 8u) != 0u then { 1u } else { 0u });
    ordinal(if file.is_foreign(member.offset) then { 1u } else { 0u }); write_str("\n");
}
func class_rows(file:AbcFile, method:AbcMethodInfo) {
    let result = AbcRuntimeClasses.analyze(file, method); assert(result.valid, 707);
    let i = 0u;
    while i < result.classes.len do {
        let cls = result.classes[i];
        write_str("C"); ordinal(method.offset); ordinal(cls.pc);
        write_str(if cls.is_sendable then { "\tsendable" } else { "\tnormal" });
        ordinal(cls.constructor_offset); ordinal(cls.literal_offset); write_str("\n");
        write_str("B"); ordinal(cls.constructor_offset); ordinal(cls.constructor_offset);
        write_str("\tconstructor"); text_column(file.method_at(cls.constructor_offset).name); write_str("\n");
        let j = 0u;
        while j < result.members.len do {
            let m = result.members[j];
            if m.class_pc == cls.pc and m.method_offset != 0u then {
                write_str("B"); ordinal(cls.constructor_offset); ordinal(m.method_offset);
                write_str(if m.is_static then { "\tstatic" } else { "\tinstance" });
                match m.kind do {
                    AbcRuntimeMemberKind.Getter => { write_str("-getter"); },
                    AbcRuntimeMemberKind.Setter => { write_str("-setter"); },
                    _ => { },
                };
                text_column(m.name); write_str("\n");
            };
            j = j + 1u;
        };
        i = i + 1u;
    };
}
func main():USize {
    let raw = input.read_all();
    let file = AbcFile.parse(Str(raw.data[..raw.used]));
    let index = AbcCatalog.parse(file); assert(index.valid, 700);
    let i = 0u;
    while i < index.records.len do {
        let record = index.records[i]; let cls = record.info;
        write_str("R"); text_column(cls.name); ordinal(cls.offset);
        ordinal(if cls.foreign then { 1u } else { 0u }); write_str("\n");
        let j = 0u;
        while j < record.body.fields.len do {
            let field = record.body.fields[j];
            let ty = AbcCatalog.field_type(file,field).name(); assert(ty.len != 0u, 705);
            write_str("P"); text_column(cls.name); text_column(field.name); ordinal(field.offset); text_column(ty);
            write_str("\n"); j = j + 1u;
        };
        j = 0u;
        while j < record.body.methods.len do {
            let member = record.body.methods[j]; method_row(file, cls.name, member);
            class_rows(file, member);
            j = j + 1u;
        };
        i = i + 1u;
    };
    i = 0u;
    while i < index.foreign_methods.len do {
        let member = index.foreign_methods[i];
        let owner = file.class_info(file.resolve_class(file.region_index_for(member.offset), member.class_index));
        assert(owner.valid, 706); method_row(file, owner.name, member); i = i + 1u;
    };
    project_modules(file);
    0u
}
