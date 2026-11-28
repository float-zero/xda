# ABC record inventory. Methods and fields retain their binary entity IDs.
import { AbcFile, AbcClassInfo, AbcClassBody, AbcFieldInfo, AbcMethodInfo } from "./parser";
import { AbcInstructionDecoder } from "../../xdis/ark";
import { abc_is_prefix, abc_opcode_info, abc_decode_operands } from "../../isa/ark/isa";
import { Operand, ReferenceKind } from "../../isa/common/operand";

class AbcRecord { info:AbcClassInfo, body:AbcClassBody };
class AbcCatalog { valid:Bool, records:Dsa[AbcRecord], foreign_methods:Dsa[AbcMethodInfo] };

# libpandafile/types.yaml and Type.GetFieldEncoding: primitive encodings
# start at U1. A concrete reference type is the Class or ForeignClass offset.
@repr(USize) enum Primitive { U1, I8, U8, I16, U16, I32, U32, F32, F64, I64, U64, Reference, Tagged };
impl Primitive {
    func name(self):Str {
        match self do {
            Primitive.U1 => { Str("u1") }, Primitive.I8 => { Str("i8") }, Primitive.U8 => { Str("u8") },
            Primitive.I16 => { Str("i16") }, Primitive.U16 => { Str("u16") }, Primitive.I32 => { Str("i32") },
            Primitive.U32 => { Str("u32") }, Primitive.F32 => { Str("f32") }, Primitive.F64 => { Str("f64") },
            Primitive.I64 => { Str("i64") }, Primitive.U64 => { Str("u64") },
            Primitive.Reference => { Str("reference") }, Primitive.Tagged => { Str("any") },
        }
    }
};
union FieldType { Invalid, Scalar(Primitive), Record(AbcClassInfo) };
impl FieldType {
    func name(self):Str {
        match self do {
            FieldType.Invalid => { Str("") }, FieldType.Scalar(ty) => { ty.name() },
            FieldType.Record(info) => { info.name },
        }
    }
};
class ForeignMethods {
    valid:Bool, seen:Dsa[UByte], entries:Dsa[AbcMethodInfo], used:USize,
};
impl ForeignMethods {
    func add(self, file:AbcFile, offset:USize) {
        if not file.is_foreign(offset) then { return; };
        let index = offset - file.foreign_offset;
        if self.seen[index] != 0ub then { return; };
        self.seen[index] = 1ub;
        let method = file.method_at(offset);
        if not method.valid then { self.valid = false; return; };
        if self.used == self.entries.len then {
            let next = Dsa[AbcMethodInfo; self.used * 2u + 1u]; let i = 0u;
            while i < self.used do { next[i] = self.entries[i]; i = i + 1u; };
            self.entries = next;
        };
        self.entries[self.used] = method; self.used = self.used + 1u;
    }

    func visit(self, file:AbcFile, method:AbcMethodInfo) {
        if file.foreign_size == 0u or method.code_offset == 0u then { return; };
        let code = file.parse_code(method.code_offset);
        if not code.valid then { self.valid = false; return; };
        let region = file.region_index_for(method.offset); let pc = 0u;
        while pc < code.code_size do {
            let at = code.instructions_offset + pc;
            let op = file.bytes[at] as USize; let prefix = 0u; let header = 1u;
            if abc_is_prefix(op) then {
                if code.code_size - pc < 2u then { self.valid = false; return; };
                prefix = op; op = file.bytes[at + 1u] as USize; header = 2u;
            };
            let info = abc_opcode_info(prefix, op);
            if not info.valid or info.size < header or info.size > code.code_size - pc then { self.valid = false; return; };
            let values = abc_decode_operands(info, file.bytes, at + header); let k = 0u;
            while k < values.len do {
                match values[k] do {
                    Operand.Reference(kind, id) => {
                        if kind == ReferenceKind.Method then {
                            let entity = file.resolve_method(region, id);
                            if entity < 60u or entity >= file.file_size then { self.valid = false; return; };
                            self.add(file, entity);
                        };
                    }, _ => { },
                };
                k = k + 1u;
            };
            pc = pc + info.size;
        };
    }
};

impl AbcCatalog {
    func field_type(file:AbcFile, field:AbcFieldInfo):FieldType {
        let region = file.region_index_for(field.offset);
        if region >= file.indexes.len or field.type_index >= file.indexes[region].class_index_size then { return FieldType.Invalid; };
        let id = file.resolve_class(region, field.type_index);
        match id do {
            0u => { return FieldType.Scalar(Primitive.U1); },
            1u => { return FieldType.Scalar(Primitive.I8); },
            2u => { return FieldType.Scalar(Primitive.U8); },
            3u => { return FieldType.Scalar(Primitive.I16); },
            4u => { return FieldType.Scalar(Primitive.U16); },
            5u => { return FieldType.Scalar(Primitive.I32); },
            6u => { return FieldType.Scalar(Primitive.U32); },
            7u => { return FieldType.Scalar(Primitive.F32); },
            8u => { return FieldType.Scalar(Primitive.F64); },
            9u => { return FieldType.Scalar(Primitive.I64); },
            10u => { return FieldType.Scalar(Primitive.U64); },
            11u => { return FieldType.Scalar(Primitive.Reference); },
            12u => { return FieldType.Scalar(Primitive.Tagged); },
            _ => { },
        };
        let ty = file.class_info(id);
        if ty.valid then { FieldType.Record(ty) } else { FieldType.Invalid }
    }

    func parse(file:AbcFile):AbcCatalog {
        let result = AbcCatalog { valid = false, records = Dsa[AbcRecord; 0], foreign_methods = Dsa[AbcMethodInfo; 0] };
        if not file.valid then { return result; };
        let refs = ForeignMethods { valid = true, seen = Dsa[UByte; file.foreign_size],
            entries = Dsa[AbcMethodInfo; 0], used = 0u };
        let records = Dsa[AbcRecord; file.classes.len]; let i = 0u;
        while i < records.len do {
            let cls = file.class_info(file.classes[i]);
            if not cls.valid then { return result; };
            let body = AbcFile.invalid_body();
            if not cls.foreign then {
                body = file.class_body(cls.offset);
                if not body.valid then { return result; };
                let j = 0u;
                while j < body.methods.len do {
                    let method = body.methods[j];
                    if not method.valid or file.resolve_class(file.region_index_for(method.offset),method.class_index) != cls.offset then { return result; };
                    if AbcInstructionDecoder.supports(file) then { refs.visit(file, method); };
                    j = j + 1u;
                };
            };
            records[i] = AbcRecord { info = cls, body = body }; i = i + 1u;
        };
        if not refs.valid then { return result; };
        let external = Dsa[AbcMethodInfo; refs.used]; i = 0u;
        while i < external.len do { external[i] = refs.entries[i]; i = i + 1u; };
        AbcCatalog { valid = true, records = records, foreign_methods = external }
    }
};
