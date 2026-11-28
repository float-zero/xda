// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

export const manifest = JSON.parse(fs.readFileSync(new URL('fixed_reference_manifest.json',import.meta.url),'utf8'));

export function verifySource(name, directory, resolveRevision) {
  const {revision, licenseFile} = manifest.sources[name];
  assert.equal(resolveRevision(directory),revision);
  fs.accessSync(path.join(directory,licenseFile));
}

export function assemblyDiagnostics(result, rows) {
  const diagnostics = new Map();
  for (const message of result.stderr.split('\n')) {
    const found = message.match(/^.*?:(\d+):\d+: (?:error|warning): (.*)$/);
    if (!found) continue;
    const row = rows[Math.floor((Number(found[1])-1)/2)];
    if (!row) continue;
    if (!diagnostics.has(row.id)) diagnostics.set(row.id,[]);
    diagnostics.get(row.id).push(found[2]);
  }
  return diagnostics;
}
