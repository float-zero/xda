# Validate the complete generated A64 dependency graph in one compilation.
import runtime from "./a64_runtime_metadata";
import helpers from "./a64_helpers";
import printing from "./a64_print_commands";
import registers from "./register_structure";
import behavior from "./a64_helper_behavior";
import aliases from "./a64_alias_rejection";
import atomic_output from "./a64_atomic_output";
import sve_rules from "./a64_generated_operand_rules";
func main():USize {
    assert(runtime.run() == 0u, 1);
    assert(helpers.run() == 0u, 2);
    assert(printing.run() == 0u, 3);
    assert(registers.run() == 0u, 4);
    assert(behavior.run() == 0u, 5);
    assert(aliases.run() == 0u, 6);
    assert(atomic_output.run() == 0u, 7);
    assert(sve_rules.run() == 0u, 8);
    0u
};
