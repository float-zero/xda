import assert from 'node:assert/strict';
import {test} from 'node:test';
import {findRegressions, reviewRegressions} from './coverage_regression.mjs';

const exported = (name, rows) => ({name, rows, stage: 'exported-unverified'});
const report = (...instructions) => ({
  schema: 1, target: 'ARM', llvm: '17.0.6',
  instructions: instructions.map((row, id) => ({id, ...row})),
});
const baseline = report(exported('Retained', 2), exported('Dropped', 2), exported('Renamed', 2), exported('Reduced', 2));
const changed = report(exported('Retained', 3), {name: 'Dropped', rows: 0, stage: 'operand-lowering'},
  exported('NewName', 2), exported('Reduced', 1));
const regressions = findRegressions(baseline, changed);

test('normal additions and changed LLVM IDs preserve record identity', () => {
  const next = report(exported('Renamed', 4), exported('Dropped', 2), exported('Reduced', 2),
    exported('Retained', 3), exported('Added', 1));
  assert.deepEqual(findRegressions(baseline, next), []);
});

test('dropped export, renamed record, and fewer rows each fail', () => {
  assert.deepEqual(regressions.map(r => [r.record, r.previous_rows, r.current_rows, r.currentStage]),
    [['Dropped', 2, 0, 'operand-lowering'], ['Renamed', 2, 0, 'missing-record'], ['Reduced', 2, 1, 'exported-unverified']]);
  assert.equal(reviewRegressions(regressions, [], ['ARM']).failures.length, 3);
});

test('different targets, schemas, and LLVM versions reject a baseline', () => {
  for (const [field, value] of [['target', 'X86'], ['schema', 2], ['llvm', '18.1.8']]) {
    assert.throws(() => findRegressions({...baseline, [field]: value}, changed), new RegExp(field + ' mismatch'));
  }
});

test('allowances must match an exact target, record, and counts and all be consumed', () => {
  const rule = {target: 'ARM', record: 'Reduced', previous_rows: 2, current_rows: 1, reason: 'Remove duplicate row'};
  const pass = reviewRegressions([regressions[2]], [rule], ['ARM']);
  assert.deepEqual(pass.failures, []);
  assert.match(pass.approved[0], /Remove duplicate row/);
  assert.deepEqual(reviewRegressions(regressions, [rule], ['ARM']).failures.length, 2);
  const unused = reviewRegressions([regressions[2]], [{...rule, current_rows: 0}], ['ARM']);
  assert.match(unused.failures[1], /unused allowance/);
  assert.throws(() => reviewRegressions(regressions, [{...rule, record: '*'}], ['ARM']), /invalid coverage allowance/);
  assert.throws(() => reviewRegressions(regressions, [rule, rule], ['ARM']), /duplicate coverage allowance/);
});
