# Four-target generation candidate

Use the LLVM 17.0.6 source and host build instructions in
`build/OHOS_BUILD.md`. Build one full custom TableGen with
`tools/build_tblgen.sh` and use that binary for all targets in the candidate.
Keep the independent LLVM 17.0.6 `llvm-mc` and `llvm-objdump` build separate
from the patched TableGen build.

```sh
TBLGEN=/absolute/path/to/custom/llvm-tblgen sh tools/gen_joint_candidate.sh
```

The script takes an optional runtime overlay patch for files under `xs/`.
Apply any TableGen source patch before building the custom binary. The script
copies the runtime tree to the external build directory, generates each output
twice, compares both copies, and writes tool and artifact hashes. `MODULES.tsv` lists the regeneration output paths by target. X86 additionally
checks the 2.3/ABI 9 pack sections against the directly generated XS modules,
runs the independent XS pack validator, and compiles and executes a candidate
smoke test. A staged AArch64 source cutover also runs its feature-profile probe. Use `XDA_FIXED_PRIVATE_PROBE` for a private ARM/RISC-V runtime probe
written against the exact staged producers. The output's `STATUS` file records
that the public cutover and publication are disabled. Once both fixed-width public adapters are staged,
pass `--check-public` to run the single four-target Context smoke, including
real mode coverage and truncated input. Before compiling that smoke, the
generator removes superseded modules from the staged architecture directories
and records their paths in `RETIRED_MODULES.tsv`. The smoke leaves the stage
private.

| Target | Generated candidate modules | Build-time audit |
| --- | --- | --- |
| AArch64 | `features`, `names`, `regs`, `dis`, `matcher`, `emit`, `writer`, `helpers` | Rule inventory and LLVM model audit |
| X86 | `features`, `predicates`, `selector`, `operands`, `writer`, `encoder`, `match_rules` | Canonical rule inventory, matcher audit and execution pack |
| ARM | `features`, `fixed_catalog`, `fixed_native`, `fixed_matcher`, `fixed_writer`, `fixed_encoder` | Fixed rule inventory |
| RISC-V | ARM's module set, plus `fixed_pseudo` and `fixed_compression` | Fixed rule inventory |

The two fixed targets still require public adapters. The adapter needs to consume the standalone register
catalog independent of the old decoder, typed operand projection, the final
instruction length from the encoder, and absolute numeric branch targets at the
public address. Feature-disabled and invalid encodings must remain distinct. The
fixed feature registry has its own IDs, so old predicate caches cannot consume
the new registry.

Run the independent X86 oracles on the staged graph with these commands.

```sh
node tools/tests/x86_reference_corpus.mjs "$STAGE" --report-only
node tools/tests/x86_canonical_oracle.mjs "$STAGE" "$STAGE/audit/x86/match-audit.json"
```

For a fixed-corpus comparison, set `XDA_X86_ORACLE_INVENTORY` to the earlier
oracle's `inventory.json`. Retain the reference-corpus and canonical-corpus
reports separately so upstream compatibility and LLVM17 agreement can be
reviewed independently.

## Publication requirements

A future release needs a reviewed file map covering the generated modules, their
runtime sources, accepted coverage snapshots, and retired artifacts. Validate the
entire graph with independent LLVM 17 encode, decode and print checks, plus
public context, feature gates, length, truncation and diagnostic tests. Compare
coverage to the accepted baseline and account precisely for changes in identity,
row count and semantic execution. Record source identity, tool hashes and accepted
artifact hashes before publication.

Use the shared publication lock and journal for one transaction. Recheck the
reviewed candidate hashes and the expected currently published file hashes
inside the lock before changing destinations. A concurrent coherent change to
any target invalidates the reviewed transaction. Journal replacements and
retirements together with `publish_file` and `publish_remove`, then compare the
installed graph to the accepted manifest. Run `node tools/tests/publication_failure.mjs --component-only`
to exercise replacement and retirement rollback in isolated directories.
Failure must restore all prior files and release the lock. Independent publication
of a target's feature registry cannot safely update this graph. The stage-only
script has no publication entry point.

`tools/publish_joint.sh STAGE APPROVAL.json` is the promotion entry point.
The reviewed JSON uses schema 1, the SHA-256 of the stage's `SHA256SUMS` in
`stageManifest`, and a `files` array. Each entry gives a repository-relative
`path` with its `before` and `after` SHA-256. Use a null predecessor for a new
file and a null replacement for a retirement. Include every module listed in
`MODULES.tsv`, every retirement in `RETIRED_MODULES.tsv`, and the reviewed source and coverage changes required by the
cutover. Replacement files appear in the stage manifest under their final
repository-relative paths.

The publication gate requires the smoke result `public-context-smoke=passed`
and reviewed stage metadata `fixed-public-adapters=validated` and
`publication=approved`. The normal
candidate generator leaves its artifacts private. Final review must establish
both conditions and hash the resulting stage manifest before approving a
publication. The gate checks hashes twice before journaled changes, including
once inside the shared lock, and checks the installed digests again before
committing. The sandbox test `node tools/tests/joint_publication.mjs` exercises
the full gate and transaction without publishing into the maintained tree.
