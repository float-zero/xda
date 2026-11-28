import { ByteReader, signed32, add_i32 } from "../common/reader";
import { DexFile, DexCodeInfo } from "./parser";

# DEX debug_info_item. Addresses are measured in 16-bit code units.
# Index operands use NO_INDEX (0xffffffff) for the uleb128p1 sentinel.
enum DexDebugKind { End, Position, StartLocal, EndLocal, RestartLocal, PrologueEnd, EpilogueBegin, SetFile };
class DexDebugEvent {
    kind: DexDebugKind, address: USize, line: ISize, reg: USize,
    name_idx: USize, type_idx: USize, signature_idx: USize,
};
class DexDebugInfo {
    valid: Bool, present: Bool, ended: Bool, line_start: USize, line: ISize, address: USize,
    parameter_names: Dsa[USize], reader: ByteReader, file: DexFile, code: DexCodeInfo,
};
impl DexDebugInfo {
    func open(file: DexFile, code: DexCodeInfo): DexDebugInfo {
        let offset = code.debug_info_offset;
        let found = offset != 0u;
        let ok = file.valid and code.valid and (not found or file.data_contains(offset, 1u));
        let r = ByteReader.region(file.bytes, offset, if ok and found then {
            file.data_offset + file.data_size - offset
        } else { 0u }, true);
        let info = DexDebugInfo { valid = ok, present = found, ended = not found, line_start = 0u,
            line = 0i, address = 0u, parameter_names = Dsa[USize; 0], reader = r, file = file, code = code };
        if ok and found then {
            info.line_start = r.uleb128(); info.line = signed32(info.line_start);
            let count = r.uleb128();
            if count > r.remaining() then { r.fail(); } else {
                info.parameter_names = Dsa[USize; count];
                let i = 0u;
                while r.valid() and i < count do {
                    info.parameter_names[i] = info.index(file.strings.len); i = i + 1u;
                };
            };
            info.valid = r.valid();
        } else { };
        info
    }
    func index(self, count: USize): USize {
        let raw = self.reader.uleb128();
        if raw == 0u then { return 0xffffffffu; } else { };
        if raw > count then { self.reader.fail(); } else { };
        raw - 1u
    }
    func advance(self, delta: USize) {
        if delta > self.code.insns_size - self.address then { self.reader.fail(); }
        else { self.address = self.address + delta; };
    }
    func next(self): DexDebugEvent {
        let r = self.reader;
        let item = DexDebugEvent { kind = DexDebugKind.End, address = self.address, line = self.line,
            reg = 0u, name_idx = 0xffffffffu, type_idx = 0xffffffffu, signature_idx = 0xffffffffu };
        while self.valid and not self.ended and r.valid() do {
            let op = r.u1();
            if op == 0u then { self.ended = true; break; }
            else if op == 1u then { self.advance(r.uleb128()); }
            else if op == 2u then { self.line = add_i32(self.line, r.sleb128()); }
            else if op >= 3u and op <= 6u then {
                item.reg = r.uleb128();
                if item.reg >= self.code.registers_size then { r.fail(); } else { };
                if op <= 4u then {
                    item.kind = DexDebugKind.StartLocal;
                    item.name_idx = self.index(self.file.strings.len);
                    item.type_idx = self.index(self.file.types.len);
                    if op == 4u then { item.signature_idx = self.index(self.file.strings.len); } else { };
                } else if op == 5u then { item.kind = DexDebugKind.EndLocal; }
                else { item.kind = DexDebugKind.RestartLocal; };
                break;
            } else if op == 7u then { item.kind = DexDebugKind.PrologueEnd; break; }
            else if op == 8u then { item.kind = DexDebugKind.EpilogueBegin; break; }
            else if op == 9u then {
                item.kind = DexDebugKind.SetFile; item.name_idx = self.index(self.file.strings.len); break;
            } else {
                let adjusted = op - 10u;
                self.advance(adjusted / 15u);
                self.line = add_i32(self.line, ((adjusted % 15u) as ISize) - 4i);
                item.kind = DexDebugKind.Position;
                break;
            };
        };
        self.valid = self.valid and r.valid();
        item.address = self.address; item.line = self.line;
        item
    }
}
