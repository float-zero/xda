import diagnostic from "./core/diagnostic";
import { Cause, Site, Detail, Diagnostic } from "./core/diagnostic";
# Public context only selects and dispatches a target context.
import object from "./obj/elf/object";
import { Assembly as ObjectAssembly, Relocation, RelocationKind, Symbol as RelocationSymbol } from "./obj/elf/object";
import { U64, USIZE_MAX } from "builtins";
import arm from "./isa/arm/context";
import aarch64 from "./isa/aarch64/context";
import x86 from "./isa/x86/canonical";
import x86_prefix from "./isa/x86/prefix";
import x86_writer from "./isa/x86/printing";
import riscv from "./isa/riscv/context";
import target from "./core/target";
import result from "./core/result";
import { Mc, Opcode, mc } from "./core/instruction";
import arm_features from "./gen/arm/features";
import a64_features from "./gen/aarch64/features";
import riscv_features from "./gen/riscv/features";
import x86_features from "./gen/x86/features";

union Backend { Arm(arm.Arm), Unsupported, AArch64(aarch64.AArch64), X86(x86.X86), RiscV(riscv.RiscV) };
class Context { backend:Backend, configuration:diagnostic.Diagnostic };
impl Context {
    func create(config:target.Config):Context {
        let configuration = target.validate(config);
        match configuration do {
            diagnostic.Diagnostic.Failure(_) => { return Context { backend = Backend.Unsupported, configuration = configuration }; },
            diagnostic.Diagnostic.None => { },
        };
        if config.arch == target.ARM then {
            let profile = match config.profile do {
                target.Profile.Arm(value) => { value },
                _ => { arm_features.Profile.V7A },
            };
            let selected = Dsa[arm_features.Feature; config.extensions.len];
            let i = 0u;
            while i < selected.len do {
                match config.extensions[i] do {
                    target.Extension.Arm(feature) => { selected[i] = feature; },
                    _ => { assert(false, 962); },
                };
                i = i + 1u;
            };
            let active = arm_features.initialize(selected, profile, config.all_features);
            return Context { backend = Backend.Arm(arm.Arm.create(config.bits == 16u, active)), configuration = configuration };
        };
        if config.arch == target.X86 then {
            let profile = match config.profile do {
                target.Profile.X86(value) => { value },
                _ => {
                    match config.bits do {
                        16u => { x86_features.Profile.Baseline16 },
                        32u => { x86_features.Profile.Baseline32 },
                        _ => { x86_features.Profile.Baseline64 },
                    }
                },
            };
            let selected = Dsa[x86_features.Feature; config.extensions.len];
            let i = 0u;
            while i < selected.len do {
                match config.extensions[i] do {
                    target.Extension.X86(feature) => { selected[i] = feature; },
                    _ => { assert(false, 962); },
                };
                i = i + 1u;
            };
            let active = x86_features.initialize(selected, profile, config.all_features);
            let mode = match config.bits do {
                16u => { x86_prefix.Mode.Real16 },
                32u => { x86_prefix.Mode.Protected32 },
                _ => { x86_prefix.Mode.Long64 },
            };
            let syntax = match config.x86_syntax do {
                target.X86Syntax.Intel => { x86_writer.Flavor.Intel },
                target.X86Syntax.Att => { x86_writer.Flavor.Att },
            };
            return Context { backend = Backend.X86(x86.X86.create(mode, syntax, active)), configuration = configuration };
        };
        if config.arch == target.RISCV then {
            let profile = match config.profile do {
                target.Profile.RiscV(value) => { value },
                _ => { if config.bits == 32u then { riscv_features.Profile.RV32I } else { riscv_features.Profile.RV64I } },
            };
            let selected = Dsa[riscv_features.Feature; config.extensions.len];
            let i = 0u;
            while i < selected.len do {
                match config.extensions[i] do {
                    target.Extension.RiscV(feature) => { selected[i] = feature; },
                    _ => { assert(false, 962); },
                };
                i = i + 1u;
            };
            let active = riscv_features.initialize(selected, profile, config.all_features);
            return Context { backend = Backend.RiscV(riscv.RiscV.create(config.bits, active)), configuration = configuration };
        };
        let profile = match config.profile do {
            target.Profile.AArch64(value) => { value },
            _ => { a64_features.Profile.Baseline },
        };
        let selected = Dsa[a64_features.Feature; config.extensions.len];
        let i = 0u;
        while i < selected.len do {
            match config.extensions[i] do {
                target.Extension.AArch64(feature) => { selected[i] = feature; },
                _ => { assert(false, 962); },
            };
            i = i + 1u;
        };
        let active = a64_features.initialize(selected, profile, config.all_features);
        Context { backend = Backend.AArch64(aarch64.AArch64.create(active, config.all_features)), configuration = configuration }
    };
    func decode_one(self, bytes:Dsa[UByte], offset:USize, address:U64):result.Decoded {
        match self.backend do {
            Backend.Unsupported => { result.Decoded { status = target.UNSUPPORTED, diagnostic = self.configuration, consumed = 0u, inst = mc() } },
            Backend.Arm(a32) => { a32.decode_one(bytes, offset, address) },
            Backend.AArch64(a64) => { a64.decode_one(bytes, offset, address) },
            Backend.X86(intel) => { intel.decode_one(bytes, offset, address) },
            Backend.RiscV(rv) => { rv.decode_one(bytes, offset, address) },
        }
    };
    func assemble_one(self, text:StrView, address:U64):result.Encoded {
        match self.backend do {
            Backend.Unsupported => { result.Encoded { status = target.UNSUPPORTED, diagnostic = self.configuration, data = Dsa[UByte; 0u], used = 0u } },
            Backend.Arm(a32) => { a32.assemble_one(text, address) },
            Backend.AArch64(a64) => { a64.assemble_one(text, address) },
            Backend.X86(intel) => { intel.assemble_one(text, address) },
            Backend.RiscV(rv) => { rv.assemble_one(text, address) },
        }
    };
    func assemble_object(self, statements:Dsa[Str], address:U64):object.Assembly {
        let limit = match self.backend do {
            Backend.Unsupported => { return object.failure(0u, target.UNSUPPORTED, self.configuration); },
            Backend.AArch64(_) => { 0xffffffffffffffffu64 },
            Backend.RiscV(cpu) => { if cpu.bits() == 32u then { 0xffffffffu64 } else { 0xffffffffffffffffu64 } },
            _ => {
                return object.failure(0u, target.UNSUPPORTED,
                    diagnostic.at(Cause.UnsupportedForm, Site.Configuration, 0u, 0u));
            },
        };
        if address > limit then { return object.failure(0u, target.RANGE_ERROR, diagnostic.address(Cause.Range, address)); };
        let parts = Dsa[object.Fragment; statements.len];
        let size = 0u;
        let count = 0u;
        let i = 0u;
        while i < statements.len do {
            if (size as U64) > limit - address then {
                return object.failure(i, target.RANGE_ERROR, diagnostic.address(Cause.Range, address));
            };
            let pc = address + (size as U64);
            let text = statements[i];
            let part = match self.backend do {
                Backend.AArch64(cpu) => { cpu.assemble_object_statement(text[..], pc) },
                Backend.RiscV(cpu) => { cpu.assemble_object_statement(text[..], pc) },
                _ => { object.failed(target.UNSUPPORTED, self.configuration) },
            };
            if part.status != target.OK then { return object.failure(i, part.status, part.diagnostic); };
            if part.data.len > USIZE_MAX - size or part.relocations.len > USIZE_MAX - count or
                (part.data.len > 0u and ((part.data.len - 1u) as U64) > limit - pc) then {
                return object.failure(i, target.RANGE_ERROR, diagnostic.address(Cause.Range, pc));
            };
            parts[i] = part;
            size = size + part.data.len;
            count = count + part.relocations.len;
            i = i + 1u;
        };
        object.join(parts, size, count)
    };
    func start_assembly(self):AssemblySession {
        let backend = match self.backend do {
            Backend.Arm(arm) => { AssemblyBackend.Arm(arm.start_assembly()) },
            _ => { AssemblyBackend.Single(self) },
        };
        AssemblySession { backend = backend }
    };
    func format(self, inst:Mc, address:U64):Str {
        match self.backend do {
            Backend.Unsupported => { Str("") },
            Backend.Arm(a32) => { a32.format(inst, address) },
            Backend.AArch64(a64) => { a64.format(inst, address) },
            Backend.X86(intel) => { if intel.accepts_address(address) then { intel.format(inst) } else { Str("") } },
            Backend.RiscV(rv) => { rv.format(inst, address) },
        }
    };
};

union AssemblyBackend { Single(Context), Arm(arm.AssemblySession) };
class AssemblySession { backend:AssemblyBackend };
impl AssemblySession {
    func assemble(self, text:StrView, address:U64):result.Encoded {
        match self.backend do {
            AssemblyBackend.Single(context) => { context.assemble_one(text, address) },
            AssemblyBackend.Arm(session) => { session.assemble(text, address) },
        }
    };
    func remaining(self):USize {
        match self.backend do {
            AssemblyBackend.Single(_) => { 0u },
            AssemblyBackend.Arm(session) => { session.remaining() },
        }
    };
    func finish(self):Diagnostic {
        if self.remaining() == 0u then { return Diagnostic.None; };
        diagnostic.at(Cause.IncompleteBlock, Site.InputText, 0u, 0u)
    };
};
export { Context, AssemblySession, ObjectAssembly, Relocation, RelocationKind, RelocationSymbol, Mc, Opcode, mc, Cause, Site, Detail, Diagnostic };
