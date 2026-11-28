import diagnostic from "../../core/diagnostic";
import { U64 } from "builtins";
# RISCV target context: instance state and stateless helpers stay on the class.
import tables from "../../core/exec";
import predicates from "../../core/features";
import result from "../../core/result";
import obj from "../../obj/elf/object";
import model from "../../core/mc";
import instruction from "../../core/instruction";
import opcodes from "../../gen/riscv/opcode";
import opcode_catalog from "../../gen/riscv/opcode_catalog";
import target from "../../core/target";
import features from "../../gen/riscv/features";
import native from "../../gen/riscv/fixed_native";
import matcher from "../../gen/riscv/fixed_matcher";
import encoder from "../../gen/riscv/fixed_encoder";
import writer from "../../gen/riscv/fixed_writer";
import pseudo from "../../gen/riscv/fixed_pseudo";
import compression from "../../gen/riscv/fixed_compression";
import generated from "../../gen/riscv/fixed_catalog";


enum RiscVMode { RV32, RV64 };
class RiscV { data:tables.Tables, mode:RiscVMode, active:features.Active, decode_predicates:predicates.PredicateCache,
    match_predicates:predicates.PredicateCache, print_predicates:predicates.PredicateCache, };

impl RiscV {
    func bits(self):USize {
        match self.mode do {
            RiscVMode.RV32 => { 32u },
            RiscVMode.RV64 => { 64u },
        }
    };
    func create(bits:USize, active:features.Active):RiscV {
        assert(bits == 32u or bits == 64u, 950);
        let data = generated.build();
        RiscV { data = data,
            mode = if bits == 32u then { RiscVMode.RV32 } else { RiscVMode.RV64 },
            active = active, decode_predicates = native.predicate_cache(active),
            match_predicates = matcher.predicate_cache(active), print_predicates = writer.predicate_cache(active) }
    };

    func accepts_address(self, address:U64):Bool {
        self.mode == RiscVMode.RV64 or address <= 0xffffffffu64
    };

    func decode_one(self, bytes:Dsa[UByte], offset:USize, address:U64):result.Decoded {
        let raw = self.decode_machine(bytes, offset, address);
        if raw.status != target.OK then {
            raw.locate_failure(bytes.len, offset, 4u);
            return raw.publish(instruction.Opcode.Unknown, offset);
        };
        raw.publish(instruction.Opcode.RiscV(opcode_catalog.opcode_from_id(raw.inst.opcode)), offset)
    };

    func decode_machine(self, bytes:Dsa[UByte], offset:USize, address:U64):result.MachineDecoded {
        let t = self.data; let bits = self.bits();
        let out = result.MachineDecoded { status = target.TRUNCATED, diagnostic = diagnostic.Diagnostic.None, consumed = 0u, inst = model.mc() };
        if not self.accepts_address(address) then {
            out.status = target.RANGE_ERROR;
            out.diagnostic = diagnostic.address(diagnostic.Cause.Range, address);
            return out;
        };
        if t.arch != target.RISCV or (bits != 32u and bits != 64u) then { out.status = target.UNSUPPORTED; return out; };
        if offset > bytes.len or bytes.len - offset < 2u then {
            out.diagnostic = diagnostic.truncated(bytes.len, offset, 2u);
            return out;
        };
        let low = bytes[offset] as USize;
        if (low & 31u) == 31u then {
            out.status = target.UNSUPPORTED;
            out.diagnostic = diagnostic.at(diagnostic.Cause.UnsupportedForm, diagnostic.Site.InputBytes, offset, 2u);
            return out;
        };
        let length = if (low & 3u) == 3u then { 4u } else { 2u };
        if bytes.len - offset < length then {
            out.diagnostic = diagnostic.truncated(bytes.len, offset, length);
            return out;
        };
        let word = 0u; let i = 0u; while i < length do { word = word | (bytes[offset + i] as USize << (i * 8u)); i = i + 1u; };
        match native.decode_public(out.inst, word, length, false, self.decode_predicates) do {
            native.DecodeStatus.Decoded => {
                out.inst.attributes = model.Attributes.Fixed(self.encoding_mode());
                out.status = target.OK;
                out.consumed = length;
            },
            native.DecodeStatus.Unsupported => { out.status = target.UNSUPPORTED; out.diagnostic = diagnostic.at(diagnostic.Cause.FeatureDisabled, diagnostic.Site.InputBytes, offset, length); },
            native.DecodeStatus.HelperUnsupported => {
                out.status = target.UNSUPPORTED;
                out.diagnostic = diagnostic.at(diagnostic.Cause.UnimplementedHelper, diagnostic.Site.InputBytes, offset, length);
            },
            native.DecodeStatus.Invalid => { out.status = target.INVALID; },
        }; out
    };

    func assemble_one(self, text:StrView, address:U64):result.Encoded {
        if not self.accepts_address(address) then {
            return result.failed(target.RANGE_ERROR, diagnostic.address(diagnostic.Cause.Range, address));
        };
        let inst = model.mc();
        let status = matcher.match_cached(self.data, inst, text, self.match_predicates, 0u);
        match status do {
            matcher.MatchStatus.Matched => { },
            matcher.MatchStatus.OperandMismatch => { return result.failed(target.OPERAND_ERROR, diagnostic.text(diagnostic.Cause.Operand, text)); },
            matcher.MatchStatus.RangeError => { return result.failed(target.RANGE_ERROR, diagnostic.text(diagnostic.Cause.Range, text)); },
            matcher.MatchStatus.RelocationRequired => { return result.failed(target.RELOCATION_REQUIRED, diagnostic.text(diagnostic.Cause.Relocation, text)); },
            matcher.MatchStatus.Unsupported => { return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.FeatureDisabled, text)); },
            _ => { return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.UnsupportedForm, text)); },
        };
        let sequence = if pseudo.applies(inst.opcode) then { pseudo.expand(inst, self.active) }
            else {
                let one = Dsa[model.Mc; 1u];
                one[0u] = inst;
                one
            };
        if sequence.len == 0u then { return result.failed(target.OPERAND_ERROR, diagnostic.text(diagnostic.Cause.Operand, text)); };
        let scratch = Dsa[UByte; sequence.len * 4u];
        let used = 0u;
        let i = 0u;
        while i < sequence.len do {
            let candidate = match compression.compress(sequence[i], self.active) do {
                compression.Transform.Changed(value) => { value },
                compression.Transform.NoMatch => { sequence[i] },
            };
            match encoder.encode(candidate, false) do {
                encoder.Word.Invalid => { return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.UnsupportedForm, text)); },
                encoder.Word.Encoded(word) => {
                    let size = encoder.encoded_size(candidate.opcode);
                    if size == 0u then { return result.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.UnimplementedHelper, text)); };
                    let byte = 0u;
                    while byte < size do {
                        scratch[used] = ((word >> (byte * 8u)) & 255u) as UByte;
                        used = used + 1u;
                        byte = byte + 1u;
                    };
                },
            };
            i = i + 1u;
        };
        let data = Dsa[UByte; used];
        i = 0u;
        while i < used do { data[i] = scratch[i]; i = i + 1u; };
        result.Encoded { status = target.OK, diagnostic = diagnostic.Diagnostic.None, data = data, used = used }
    };

    func assemble_object_statement(self, text:StrView, address:U64):obj.Fragment {
        if not self.accepts_address(address) then {
            return obj.failed(target.RANGE_ERROR, diagnostic.address(diagnostic.Cause.Range, address));
        };
        let inst = model.mc();
        let matched = matcher.match_object(self.data, inst, text, self.match_predicates);
        match matched.status do {
            matcher.MatchStatus.RelocationRequired => {
                let rv64 = self.mode == RiscVMode.RV64;
                # ELF32 RELA stores the low 32 bits and exposes a signed addend.
                let addend = if rv64 then { matched.addend } else { tables.sign(matched.addend & 0xffffffffu64, 32u) };
                let expanded = pseudo.expand_object(inst, matched.symbol, addend, rv64);
                if expanded.status != target.OK then {
                    return obj.failed(expanded.status, diagnostic.text(diagnostic.Cause.UnsupportedForm, text));
                };
                expanded
            },
            matcher.MatchStatus.Unsupported => {
                obj.failed(target.UNSUPPORTED, diagnostic.text(diagnostic.Cause.FeatureDisabled, text))
            },
            _ => { obj.from_encoded(self.assemble_one(text, address)) },
        }
    };

    func format(self, inst:instruction.Mc, address:U64):Str {
        if not self.accepts_address(address) then { return Str(""); };
        let opcode = inst.opcode.riscv();
        if opcode == opcodes.Opcode.Unknown then { return Str(""); };
        match inst.attributes do {
            model.Attributes.Fixed(mode) => {
                if mode != self.encoding_mode() then { return Str(""); };
            },
            _ => { return Str(""); },
        };
        writer.format_public(self.data, instruction.lower(inst, opcode as USize), self.print_predicates)
    };

    func encoding_mode(self):model.FixedMode {
        if self.mode == RiscVMode.RV32 then { model.FixedMode.Rv32 } else { model.FixedMode.Rv64 }
    };
};

export { RiscV, RiscVMode };
