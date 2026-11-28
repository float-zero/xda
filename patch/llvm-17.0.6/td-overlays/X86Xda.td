// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
include "X86.td"

// Prefix semantics missing from the pinned record. Instruction encoding,
// registers, and matching continue to come from the original record.
// VIA PadLock RNG Programming Guide, Quick Reference r0.95, XSTORE.
class XdaLegacyRepeatAnnotation<Instruction instruction> {
  Instruction Target = instruction;
}
class XdaOptionalF3<Instruction instruction>
    : XdaLegacyRepeatAnnotation<instruction>;
def XdaPadLockRandomRepeat : XdaOptionalF3<XSTORE>;

// Intel SDM 253665, Volume 1 Appendix E.5.3, table E-4.
// Explicit selection affects only interpretation of the F2 branch prefix.
class XdaBoundsPrefixPolicy : SubtargetFeature<"bnd-prefix",
    "XdaInterpretBoundsPrefix", "true", "Recognize the Intel BND control-flow prefix"> {
  string XdaPolicySymbol = "BND_PREFIX";
}
def XdaIntelBndPrefix : XdaBoundsPrefixPolicy;
