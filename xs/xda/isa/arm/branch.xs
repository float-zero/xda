# ARM direct branches store a signed byte displacement from the architectural PC.
import { U64 } from "builtins";
import op from "../../core/operand";
import tables from "../../core/exec";

enum AddressMode { Relative, Absolute };
class MatchOptions {
    mode:AddressMode,
    address:U64,
    thumb:Bool,
    active_operand_form:Bool,
    range_error:Bool,
    range_candidate_active:Bool,
};
class BranchOffset { ok:Bool, value:U64, };
const ADDRESS_MASK:U64 = 0xffffffffu64;

func is_relative(source:op.Source):Bool {
    match source do {
        op.Source.ArmBranch => { true },
        op.Source.ThumbBranch => { true },
        op.Source.ThumbLongBranch => { true },
        op.Source.ThumbExchangeBranch => { true },
        _ => { false },
    }
};

func pc(source:op.Source, address:U64):U64 {
    let base = match source do {
        op.Source.ArmBranch => { address + 8u64 },
        op.Source.ThumbExchangeBranch => { (address + 4u64) & ~3u64 },
        _ => { address + 4u64 },
    };
    base & ADDRESS_MASK
};

func offset(source:op.Source, address:U64, absolute:U64):BranchOffset {
    let value = tables.sign((absolute - pc(source, address)) & ADDRESS_MASK, 32u);
    let address_alignment = if source == op.Source.ArmBranch then { 3u64 } else { 1u64 };
    let target_alignment = if source == op.Source.ThumbExchangeBranch then { 3u64 } else { 1u64 };
    BranchOffset { ok = address <= ADDRESS_MASK and absolute <= ADDRESS_MASK and
        (address & address_alignment) == 0u64 and (absolute & target_alignment) == 0u64, value = value }
};

func destination(source:op.Source, address:U64, value:U64):U64 {
    (pc(source, address) + value) & ADDRESS_MASK
};

func relative_options(thumb:Bool):MatchOptions {
    MatchOptions {
        mode = AddressMode.Relative, address = 0u64, thumb = thumb,
        active_operand_form = false, range_error = false, range_candidate_active = true,
    }
};

# Encode J1/J2 from I1/I2, or recover I1/I2 from J1/J2. The transform is its own inverse.
func transform_long(value:USize):USize {
    if (value & (1u << 24u)) == 0u then { value ^ (3u << 22u) } else { value }
};

func note_range(options:MatchOptions) {
    if options.range_candidate_active then { options.range_error = true; };
};

export { AddressMode, MatchOptions, relative_options, note_range,
    BranchOffset, ADDRESS_MASK, is_relative, offset, destination, transform_long };
