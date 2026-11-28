import common from "../isa/common/instruction";
import isa from "../isa/dalvik/isa";
import dex from "../obj/dex/parser";
import dis from "../xdis/dalvik";
import bits from "../isa/common/word64";
import numeric from "../isa/common/number";

# Registers are listed in operand order. Range forms take only the starting
# register and carry their separately encoded register count.
class DexOperands {
    registers:Dsa[USize], literal:bits.Word64, reference:USize, prototype:USize,
    displacement:ISize, range_count:USize,
};
func operands():DexOperands {
    DexOperands { registers = Dsa[USize; 0u], literal = bits.Word64.zero(),
        reference = 0u, prototype = 0u, displacement = 0i, range_count = 0u }
};
func fits_signed(value:bits.Word64, width:USize):Bool {
    let sign = value.bit(width - 1u);
    let at = width;
    while at < 64u do {
        if value.bit(at) != sign then { return false; };
        at = at + 1u;
    };
    true
};
func signed_word(value:ISize):bits.Word64 {
    if value < 0i then {
        let less = bits.Word64.from_size((0i - (value + 1i)) as USize);
        bits.Word64.make(less.hi ^ 0xffffffffu, less.lo ^ 0xffffffffu)
    } else { bits.Word64.from_size(value as USize) }
};
func put(out:Dsa[UByte], index:USize, word:USize) {
    out[index * 2u] = (word & 255u) as UByte;
    out[index * 2u + 1u] = ((word >> 8u) & 255u) as UByte;
};
func encode_one(opcode:USize, args:DexOperands, pc:USize, code_units:USize, version:USize):common.AssembleResult {
    let info = isa.dex_opcode_info(opcode);
    if not info.valid then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
    if not isa.dex_version_allows(opcode, version) then { return common.assembly_failure(common.AssemblyStatus.Version); };
    if pc >= code_units or info.size > code_units - pc then { return common.assembly_failure(common.AssemblyStatus.Range); };
    let form = info.format;
    let count = args.registers.len;
    let expected = match form do {
        isa.DexFormat.F10x => { 0u }, isa.DexFormat.F10t => { 0u }, isa.DexFormat.F20t => { 0u }, isa.DexFormat.F30t => { 0u },
        isa.DexFormat.F12x => { 2u }, isa.DexFormat.F22x => { 2u }, isa.DexFormat.F22b => { 2u }, isa.DexFormat.F22t => { 2u }, isa.DexFormat.F22s => { 2u },
        isa.DexFormat.F22c => { 2u }, isa.DexFormat.F32x => { 2u }, isa.DexFormat.F23x => { 3u },
        isa.DexFormat.F35c => { count }, isa.DexFormat.F45cc => { count },
        isa.DexFormat.F3rc => { if args.range_count == 0u then { 0u } else { 1u } },
        isa.DexFormat.F4rcc => { if args.range_count == 0u then { 0u } else { 1u } },
        _ => { 1u },
    };
    if count != expected then { return common.assembly_failure(common.AssemblyStatus.Operand); };
    let a = if count > 0u then { args.registers[0u] } else { 0u };
    let b = if count > 1u then { args.registers[1u] } else { 0u };
    let c = if count > 2u then { args.registers[2u] } else { 0u };
    let nibble = form == isa.DexFormat.F12x or form == isa.DexFormat.F11n or form == isa.DexFormat.F22t or form == isa.DexFormat.F22s or form == isa.DexFormat.F22c;
    let range = form == isa.DexFormat.F3rc or form == isa.DexFormat.F4rcc;
    let list = form == isa.DexFormat.F35c or form == isa.DexFormat.F45cc;
    let width_a = if nibble or list then { 15u } else if range or form == isa.DexFormat.F32x then { 65535u } else { 255u };
    let width_b = if nibble or list then { 15u } else if form == isa.DexFormat.F22x or form == isa.DexFormat.F32x then { 65535u } else { 255u };
    if a > width_a or b > width_b or c > 255u or (list and count > 5u) or
       (range and (args.range_count > 255u or a + args.range_count > 65536u)) then {
        return common.assembly_failure(common.AssemblyStatus.Range);
    };
    if (info.ref_kind == isa.DexReference.None and args.reference != 0u) or
       (not range and args.range_count != 0u) or
       (form != isa.DexFormat.F45cc and form != isa.DexFormat.F4rcc and args.prototype != 0u) or
       (info.branch == isa.DexBranch.None and args.displacement != 0i) then {
        return common.assembly_failure(common.AssemblyStatus.Operand);
    };
    if info.ref_kind != isa.DexReference.None and (args.reference > 0xffffffffu or (form != isa.DexFormat.F31c and args.reference > 65535u)) then {
        return common.assembly_failure(common.AssemblyStatus.Reference);
    };
    if (form == isa.DexFormat.F45cc or form == isa.DexFormat.F4rcc) and args.prototype > 65535u then {
        return common.assembly_failure(common.AssemblyStatus.Reference);
    };
    let literal = args.literal;
    let delta = signed_word(args.displacement);
    if info.branch != isa.DexBranch.None then {
        let width = if form == isa.DexFormat.F10t then { 8u } else if form == isa.DexFormat.F30t or form == isa.DexFormat.F31t then { 32u } else { 16u };
        if not fits_signed(delta,width) or not dis.dex_delta_fits(pc,args.displacement,code_units) or
           (args.displacement == 0i and info.branch != isa.DexBranch.AllowZero) then {
            return common.assembly_failure(common.AssemblyStatus.Range);
        };
        if form == isa.DexFormat.F31t and ((pc & 1u) ^ (delta.lo & 1u)) != 0u then {
            return common.assembly_failure(common.AssemblyStatus.Range);
        };
    };
    let literal_width = match form do { isa.DexFormat.F11n => { 4u }, isa.DexFormat.F21s => { 16u }, isa.DexFormat.F22b => { 8u }, isa.DexFormat.F22s => { 16u }, isa.DexFormat.F31i => { 32u }, _ => { 64u }, };
    let raw32 = info.raw_literal32 and literal.hi == 0u;
    if not raw32 and not fits_signed(literal,literal_width) then { return common.assembly_failure(common.AssemblyStatus.Range); };
    let first = opcode;
    let second = 0u; let third = 0u; let fourth = 0u; let fifth = 0u;
    match form do {
        isa.DexFormat.F10x => { },
        isa.DexFormat.F12x => { first = first | (a << 8u) | (b << 12u); },
        isa.DexFormat.F11n => { first = first | (a << 8u) | ((literal.lo & 15u) << 12u); },
        isa.DexFormat.F11x => { first = first | (a << 8u); },
        isa.DexFormat.F10t => { first = first | ((delta.lo & 255u) << 8u); },
        isa.DexFormat.F20t => { second = delta.lo; },
        isa.DexFormat.F22x => { first = first | (a << 8u); second = b; },
        isa.DexFormat.F21t => { first = first | (a << 8u); second = delta.lo; },
        isa.DexFormat.F21s => { first = first | (a << 8u); second = literal.lo; },
        isa.DexFormat.F21h => {
            first = first | (a << 8u);
            let wide = info.literal_high == 48u;
            if (wide and (literal.lo != 0u or (literal.hi & 65535u) != 0u)) or
               (not wide and ((literal.lo & 65535u) != 0u or (not raw32 and not fits_signed(literal,32u)))) then {
                return common.assembly_failure(common.AssemblyStatus.Range);
            };
            second = if wide then { literal.hi >> 16u } else { literal.lo >> 16u };
        },
        isa.DexFormat.F21c => { first = first | (a << 8u); second = args.reference; },
        isa.DexFormat.F23x => { first = first | (a << 8u); second = b | (c << 8u); },
        isa.DexFormat.F22b => { first = first | (a << 8u); second = b | ((literal.lo & 255u) << 8u); },
        isa.DexFormat.F22t => { first = first | (a << 8u) | (b << 12u); second = delta.lo; },
        isa.DexFormat.F22s => { first = first | (a << 8u) | (b << 12u); second = literal.lo; },
        isa.DexFormat.F22c => { first = first | (a << 8u) | (b << 12u); second = args.reference; },
        isa.DexFormat.F30t => { second = delta.lo; third = delta.lo >> 16u; },
        isa.DexFormat.F32x => { second = a; third = b; },
        isa.DexFormat.F31i => { first = first | (a << 8u); second = literal.lo; third = literal.lo >> 16u; },
        isa.DexFormat.F31t => { first = first | (a << 8u); second = delta.lo; third = delta.lo >> 16u; },
        isa.DexFormat.F31c => { first = first | (a << 8u); second = args.reference; third = args.reference >> 16u; },
        isa.DexFormat.F51l => {
            first = first | (a << 8u); second = literal.lo; third = literal.lo >> 16u;
            fourth = literal.hi; fifth = literal.hi >> 16u;
        },
        _ => {
            second = args.reference;
            fourth = args.prototype;
            if list then {
                first = first | (count << 12u);
                let i = 0u;
                while i < count do {
                    let register = args.registers[i];
                    if register > 15u then { return common.assembly_failure(common.AssemblyStatus.Range); };
                    if i < 4u then { third = third | (register << (i * 4u)); }
                    else { first = first | (register << 8u); };
                    i = i + 1u;
                };
            } else { first = first | (args.range_count << 8u); third = a; };
        },
    };
    let bytes = Dsa[UByte; info.size * 2u];
    put(bytes,0u,first);
    if info.size > 1u then { put(bytes,1u,second); };
    if info.size > 2u then { put(bytes,2u,third); };
    if info.size > 3u then { put(bytes,3u,fourth); };
    if info.size > 4u then { put(bytes,4u,fifth); };
    common.AssembleResult { status = common.AssemblyStatus.Ok, bytes = bytes }
};

func encode_in(file:dex.DexFile, code:dex.DexCodeInfo, opcode:USize, args:DexOperands, pc:USize):common.AssembleResult {
    if not file.valid or not code.valid then { return common.assembly_failure(common.AssemblyStatus.Reference); };
    let info = isa.dex_opcode_info(opcode);
    if info.ref_kind != isa.DexReference.None and not dis.dex_reference_fits(file,info.ref_kind,args.reference) then {
        return common.assembly_failure(common.AssemblyStatus.Reference);
    };
    if (info.format == isa.DexFormat.F45cc or info.format == isa.DexFormat.F4rcc) and args.prototype >= file.protos.len then {
        return common.assembly_failure(common.AssemblyStatus.Reference);
    };
    let result = encode_one(opcode,args,pc,code.insns_size,dex.dex_version_number(file.version));
    if result.status != common.AssemblyStatus.Ok then { return result; };
    let i = 0u;
    while i < args.registers.len do {
        if args.registers[i] >= code.registers_size then { return common.assembly_failure(common.AssemblyStatus.Operand); };
        i = i + 1u;
    };
    if (info.format == isa.DexFormat.F3rc or info.format == isa.DexFormat.F4rcc) and args.range_count > 0u and
       (args.registers.len != 1u or args.range_count > code.registers_size - args.registers[0u]) then {
        return common.assembly_failure(common.AssemblyStatus.Operand);
    };
    if info.branch != isa.DexBranch.None then {
        let stream = dis.DexInstructionDecoder.decode(file.bytes,code.instructions_offset,code.insns_size);
        if not stream.valid then { return common.assembly_failure(common.AssemblyStatus.Reference); };
        let target = dis.dex_branch_target(pc,args.displacement);
        let valid = if info.branch == isa.DexBranch.NonZero or info.branch == isa.DexBranch.AllowZero then {
            dis.dex_executable_boundary(stream.instructions,target)
        } else { dis.DexInstructionDecoder.payload_matches(stream.instructions,target,info.branch) };
        if not valid then { return common.assembly_failure(common.AssemblyStatus.Reference); };
    };
    result
};

# Canonical spelling uses vN, #literal, type@index, target=N and register braces.
class Cursor { text:Str, position:USize };
impl Cursor {
    func peek(self):UByte {
        if self.position >= self.text.len then { 0ub } else { self.text[..][self.position] }
    };
    func spaces(self) {
        while self.peek() == 32ub or self.peek() == 9ub do { self.position = self.position + 1u; };
    };
    func take(self, ch:UByte):Bool {
        self.spaces();
        if self.peek() != ch then { return false; };
        self.position = self.position + 1u;
        true
    };
    func token(self):Str {
        self.spaces();
        let first = self.position;
        let ch = self.peek();
        while ch != 0ub and ch != 32ub and ch != 9ub and ch != 44ub and ch != 125ub and ch != 123ub and ch != 46ub do {
            self.position = self.position + 1u;
            ch = self.peek();
        };
        Str(self.text[..][first..self.position])
    };
};
func index(text:StrView):USize {
    let parsed = numeric.number(text);
    if not parsed.valid or parsed.negative or parsed.bits.hi != 0u then { return ~0u; };
    parsed.bits.lo
};
class TextInstruction { valid:Bool, opcode:USize, args:DexOperands };
func parse(text:StrView, pc:USize):TextInstruction {
    let out = TextInstruction { valid = false, opcode = 256u, args = operands() };
    let cur = Cursor { text = Str(text), position = 0u };
    let mnemonic = cur.token();
    let op = isa.dex_opcode_by_name(mnemonic[..]);
    if op >= 256u then { return out; };
    out.opcode = op;
    let info = isa.dex_opcode_info(op);
    let form = info.format;
    let list = form == isa.DexFormat.F35c or form == isa.DexFormat.F45cc;
    let range = form == isa.DexFormat.F3rc or form == isa.DexFormat.F4rcc;
    let regs = Dsa[USize; 5u]; let count = 0u;
    if list or range then {
        if not cur.take(123ub) then { return out; };
        if not cur.take(125ub) then {
            let more = true;
            while more do {
                let first = cur.token();
                if first.len < 2u or first[..][0u] != 118ub or count >= 5u then { return out; };
                let v = index(first[..][1u..first.len]);
                if v > 65535u then { return out; };
                regs[count] = v; count = count + 1u;
                if range then {
                    if not cur.take(46ub) or not cur.take(46ub) then { return out; };
                    let last = cur.token();
                    if last.len < 2u or last[..][0u] != 118ub then { return out; };
                    let end = index(last[..][1u..last.len]);
                    if end > 65535u or end < v then { return out; };
                    out.args.range_count = end - v + 1u;
                    more = false;
                } else { more = cur.take(44ub); };
            };
            if not cur.take(125ub) then { return out; };
        };
        if not cur.take(44ub) then { return out; };
    };
    let references = 0u;
    let branch = false; let literal = false;
    cur.spaces();
    while cur.position < cur.text.len do {
        let item = cur.token();
        if item.len == 0u then { return out; };
        let view = item[..];
        if view[0u] == 118ub and not list and not range and not branch and not literal and references == 0u then {
            if count >= 5u then { return out; };
            let v = index(view[1u..item.len]);
            if v > 65535u then { return out; };
            regs[count] = v; count = count + 1u;
        } else if view[0u] == 35ub and not literal and not branch and references == 0u then {
            let parsed = numeric.number(view[1u..item.len]);
            if not parsed.valid or (parsed.negative and bits.Word64.make(0x80000000u,0u).less(parsed.bits)) then { return out; };
            out.args.literal = if parsed.negative then { parsed.bits.negated() } else { parsed.bits };
            literal = true;
        } else if info.branch != isa.DexBranch.None and not branch and item.len > 7u and view[..7u] == "target="[..] then {
            let target = index(view[7u..item.len]);
            if target == ~0u then { return out; };
            if target >= pc then {
                if target - pc > 0x7fffffffu then { return out; };
                out.args.displacement = (target - pc) as ISize;
            } else {
                if pc - target > 0x80000000u then { return out; };
                out.args.displacement = 0i - ((pc - target - 1u) as ISize) - 1i;
            };
            branch = true;
        } else if info.ref_kind != isa.DexReference.None and not literal and not branch and references < 2u then {
            let kind = if references == 0u then { info.ref_kind } else { isa.DexReference.ProtoId };
            let name = dis.dex_ref(kind,0u);
            let length = name.len - 1u;
            if item.len <= length or view[..length] != name[..][..length] then { return out; };
            let ref = numeric.number(view[length..item.len]);
            if not ref.valid or ref.negative or ref.bits.hi != 0u then { return out; };
            if references == 0u then { out.args.reference = ref.bits.lo; }
            else { out.args.prototype = ref.bits.lo; };
            references = references + 1u;
        } else { return out; };
        cur.spaces();
        if cur.position < cur.text.len then {
            if not cur.take(44ub) then { return out; };
            cur.spaces();
            if cur.position == cur.text.len then { return out; };
        };
    };
    let immediate = form == isa.DexFormat.F11n or form == isa.DexFormat.F21s or form == isa.DexFormat.F21h or
        form == isa.DexFormat.F22b or form == isa.DexFormat.F22s or form == isa.DexFormat.F31i or form == isa.DexFormat.F51l;
    let reference_count = if form == isa.DexFormat.F45cc or form == isa.DexFormat.F4rcc then { 2u }
        else if info.ref_kind != isa.DexReference.None then { 1u } else { 0u };
    if immediate != literal or (info.branch != isa.DexBranch.None) != branch or references != reference_count then { return out; };
    out.args.registers = Dsa[USize; count];
    let i = 0u;
    while i < count do { out.args.registers[i] = regs[i]; i = i + 1u; };
    out.valid = true;
    out
};
func assemble_text(text:StrView, pc:USize, code_units:USize, version:USize):common.AssembleResult {
    let parsed = parse(text,pc);
    if not parsed.valid then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
    encode_one(parsed.opcode,parsed.args,pc,code_units,version)
};
func assemble_text_in(file:dex.DexFile, code:dex.DexCodeInfo, text:StrView, pc:USize):common.AssembleResult {
    let parsed = parse(text,pc);
    if not parsed.valid then { return common.assembly_failure(common.AssemblyStatus.Syntax); };
    encode_in(file,code,parsed.opcode,parsed.args,pc)
};

union Payload {
    PackedSwitch(ISize,Dsa[ISize]),
    SparseSwitch(Dsa[ISize],Dsa[ISize]),
    ArrayData(USize,Dsa[UByte]),
};
func put32(out:Dsa[UByte], index:USize, value:USize) {
    put(out,index,value);
    put(out,index + 1u,value >> 16u);
};
func switch_payload(keys:Dsa[ISize], first:ISize, offsets:Dsa[ISize], sparse:Bool,
                    pc:USize, switch_pc:USize, code_units:USize):common.AssembleResult {
    let count = offsets.len;
    if count > 65535u or switch_pc >= code_units or (sparse and keys.len != count) then {
        return common.assembly_failure(common.AssemblyStatus.Range);
    };
    let size = if sparse then { 2u + count * 4u } else { 4u + count * 2u };
    if size > code_units - pc or size > (~0u / 2u) then { return common.assembly_failure(common.AssemblyStatus.Range); };
    if not sparse and (not fits_signed(signed_word(first),32u) or
        (count > 0u and first > 2147483647i - ((count - 1u) as ISize))) then {
        return common.assembly_failure(common.AssemblyStatus.Range);
    };
    let i = 0u;
    while i < count do {
        if not fits_signed(signed_word(offsets[i]),32u) or not dis.dex_delta_fits(switch_pc,offsets[i],code_units) then {
            return common.assembly_failure(common.AssemblyStatus.Range);
        };
        if sparse and (not fits_signed(signed_word(keys[i]),32u) or (i > 0u and keys[i] <= keys[i - 1u])) then {
            return common.assembly_failure(common.AssemblyStatus.Operand);
        };
        i = i + 1u;
    };
    let data = Dsa[UByte; size * 2u];
    put(data,0u,if sparse then { 0x0200u } else { 0x0100u });
    put(data,1u,count);
    let target_base = 4u;
    if not sparse then { put32(data,2u,signed_word(first).lo); }
    else { target_base = 2u + count * 2u; };
    i = 0u;
    while i < count do {
        if sparse then { put32(data,2u + i * 2u,signed_word(keys[i]).lo); };
        put32(data,target_base + i * 2u,signed_word(offsets[i]).lo);
        i = i + 1u;
    };
    common.AssembleResult { status = common.AssemblyStatus.Ok, bytes = data }
};
func assemble_payload(payload:Payload, pc:USize, switch_pc:USize, code_units:USize):common.AssembleResult {
    if pc >= code_units or pc % 2u != 0u then { return common.assembly_failure(common.AssemblyStatus.Range); };
    match payload do {
        Payload.PackedSwitch(first,offsets) => {
            switch_payload(Dsa[ISize; 0u],first,offsets,false,pc,switch_pc,code_units)
        },
        Payload.SparseSwitch(keys,offsets) => {
            switch_payload(keys,0i,offsets,true,pc,switch_pc,code_units)
        },
        Payload.ArrayData(width,elements) => {
            if width != 1u and width != 2u and width != 4u and width != 8u then {
                return common.assembly_failure(common.AssemblyStatus.Operand);
            };
            let size = 4u + elements.len / 2u + elements.len % 2u;
            if elements.len % width != 0u or elements.len / width > 0xffffffffu or
                size > code_units - pc or size > (~0u / 2u) then {
                return common.assembly_failure(common.AssemblyStatus.Range);
            };
            let bytes = Dsa[UByte; size * 2u];
            put(bytes,0u,0x0300u); put(bytes,1u,width); put32(bytes,2u,elements.len / width);
            let i = 0u;
            while i < elements.len do { bytes[8u + i] = elements[i]; i = i + 1u; };
            common.AssembleResult { status = common.AssemblyStatus.Ok, bytes = bytes }
        },
    }
};

class DexAssembler {};
impl DexAssembler {
    func assemble_one(text:StrView, pc:USize, code_units:USize, version:USize):common.AssembleResult {
        assemble_text(text,pc,code_units,version)
    };
    func assemble_in(file:dex.DexFile, code:dex.DexCodeInfo, text:StrView, pc:USize):common.AssembleResult {
        assemble_text_in(file,code,text,pc)
    };
    func arguments():DexOperands { operands() };
    func encode(opcode:USize, args:DexOperands, pc:USize, code_units:USize, version:USize):common.AssembleResult {
        encode_one(opcode,args,pc,code_units,version)
    };
    func encode_payload(payload:Payload, pc:USize, switch_pc:USize, code_units:USize):common.AssembleResult {
        assemble_payload(payload,pc,switch_pc,code_units)
    };
};
