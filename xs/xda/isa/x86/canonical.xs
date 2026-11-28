import diagnostic from "../../core/diagnostic";
# Consumers of the generated LLVM X86 execution models.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import { U64 } from "builtins";
import prefix from "./prefix";
import address from "./address";
import machine from "./machine";
import fields from "./decode_fields";
import decision from "./selection";
import printing from "./printing";
import lex from "./lexer";
import selector from "../../gen/x86/selector";
import operands from "../../gen/x86/operands";
import predicates from "../../gen/x86/predicates";
import local from "../../gen/x86/features";
import writer from "../../gen/x86/writer";
import encoder from "../../gen/x86/encoder";
import matcher from "../../gen/x86/match_rules";
import features from "../../core/features";
import target from "../../core/target";
import result from "../../core/result";
import model from "../../core/mc";
import instruction from "../../core/instruction";
import opcodes from "../../gen/x86/opcode";
import opcode_catalog from "../../gen/x86/opcode_catalog";
import names from "../../core/names";

class Selection {
    uid:USize, status:USize,
};
class X86 {
    mode:prefix.Mode, flavor:printing.Flavor, active:features.PredicateCache,
    registers:names.Catalog, bounds_prefix:Bool,
};

func failed_decode(out:result.MachineDecoded, cursor:machine.Cursor, status:USize):result.MachineDecoded {
    out.status = status;
    if status == target.TRUNCATED and cursor.needed != 0u then {
        out.diagnostic = diagnostic.truncated(cursor.data.len, cursor.start, cursor.needed);
    };
    out
};

impl X86 {
    func create(mode:prefix.Mode, flavor:printing.Flavor, active:local.Active):X86 {
        X86 { mode = mode, flavor = flavor, active = predicates.predicate_cache(active),
            registers = writer.register_names(), bounds_prefix = active.has(local.Feature.BND_PREFIX) }
    };

    func select(self, c:machine.Cursor, frame:prefix.Frame, opcode:USize,
                with_operand_size:Bool, with_address_width:Bool, vector_w:Bool):Selection {
        let context = selector.context(frame, self.mode, with_operand_size, with_address_width, vector_w);
        let match_value = selector.select(frame.map, opcode, context, 256u);
        match match_value do {
            decision.Decision.NeedModRM => {
                let position = c.pos;
                let modrm = machine.read(c, 1u);
                if c.error != target.OK then { return Selection { uid = 0u, status = c.error }; };
                c.pos = position;
                match_value = selector.select(frame.map, opcode, context, modrm);
            },
            _ => { },
        };
        match match_value do {
            decision.Decision.Instruction(uid) => { Selection { uid = uid, status = target.OK } },
            _ => { Selection { uid = 0u, status = target.INVALID } },
        }
    };

    func opcode(self, c:machine.Cursor, f:prefix.Frame):USize {
        match f.opcode do {
            prefix.Opcode.Front(byte) => { byte },
            prefix.Opcode.AfterAddress => {
                let position = c.pos;
                let modrm = machine.read(c, 1u);
                if c.error != target.OK then { return 0u; };
                if modrm < 192u then {
                    let extra = address.decode(c, self.mode, f, modrm, address.Sib.Standard, address.Disp8Scale.Bytes1);
                    if extra.status != target.OK then { c.error = extra.status; return 0u; };
                };
                let value = machine.read(c, 1u);
                c.pos = position;
                value
            },
        }
    };

    func select_widths(self, c:machine.Cursor, frame:prefix.Frame, opcode:USize,
                      operand_size:Bool, address_size:Bool):Selection {
        let initial = self.select(c, frame, opcode, operand_size, address_size, false);
        if initial.status == target.TRUNCATED then { return initial; };
        let requested = selector.widths(initial.uid);
        let wrong_operand = not selector.supports_operand(requested, frame.operand_width);
        let wrong_address = not selector.supports(requested.address, frame.address_width);
        let real_operand = self.mode == prefix.Mode.Real16 and not frame.operand_override;
        # LLVM shares an attribute bit between operand size and mandatory 66.
        let real_mandatory = self.mode == prefix.Mode.Real16 and
            frame.mandatory == prefix.Selector.P66;
        let try_operand = wrong_operand or real_operand or real_mandatory;
        let try_address = wrong_address or self.mode == prefix.Mode.Real16;
        if try_address then {
            c.error = target.OK;
            let alternate = self.select(c, frame, opcode, operand_size, not address_size, false);
            if alternate.status == target.OK then {
                let widths = selector.widths(alternate.uid);
                if selector.specifies(widths.address) and
                   selector.supports(widths.address, frame.address_width) and
                   selector.supports_operand(widths, frame.operand_width) then { return alternate; };
            };
        };
        let alt_operand = operand_size != try_operand;
        let alt_address = address_size != try_address;
        if not try_operand and not try_address then { return initial; };
        c.error = target.OK;
        let alternate = self.select(c, frame, opcode, alt_operand, alt_address, false);
        if alternate.status == target.OK then {
            let widths = selector.widths(alternate.uid);
            # REX.W defines the width of legacy records whose OpSize is
            # unspecified. Keep a mandatory 66 distinct from a size override.
            let rex_width = frame.operand_width == prefix.Width.W64 and widths.rex_w and
                not requested.mandatory66 and not widths.mandatory66;
            if selector.supports_operand(widths, frame.operand_width) and
               selector.supports(widths.address, frame.address_width) and
               ((real_mandatory and widths.mandatory66) or
                (try_operand and (selector.specifies(widths.operand) or rex_width)) or
                (try_address and selector.specifies(widths.address))) then { return alternate; };
        };
        # A repeat prefix can select a legacy entry without being a mandatory
        # opcode byte. Reapply the real operand size in that case, without
        # permitting a different mandatory instruction to claim the input.
        if initial.status == target.OK and wrong_operand and not requested.mandatory_repeat and
           (frame.mandatory == prefix.Selector.PF2 or frame.mandatory == prefix.Selector.PF3) then {
            let saved = frame.mandatory;
            frame.mandatory = prefix.Selector.P66;
            c.error = target.OK;
            let narrow = self.select(c, frame, opcode, frame.operand_width == prefix.Width.W16,
                frame.address_override and (frame.rex & 8u) == 0u, false);
            frame.mandatory = saved;
            if narrow.status == target.OK then {
                let widths = selector.widths(narrow.uid);
                if not widths.mandatory66 and not widths.mandatory_repeat and
                   (selector.specifies(widths.operand) or (widths.rex_w and frame.operand_width == prefix.Width.W64)) and
                   selector.supports_operand(widths, frame.operand_width) and
                   selector.supports(widths.address, frame.address_width) then { return narrow; };
            };
        };
        if wrong_operand or wrong_address then { return Selection { uid = 0u, status = target.INVALID }; };
        c.error = target.OK;
        initial
    };

    func accepts_address(self, pc:U64):Bool {
        self.mode == prefix.Mode.Long64 or pc <= 0xffffffffu64
    };

    func decode_one(self, data:Dsa[UByte], offset:USize, pc:U64):result.Decoded {
        let raw = self.decode_machine(data, offset, pc);
        if raw.status != target.OK then {
            raw.locate_failure(data.len, offset, 15u);
            return raw.publish(instruction.Opcode.Unknown, offset);
        };
        raw.publish(instruction.Opcode.X86(opcode_catalog.opcode_from_id(raw.inst.opcode)), offset)
    };

    func decode_machine(self, data:Dsa[UByte], offset:USize, pc:U64):result.MachineDecoded {
        if not self.accepts_address(pc) then {
            return result.MachineDecoded { status = target.RANGE_ERROR,
                diagnostic = diagnostic.address(diagnostic.Cause.Range, pc), consumed = 0u, inst = model.mc() };
        };
        self.decode_instruction(data, offset, pc, true)
    };

    func decode_instruction(self, data:Dsa[UByte], offset:USize, pc:U64, allow_elision:Bool):result.MachineDecoded {
        let out = result.MachineDecoded { status = target.TRUNCATED, diagnostic = diagnostic.Diagnostic.None, consumed = 0u, inst = model.mc() };
        if offset >= data.len then { return out; };
        let c = machine.Cursor { data = data, start = offset, pos = offset, error = target.OK, needed = 0u };
        let frame = prefix.decode(c, self.mode);
        if frame.status != target.OK then { return failed_decode(out, c, frame.status); };
        if frame.lock == prefix.Lock.Acquire or frame.lock == prefix.Lock.Release then {
            if not allow_elision then { out.status = target.INVALID; return out; };
            let explicit_lock = c.pos < data.len and data[c.pos] == 0xf0ub;
            let suffix_at = if explicit_lock then { c.pos + 1u } else { c.pos };
            let suffix = self.decode_instruction(data, suffix_at, pc + ((suffix_at - offset) as U64), false);
            if suffix.status != target.OK then { out.status = suffix.status; out.diagnostic = suffix.diagnostic; return out; };
            let eligible = if explicit_lock then { selector.locked_elision(suffix.inst.opcode) } else {
                selector.unlocked_elision(suffix.inst.opcode, frame.lock == prefix.Lock.Release)
            };
            if not eligible or suffix_at - offset + suffix.consumed > 15u then {
                out.status = target.INVALID; return out;
            };
        };
        let opcode = self.opcode(c, frame);
        if c.error != target.OK then { return failed_decode(out, c, c.error); };
        let vector = frame.extension.family != prefix.Family.Legacy;
        let mandatory = frame.mandatory;
        let operand_size = false;
        let address_size = false;
        if vector then {
            address_size = frame.extension.family == prefix.Family.Vex2 and
                frame.extension.selector == prefix.Selector.P66 and frame.address_override;
        } else {
            if frame.mandatory == prefix.Selector.Unprefixed and frame.map != prefix.Map.Primary then {
                frame.mandatory = match frame.repeat do {
                    prefix.Repeat.Rep => { prefix.Selector.PF3 },
                    prefix.Repeat.Repne => { prefix.Selector.PF2 },
                    _ => { prefix.Selector.Unprefixed },
                };
            };
            operand_size = frame.mandatory != prefix.Selector.PF2 and frame.mandatory != prefix.Selector.PF3 and
                frame.operand_override and self.mode != prefix.Mode.Real16;
            address_size = frame.mandatory != prefix.Selector.PF2 and frame.mandatory != prefix.Selector.PF3 and
                frame.address_override and (frame.rex & 8u) == 0u;
        };
        let candidate = if vector then { self.select(c, frame, opcode, operand_size, address_size, false) }
                        else { self.select_widths(c, frame, opcode, operand_size, address_size) };
        if self.mode != prefix.Mode.Long64 and vector and frame.extension.w then {
            c.error = target.OK;
            let alternate = self.select(c, frame, opcode, operand_size, address_size, true);
            if alternate.status == target.OK and
               not selector.widths(alternate.uid).mode_sized_vector_w and
               (candidate.status == target.INVALID or predicates.decode_enabled(self.active, alternate.uid)) then {
                candidate = alternate;
            };
        };
        if not vector and frame.repeat == prefix.Repeat.Repne and frame.ordered_elision and
           frame.lock == prefix.Lock.None and selector.repeat_policy(candidate.uid) != selector.RepeatPolicy.MandatoryF2 then {
            let saved = frame.mandatory;
            let previous_error = c.error;
            frame.mandatory = prefix.Selector.Unprefixed;
            c.error = target.OK;
            let branch = self.select_widths(c, frame, opcode,
                frame.operand_override and self.mode != prefix.Mode.Real16, frame.address_override);
            frame.mandatory = saved;
            if branch.status == target.OK and selector.bounds_prefix(branch.uid) then { candidate = branch; }
            else { c.error = previous_error; };
        };
        let combined_elision = false;
        if not vector and frame.ordered_elision and frame.repeat != prefix.Repeat.None then {
            # Prefix bytes before the HLE hint belong to the instruction.
            # Decode those prefixes with the successor and preserve its MC operands.
            let saved = frame.mandatory;
            let previous_error = c.error;
            frame.mandatory = prefix.Selector.Unprefixed;
            c.error = target.OK;
            let ordinary = self.select_widths(c, frame, opcode,
                frame.operand_override and self.mode != prefix.Mode.Real16, frame.address_override);
            frame.mandatory = saved;
            if ordinary.status == target.OK then {
                combined_elision = if frame.lock == prefix.Lock.Locked then { selector.locked_elision(ordinary.uid) } else {
                    selector.unlocked_elision(ordinary.uid, frame.repeat == prefix.Repeat.Rep)
                };
                if combined_elision then { candidate = ordinary; };
            };
            if not combined_elision then { c.error = previous_error; };
        };
        if candidate.status != target.OK then { return failed_decode(out, c, candidate.status); };
        let repeat_policy = selector.repeat_policy(candidate.uid);
        let bounds_eligible = not vector and selector.bounds_prefix(candidate.uid);
        if bounds_eligible and frame.saw_f2 and not frame.ordered_elision then {
            out.status = target.INVALID; return out;
        };
        let bounds_prefix = bounds_eligible and frame.repeat == prefix.Repeat.Repne and
            frame.ordered_elision and frame.lock == prefix.Lock.None;
        if not combined_elision and not bounds_prefix and (not selector.valid_raw_repeat(repeat_policy, frame.repeat) or
           (frame.lock == prefix.Lock.Locked and frame.repeat != prefix.Repeat.None)) then {
            out.status = target.INVALID; return out;
        };
        let state = fields.create(c, frame, self.mode, opcode);
        state.pc = pc;
        out.inst.opcode = candidate.uid;
        let status = operands.extract(candidate.uid, state, out.inst);
        if status != target.OK then {
            out.inst.clear();
            return failed_decode(out, c, status);
        };
        if out.inst.is_reg(0u) and selector.writes_code_segment(candidate.uid, out.inst.reg(0u)) then {
            out.inst.clear(); out.status = target.INVALID; return out;
        };
        match frame.opcode do {
            prefix.Opcode.AfterAddress => {
                if machine.read(c, 1u) != opcode or c.error != target.OK then {
                    out.inst.clear(); out.status = if c.error == target.OK then { target.INVALID } else { c.error };
                    return out;
                };
            },
            _ => { },
        };
        if (bounds_prefix and not self.bounds_prefix) or not predicates.decode_enabled(self.active, candidate.uid) then {
            out.inst.clear(); out.status = target.UNSUPPORTED;
            out.diagnostic = diagnostic.at(diagnostic.Cause.FeatureDisabled, diagnostic.Site.InputBytes, offset, c.pos - offset);
            return out;
        };
        if frame.lock == prefix.Lock.Acquire or frame.lock == prefix.Lock.Release then {
            out.inst.opcode = selector.contextual_prefix(candidate.uid);
        };
        let repeat = model.X86Repeat.None;
        let locked = false;
        if bounds_prefix then { repeat = model.X86Repeat.Bounds; } else { if combined_elision then {
            repeat = if frame.repeat == prefix.Repeat.Rep then { model.X86Repeat.Release } else { model.X86Repeat.Acquire };
        } else { if not vector and selector.optional_repeat(repeat_policy, frame.repeat) then {
            repeat = match frame.repeat do {
                prefix.Repeat.Rep => { model.X86Repeat.Equal },
                prefix.Repeat.Repne => { model.X86Repeat.NotEqual },
                _ => { model.X86Repeat.None },
            };
        }; }; };
        locked = not vector and frame.lock == prefix.Lock.Locked;
        let override = model.X86AddressOverride.None;
        if frame.address_override then {
            override = if frame.address_width == prefix.Width.W16 then { model.X86AddressOverride.Word }
                       else { model.X86AddressOverride.DWord };
        };
        let operand_override = if bounds_prefix and frame.operand_override and self.mode != prefix.Mode.Long64 then {
            if frame.operand_width == prefix.Width.W16 then { model.X86OperandOverride.Word } else { model.X86OperandOverride.DWord }
        } else { model.X86OperandOverride.Natural };
        out.inst.attributes = model.Attributes.X86(model.X86Attributes {
            repeat = repeat, locked = locked, no_track = false, address_override = override, operand_override = operand_override,
            vector = model.X86VectorEncoding.Natural, displacement = model.X86DisplacementEncoding.Natural,
        });
        out.consumed = c.pos - c.start;
        out.status = target.OK;
        out
    };

    func format(self, inst:instruction.Mc):Str {
        let opcode = inst.opcode.x86();
        if opcode == opcodes.Opcode.Unknown then { return Str(""); };
        let id = opcode as USize;
        match inst.attributes do {
            model.Attributes.X86(attrs) => {
                if attrs.repeat == model.X86Repeat.Bounds and
                   (attrs.locked or not self.bounds_prefix or not selector.bounds_prefix(id) or
                    (attrs.operand_override != model.X86OperandOverride.Natural and
                     (self.mode == prefix.Mode.Long64 or not selector.supports_operand(selector.widths(id),
                        if attrs.operand_override == model.X86OperandOverride.Word then { prefix.Width.W16 } else { prefix.Width.W32 }))) or
                    not predicates.decode_enabled(self.active, id)) then { return Str(""); };
            },
            _ => { },
        };
        writer.format(instruction.lower(inst, id), self.flavor, self.registers)
    };

    func encode_matched(self, inst:instruction.Mc, pc:U64):result.Encoded {
        if not self.accepts_address(pc) then {
            return result.failed(target.RANGE_ERROR, diagnostic.address(diagnostic.Cause.Range, pc));
        };
        let opcode = inst.opcode.x86();
        if opcode == opcodes.Opcode.Unknown then {
            return result.Encoded { status = target.UNSUPPORTED, diagnostic = diagnostic.Diagnostic.None, data = Dsa[UByte; 0u], used = 0u };
        };
        let encoded = encoder.encode(instruction.lower(inst, opcode as USize), pc, self.mode);
        if encoded.status != target.OK then {
            return result.Encoded { status = encoded.status, diagnostic = diagnostic.Diagnostic.None, data = Dsa[UByte; 0u], used = 0u };
        };
        result.Encoded { status = target.OK, diagnostic = diagnostic.Diagnostic.None, data = encoded.bytes, used = encoded.used }
    };

    func assemble_one(self, text:StrView, pc:U64):result.Encoded {
        if not self.accepts_address(pc) then {
            return result.failed(target.RANGE_ERROR, diagnostic.address(diagnostic.Cause.Range, pc));
        };
        let parsed = lex.parse(text, self.flavor == printing.Flavor.Att);
        let encoded = matcher.assemble(parsed, self.mode, self.flavor == printing.Flavor.Att, self.active, self.bounds_prefix, pc);
        if encoded.status != target.OK then {
            let cause = if not parsed.valid then { diagnostic.Cause.MalformedInput }
                else if encoded.status == target.UNSUPPORTED then { diagnostic.Cause.FeatureDisabled }
                else if encoded.status == target.RANGE_ERROR then { diagnostic.Cause.Range }
                else { diagnostic.Cause.Operand };
            return result.failed(encoded.status, diagnostic.text(cause, text));
        };
        result.Encoded { status = encoded.status, diagnostic = diagnostic.Diagnostic.None, data = encoded.bytes, used = encoded.used }
    };
};

export { X86 };
