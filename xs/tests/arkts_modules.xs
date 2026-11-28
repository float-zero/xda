# Machine-readable test projection of XDA's Panda module records.
import input from "../xda/stream";
import { AbcFile } from "../xda/obj/abc/parser";
import { AbcModuleTable, AbcModuleRecord, AbcModuleBinding, NO_MODULE_INDEX } from "../xda/obj/abc/modules";
import { dis_u2s } from "../xda/isa/common/instruction";

func number(value: USize) {
    write_str(dis_u2s(value)[..]);
}

func ordinal(value: USize) {
    write_str("\t");
    if value == NO_MODULE_INDEX then { write_str("-"); } else { number(value); };
}

func hex(text: Str) {
    let digits = "0123456789abcdef";
    let encoded = Dsa[UByte; text.len * 2u];
    let i = 0u;
    while i < text.len do {
        let octet = text[..][i] as USize;
        encoded[2u * i] = digits[octet >> 4u];
        encoded[2u * i + 1u] = digits[octet & 15u];
        i = i + 1u;
    };
    write_str(Str(encoded[..])[..]);
}

func text_column(text: Str) {
    write_str("\t");
    hex(text);
}

func bindings(record: AbcModuleRecord, rows: Dsa[AbcModuleBinding]) {
    let i = 0u;
    while i < rows.len do {
        let binding = rows[i];
        write_str("BINDING"); text_column(record.owner);
        write_str("\t"); write_str(binding.kind.name());
        ordinal(i);
        ordinal(binding.request_index);
        text_column(record.request_at(binding.request_index).text);
        text_column(binding.local_name.text);
        text_column(binding.import_name.text);
        text_column(binding.export_name.text);
        ordinal(binding.slot);
        write_str("\n");
        i = i + 1u;
    };
}

func project_modules(file: AbcFile) {
    assert(file.valid, 530);
    let i = 0u;
    while i < file.classes.len do {
        let table = AbcModuleTable.for_record(file, file.classes[i]); assert(table.valid, 531);
        let k = 0u;
        while k < table.modules.len do {
            let record = table.modules[k];
            write_str("MODULE"); text_column(record.owner); ordinal(record.offset); write_str("\n");
            let j = 0u;
            while j < record.requests.len do {
                write_str("REQUEST"); text_column(record.owner); ordinal(j);
                text_column(record.request_at(j).text); write_str("\n");
                j = j + 1u;
            };
            bindings(record, record.regular_imports);
            bindings(record, record.namespace_imports);
            bindings(record, record.local_exports);
            bindings(record, record.indirect_exports);
            bindings(record, record.star_exports);
            j = 0u;
            while j < record.local_exports.len do {
                let binding = record.local_exports[j];
                let local = record.local_slot(binding.slot);
                assert(local.valid and local.text == binding.local_name.text, 535);
                j = j + 1u;
            };
            j = 0u;
            while j < record.regular_imports.len do {
                let name = record.external_slot(j);
                assert(name.valid and name.text == record.regular_imports[j].local_name.text, 536);
                j = j + 1u;
            };
            assert(not record.request_at(record.requests.len).valid, 532);
            assert(not record.local_slot(NO_MODULE_INDEX).valid, 533);
            assert(not record.external_slot(record.regular_imports.len).valid, 534);
            k = k + 1u;
        };
        i = i + 1u;
    };
}

func main(): USize {
    let raw = input.read_all();
    project_modules(AbcFile.parse(Str(raw.data[..raw.used])));
    0u
}
