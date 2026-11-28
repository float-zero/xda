import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

export function physicalA64Attributes(build) {
    // Test with the same physical A-profile extension union as the generated Context.
    const llvm = process.env.LLVM_SRC || path.join(build, 'llvm-src/llvm');
    const targetParser = fs.readFileSync(path.join(llvm, 'include/llvm/TargetParser/AArch64TargetParser.h'), 'utf8');
    const arch = [...targetParser.matchAll(/^inline constexpr ArchInfo .*?, AProfile, "[^"]+", "(\+[^"]+)"/gm)].map(m => m[1]);
    const extensionTable = targetParser.split('inline constexpr ExtensionInfo Extensions[] = {')[1]?.split('};')[0];
    assert(extensionTable, 'LLVM AArch64 extension table missing');
    const extensions = [...extensionTable.matchAll(/^    \{"[^"]+", [^,]+, "(\+[^"]+)"/gm)].map(m => m[1]);
    assert(arch.length && extensions.length, 'LLVM AArch64 test profile roots missing');
    return [...new Set([...arch, ...extensions, '+all'])];
}
