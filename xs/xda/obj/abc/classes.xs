import { AbcFile, AbcMethodInfo, AbcCodeInfo } from "./parser";
import { AbcDetails } from "./details";
import { AbcInstructionDecoder } from "../../xdis/ark";
import { AbcForm, abc_opcode_info, abc_decode_operands } from "../../isa/ark/isa";
import { DecodedInstruction } from "../../isa/common/instruction";
import { Operand, ReferenceKind } from "../../isa/common/operand";

enum AbcRuntimeMemberKind { Method, Getter, Setter, Property };

class AbcRuntimeClass {
    pc: USize,
    constructor_offset: USize,
    literal_offset: USize,
    is_sendable: Bool,
};

class AbcRuntimeMember {
    class_pc: USize,
    pc: USize,
    kind: AbcRuntimeMemberKind,
    is_static: Bool,
    name: Str,
    method_offset: USize,
};

class AbcRuntimeClasses {
    valid: Bool,
    classes: Dsa[AbcRuntimeClass],
    members: Dsa[AbcRuntimeMember],
};

union ClassTrace {
    Unknown,
    Receiver(USize, Bool),
    String(USize),
    Method(USize),
};

class ClassAnalysis {
    valid: Bool,
    classes: Dsa[AbcRuntimeClass],
    class_count: USize,
    members: Dsa[AbcRuntimeMember],
    member_count: USize,
    accumulator: ClassTrace,
    registers: Dsa[ClassTrace],
};

impl ClassAnalysis {
    func reset(self) {
        self.accumulator = ClassTrace.Unknown;
        let i = 0u;
        while i < self.registers.len do {
            self.registers[i] = ClassTrace.Unknown;
            i = i + 1u;
        };
    }

    func get(self, operand: Operand): ClassTrace {
        match operand do {
            Operand.Register(i) => {
                if i < self.registers.len then { self.registers[i] } else { ClassTrace.Unknown }
            },
            _ => { ClassTrace.Unknown },
        }
    }

    func set(self, operand: Operand, value: ClassTrace) {
        match operand do {
            Operand.Register(i) => {
                if i < self.registers.len then { self.registers[i] = value; };
            },
            _ => { self.valid = false; },
        };
    }

    func push_class(self, value: AbcRuntimeClass) {
        self.classes[self.class_count] = value;
        self.class_count = self.class_count + 1u;
    }

    func push_member(self, value: AbcRuntimeMember) {
        if self.member_count == self.members.len then {
            let next = Dsa[AbcRuntimeMember; 2u * self.members.len];
            let i = 0u;
            while i < self.member_count do { next[i] = self.members[i]; i = i + 1u; };
            self.members = next;
        };
        self.members[self.member_count] = value;
        self.member_count = self.member_count + 1u;
    }

    func associate(self, file: AbcFile, pc: USize, receiver: ClassTrace,
        key: ClassTrace, value: ClassTrace, kind: AbcRuntimeMemberKind) {
        match receiver do {
            ClassTrace.Receiver(class_pc, is_static) => {
                match key do {
                    ClassTrace.String(offset) => {
                        let target = match value do {
                            ClassTrace.Method(method_offset) => { method_offset },
                            _ => { 0u },
                        };
                        if kind == AbcRuntimeMemberKind.Method or target != 0u then {
                            let name = AbcDetails.string(file, offset);
                            if not name.valid then { self.valid = false; return; };
                            self.push_member(AbcRuntimeMember { class_pc = class_pc, pc = pc,
                                kind = if target != 0u then { kind } else { AbcRuntimeMemberKind.Property },
                                is_static = is_static, name = name.text, method_offset = target });
                        };
                    },
                    _ => { },
                };
            },
            _ => { },
        };
    }

    func definition(self, file: AbcFile, region: USize, pc: USize, operands: Dsa[Operand], sendable: Bool) {
        let constructor = AbcRuntimeClasses.reference(file, region, operands[1], ReferenceKind.Method);
        let literal = AbcRuntimeClasses.reference(file, region, operands[2], ReferenceKind.LiteralArray);
        let buffer = AbcDetails.literal_array(file, literal);
        if not file.method_at(constructor).valid or not buffer.valid then {
            self.valid = false; return;
        };
        let tail = if sendable then { 2u } else { 1u };
        if buffer.children.len < tail then {
            self.valid = false; return;
        };
        if sendable then {
            let properties = buffer.children[buffer.children.len - 1u];
            # LITERALARRAY points to the sendable property type table.
            if properties.value != 24u or not AbcDetails.literal_array(file, properties.children[0].value).valid then {
                self.valid = false; return;
            };
        };
        let values_end = buffer.children.len - tail;
        let separator = buffer.children[values_end];
        # The final INTEGER gives the number of leading prototype entries.
        if separator.value != 2u or separator.children[0].value > values_end / 2u then {
            self.valid = false; return;
        };
        let instance_count = separator.children[0].value;
        self.push_class(AbcRuntimeClass { pc = pc, constructor_offset = constructor,
            literal_offset = literal, is_sendable = sendable });
        let i = 0u;
        let entry = 0u;
        while i < values_end do {
            let key = buffer.children[i];
            if key.value != 5u or values_end - i < 2u then {
                self.valid = false; return;
            };
            let value = buffer.children[i + 1u];
            let tag = value.value;
            let kind = AbcRuntimeClasses.literal_kind(tag);
            let offset = 0u;
            if kind != AbcRuntimeMemberKind.Property then {
                if values_end - i < 3u or buffer.children[i + 2u].value != 9u then {
                    self.valid = false; return;
                };
                offset = value.children[0].value;
                if not file.method_at(offset).valid then { self.valid = false; return; };
                i = i + 1u;
            } else if tag != 1u and tag != 2u and tag != 4u and tag != 5u
                and tag != 8u and tag != 24u and tag != 255u then {
                self.valid = false; return;
            };
            self.push_member(AbcRuntimeMember { class_pc = pc, pc = pc,
                kind = kind, is_static = entry >= instance_count,
                name = key.text, method_offset = offset });
            i = i + 2u;
            entry = entry + 1u;
        };
        if instance_count > entry then { self.valid = false; return; };
        self.accumulator = ClassTrace.Receiver(pc, true);
    }
};

impl AbcRuntimeClasses {
    # Panda LiteralTag values from LiteralDataExtractor::GetDatasIgnoreType.
    func literal_kind(tag: USize): AbcRuntimeMemberKind {
        if tag == 26u then { AbcRuntimeMemberKind.Getter }
        else if tag == 27u then { AbcRuntimeMemberKind.Setter }
        else if tag == 6u or tag == 7u or tag == 22u then { AbcRuntimeMemberKind.Method }
        else { AbcRuntimeMemberKind.Property }
    }

    func empty(valid: Bool): AbcRuntimeClasses {
        AbcRuntimeClasses { valid = valid, classes = Dsa[AbcRuntimeClass; 0], members = Dsa[AbcRuntimeMember; 0] }
    }

    func reference(file: AbcFile, region: USize, operand: Operand, expected: ReferenceKind): USize {
        match operand do {
            Operand.Reference(kind, index) => {
                if kind == expected then { file.resolve_method(region, index) } else { 0u }
            },
            _ => { 0u },
        }
    }

    func is_definition(form: AbcForm): Bool {
        form == AbcForm.defineclasswithbuffer_0035 or form == AbcForm.defineclasswithbuffer_0075
            or form == AbcForm.callruntime_definesendableclass_FB07
    }

    func terminals(form: AbcForm): Bool {
        form == AbcForm.jmp_004D or form == AbcForm.jmp_004E or form == AbcForm.jmp_0098
            or form == AbcForm.return_0064 or form == AbcForm.returnundefined_0065
            or form == AbcForm.throw_FE00 or form == AbcForm.throw_notexists_FE01
            or form == AbcForm.throw_patternnoncoercible_FE02 or form == AbcForm.throw_deletesuperproperty_FE03
            or form == AbcForm.throw_constassignment_FE04
    }

    func operands(file: AbcFile, code: AbcCodeInfo, item: DecodedInstruction): Dsa[Operand] {
        let prefix = item.opcode >> 8u;
        abc_decode_operands(abc_opcode_info(prefix, item.opcode & 255u), file.bytes,
            code.instructions_offset + item.offset + (if prefix == 0u then { 1u } else { 2u }))
    }

    func analyze(file: AbcFile, method: AbcMethodInfo): AbcRuntimeClasses {
        if not file.valid or not method.valid or not AbcInstructionDecoder.supports(file) then {
            return AbcRuntimeClasses.empty(false);
        };
        if method.code_offset == 0u then { return AbcRuntimeClasses.empty(true); };
        let code = file.parse_code(method.code_offset);
        let stream = AbcInstructionDecoder.decode_code(file, code);
        if not stream.valid then { return AbcRuntimeClasses.empty(false); };
        let definitions = 0u;
        let i = 0u;
        while i < stream.instructions.len do {
            let item = stream.instructions[i];
            let info = abc_opcode_info(item.opcode >> 8u, item.opcode & 255u);
            if AbcRuntimeClasses.is_definition(info.form) then { definitions = definitions + 1u; };
            i = i + 1u;
        };
        if definitions == 0u then { return AbcRuntimeClasses.empty(true); };
        let boundaries = Dsa[UByte; code.code_size];
        i = 0u;
        while i < stream.instructions.len do {
            let item = stream.instructions[i];
            let info = abc_opcode_info(item.opcode >> 8u, item.opcode & 255u);
            if info.branch_slot < info.operand_count then {
                let operands = AbcRuntimeClasses.operands(file, code, item);
                let target = AbcInstructionDecoder.target(item.offset,
                    AbcInstructionDecoder.branch_delta(operands[info.branch_slot]));
                boundaries[target] = 1ub;
            };
            i = i + 1u;
        };
        i = 0u;
        while i < code.tries.len do {
            let block = code.tries[i];
            boundaries[block.start_pc] = 1ub;
            if block.start_pc + block.length < code.code_size then {
                boundaries[block.start_pc + block.length] = 1ub;
            };
            let j = 0u;
            while j < block.catches.len do {
                let handler = block.catches[j];
                boundaries[handler.handler_pc] = 1ub;
                if handler.handler_pc + handler.code_size < code.code_size then {
                    boundaries[handler.handler_pc + handler.code_size] = 1ub;
                };
                j = j + 1u;
            };
            i = i + 1u;
        };
        # Ark's largest register operand is sixteen bits.
        let count = if code.num_vregs >= 65536u or code.num_args >= 65536u - code.num_vregs
            then { 65536u } else { code.num_vregs + code.num_args };
        let state = ClassAnalysis { valid = true, classes = Dsa[AbcRuntimeClass; definitions], class_count = 0u,
            members = Dsa[AbcRuntimeMember; 8], member_count = 0u,
            accumulator = ClassTrace.Unknown, registers = Dsa[ClassTrace; count] };
        state.reset();
        let region = file.region_index_for(method.offset);
        i = 0u;
        while i < stream.instructions.len and state.valid do {
            let item = stream.instructions[i];
            let info = abc_opcode_info(item.opcode >> 8u, item.opcode & 255u);
            if boundaries[item.offset] != 0ub then { state.reset(); };
            let operands = AbcRuntimeClasses.operands(file, code, item);
            AbcRuntimeClasses.step(file, region, state, item.offset, info.form, info.writes_acc, operands);
            if AbcRuntimeClasses.terminals(info.form) then { state.reset(); };
            i = i + 1u;
        };
        if not state.valid then { return AbcRuntimeClasses.empty(false); };
        let members = Dsa[AbcRuntimeMember; state.member_count];
        i = 0u;
        while i < members.len do { members[i] = state.members[i]; i = i + 1u; };
        AbcRuntimeClasses { valid = true, classes = state.classes, members = members }
    }

    func step(file: AbcFile, region: USize, state: ClassAnalysis, pc: USize, form: AbcForm,
        writes_acc: Bool, operands: Dsa[Operand]) {
        # Only direct class/prototype provenance and literal string keys can
        # establish an association. Calls, computed values and joins provide
        # no evidence of class membership.
        if AbcRuntimeClasses.is_definition(form) then {
            state.definition(file, region, pc, operands, form == AbcForm.callruntime_definesendableclass_FB07);
        } else if form == AbcForm.sta_0061 then {
            state.set(operands[0], state.accumulator);
        } else if form == AbcForm.lda_0060 then {
            state.accumulator = state.get(operands[0]);
        } else if form == AbcForm.mov_0044 or form == AbcForm.mov_0045 or form == AbcForm.mov_008F then {
            state.set(operands[0], state.get(operands[1]));
        } else if form == AbcForm.ldobjbyname_0042 or form == AbcForm.ldobjbyname_0090 then {
            let owner = state.accumulator;
            state.accumulator = ClassTrace.Unknown;
            match owner do {
                ClassTrace.Receiver(class_pc, is_static) => {
                    let offset = AbcRuntimeClasses.reference(file, region, operands[1], ReferenceKind.String);
                    let name = AbcDetails.string(file, offset);
                    if not name.valid then { state.valid = false; return; };
                    if is_static and name.text == Str("prototype") then {
                        state.accumulator = ClassTrace.Receiver(class_pc, false);
                    };
                },
                _ => { },
            };
        } else if form == AbcForm.lda_str_003E then {
            let offset = AbcRuntimeClasses.reference(file, region, operands[0], ReferenceKind.String);
            if not AbcDetails.string(file, offset).valid then { state.valid = false; return; };
            state.accumulator = ClassTrace.String(offset);
        } else if form == AbcForm.definemethod_0034 or form == AbcForm.definemethod_00BE then {
            let offset = AbcRuntimeClasses.reference(file, region, operands[1], ReferenceKind.Method);
            if not file.method_at(offset).valid then { state.valid = false; return; };
            state.accumulator = ClassTrace.Method(offset);
        } else if form == AbcForm.stownbyname_007A or form == AbcForm.stownbyname_00CC
            or form == AbcForm.stownbynamewithnameset_008E or form == AbcForm.stownbynamewithnameset_00D4
            or form == AbcForm.definepropertybyname_00DC or form == AbcForm.definefieldbyname_00DB then {
            let offset = AbcRuntimeClasses.reference(file, region, operands[1], ReferenceKind.String);
            state.associate(file, pc, state.get(operands[2]), ClassTrace.String(offset),
                state.accumulator, AbcRuntimeMemberKind.Method);
        } else if form == AbcForm.stownbyvalue_0078 or form == AbcForm.stownbyvalue_00C8
            or form == AbcForm.stownbyvaluewithnameset_0099 or form == AbcForm.stownbyvaluewithnameset_00D2
            or form == AbcForm.callruntime_definefieldbyvalue_FB01 then {
            state.associate(file, pc, state.get(operands[1]), state.get(operands[2]),
                state.accumulator, AbcRuntimeMemberKind.Method);
        } else if form == AbcForm.definegettersetterbyvalue_00BC then {
            let receiver = state.get(operands[0]);
            let key = state.get(operands[1]);
            state.associate(file, pc, receiver, key, state.get(operands[2]), AbcRuntimeMemberKind.Getter);
            state.associate(file, pc, receiver, key, state.get(operands[3]), AbcRuntimeMemberKind.Setter);
            state.accumulator = ClassTrace.Unknown;
        } else if writes_acc then {
            state.accumulator = ClassTrace.Unknown;
        };
    }
};
