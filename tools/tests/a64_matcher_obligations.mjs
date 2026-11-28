// Build the coverage worklist from the LLVM matcher, not from a witness total.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import fs from 'node:fs';

const [formsFile, inventoryFile, physicalFile, aliasFile, output] = process.argv.slice(2);
assert(
  formsFile && inventoryFile && physicalFile && aliasFile && output,
  'usage: a64_matcher_obligations.mjs MATCHER_FORMS INVENTORY PHYSICAL ALIASES OUTPUT'
);
const load = (file) => JSON.parse(fs.readFileSync(file, 'utf8'));
const hash = (file) => createHash('sha256').update(fs.readFileSync(file)).digest('hex');
const model = load(formsFile);
const inventory = load(inventoryFile);
const physical = load(physicalFile);
const aliases = load(aliasFile);
assert.equal(model.schema, 1);
assert.equal(model.llvm, inventory.llvm);
assert.equal(model.target, inventory.target);
assert.equal(model.target, 'AArch64');
const named = (record) => record?.trim().match(/^\S+/)?.[0].toLowerCase();
const spelling = (text) => text.trim().replace(/\s+/g, ' ');
const append = (map, key, value) => {
  if (!map.has(key)) map.set(key, []);
  map.get(key).push(value);
};
const seedsByInstruction = new Map();
for (const [index, row] of physical.cases.entries()) {
  append(seedsByInstruction, row.llvmUID, { index, input: row.input, assembly: row.assembly });
}
const seedsByAlias = new Map();
for (const [index, row] of aliases.details.entries()) {
  append(seedsByAlias, row.name, {
    index,
    input: row.input,
    assembly: row.source,
    provenance: row.classification,
  });
}
const publicByOpcode = new Map(inventory.instructions.map((row) => [row.id, row]));
const publicAliases = new Set(inventory.aliases.map((row) => row.name));

// Match the raw inventory against the corresponding TableGen publication view.
const original = new Map();
const identity = (source, form) =>
  JSON.stringify([source, form.variant, form.syntax, form.result, [...form.features].sort()]);
for (const row of [...inventory.instructions, ...inventory.aliases]) {
  for (const match of row.matcher || []) {
    const key = identity(row.name, match);
    original.set(key, (original.get(key) || 0) + 1);
  }
}

const groups = new Map();
const spellings = new Map();
const semantics = new Map();
const featureSignatures = new Map();
const forms = model.forms.map((form, id) => {
  const selectedByLLVM = identity(form.source, {
    ...form,
    result: form.opcode,
    features: form.features.map((feature) => feature.name),
  });
  const count = original.get(selectedByLLVM);
  assert(count > 0, 'Matcher form missing from LLVM inventory: ' + form.source);
  if (count === 1) original.delete(selectedByLLVM);
  else original.set(selectedByLLVM, count - 1);
  const result = publicByOpcode.get(form.opcode);
  assert.equal(result?.name, form.result);
  if (form.source_kind === 'alias') assert(publicAliases.has(form.source), form.source);
  assert(form.classes.every((i) => Number.isInteger(i) && i >= 0 && i < model.classes.length));

  const ordinary =
    !form.frontend_rewrite &&
    !form.empty_alternative &&
    !form.move_wide_fixup &&
    !form.unsupported_shape &&
    !form.custom_conversion;
  const disposition = form.frontend_rewrite
    ? 'frontend-rewrite'
    : form.move_wide_fixup
      ? 'move-wide-fixup'
      : form.empty_alternative
        ? 'malformed-empty-variant'
        : form.custom_conversion
          ? 'custom-conversion'
          : form.unsupported_shape
            ? 'unsupported-generated-shape'
            : 'generated';
  let group = null;
  let spellingGroup = null;
  let semanticGroup = null;
  if (!form.frontend_rewrite && !form.empty_alternative && !form.move_wide_fixup) {
    assert(model.generated_shapes[form.shape] && model.generated_predicates[form.predicate], form.source);
    group = JSON.stringify([form.opcode, form.mnemonic.toLowerCase(), form.shape, form.predicate]);
    spellingGroup = JSON.stringify([group, spelling(form.syntax)]);
    semanticGroup = JSON.stringify([form.opcode, form.shape, form.predicate]);
    append(semantics, semanticGroup, id);
    append(groups, group, id);
    append(spellings, spellingGroup, id);
  }
  const written = form.classes.map((classID, position) => {
    const cls = model.classes[classID];
    const renderer = form.conversions
      .filter((c) => c.kind === 'render' && c.operand === position)
      .map((c) => c.count);
    if (cls.kind === 'token') {
      const kind = /^#[-+]?\d/.test(cls.value) ? 'constant-operand' : 'syntax-token';
      return {
        position,
        classID,
        kind,
        expected: cls.value,
        renderer,
        obligations: ['accept-expected-token', 'reject-absent-or-wrong-token'],
      };
    }
    if (cls.kind === 'register') {
      return {
        position,
        classID,
        kind: 'register-class',
        members: cls.registers.length,
        renderer,
        obligations: ['accept-in-class', 'reject-out-of-class', 'test-class-endpoints'],
      };
    }
    assert.equal(cls.kind, 'target');
    return {
      position,
      classID,
      kind: 'operand-predicate',
      predicate: cls.predicate,
      lowering: cls.lowering ?? '',
      parser: cls.parser,
      optional: cls.optional,
      renderer,
      obligations: ['accept-predicate', 'reject-predicate', 'test-applicable-range-or-alignment-boundaries'],
    };
  });
  const tied = form.conversions
    .filter(
      (c) =>
        c.kind === 'tied' && c.first !== c.second && c.first < written.length && c.second < written.length
    )
    .map((c) => ({
      first: c.first,
      second: c.second,
      obligations: ['accept-equal', 'reject-unequal'],
    }));
  const feature = JSON.stringify([...form.features].sort((a, b) => a.name.localeCompare(b.name)));
  append(featureSignatures, feature, id);
  const candidates =
    form.source_kind === 'alias'
      ? seedsByAlias.get(form.source) || []
      : seedsByInstruction.get(form.opcode) || [];
  const seedCandidates = candidates.filter((seed) => named(seed.assembly) === form.mnemonic.toLowerCase());
  const expectedConfigurations = form.empty_alternative
    ? ['reject-missing-required-operands']
    : form.move_wide_fixup
      ? [
          'emit-bytes-for-absolute-fixup',
          'require-relocation-for-valid-symbol',
          'reject-invalid-operands-without-output',
        ]
      : !ordinary
        ? ['verify-frontend-route-or-missing-lowering']
        : form.features.length
          ? [
              'describe-predicate-closure',
              'accept-when-enabled',
              'reject-when-disabled',
              'reject-invalid-operands-before-feature',
            ]
          : ['accept-baseline', 'reject-invalid-operands'];
  return {
    id,
    source: form.source,
    opcode: form.opcode,
    variant: form.variant,
    resultScope: result.scope,
    syntax: form.syntax,
    disposition,
    group,
    spellingGroup,
    semanticGroup,
    feature,
    runtimeBound: ordinary,
    seedCandidates,
    written,
    tied,
    expectedConfigurations,
    positive: form.empty_alternative
      ? 'syntax-variant-omits-required-inputs'
      : form.move_wide_fixup
        ? 'open-absolute-and-relocation-witness'
        : ordinary
          ? 'open-exact-form'
          : 'open-equivalent-frontend-or-lowering',
    negatives: form.empty_alternative
      ? 'open-empty-variant-rejection'
      : form.move_wide_fixup
        ? 'open-relocation-form-negative'
        : ordinary
          ? 'open-exact-form'
          : 'open-unsupported-or-frontend',
  };
});
assert.equal(original.size, 0, 'LLVM inventory contains an unaccounted matcher form');

const groupEvidence = [...groups.entries()].map(([key, members]) => ({
  key,
  members,
  spellings: [...new Set(members.map((i) => forms[i].spellingGroup))].length,
  variants: [...new Set(members.map((i) => forms[i].variant))].sort(),
}));
const semanticEvidence = [...semantics.entries()].map(([key, members]) => ({
  key,
  members,
  spellings: [...new Set(members.map((i) => spelling(forms[i].syntax)))].length,
  lookupGroups: [...new Set(members.map((i) => forms[i].group))].length,
}));
const summary = {
  rawForms: forms.length,
  byDisposition: Object.fromEntries(
    Object.entries(Object.groupBy(forms, (row) => row.disposition)).map(([kind, rows]) => [kind, rows.length])
  ),
  generatedGroups: groups.size,
  generatedSpellingGroups: spellings.size,
  sharedGeneratedGroups: groupEvidence.filter((group) => group.members.length > 1).length,
  semanticGroups: semantics.size,
  semanticGroupsBehindDifferentSpellings: semanticEvidence.filter((group) => group.spellings > 1).length,
  lexicalOnlyForms: forms.filter(
    (row) =>
      row.written.length > 0 && row.written.every((slot) => slot.kind === 'syntax-token') && !row.tied.length
  ).length,
  featureSignatures: featureSignatures.size,
  seededRawForms: forms.filter((row) => row.seedCandidates.length).length,
  unseededRawForms: forms.filter((row) => !row.seedCandidates.length).length,
  operandSlots: forms.reduce((count, row) => count + row.written.length, 0),
  explicitTiedPairs: forms.reduce((count, row) => count + row.tied.length, 0),
};
const report = {
  schema: 1,
  scope: 'aarch64-matcher-forms',
  inputs: {
    forms: hash(formsFile),
    inventory: hash(inventoryFile),
    physical: hash(physicalFile),
    aliases: hash(aliasFile),
  },
  note: 'Seed witnesses identify a mnemonic/record, not an exact matched row. Identical generated shapes share runtime programs; syntax obligations remain explicit.',
  summary,
  forms,
  lookupGroups: groupEvidence,
  semanticGroups: semanticEvidence,
  featureSignatures: [...featureSignatures].map(([signature, members]) => ({
    signature: JSON.parse(signature),
    members,
  })),
  directives: inventory.instructions
    .filter((row) => row.scope === 'public-directive')
    .map((row) => ({
      source: row.name,
      opcode: row.id,
      syntax: row.syntax,
      obligation: 'separate-directive-lexer-and-result-contract',
    })),
};
fs.writeFileSync(output, JSON.stringify(report) + '\n');
console.log(JSON.stringify(summary, null, 2));
