# JVM one-instruction assembly, driven by generated JVMS operand layouts.
import common from "../isa/common/instruction";
import isa from "../isa/jvm/isa";
import classfile from "../obj/class/parser";

class ClassNumber { magnitude:USize, negative:Bool, ok:Bool };
class ClassCursor { source:Str, pos:USize, status:common.AssemblyStatus };


impl ClassCursor {
    func peek(self):UByte {
        if self.pos < self.source.len then { self.source[..][self.pos] } else { 0ub }
    };
    func spaces(self) {
        while self.peek() == 32ub or self.peek() == 9ub do { self.pos = self.pos + 1u; };
    };
    func finished(self):Bool {
        self.spaces();
        if self.pos == self.source.len then { return true; };
        if self.source.len - self.pos < 2u then { return false; };
        self.source[..][self.pos..self.pos + 2u] == "//"[..]
    };
    func word(self):Str {
        self.spaces();
        let begin = self.pos;
        while self.pos < self.source.len do {
            let b = self.source[..][self.pos] as USize;
            if not ((b >= 97u and b <= 122u) or (b >= 48u and b <= 57u) or b == 95u or b == 46u) then { break; };
            self.pos = self.pos + 1u;
        };
        Str(self.source[..][begin..self.pos])
    };
    func separator(self, expected:UByte) {
        self.spaces();
        if self.peek() != expected then { self.status = common.AssemblyStatus.Operand; return; };
        self.pos = self.pos + 1u;
    };
    func optional_label(self, label:StrView) {
        self.spaces();
        if label.len > self.source.len - self.pos then { return; };
        if self.source[..][self.pos..self.pos + label.len] == label then {
            self.pos = self.pos + label.len;
        };
    };
    func number(self):ClassNumber {
        let out = ClassNumber { magnitude = 0u, negative = false, ok = false };
        self.spaces();
        let first = self.peek();
        if first == 43ub or first == 45ub then {
            out.negative = first == 45ub;
            self.pos = self.pos + 1u;
        };
        let base = 10u;
        if self.source.len - self.pos >= 2u then {
            let prefix = self.source[..][self.pos + 1u];
            if self.peek() == 48ub and (prefix == 120ub or prefix == 88ub) then {
                self.pos = self.pos + 2u;
                base = 16u;
            };
        };
        let begin = self.pos;
        while self.pos < self.source.len do {
            let ch = self.peek() as USize;
            let digit = if ch >= 48u and ch <= 57u then { ch - 48u }
                else if ch >= 97u and ch <= 102u then { ch - 87u }
                else if ch >= 65u and ch <= 70u then { ch - 55u } else { base };
            if digit >= base then { break; };
            if out.magnitude > (0xffffffffu - digit) / base then {
                self.status = common.AssemblyStatus.Range;
                return out;
            };
            out.magnitude = out.magnitude * base + digit;
            self.pos = self.pos + 1u;
        };
        out.ok = self.pos != begin;
        if not out.ok then { self.status = common.AssemblyStatus.Operand; };
        out
    };
    func unsigned(self, minimum:USize, maximum:USize):USize {
        let value = self.number();
        if value.ok and (value.negative or value.magnitude < minimum or value.magnitude > maximum) then {
            self.status = common.AssemblyStatus.Range;
        };
        value.magnitude
    };
    func signed(self, bits:USize):USize {
        let value = self.number();
        let limit = 1u << (bits - 1u);
        if value.ok and (value.magnitude > limit or (not value.negative and value.magnitude == limit)) then {
            self.status = common.AssemblyStatus.Range;
        };
        if value.negative then { 0u - value.magnitude } else { value.magnitude }
    };
    func target(self, pc:USize, length:USize, width:USize):USize {
        self.optional_label("target="[..]);
        let to = self.unsigned(0u, length - 1u);
        let value = if to >= pc then { to - pc } else { pc - to };
        let limit = 1u << (width - 1u);
        if value > limit or (to >= pc and value == limit) then { self.status = common.AssemblyStatus.Range; };
        if to < pc then { 0u - value } else { value }
    };
};

func put(out:Dsa[UByte], at:USize, size:USize, value:USize) {
    let i = 0u;
    while i < size do {
        out[at + i] = ((value >> ((size - 1u - i) * 8u)) & 255u) as UByte;
        i = i + 1u;
    };
};

func room(pc:USize, code_length:USize, size:USize):Bool {
    pc < code_length and code_length <= 65535u and size <= code_length - pc
};

func pool_operand(cursor:ClassCursor, width:USize):USize {
    cursor.separator(35ub);
    cursor.unsigned(1u, if width == 1u then { 255u } else { 65535u })
};

func is_switch(layout:isa.ClassLayout):Bool {
    layout == isa.ClassLayout.TableSwitch or layout == isa.ClassLayout.LookupSwitch
};

func emit_switch(cursor:ClassCursor, info:isa.ClassOpcodeInfo,
                 pc:USize, code_length:USize):Dsa[UByte] {
    let table = info.layout == isa.ClassLayout.TableSwitch;
    let pad = (4u - ((pc + 1u) % 4u)) % 4u;
    let head = 1u + pad;
    let header = if table then { 12u } else { 8u };
    let stride = if table then { 4u } else { 8u };
    let low = 0u;
    let high = 0u;
    let count = 0u;
    if table then {
        cursor.optional_label("low="[..]);
        low = cursor.signed(32u) & 0xffffffffu;
        cursor.separator(44ub);
        cursor.optional_label("high="[..]);
        high = cursor.signed(32u) & 0xffffffffu;
        let biased_low = low ^ 0x80000000u;
        let biased_high = high ^ 0x80000000u;
        if biased_high < biased_low then { cursor.status = common.AssemblyStatus.Operand; }
        else { count = biased_high - biased_low; };
    } else {
        cursor.optional_label("pairs="[..]);
        count = cursor.unsigned(0u, 8191u);
    };
    cursor.separator(44ub);
    cursor.optional_label("default="[..]);
    let default = cursor.target(pc, code_length, 32u);
    if not room(pc, code_length, head + header) then { cursor.status = common.AssemblyStatus.Range; };
    if cursor.status == common.AssemblyStatus.Ok then {
        let limit = (code_length - pc - head - header) / stride;
        if table then {
            if count >= limit then { cursor.status = common.AssemblyStatus.Range; }
            else { count = count + 1u; };
        } else if count > limit then { cursor.status = common.AssemblyStatus.Range; };
    };
    if cursor.status != common.AssemblyStatus.Ok then { return Dsa[UByte; 0u]; };
    let out = Dsa[UByte; head + header + count * stride];
    out[0u] = info.opcode as UByte;
    put(out, head, 4u, default);
    if table then {
        put(out, head + 4u, 4u, low);
        put(out, head + 8u, 4u, high);
    } else { put(out, head + 4u, 4u, count); };
    let previous = 0u;
    let i = 0u;
    while i < count and cursor.status == common.AssemblyStatus.Ok do {
        cursor.separator(44ub);
        let key = cursor.signed(32u) & 0xffffffffu;
        cursor.separator(58ub);
        let target = cursor.target(pc, code_length, 32u);
        let biased = key ^ 0x80000000u;
        if table then {
            if key != ((low + i) & 0xffffffffu) then { cursor.status = common.AssemblyStatus.Operand; };
        } else if i != 0u and biased <= previous then { cursor.status = common.AssemblyStatus.Operand; };
        let at = head + header + i * stride;
        if table then { put(out, at, 4u, target); }
        else { put(out, at, 4u, key); put(out, at + 4u, 4u, target); };
        previous = biased;
        i = i + 1u;
    };
    out
};

func emit_fixed(cursor:ClassCursor, info:isa.ClassOpcodeInfo, pc:USize,
                code_length:USize, wide:Bool):Dsa[UByte] {
    let layout = info.layout;
    let size = if wide then {
        if layout == isa.ClassLayout.Increment then { 6u } else { 4u }
    } else { info.size };
    if not room(pc, code_length, size) then {
        cursor.status = common.AssemblyStatus.Range;
        return Dsa[UByte; 0u];
    };
    let out = Dsa[UByte; size];
    if wide then {
        out[0u] = isa.class_opcode_named("wide"[..]).opcode as UByte;
        out[1u] = info.opcode as UByte;
        put(out, 2u, 2u, cursor.unsigned(0u, 65535u));
        if layout == isa.ClassLayout.Increment then {
            cursor.separator(44ub);
            put(out, 4u, 2u, cursor.signed(16u));
        };
        return out;
    };
    out[0u] = info.opcode as UByte;
    match layout do {
        isa.ClassLayout.Plain => { },
        isa.ClassLayout.SignedByte => { put(out, 1u, 1u, cursor.signed(8u)); },
        isa.ClassLayout.SignedShort => { put(out, 1u, 2u, cursor.signed(16u)); },
        isa.ClassLayout.Local => { put(out, 1u, 1u, cursor.unsigned(0u, 255u)); },
        isa.ClassLayout.Increment => {
            put(out, 1u, 1u, cursor.unsigned(0u, 255u));
            cursor.separator(44ub);
            put(out, 2u, 1u, cursor.signed(8u));
        },
        isa.ClassLayout.BranchShort => { put(out, 1u, 2u, cursor.target(pc, code_length, 16u)); },
        isa.ClassLayout.BranchWord => { put(out, 1u, 4u, cursor.target(pc, code_length, 32u)); },
        isa.ClassLayout.PoolByte => { put(out, 1u, 1u, pool_operand(cursor, 1u)); },
        isa.ClassLayout.PoolShort => { put(out, 1u, 2u, pool_operand(cursor, 2u)); },
        isa.ClassLayout.InvokeDynamic => { put(out, 1u, 2u, pool_operand(cursor, 2u)); },
        isa.ClassLayout.InvokeInterface => {
            put(out, 1u, 2u, pool_operand(cursor, 2u));
            cursor.separator(44ub);
            cursor.optional_label("count="[..]);
            put(out, 3u, 1u, cursor.unsigned(1u, 255u));
        },
        isa.ClassLayout.MultiArray => {
            put(out, 1u, 2u, pool_operand(cursor, 2u));
            cursor.separator(44ub);
            cursor.optional_label("dimensions="[..]);
            put(out, 3u, 1u, cursor.unsigned(1u, 255u));
        },
        isa.ClassLayout.ArrayType => {
            cursor.optional_label("atype="[..]);
            put(out, 1u, 1u, cursor.unsigned(4u, 11u));
        },
        _ => { cursor.status = common.AssemblyStatus.Operand; },
    };
    out
};

class ClassAssembler {};
impl ClassAssembler {
    func assemble_in(file:classfile.ClassFile, text:StrView, pc:USize, code_length:USize):common.AssembleResult {
        if not file.valid then { return common.assembly_failure(common.AssemblyStatus.Reference); };
        let result = ClassAssembler.assemble_one(text, pc, code_length);
        if result.status != common.AssemblyStatus.Ok then { return result; };
        let out = result.bytes;
        let root = isa.class_opcode_info(out[0u]);
        let info = if root.layout == isa.ClassLayout.Wide then { isa.class_opcode_info(out[1u]) } else { root };
        if not classfile.class_instruction_version(info.opcode, file.major) then {
            return common.assembly_failure(common.AssemblyStatus.Version);
        };
        if info.pool != isa.ClassPoolKind.None then {
            let index = if info.layout == isa.ClassLayout.PoolByte then { out[1u] as USize }
                else { (out[1u] as USize << 8u) | out[2u] as USize };
            let argument = if info.layout == isa.ClassLayout.MultiArray or info.layout == isa.ClassLayout.InvokeInterface
                then { out[3u] as USize } else { 0u };
            if not classfile.class_instruction_reference(file, info, index, argument) then {
                return common.assembly_failure(common.AssemblyStatus.Reference);
            };
        };
        result
    };
    func assemble_one(text:StrView, pc:USize, code_length:USize):common.AssembleResult {
        if not room(pc, code_length, 1u) then { return common.assembly_failure(common.AssemblyStatus.Range); };
        let i = 0u;
        while i < text.len do {
            if text[i] == 10ub or text[i] == 13ub then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
            i = i + 1u;
        };
        let cursor = ClassCursor { source = Str(text), pos = 0u, status = common.AssemblyStatus.Ok };
        let mnemonic = cursor.word();
        let delimiter = cursor.peek();
        if delimiter != 0ub and delimiter != 32ub and delimiter != 9ub and delimiter != 47ub then {
            return common.assembly_failure(common.AssemblyStatus.Syntax);
        };
        let wide = if mnemonic.len > 5u then { mnemonic[..][0u..5u] == "wide."[..] } else { false };
        let info = isa.class_opcode_named(mnemonic[..]);
        if wide then { info = isa.class_opcode_named(mnemonic[..][5u..mnemonic.len]); };
        if not info.valid then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
        if wide and info.layout != isa.ClassLayout.Local and info.layout != isa.ClassLayout.Increment then {
            return common.assembly_failure(common.AssemblyStatus.Operand);
        };
        if info.layout == isa.ClassLayout.Wide then { return common.assembly_failure(common.AssemblyStatus.Operand); };
        if is_switch(info.layout) then { return finish_assembly(cursor, emit_switch(cursor, info, pc, code_length)); };
        finish_assembly(cursor, emit_fixed(cursor, info, pc, code_length, wide))
    };
};

func finish_assembly(cursor:ClassCursor, out:Dsa[UByte]):common.AssembleResult {
    if cursor.status != common.AssemblyStatus.Ok then { return common.assembly_failure(cursor.status); };
    if not cursor.finished() then { return common.assembly_failure(common.AssemblyStatus.Operand); };
    common.AssembleResult { status = common.AssemblyStatus.Ok, bytes = out }
};

export { ClassAssembler };
