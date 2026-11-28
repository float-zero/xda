# Private line protocol for tools/xda.mjs. All instruction work uses the public Context.
import xasm from "../xda/xasm/driver";
import xdis from "../xda/xdis/driver";
import api from "../xda/api";
import target from "../xda/core/target";
import asm from "../xda/core/asm";
import a64 from "../xda/gen/aarch64/features";
import arm from "../xda/gen/arm/features";
import rv from "../xda/gen/riscv/features";
import x86 from "../xda/gen/x86/features";
import strbuf from "std/strbuf";

class Input { buffer:Dsa[UByte], next:USize, end:USize };
impl Input {
    func line(self):Str {
        let line = strbuf.StrBuf.create(128u);
        while true do {
            if self.next == self.end then {
                self.end = read(self.buffer[..]);
                self.next = 0u;
                if self.end == 0u then {
                    assert(line.size() == 0u, 720);
                    return Str("");
                };
            };
            let c = self.buffer[self.next];
            self.next = self.next + 1u;
            if c == 10ub then { return line.to_str(); };
            assert(line.size() < 4120u, 721);
            line.push_byte(c);
        };
        Str("")
    };
};

func separator(text:StrView, start:USize, delimiter:UByte):USize {
    let end = start;
    while end < text.len and text[end] != delimiter do { end = end + 1u; };
    end
};

func config(header:StrView):target.Config {
    let part = Dsa[Str; 5u];
    let start = 0u;
    let i = 0u;
    while i < part.len do {
        let end = separator(header, start, 9ub);
        part[i] = Str(header[start..end]);
        start = end + 1u;
        i = i + 1u;
    };
    let c = target.a64();
    c.arch = asm.number(part[0u][..]).value as USize;
    c.bits = asm.number(part[1u][..]).value as USize;
    c.x86_syntax = if part[2u][..] == "att"[..] then { target.X86Syntax.Att } else { target.X86Syntax.Intel };
    c.all_features = part[3u][..] == "all"[..];
    let features = part[4u][..];
    start = 0u;
    while start < features.len do {
        let end = separator(features, start, 44ub);
        let name = features[start..end];
        let extension = if c.arch == target.AARCH64 then { target.Extension.AArch64(a64.by_name(name)) }
            else { if c.arch == target.ARM then { target.Extension.Arm(arm.by_name(name)) }
            else { if c.arch == target.RISCV then { target.Extension.RiscV(rv.by_name(name)) }
            else { target.Extension.X86(x86.by_name(name)) } } };
        c.enable(extension);
        start = end + 1u;
    };
    c
};

func respond(context:api.Context, line:StrView) {
    let end = separator(line, 1u, 9ub);
    let address = asm.number(line[1u..end]);
    assert(address.ok and end < line.len, 722);
    let text = line[end + 1u..line.len];
    let out = strbuf.StrBuf.create(128u);
    if line[0u] == 97ub then {
        xasm.respond(context, text, address.value, out);
    } else {
        xdis.respond(context, text, address.value, out);
    };
    out.push_byte(10ub);
    write_str(out.to_str()[..]);
};

func main():USize {
    let input = Input { buffer = Dsa[UByte; 4096u], next = 0u, end = 0u };
    let header = input.line();
    let c = config(header[..]);
    if not target.supported(c) then {
        write_str("unsupported-config\n");
        return 0u;
    };
    let context = api.Context.create(c);
    write_str("ready\n");
    let request = input.line();
    while request.len != 0u do {
        respond(context, request[..]);
        request = input.line();
    };
    0u
};
