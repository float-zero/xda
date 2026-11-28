import input from "../xda/stream";
import { ClassDetails } from "../xda/obj/class/details";
import { BinaryNode } from "../xda/obj/common/structure";
import { dis_u2s } from "../xda/isa/common/instruction";

func cp(d: ClassDetails, n: BinaryNode): Str {
    if n.value == 0u then { return Str(""); } else { };
    let item = d.file.pool[n.value];
    if item.tag == 1u then { item.utf8 } else { d.file.utf8_at(item.name_index) }
}
func col(text: Str) { write_str("\t"); write_str(text[..]); }
func main(): USize {
    let input_data = input.read_all();
    let bytes = Dsa[UByte; input_data.used]; let i = 0u;
    while i < bytes.len do { bytes[i] = input_data.data[i]; i = i + 1u; };
    let d = ClassDetails.parse(bytes); assert(d.valid, 93);
    let attrs = d.root.children[0].children; i = 0u; let seen = 0u;
    while i < attrs.len do {
        let a = attrs[i]; i = i + 1u;
        if a.name == Str("ModuleMainClass") then { write_str("main"); col(cp(d,a)); write_str("\n"); }
        else if a.name == Str("ModulePackages") then {
            let j = 0u; while j < a.children.len do {
                write_str("package"); col(cp(d,a.children[j])); write_str("\n"); j = j + 1u;
            };
        } else if a.name == Str("Module") then {
            seen = seen + 1u;
            write_str("module"); col(cp(d,a.children[0])); col(dis_u2s(a.children[1].value)); col(cp(d,a.children[2])); write_str("\n");
            let section = 3u;
            while section < 8u do {
                let rows = a.children[section]; let j = 0u;
                while j < rows.children.len do {
                    let e = rows.children[j]; j = j + 1u;
                    if section == 6u then { write_str("uses"); col(cp(d,e)); write_str("\n"); }
                    else {
                        let subject = cp(d,e.children[0]);
                        write_str(rows.name[..]); col(subject);
                        if section <= 5u then { col(dis_u2s(e.children[1].value)); } else { };
                        if section == 3u then { col(cp(d,e.children[2])); } else { };
                        write_str("\n");
                        if section != 3u then {
                            let list = e.children[if section == 7u then { 1u } else { 2u }]; let k = 0u;
                            while k < list.children.len do {
                                write_str(rows.name[..]); write_str("-to"); col(subject);
                                if section == 7u then { col(dis_u2s(k)); } else { };
                                col(cp(d,list.children[k])); write_str("\n"); k = k + 1u;
                            };
                        } else { };
                    };
                };
                section = section + 1u;
            };
        } else { };
    };
    assert(seen == 1u, 94); 0u
}
