// Gives every grammar's punctuation and operator tokens a class, where no query does.
//   node scripts/token-classes.mjs [--only rust,go] [--check]
// For each plugin it reads the anonymous tokens of each grammar (src/node-types.json of the
// pinned source), writes queries/<grammar>/loog-tokens.scm with
//   [ "(" ")" ... ] @punctuation        [ "+" "==" ... ] @operator
// and registers the file first in tree-sitter.json's "highlights" and in build.mjs's
// CONFIG.files. It comes before the upstream query, so any capture of the same token that
// the upstream query or loog.scm makes wins; this file only fills the tokens nothing names.
// Prose and markup grammars are skipped: their `-`, `*` and `.` are text markers.
// --check lists what would change without writing. Safe to run again.
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const only = (args.includes('--only') ? args[args.indexOf('--only') + 1] : '').split(',').filter(Boolean);
const check = args.includes('--check');

const SKIP = new Set(['markdown', 'markdown_inline', 'rst', 'latex', 'typst', 'html', 'xml', 'vue', 'svelte', 'diff',
  'gitcommit', 'gitignore', 'gitattributes']);
const PUNCTUATION = new Set(['(', ')', '[', ']', '{', '}', ',', ';', '.', ':', '::', '...', '..', '..=', '$(', '${']);
const OPERATOR_CHARS = /^[-+*/%=<>!&|^~?]+$/;
const PUNCTUATION_BRACKETS = new Set(['(', ')', '[', ']', '{', '}', ',', ';', '.', ':', '::', '...']);

function classify(token) {
  if (PUNCTUATION_BRACKETS.has(token)) return 'punctuation';
  if (PUNCTUATION.has(token)) return null; // ranges and interpolation openers: leave to the query
  if (OPERATOR_CHARS.test(token)) return 'operator';
  if (/^[-+*/%=<>!&|^~?:]+$/.test(token) && token.length > 1 && token !== '::') return 'operator'; // :=  <-  ?:
  return null;
}

const quote = token => `"${token.replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"`;

function configOf(text) {
  if (!text.includes('const CONFIG = ')) return null; // bash and json build from a single pinned source
  const start = text.indexOf('const CONFIG = ') + 'const CONFIG = '.length;
  const end = text.indexOf('\n};', start) + 2;
  return JSON.parse(text.slice(start, end));
}

// Where a pinned source was unpacked: packages differ in the folder name and in whether the
// archive has one top folder, so every candidate that holds the grammar's node-types.json counts.
function nodeTypesOf(folder, config, name, grammarPath) {
  const spec = config.sources[name];
  const roots = spec.directory
    ? [path.join(folder, ...spec.directory.split('/'))]
    : ['sources', 'src'].flatMap(dir => {
        const parent = path.join(folder, '.work', dir);
        const own = path.join(parent, spec.sha256);
        if (fs.existsSync(own)) return [own];
        // Some packages name the folder after the archive instead.
        return fs.existsSync(parent) ? fs.readdirSync(parent, {withFileTypes: true}).filter(e => e.isDirectory()).map(e => path.join(parent, e.name)) : [];
      });
  for (const root of roots) {
    if (!fs.existsSync(root)) continue;
    const children = fs.readdirSync(root, {withFileTypes: true}).filter(e => e.isDirectory()).map(e => path.join(root, e.name));
    for (const base of [root, ...children]) {
      const file = path.join(base, ...grammarPath.split('/'), 'src', 'node-types.json');
      if (fs.existsSync(file)) return file;
    }
  }
  return null;
}

const report = [];
for (const name of fs.readdirSync(root).filter(n => n.startsWith('loog.lang.')).sort()) {
  if (only.length && !only.includes(name.slice('loog.lang.'.length))) continue;
  const folder = path.join(root, name);
  const buildPath = path.join(folder, 'build.mjs');
  const packPath = path.join(folder, 'tree-sitter.json');
  let build = fs.readFileSync(buildPath, 'utf8');
  const pack = JSON.parse(fs.readFileSync(packPath, 'utf8'));
  const config = configOf(build);
  let packChanged = false;
  for (const grammar of pack.grammars) {
    if (SKIP.has(grammar.name)) {
      report.push(`${name}/${grammar.name}: skipped (markup)`);
      continue;
    }
    const spec = config?.grammars[grammar.name];
    const nodeTypes = config ? spec && nodeTypesOf(folder, config, spec.source, spec.path) : path.join(folder, '.work', 'source', 'src', 'node-types.json');
    // The json package ships a compiled grammar without its source: its tokens are known.
    const known = {json: ['{', '}', '[', ']', ',', ':']}[grammar.name];
    if (!known && (!nodeTypes || !fs.existsSync(nodeTypes))) {
      report.push(`${name}/${grammar.name}: NO node-types.json (${nodeTypes})`);
      continue;
    }
    const tokens = known ?? JSON.parse(fs.readFileSync(nodeTypes, 'utf8')).filter(node => !node.named).map(node => node.type);
    const groups = {punctuation: [], operator: []};
    for (const token of [...new Set(tokens)].sort()) {
      const kind = classify(token);
      if (kind) groups[kind].push(token);
    }
    const listed = Array.isArray(grammar.highlights) ? grammar.highlights : [grammar.highlights];
    const directory = path.posix.dirname(listed[0]);
    const relative = `${directory}/loog-tokens.scm`;
    const text = `; Generated by scripts/token-classes.mjs from this grammar's node-types.json.\n`
      + `; Punctuation and operator tokens that no query colours get a class here. This file comes\n`
      + `; first, so any capture of the same token in the upstream query or loog.scm wins.\n`
      + ['punctuation', 'operator'].filter(kind => groups[kind].length)
        .map(kind => `[${groups[kind].map(quote).join(' ')}] @${kind}\n`).join('');
    report.push(`${name}/${grammar.name}: ${groups.punctuation.length} punctuation, ${groups.operator.length} operator`);
    if (check) continue;
    fs.mkdirSync(path.join(folder, directory), {recursive: true});
    fs.writeFileSync(path.join(folder, relative), text);
    if (!listed.includes(relative)) {
      grammar.highlights = [relative, ...listed];
      packChanged = true;
    }
    if (!build.includes(relative)) {
      const escape = value => value.replace(/[.*+?^${}()|[\]\\]/g, (c) => "\\" + c);
      const anchor = new RegExp(`(["'])${escape(directory)}/loog\\.scm\\1`);
      const found = build.match(anchor);
      if (found) {
        // On a line of its own the new entry gets one too; in a one-line list it stays inline.
        const own = new RegExp(`\\n[ \\t]*${escape(found[0])}`).test(build);
        build = build.replace(anchor, (all) => `${found[1]}${relative}${found[1]},${own ? "\n    " : " "}${all}`);
      } else report.push(`${name}/${grammar.name}: build.mjs has no loog.scm entry to register next to`);
    }
  }
  if (!check) {
    if (packChanged) fs.writeFileSync(packPath, JSON.stringify(pack, null, 2) + '\n');
    fs.writeFileSync(buildPath, build);
  }
}
console.log(report.join('\n'));
