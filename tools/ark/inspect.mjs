import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { parseResourceIndex } from './resources.mjs';

export function readArkResources(filename) {
    const file = path.resolve(filename);
    if (!/\.(hap|hsp)$/i.test(file)) return parseResourceIndex(readFileSync(file));
    const listing = execFileSync('unzip', ['-Z1', file], { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 });
    const entries = listing.split('\n').filter(entry => /^(?:assets\/[\w.-]+\/)?resources\.index$/.test(entry));
    if (entries.length !== 1) throw new Error(`expected one module resources.index, found ${entries.length}`);
    return parseResourceIndex(execFileSync('unzip', ['-p', file, entries[0]], { maxBuffer: 256 * 1024 * 1024 }));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
    try {
        if (process.argv.length !== 3) throw new Error('usage: node tools/ark/inspect.mjs FILE.index|MODULE.hap|MODULE.hsp');
        console.log(JSON.stringify(readArkResources(process.argv[2]), null, 2));
    } catch (error) {
        console.error(error.message);
        process.exitCode = 1;
    }
}
