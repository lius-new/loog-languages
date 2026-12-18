// Rebuild the checked-in WASM from the original pinned upstream archive.
// Usage: npm ci && node scripts/rebuild-grammar.mjs [path-to-tree-sitter-cli.js]
// Without a path, use tree-sitter 0.27.1 on PATH. The CLI selects WASI SDK 34.0.
import fs from 'node:fs';
import path from 'node:path';
import {createHash} from 'node:crypto';
import {execFileSync} from 'node:child_process';
import * as tar from 'tar';

const ROOT = path.dirname(import.meta.dirname);
const WORK = path.join(ROOT, '.work');
const REVISION = 'ee35a6ebefcef0c5c416c0d1ccec7370cfca5a24';
const ARCHIVE_SHA256 = '9e4a7391cc3a9f4b87b382956dd01bc1f99fb1afcdc86b2c152c8a1bd14444d5';
const PATCH = path.join(ROOT, 'scripts', 'patches', 'json-unicode-escape.patch');
const cli = process.argv[2] ? path.resolve(process.argv[2]) : 'tree-sitter';
const hash = bytes => createHash('sha256').update(bytes).digest('hex');

function run(args, options = {}) {
  const invocation = cli.endsWith('.js') ? [process.execPath, [cli, ...args]] : [cli, args];
  return execFileSync(...invocation, {stdio: 'inherit', ...options});
}

const version = run(['--version'], {encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit']}).trim();
if (!/^tree-sitter 0\.27\.1\b/.test(version)) throw new Error(`Expected Tree-sitter CLI 0.27.1, got ${version}`);

fs.mkdirSync(WORK, {recursive: true});
const archive = path.join(WORK, `${ARCHIVE_SHA256}.tar.gz`);
if (!fs.existsSync(archive)) {
  const url = `https://codeload.github.com/tree-sitter/tree-sitter-json/tar.gz/${REVISION}`;
  const response = await fetch(url, {signal: AbortSignal.timeout(600000)});
  if (!response.ok) throw new Error(`${url}: HTTP ${response.status}`);
  const bytes = Buffer.from(await response.arrayBuffer());
  if (hash(bytes) !== ARCHIVE_SHA256) throw new Error('The upstream archive does not match its pinned SHA-256');
  fs.writeFileSync(archive, bytes);
}
if (hash(fs.readFileSync(archive)) !== ARCHIVE_SHA256) throw new Error('The cached upstream archive does not match its pinned SHA-256');

const copy = fs.mkdtempSync(path.join(WORK, 'json-grammar-'));
try {
  await tar.x({file: archive, cwd: copy, strip: 1});
  execFileSync('git', ['apply', '--unsafe-paths', '--whitespace=error', PATCH], {cwd: copy, stdio: 'inherit'});
  const lib = path.join(copy, 'parser-lib');
  fs.mkdirSync(lib);
  const env = {...process.env, TREE_SITTER_LIBDIR: lib};
  run(['generate', '--abi', '14'], {cwd: copy, env});
  run(['test'], {cwd: copy, env});
  const output = path.join(copy, 'tree-sitter-json.wasm');
  run(['build', '--wasm', '--output', output, copy], {cwd: copy, env});
  fs.copyFileSync(output, path.join(ROOT, 'tree-sitter-json.wasm'));
  console.log(`WASM SHA-256: ${hash(fs.readFileSync(output))}`);
} finally {
  fs.rmSync(copy, {recursive: true, force: true});
}
