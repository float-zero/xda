import assert from 'node:assert/strict';

function instructionsByName(report) {
  assert(Array.isArray(report.instructions), `${report.target}: missing instruction inventory`);
  const byName = new Map();
  for (const row of report.instructions) {
    assert(typeof row.name === 'string' && row.name.length > 0, `${report.target}: missing record name`);
    assert(!byName.has(row.name), `${report.target}: duplicate record ${row.name}`);
    assert(typeof row.stage === 'string' && row.stage.length > 0, `${report.target}/${row.name}: invalid stage`);
    assert(Number.isSafeInteger(row.rows) && row.rows >= 0 && (row.rows > 0) === (row.stage === 'exported-unverified'),
      `${report.target}/${row.name}: invalid row count`);
    byName.set(row.name, row);
  }
  return byName;
}

export function findRegressions(baseline, current) {
  for (const field of ['schema', 'target', 'llvm']) {
    assert.equal(baseline[field], current[field], `${current.target}: baseline ${field} mismatch`);
  }
  const before = instructionsByName(baseline);
  const after = instructionsByName(current);
  const regressions = [];
  for (const [record, old] of before) {
    const next = after.get(record);
    const currentRows = next?.rows ?? 0;
    if (currentRows < old.rows) regressions.push({
      target: current.target, record, previous_rows: old.rows, current_rows: currentRows,
      previousStage: old.stage, currentStage: next?.stage ?? 'missing-record',
    });
  }
  return regressions;
}

function exactKey({target, record, previous_rows, current_rows}) {
  return JSON.stringify([target, record, previous_rows, current_rows]);
}

export function reviewRegressions(regressions, allowances, targets) {
  assert(Array.isArray(allowances), 'coverage allowances must be a JSON array');
  const allowed = new Map();
  for (const rule of allowances) {
    assert(rule && typeof rule === 'object' && Object.keys(rule).length === 5 &&
      targets.includes(rule.target) && /^[A-Za-z_][A-Za-z_0-9]*$/.test(rule.record ?? '') &&
      Number.isSafeInteger(rule.previous_rows) && Number.isSafeInteger(rule.current_rows) &&
      rule.previous_rows > rule.current_rows && rule.current_rows >= 0 &&
      typeof rule.reason === 'string' && rule.reason.trim().length > 0, 'invalid coverage allowance');
    const key = exactKey(rule);
    assert(!allowed.has(key), `duplicate coverage allowance for ${rule.target}/${rule.record}`);
    allowed.set(key, rule);
  }

  const failures = [];
  const approved = [];
  for (const regression of regressions) {
    const {target, record, previous_rows, current_rows, previousStage, currentStage} = regression;
    const detail = `${target}/${record}: ${previous_rows} (${previousStage}) → ${current_rows} (${currentStage})`;
    const key = exactKey(regression);
    const rule = allowed.get(key);
    if (rule) {
      approved.push(`${detail}. Approved reason: ${rule.reason}`);
      allowed.delete(key);
    } else {
      failures.push(detail);
    }
  }
  for (const rule of allowed.values()) {
    failures.push(`unused allowance: ${rule.target}/${rule.record} ${rule.previous_rows} → ${rule.current_rows}`);
  }
  return {approved, failures};
}
