import diagnostic from "../../core/diagnostic";
# ARM uses architectural byte framing and the direct LLVM-derived programs.
import { U64 } from "builtins";
import tables from "../../core/exec";
import predicates from "../../core/features";
import result from "../../core/result";
import model from "../../core/mc";
import instruction from "../../core/instruction";
import opcodes from "../../gen/arm/opcode";
import opcode_catalog from "../../gen/arm/opcode_catalog";
import target from "../../core/target";
import features from "../../gen/arm/features";
import generated from "../../gen/arm/fixed_catalog";
import native from "../../gen/arm/fixed_native";
import matcher from "../../gen/arm/fixed_matcher";
import encoder from "../../gen/arm/fixed_encoder";
import writer from "../../gen/arm/fixed_writer";
import branch from "./branch";
import thumb_stream from "./thumb_stream";

enum ArmMode { A32, Thumb };

class Arm {
    data:tables.Tables,
    mode:ArmMode,
    classic_link:Bool,
    mve:Bool,
    decode_predicates:predicates.PredicateCache,
    match_predicates:predicates.PredicateCache,
    print_predicates:predicates.PredicateCache,
};

impl Arm {
    func create(thumb:Bool, active:features.Active):Arm {
        Arm { data = generated.build(), mode = if thumb then { ArmMode.Thumb } else { ArmMode.A32 },
            classic_link = not (active.thumb2() or
                active.flags[features.FeatureAtom.HasV6MOps.id()] != 0ub or
                active.flags[features.FeatureAtom.HasV8MBaselineOps.id()] != 0ub),
            mve = active.has(features.Feature.MVE),
            decode_predicates = native.predicate_cache(active,thumb),
            match_predicates = matcher.predicate_cache(active,thumb),
            print_predicates = writer.predicate_cache(active,thumb) }
    };

    func decode_one(self, bytes:Dsa[UByte], offset:USize, address:U64):result.Decoded {
        let raw = self.decode_machine(bytes, offset, address);
        if raw.status != target.OK then {
            raw.locate_failure(bytes.len, offset, 4u);
            return raw.publish(instruction.Opcode.Unknown, offset);
        };
        raw.publish(instruction.Opcode.Arm(opcode_catalog.opcode_from_id(raw.inst.opcode)), offset)
    };

    func decode_machine(self, bytes:Dsa[UByte], offset:USize, address:U64):result.MachineDecoded {
        let out = result.MachineDecoded { status = target.TRUNCATED, diagnostic = diagnostic.Diagnostic.None, consumed = 0u, inst = model.mc() };
        if address > branch.ADDRESS_MASK then {
            out.status = target.RANGE_ERROR;
            out.diagnostic = diagnostic.address(diagnostic.Cause.Range, address);
            return out;
        };
        let thumb = self.mode == ArmMode.Thumb;
        let needed = if thumb then { 2u } else { 4u };
        if offset > bytes.len or bytes.len - offset < needed then {
            out.diagnostic = diagnostic.truncated(bytes.len, offset, needed);
            return out;
        };
        let first = bytes[offset] as USize | (bytes[offset + 1u] as USize << 8u);
        let length = if thumb and (first >> 11u) < 29u then { 2u } else { 4u };
        if bytes.len - offset < length then {
            out.diagnostic = diagnostic.truncated(bytes.len, offset, length);
            return out;
        };
        let word = first;
        if length == 4u then {
            let second = bytes[offset + 2u] as USize | (bytes[offset + 3u] as USize << 8u);
            word = if thumb then { (first << 16u) | second } else { first | (second << 16u) };
        };
        match native.decode_public(out.inst,word,length,thumb,self.decode_predicates) do {
            native.DecodeStatus.Decoded => {
                if thumb and self.classic_link and not native.classic_link_in_range(out.inst) then {
                    out.inst.clear();
                    out.status = target.INVALID;
                    return out;
                };
                out.inst.attributes = model.Attributes.Fixed(self.encoding_mode());
                out.inst = native.public_operands(out.inst);
                if out.inst.opcode == 0u then { out.status = target.INVALID; return out; };
                out.status = target.OK;
                out.consumed = length;
            },
            native.DecodeStatus.Unsupported => { out.status = target.UNSUPPORTED; out.diagnostic = diagnostic.at(diagnostic.Cause.FeatureDisabled, diagnostic.Site.InputBytes, offset, length); },
            native.DecodeStatus.HelperUnsupported => {
                out.status = target.UNSUPPORTED;
                out.diagnostic = diagnostic.at(diagnostic.Cause.UnimplementedHelper, diagnostic.Site.InputBytes, offset, length);
            },
            native.DecodeStatus.Invalid => { out.status = target.INVALID; },
        };
        out
    };

    func assemble_one(self, text:StrView, address:U64):result.Encoded {
        self.assemble_statement(model.mc(), text, address, thumb_stream.Predicate.Unconditional)
    };

    func start_assembly(self):AssemblySession {
        AssemblySession { backend = self, state = thumb_stream.create() }
    };

    func assemble_statement(self, inst:model.Mc, text:StrView, address:U64, position:thumb_stream.Predicate):result.Encoded {
        if address > branch.ADDRESS_MASK then {
            return result.failed(target.RANGE_ERROR, diagnostic.address(diagnostic.Cause.Range, address));
        };
        let thumb = self.mode == ArmMode.Thumb;
        let matched = matcher.match_session(self.data,inst,text,self.match_predicates,thumb,address,position);
        match matched.status do {
            matcher.MatchStatus.Matched => { },
            matcher.MatchStatus.OperandMismatch => {
                if matched.range_error then { return result.failed(target.RANGE_ERROR, diagnostic.text(diagnostic.Cause.Range, text)); };
                return result.failed(target.OPERAND_ERROR, diagnostic.text(diagnostic.Cause.Operand, text));
            },
            matcher.MatchStatus.Unsupported => { return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.FeatureDisabled, text)); },
            _ => { return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.UnsupportedForm, text)); },
        };
        let size = encoder.encoded_size(inst.opcode);
        if thumb and self.classic_link and not native.classic_link_in_range(inst) then {
            return result.failed(target.RANGE_ERROR, diagnostic.text(diagnostic.Cause.Range, text));
        };
        if size == 0u then {
            return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.UnimplementedHelper, text));
        };
        match encoder.encode(inst,self.mve,thumb) do {
            encoder.Word.Invalid => { result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.UnsupportedForm, text)) },
            encoder.Word.Encoded(word) => {
                let data = Dsa[UByte; size];
                let raw = if thumb and size == 4u then { ((word & 0xffffu) << 16u) | (word >> 16u) } else { word };
                let i = 0u;
                while i < size do { data[i] = ((raw >> (i * 8u)) & 255u) as UByte; i = i + 1u; };
                result.Encoded { status = target.OK, diagnostic = diagnostic.Diagnostic.None, data = data, used = size }
            },
        }
    };

    func format(self, inst:instruction.Mc, address:U64):Str {
        let opcode = inst.opcode.arm();
        if opcode == opcodes.Opcode.Unknown then { return Str(""); };
        if address > branch.ADDRESS_MASK then { return Str(""); };
        match inst.attributes do {
            model.Attributes.Fixed(mode) => {
                if mode != self.encoding_mode() then { return Str(""); };
            },
            _ => { return Str(""); },
        };
        writer.format_public(self.data,native.physical_operands(instruction.lower(inst, opcode as USize)),self.print_predicates,address)
    };

    func encoding_mode(self):model.FixedMode {
        if self.mode == ArmMode.Thumb then { model.FixedMode.ArmThumb } else { model.FixedMode.ArmA32 }
    };
};

class AssemblySession { backend:Arm, state:thumb_stream.ThumbStream };

impl AssemblySession {
    func assemble(self, text:StrView, address:U64):result.Encoded {
        let inst = model.mc();
        let out = self.backend.assemble_statement(inst, text, address, self.state.current());
        if out.status == target.OK then {
            self.state.next();
            let mask = matcher.vpt_mask(inst);
            if mask != 0u then { self.state.start_vector(mask); };
        };
        out
    };

    func remaining(self):USize { self.state.vector_left };
};

export { Arm, ArmMode, AssemblySession };
