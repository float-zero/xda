import diagnostic from "../../core/diagnostic";
import { U64, USIZE_MAX } from "builtins";
import match_rules from "./rules";
# AArch64 context owns shared register data and per-context target helpers.
import target from "../../core/target";
import result from "../../core/result";
import obj from "../../obj/elf/object";
import model from "../../core/mc";
import instruction from "../../core/instruction";
import opcodes from "../../gen/aarch64/opcode";
import opcode_catalog from "../../gen/aarch64/opcode_catalog";
import regs from "../../core/regs";
import opnd from "./opnd";
import matcher from "./matcher";
import gen_dis from "../../gen/aarch64/dis";
import features from "../../gen/aarch64/features";
import gen_regs from "../../gen/aarch64/regs";
import gen_writer from "../../gen/aarch64/writer";
import gen_matcher from "../../gen/aarch64/matcher";
import gen_emit from "../../gen/aarch64/emit";
import decoder from "./decode";
import writer from "./writer";
import strbuf from "std/strbuf";

class AssemblyState { rules:match_rules.Rules, m:matcher.MatchEnvironment, ri:opnd.RInfo, };
union Assembler { Pending, Ready(AssemblyState) };
class AvailableFeatures { decoder:decoder.Ctx, matcher:matcher.MatchEnvironment };
union FeatureProbe { None, Enabled(AvailableFeatures) };
class AArch64 { ctx:decoder.Ctx, probe:FeatureProbe, regs:regs.Regs, printer:writer.PrintState, assembler:Assembler, };
impl AArch64 {
    func create(active:features.Active, enable_all:Bool):AArch64 {
        let r = gen_regs.build();
        let feats = active.legacy_bits();
        let ctx = decoder.Ctx { r = r, feats = feats, address = 0u64, insn = 0u };
        let probe = FeatureProbe.None;
        if not enable_all then {
            let maximum = features.initialize(Dsa[features.Feature; 0u], features.Profile.Baseline, true);
            let possible = maximum.legacy_bits();
            probe = FeatureProbe.Enabled(AvailableFeatures {
                decoder = decoder.Ctx { r = r, feats = possible, address = 0u64, insn = 0u },
                matcher = matcher.MatchEnvironment { r = r, features = possible },
            });
        };
        AArch64 { ctx = ctx, probe = probe, regs = r, printer = writer.PrintState { r = r, feats = feats, address = 0u64, reg_names = gen_regs.asm_catalog(), reg_vreg = gen_regs.vector_catalog(), op_xzr = gen_regs.Register.XZR as USize, op_x0 = gen_regs.Register.X0 as USize, op_sp = gen_regs.Register.SP as USize, op_wsp = gen_regs.Register.WSP as USize, op_w0 = gen_regs.Register.W0 as USize, op_p0 = gen_regs.Register.P0 as USize }, assembler = Assembler.Pending }
    };

    func assembly_state(self):AssemblyState {
        match self.assembler do {
            Assembler.Ready(state) => { return state; },
            Assembler.Pending => { },
        };
        let ri = opnd.RInfo {
            r = self.regs, lookup = $(text) { gen_matcher.register_lookup(text) },
            fp = USIZE_MAX, lr = USIZE_MAX, xzr = USIZE_MAX, wzr = USIZE_MAX,
        };
        ri.fp = gen_regs.Register.FP as USize;
        ri.lr = gen_regs.Register.LR as USize;
        ri.xzr = gen_regs.Register.XZR as USize;
        ri.wzr = gen_regs.Register.WZR as USize;
        let state = AssemblyState {
            rules = gen_matcher.build(),
            m = matcher.MatchEnvironment { r = self.regs, features = self.ctx.feats },
            ri = ri,
        };
        self.assembler = Assembler.Ready(state);
        state
    };
    func decode_one(self, bytes:Dsa[UByte], offset:USize, address:U64):result.Decoded {
        let raw = self.decode_machine(bytes, offset, address);
        if raw.status != target.OK then {
            raw.locate_failure(bytes.len, offset, 4u);
            return raw.publish(instruction.Opcode.Unknown, offset);
        };
        raw.publish(instruction.Opcode.AArch64(opcode_catalog.opcode_from_id(raw.inst.opcode)), offset)
    };

    func decode_machine(self, bytes:Dsa[UByte], offset:USize, address:U64):result.MachineDecoded {
        let out = result.MachineDecoded { status = target.TRUNCATED, diagnostic = diagnostic.Diagnostic.None, consumed = 0u, inst = model.mc() };
        if offset > bytes.len or bytes.len - offset < 4u then {
            out.diagnostic = diagnostic.truncated(bytes.len, offset, 4u);
            return out;
        };
        let word = bytes[offset] as USize | (bytes[offset + 1u] as USize << 8u) |
            (bytes[offset + 2u] as USize << 16u) | (bytes[offset + 3u] as USize << 24u);
        self.ctx.insn = word; self.ctx.address = address;
        let status = gen_dis.decode(self.ctx, out.inst);
        if status != decoder.ST_SUCCESS then {
            out.status = target.INVALID;
            out.inst.clear();
            if status == decoder.ST_FAIL then {
                match self.probe do {
                    FeatureProbe.None => { },
                    FeatureProbe.Enabled(known) => {
                        known.decoder.insn = word;
                        known.decoder.address = address;
                        if gen_dis.decode(known.decoder, out.inst) == decoder.ST_SUCCESS then {
                            out.status = target.UNSUPPORTED;
                            out.diagnostic = diagnostic.at(diagnostic.Cause.FeatureDisabled, diagnostic.Site.InputBytes, offset, 4u);
                        };
                        out.inst.clear();
                    },
                };
            };
            return out;
        };
        out.status = target.OK; out.consumed = 4u; out
    };
    func assemble_object_statement(self, text:StrView, address:U64):obj.Fragment {
        match gen_matcher.tlsdesc_call_operand(text) do {
            opnd.RelocationOperand.Symbol(span) => {
                let symbol = text[span.offset..span.offset + span.length];
                let name = if symbol[0u] == 34ub then { Str(symbol[1u..symbol.len - 1u]) } else { Str(symbol) };
                let relocations = Dsa[obj.Relocation; 1u];
                relocations[0u] = obj.Relocation { offset = 0u, kind = obj.RelocationKind.R_AARCH64_TLSDESC_CALL,
                    symbol = obj.Symbol.External(name), addend = 0u64 };
                return obj.Fragment { status = target.OK, diagnostic = diagnostic.Diagnostic.None,
                    data = Dsa[UByte; 0u], relocations = relocations };
            },
            opnd.RelocationOperand.None => { },
            opnd.RelocationOperand.Absolute(_) => { },
        };
        obj.from_encoded(self.assemble_one(text, address))
    };
    func assemble_one(self, text:StrView, address:U64):result.Encoded {
        match gen_matcher.relocation_operand(text) do {
            opnd.RelocationOperand.None => { },
            opnd.RelocationOperand.Symbol(span) => {
                let detail = diagnostic.at(diagnostic.Cause.Relocation, diagnostic.Site.InputText, span.offset, span.length);
                return result.failed(target.RELOCATION_REQUIRED, detail);
            },
            opnd.RelocationOperand.Absolute(value) => { return self.assemble_move_wide_absolute(value, address); },
        };
        let assembler = self.assembly_state();
        let out = result.Encoded { status = target.OPERAND_ERROR, diagnostic = diagnostic.Diagnostic.None, data = Dsa[UByte; 0u], used = 0u };
        let parsed = opnd.p_new(assembler.ri, text);
        parsed.addr = address;
        opnd.parse_line(parsed);
        if parsed.err then {
            let at = parsed.lx.tstart;
            out.diagnostic = diagnostic.at(diagnostic.Cause.MalformedInput, diagnostic.Site.InputText, at, parsed.lx.tend - at);
            return out;
        };
        let inst = model.mc();
        let status = match_rules.match_instruction(assembler.rules, assembler.m, parsed, inst);
        if status == matcher.MATCH_LITERAL_POOL then {
            return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.UnimplementedHelper, text));
        };
        if status == matcher.MATCH_MISSING_FEATURE then {
            return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.FeatureDisabled, text));
        };
        if status == matcher.MATCH_OPERAND_RANGE then {
            let detail = if parsed.range_end > parsed.range_start then {
                diagnostic.at(diagnostic.Cause.Range, diagnostic.Site.InputText, parsed.range_start, parsed.range_end - parsed.range_start)
            } else { diagnostic.text(diagnostic.Cause.Range, text) };
            return result.failed(target.RANGE_ERROR, detail);
        };
        if status != matcher.MATCH_SUCCESS then {
            match self.probe do {
                FeatureProbe.None => { },
                FeatureProbe.Enabled(known) => {
                    if match_rules.match_instruction(assembler.rules, known.matcher, parsed, inst) == matcher.MATCH_SUCCESS then {
                        out.status = target.UNSUPPORTED;
                        out.diagnostic = diagnostic.text(diagnostic.Cause.FeatureDisabled, text);
                    };
                },
            };
            if out.status == target.OPERAND_ERROR then {
                let unmatched = opnd.unmatched_delimiter(text);
                out.diagnostic = if unmatched < text.len then {
                    diagnostic.at(diagnostic.Cause.Operand, diagnostic.Site.InputText, unmatched, 1u)
                } else if parsed.operand_end > parsed.operand_start then {
                    diagnostic.at(diagnostic.Cause.Operand, diagnostic.Site.InputText, parsed.operand_start, parsed.operand_end - parsed.operand_start)
                } else { diagnostic.text(diagnostic.Cause.Operand, text) };
            };
            return out;
        };
        let encoded = self.encode_machine(inst);
        if encoded.status != target.OK then { encoded.diagnostic = diagnostic.text(diagnostic.Cause.UnsupportedForm, text); };
        encoded
    };
    func assemble_move_wide_absolute(self, operand:opnd.MoveWideSymbol, address:U64):result.Encoded {
        let span = operand.span;
        if operand.fixup == opnd.MoveWideFixup.Relocatable then {
            return result.failed(target.OPERAND_ERROR,
                diagnostic.at(diagnostic.Cause.Operand, diagnostic.Site.InputText, span.offset, span.length));
        };
        let shift = match operand.group do {
            opnd.MoveWideGroup.G0 => { 0u },
            opnd.MoveWideGroup.G1 => { 16u },
            opnd.MoveWideGroup.G2 => { 32u },
            opnd.MoveWideGroup.G3 => { 48u },
            opnd.MoveWideGroup.Unknown => { 0u },
        };
        let field = operand.value >> (shift as U64);
        let negative = (operand.value >> 63u64) != 0u64;
        if operand.fixup == opnd.MoveWideFixup.Signed and negative then {
            # LLVM's signed shift followed by one's complement for MOVN.
            field = (operand.value ^ 0xffffffffffffffffu64) >> (shift as U64);
            if field == 65535u64 then { field = 65536u64; };
        };
        if operand.fixup == opnd.MoveWideFixup.Unchecked then { field = field & 65535u64; };
        if field > 65535u64 then {
            return result.failed(target.RANGE_ERROR,
                diagnostic.at(diagnostic.Cause.Range, diagnostic.Site.InputText, span.offset, span.length));
        };
        let numeric = strbuf.StrBuf.create(40u);
        numeric.push_str(operand.mnemonic[..]);
        numeric.push_str(" ");
        numeric.push_str(operand.reg[..]);
        numeric.push_str(", #");
        numeric.push_usize(field as USize);
        numeric.push_str(", lsl #");
        numeric.push_usize(shift);
        let encoded = self.assemble_one(numeric.to_str()[..], address);
        if encoded.status == target.OK and operand.fixup == opnd.MoveWideFixup.Signed then {
            # LLVM AArch64AsmBackend::applyFixup uses the high opcode bit to
            # select the MOVN/MOVZ polarity while preserving the other fields.
            encoded.data[3u] = if negative then { encoded.data[3u] & 191ub }
                else { encoded.data[3u] | 64ub };
        };
        encoded
    };
    func encode_matched(self, inst:instruction.Mc):result.Encoded {
        let opcode = inst.opcode.aarch64();
        if opcode == opcodes.Opcode.Unknown then {
            return result.Encoded { status = target.UNSUPPORTED, diagnostic = diagnostic.Diagnostic.None, data = Dsa[UByte; 0u], used = 0u };
        };
        self.encode_machine(instruction.lower(inst, opcode as USize))
    };

    func encode_machine(self, inst:model.Mc):result.Encoded {
        let word = gen_emit.encode(self.regs, inst);
        if word == USIZE_MAX then {
            return result.Encoded { status = target.OPERAND_ERROR, diagnostic = diagnostic.Diagnostic.None, data = Dsa[UByte; 0u], used = 0u };
        };
        let bytes = Dsa[UByte; 4u];
        let i = 0u;
        while i < 4u do {
            bytes[i] = ((word >> (i * 8u)) & 255u) as UByte;
            i = i + 1u;
        };
        result.Encoded { status = target.OK, diagnostic = diagnostic.Diagnostic.None, data = bytes, used = 4u }
    };
    func format(self, inst:instruction.Mc, address:U64):Str {
        let opcode = inst.opcode.aarch64();
        if opcode == opcodes.Opcode.Unknown then { return Str(""); };
        let out = strbuf.StrBuf.create(128u);
        gen_writer.print(self.printer, instruction.lower(inst, opcode as USize), address, out);
        out.to_str()
    };
};
export { AArch64, Assembler, AssemblyState };
