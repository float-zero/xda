# Offsets and lengths count input bytes. Configuration extension errors use
# the index in Config.extensions. Needed is the minimum complete byte count.
import { U64 } from "builtins";

enum Cause {
    UnknownArchitecture, InvalidMode, InvalidByteOrder, InvalidSyntax, InvalidProfile, InvalidExtension,
    Truncated, InvalidEncoding, MalformedInput, Operand, Range, FeatureDisabled,
    UnsupportedForm, UnimplementedHelper, Relocation, IncompleteBlock,
};
enum Site { Configuration, InputBytes, InputText, TargetAddress };
class Detail { cause:Cause, site:Site, offset:USize, length:USize, needed:USize, address:U64 };
union Diagnostic { None, Failure(Detail) };

func at(cause:Cause, site:Site, offset:USize, length:USize):Diagnostic {
    Diagnostic.Failure(Detail { cause = cause, site = site, offset = offset, length = length, needed = 0u, address = 0u64 })
};

func truncated(input_length:USize, offset:USize, needed:USize):Diagnostic {
    let available = if offset > input_length then { 0u } else { input_length - offset };
    Diagnostic.Failure(Detail {
        cause = Cause.Truncated, site = Site.InputBytes, offset = offset, length = available, needed = needed, address = 0u64,
    })
};

func address(cause:Cause, value:U64):Diagnostic {
    Diagnostic.Failure(Detail {
        cause = cause, site = Site.TargetAddress, offset = 0u, length = 0u, needed = 0u, address = value,
    })
};

func text(cause:Cause, source:StrView):Diagnostic {
    let start = 0u;
    let end = source.len;
    while start < end and (source[start] == 9ub or source[start] == 32ub) do { start = start + 1u; };
    while start < end and (source[end - 1u] == 9ub or source[end - 1u] == 32ub) do { end = end - 1u; };
    at(cause, Site.InputText, start, end - start)
};

export { Cause, Site, Detail, Diagnostic, at, truncated, address, text };
