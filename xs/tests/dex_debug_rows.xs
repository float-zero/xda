import input from "../xda/stream";
import { DexFile, DexEncodedMethod } from "../xda/obj/dex/parser";
import { DexDebugInfo, DexDebugKind } from "../xda/obj/dex/debug";
import { dis_u2s } from "../xda/isa/common/instruction";
func num(value: USize) { write_str(" "); write_str(dis_u2s(value)[..]); }
func project(file: DexFile, method: DexEncodedMethod) {
    if method.code_offset == 0u then { return; } else { };
    let code = file.parse_code(method.code_offset);
    let debug = DexDebugInfo.open(file, code);
    assert(debug.valid, 91);
    let i = 0u;
    while i < debug.parameter_names.len do {
        let name = debug.parameter_names[i];
        if name != 0xffffffffu then {
            write_str("P"); num(method.method_idx); num(i); num(name); write_str("\n");
        } else { };
        i = i + 1u;
    };
    while not debug.ended do {
        let e = debug.next(); assert(debug.valid, 92);
        let tag = match e.kind do {
            DexDebugKind.Position => { "L" }, DexDebugKind.StartLocal => { "S" },
            DexDebugKind.EndLocal => { "E" }, DexDebugKind.RestartLocal => { "R" },
            DexDebugKind.PrologueEnd => { "P+" }, DexDebugKind.EpilogueBegin => { "E+" },
            DexDebugKind.SetFile => { "F" }, DexDebugKind.End => { return; },
        };
        write_str(tag); num(method.method_idx); num(e.address);
        match e.kind do {
            DexDebugKind.Position => {
                if e.line < 0i then { write_str(" -"); write_str(dis_u2s((0i - e.line) as USize)[..]); }
                else { num(e.line as USize); };
            },
            DexDebugKind.StartLocal => { num(e.reg); num(e.name_idx); num(e.type_idx); num(e.signature_idx); },
            DexDebugKind.EndLocal => { num(e.reg); }, DexDebugKind.RestartLocal => { num(e.reg); },
            DexDebugKind.SetFile => { num(e.name_idx); }, _ => { },
        };
        write_str("\n");
    };
}
func main(): USize {
    let inbuf = input.read_all();
    let bytes = Dsa[UByte; inbuf.used]; let k = 0u;
    while k < bytes.len do { bytes[k] = inbuf.data[k]; k = k + 1u; };
    let file = DexFile.parse(bytes); assert(file.valid, 90);
    let i = 0u;
    while i < file.classes.len do {
        let data = file.class_data(file.classes[i]); assert(data.valid, 93);
        let j = 0u;
        while j < data.direct_methods.len do { project(file, data.direct_methods[j]); j = j + 1u; };
        j = 0u;
        while j < data.virtual_methods.len do { project(file, data.virtual_methods[j]); j = j + 1u; };
        i = i + 1u;
    };
    0u
}
