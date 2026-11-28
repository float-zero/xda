# AArch64 helper bindings

LLVM 17.0.6 TableGen supplies each active decoder method, matcher class and
conversion, encoder hook, and printer action. The custom backend converts these
identities and template arguments into typed XS calls. See [A64_RULES.md](A64_RULES.md)
for the corresponding LLVM sources.

- Decoder helpers extract typed MC operands and return success, soft failure, or
  failure. The generated decision graph preserves LLVM's fallback ordering.
- Matcher helpers bind syntax operands and checked conversions, including tied
  cells. Feature checks read the current Context profile.
- Encoder helpers validate MC operand shape and bounds before projecting fields.
- Writer helpers receive checked MC operand indices and address metadata. Named
  system operands respect direction and the feature rules corresponding to their
  LLVM domains.

`-gen-xda-a64-record-metadata` generates register classes and named operand
identities from LLVM records. `-gen-xda-features-xs` generates the default
generic A-profile and the all-features closure. The all-features snapshot uses
LLVM TargetParser's A-profile and extension roots in addition to LLVM's explicit
FeatureAll override. R-profile and tuning features remain unselected.

An unsupported helper rejects its binding. The rule inventory records
declarations separately from live bindings. The numeric one-instruction API
does not resolve source symbols, place literal pools, or check across
instruction boundaries.
