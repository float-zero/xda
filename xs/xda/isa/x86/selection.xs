# Boundary for the LLVM-generated X86 opcode decisions.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
union Decision { NoMatch, NeedModRM, Instruction(USize) };
func result(value:USize):Decision {
    if value == 0u then { Decision.NoMatch } else { Decision.Instruction(value) }
};
export { Decision, result };
