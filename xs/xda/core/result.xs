import diagnostic from "./diagnostic";
import instruction from "./instruction";
import model from "./mc";
import target from "./target";

class Decoded { status:USize, diagnostic:diagnostic.Diagnostic, consumed:USize, inst:instruction.Mc, };
class MachineDecoded { status:USize, diagnostic:diagnostic.Diagnostic, consumed:USize, inst:model.Mc, };
impl MachineDecoded {
    func locate_failure(self, input_length:USize, offset:USize, maximum:USize) {
        match self.diagnostic do {
            diagnostic.Diagnostic.Failure(_) => { return; },
            diagnostic.Diagnostic.None => { },
        };
        let available = if offset > input_length then { 0u } else { input_length - offset };
        if self.status == target.TRUNCATED then {
            self.diagnostic = diagnostic.truncated(input_length, offset, available + 1u);
            return;
        };
        let cause = if self.status == target.UNSUPPORTED then { diagnostic.Cause.UnsupportedForm }
            else if self.status == target.RANGE_ERROR then { diagnostic.Cause.Range }
            else { diagnostic.Cause.InvalidEncoding };
        let length = if available < maximum then { available } else { maximum };
        self.diagnostic = diagnostic.at(cause, diagnostic.Site.InputBytes, offset, length);
    };
    func publish(self, opcode:instruction.Opcode, offset:USize):Decoded {
        if self.status != target.OK then {
            return Decoded { status = self.status, diagnostic = self.diagnostic, consumed = 0u, inst = instruction.mc() };
        };
        if opcode.is_unknown() then {
            let detail = diagnostic.at(diagnostic.Cause.InvalidEncoding, diagnostic.Site.InputBytes, offset, self.consumed);
            return Decoded { status = target.INVALID, diagnostic = detail, consumed = 0u, inst = instruction.mc() };
        };
        Decoded { status = target.OK, diagnostic = diagnostic.Diagnostic.None, consumed = self.consumed, inst = instruction.from_machine(self.inst, opcode) }
    };
};
class Encoded { status:USize, diagnostic:diagnostic.Diagnostic, data:Dsa[UByte], used:USize, };

func failed(status:USize, detail:diagnostic.Diagnostic):Encoded {
    Encoded { status = status, diagnostic = detail, data = Dsa[UByte; 0u], used = 0u }
};
