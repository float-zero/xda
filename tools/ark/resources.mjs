import { spawnSync } from 'node:child_process';
import { homedir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const entry = fileURLToPath(new URL('../../xs/tools/ark/resources.xs', import.meta.url));

export function parseResourceIndex(bytes) {
    if (!(bytes instanceof Uint8Array)) throw new TypeError('expected Uint8Array');
    const xs = process.env.XS_BIN || path.join(homedir(), 'projs/xs/target-xda/release/xs');
    const result = spawnSync(xs, [entry], { input: bytes, maxBuffer: 256 * 1024 * 1024 });
    if (result.error) throw result.error;
    if (result.status !== 0 || !result.stdout.length)
        throw new Error(result.stderr.toString().trim() || 'invalid or unsupported resources.index');
    return JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(result.stdout));
}
