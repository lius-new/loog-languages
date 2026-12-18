// Packs loog.lang.markdown into dist/loog.lang.markdown-<version>-any.loogext.
//   npm ci && node build.mjs
// The extension is complete as written: every file here except the build files below
// is part of the package. This project depends on nothing outside itself except what
// package.json names.
import fs from 'node:fs';
import path from 'node:path';
import {execFileSync} from 'node:child_process';
import * as tar from 'tar';

const BUILD_FILES = new Set(['build.mjs', 'package.json', 'package-lock.json', 'node_modules', 'dist', '.work', 'local', 'scripts', '.gitignore']);

const here = import.meta.dirname;
const manifest = JSON.parse(fs.readFileSync(path.join(here, 'manifest.json'), 'utf8'));
const dist = path.join(here, 'dist');

// The package folder, named after the extension.
const folder = path.join(dist, 'package', manifest.id);
fs.rmSync(path.join(dist, 'package'), {recursive: true, force: true});
fs.mkdirSync(folder, {recursive: true});
for (const entry of fs.readdirSync(here)) if (!BUILD_FILES.has(entry)) fs.cpSync(path.join(here, entry), path.join(folder, entry), {recursive: true});

// Keep the pinned block and inline modules as shipped. The small local marker
// grammar splits the composite token ranges they already identify.
const cli = path.join(here, 'node_modules', 'tree-sitter-cli', 'cli.js');
const markerDirectory = path.join(here, '.work', 'generated', 'markdown_marker');
fs.mkdirSync(path.join(markerDirectory, 'test', 'corpus'), {recursive: true});
fs.copyFileSync(path.join(here, 'local', 'markdown-marker.cjs'), path.join(markerDirectory, 'grammar.js'));
fs.copyFileSync(path.join(here, 'local', 'markdown-marker-corpus.txt'), path.join(markerDirectory, 'test', 'corpus', 'markers.txt'));
fs.writeFileSync(path.join(markerDirectory, 'package.json'), JSON.stringify({type: 'commonjs'}));
fs.writeFileSync(path.join(markerDirectory, 'tree-sitter.json'), JSON.stringify({
  grammars: [{
    name: 'markdown_marker', camelcase: 'MarkdownMarker',
    scope: 'source.markdown_marker', path: '.',
  }],
  metadata: {version: manifest.version, license: 'MIT'},
  bindings: {},
}));
const run = args => execFileSync(process.execPath, [cli, ...args], {cwd: markerDirectory, stdio: 'inherit'});
run(['generate', '--abi', '14']);
run(['build', '--wasm', '--output', path.join(folder, 'tree-sitter-markdown_marker.wasm'), markerDirectory]);
fs.copyFileSync(path.join(here, 'local', 'LICENSE'), path.join(folder, 'LICENSE.markdown_marker'));

// A .loogext is a gzip tar whose one root folder is the extension id.
const output = path.join(dist, `${manifest.id}-${manifest.version}-any.loogext`);
const names = fs.readdirSync(folder, {recursive: true, withFileTypes: true}).filter(entry => entry.isFile())
  .map(entry => path.relative(folder, path.join(entry.parentPath, entry.name)).split(path.sep).join('/')).sort();
await tar.c({file: output, cwd: path.dirname(folder), gzip: {level: 9}, portable: true, mtime: new Date(0), noDirRecurse: true},
  [manifest.id, ...names.map(name => `${manifest.id}/${name}`)]);
console.log(`Wrote ${path.relative(here, output)}`);
