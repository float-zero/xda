// Candidate-bound inventory for tests that require finer granularity than a record witness.
import assert from 'node:assert/strict';
import { realpathSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  acceptanceInventory,
  acceptanceLedger,
  checkedFile,
  readAcceptanceManifest,
  targets,
} from './acceptance_gate.mjs';

function formKey(source, kind, variant, result, syntax, predicates) {
  return JSON.stringify([source, kind, variant, result, syntax, [...predicates].sort()]);
}

function a64Forms(model, inventoryForms) {
  assert.equal(model.schema, 1);
  assert.equal(model.llvm, '17.0.6');
  assert.equal(model.target, 'AArch64');
  const bySignature = new Map();
  for (const form of inventoryForms) {
    const key = formKey(form.source, form.kind, form.variant, form.result, form.syntax, form.predicates);
    if (!bySignature.has(key)) bySignature.set(key, []);
    bySignature.get(key).push(form);
  }
  for (const [id, form] of model.forms.entries()) {
    const key = formKey(
      form.source,
      form.source_kind,
      form.variant,
      form.opcode,
      form.syntax,
      form.features.map((feature) => feature.name)
    );
    const match = bySignature.get(key)?.pop();
    assert(match, 'A64 matcher form missing from acceptance inventory: ' + key);
    match.detail = {
      id,
      frontendRewrite: form.frontend_rewrite,
      symbolicFixup: form.move_wide_fixup,
      unsupportedShape: form.unsupported_shape,
      customConversion: form.custom_conversion,
      predicates: form.features,
      operands: form.classes.map((index, position) => {
        const cls = model.classes[index];
        assert(cls, 'invalid A64 matcher class index: ' + index);
        return { position, index, kind: cls.kind };
      }),
      tied: form.conversions
        .filter((conversion) => conversion.kind === 'tied' && conversion.first !== conversion.second)
        .map(({ first, second }) => [first, second]),
    };
  }
  assert(
    [...bySignature.values()].every((matches) => matches.length === 0),
    'acceptance inventory contains forms missing from A64 matcher model'
  );
}

export function acceptanceWorklist(stage, manifest) {
  const { fingerprint, reports } = acceptanceLedger(stage, manifest);
  const architectures = {};
  for (const target of Object.keys(targets)) {
    const read = (path) => JSON.parse(checkedFile(stage, manifest, path));
    const inventory = read(acceptanceInventory(target));
    const { rows, summary: records } = reports[target];
    const forms = [];
    const featureSignatures = new Map();
    const pseudo = {};
    const aliases = {};
    function addForm(key, source, kind, index, variant, result, syntax, predicates) {
      const signature = JSON.stringify([...predicates].sort());
      if (!featureSignatures.has(signature)) featureSignatures.set(signature, []);
      featureSignatures.get(signature).push(forms.length);
      forms.push({
        key,
        source,
        kind,
        index,
        variant,
        result,
        syntax,
        predicates,
        recordAssemble: rows[key].states.assemble.status,
        verification: { positive: 'missing', invalidOperand: 'missing', configuration: 'missing' },
      });
    }
    for (const record of inventory.instructions) {
      const key = 'instruction:' + record.id;
      if (
        record.pseudo ||
        ['public-pseudo', 'internal-pseudo', 'public-directive', 'public-prefix', 'unclassified'].includes(
          record.scope
        )
      )
        pseudo[key] = { record, acceptance: rows[key] };
      for (const [index, form] of record.matcher.entries())
        addForm(
          key,
          record.name,
          'instruction',
          index,
          form.variant,
          form.result,
          form.syntax,
          form.features
        );
    }
    for (const alias of inventory.aliases) {
      const key = 'alias:' + alias.name;
      const first = forms.length;
      if (alias.kind === 'mnemonic')
        addForm(
          key,
          alias.name,
          'mnemonic-alias',
          0,
          alias.variant,
          alias.result_mnemonic,
          alias.syntax,
          alias.features
        );
      else
        for (const [index, form] of alias.matcher.entries())
          addForm(key, alias.name, 'alias', index, form.variant, form.result, form.syntax, form.features);
      aliases[key] = {
        record: alias,
        acceptance: rows[key],
        forms: forms.length - first,
        writerVariants: (alias.writers ?? []).map((variant) => ({ variant, verification: 'missing' })),
      };
    }
    if (target === 'aarch64')
      a64Forms(
        read('audit/aarch64/matcher-forms.json'),
        forms.filter((form) => form.kind !== 'mnemonic-alias')
      );
    architectures[target] = {
      records,
      pseudo,
      aliases,
      forms,
      featureSignatures: [...featureSignatures].map(([signature, matches]) => ({
        predicates: JSON.parse(signature),
        forms: matches,
      })),
    };
  }
  return { schema: 1, fingerprint, architectures };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  assert.equal(process.argv.length, 3, 'usage: acceptance_worklist.mjs STAGE');
  const stage = realpathSync(process.argv[2]);
  console.log(JSON.stringify(acceptanceWorklist(stage, readAcceptanceManifest(stage))));
}
