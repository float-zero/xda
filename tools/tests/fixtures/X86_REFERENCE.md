# X86 upstream reference tests

```sh
node tools/tests/x86_reference_corpus.mjs "$XDA_CANDIDATE"
```

Use an external XS stage that contains the generated canonical X86 runtime.
The runner reads pinned Git blobs from local Capstone and Keystone checkouts.
Their revisions, license locations, covered input files and scope are recorded
in `x86_reference.json`. Set `XDA_REFERENCE_CAPSTONE` or
`XDA_REFERENCE_KEYSTONE` to locate the clones. No upstream test program is
executed. Reports are written under `~/projs/xda/tests/`.

Capstone supplies an expected instruction sequence, the source bytes, and any
stated lengths. The runner covers the X86 MC corpus and selected YAML regressions
for prefix ordering, HLE, bit scans, mandatory prefixes and conditional
branches, plus X86 rows in the shared issues file. The adapter records the
original option list. The mixed-mode AT&T fixture uses its demonstrated 16-bit
mode. Tests for Capstone's detail-only fields, unspecified mode and AMD policy
switch are outside the current adapter's scope. Keystone supplies input, mode, address,
explicit syntax where specified, expected bytes or rejection. The port includes
the XedParse corpus, X86 assertions in its all-architecture smoke test, selected
single-statement regressions and the X86 round-trip corpus. Round-trip test
results are counted separately from upstream literal-byte tests. Multiline
assembly, NASM grammar, labels and symbol callbacks are recorded as excluded
interface families.

Differences include the independent LLVM 17.0.6 disassembly and any available
assembly diagnostics. A byte difference passes as equivalent only when LLVM
reports the same concrete instruction and typed operands, or when the
independent relative branch targets and instruction mnemonic agree. A Capstone
spelling difference confirmed by LLVM has a distinct outcome. The strict run
still reports differences against the original Capstone expectations. Use
`--report-only` to collect a discrepancy census while investigating. Use `--inventory-only` to inspect
the normalized inputs without starting XS.
