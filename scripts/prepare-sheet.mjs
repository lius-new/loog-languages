// Lays out what the sheet probe in the Loog repository reads, from the built packages.
//   node scripts/prepare-sheet.mjs
// --work NAME uses .work/NAME instead of .work/sheet; --only a,b keeps just those languages.
// Writes .work/sheet/packs/<extension id>/ (copies of each dist/package/<id>) and
// .work/sheet/samples/<grammar>-<language>.sample (the built-in sample of each language,
// named after the grammar of the package that covers it).
// LOOG_REPO names the Loog checkout; by default it is ../loog.
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const loog = path.resolve(process.env.LOOG_REPO ?? path.join(root, '..', 'loog'));
const option = (name, fallback) => {
  const at = process.argv.indexOf(name);
  return at < 0 ? fallback : process.argv[at + 1];
};
const work = option('--work', 'sheet');
const only = option('--only', '').split(',').filter(Boolean);
const sheet = path.join(root, '.work', work);
const samplesSource = path.join(loog, 'src', 'ui', 'syntax_samples');

// Built-in language name -> the package that covers it, where the names differ.
const alias = {shell: 'bash', makefile: 'make'};

fs.rmSync(path.join(sheet, 'packs'), {recursive: true, force: true});
fs.rmSync(path.join(sheet, 'samples'), {recursive: true, force: true});
fs.mkdirSync(path.join(sheet, 'packs'), {recursive: true});
fs.mkdirSync(path.join(sheet, 'samples'), {recursive: true});

const packages = new Map();
for (const folder of fs.readdirSync(root).filter(name => name.startsWith('loog.lang.')).sort()) {
  const built = path.join(root, folder, 'dist', 'package', folder);
  if (!fs.existsSync(path.join(built, 'tree-sitter.json'))) continue;
  fs.cpSync(built, path.join(sheet, 'packs', folder), {recursive: true});
  const grammars = JSON.parse(fs.readFileSync(path.join(built, 'tree-sitter.json'), 'utf8')).grammars.map(g => g.name);
  packages.set(folder.slice('loog.lang.'.length), grammars);
}

const report = {covered: [], notBuilt: [], noPackage: []};
for (const file of fs.readdirSync(samplesSource).filter(name => name.endsWith('.sample')).sort()) {
  const language = file.slice(0, -'.sample'.length);
  if (only.length && !only.includes(language)) continue;
  const pack = alias[language] ?? language;
  const grammars = packages.get(pack);
  if (!grammars) {
    (fs.existsSync(path.join(root, `loog.lang.${pack}`)) ? report.notBuilt : report.noPackage).push(language);
    continue;
  }
  // The package's own name when it has a grammar of that name, else its first grammar.
  const grammar = grammars.includes(pack) ? pack : grammars[0];
  fs.copyFileSync(path.join(samplesSource, file), path.join(sheet, 'samples', `${grammar}-${language}.sample`));
  report.covered.push(language);
}
fs.writeFileSync(path.join(sheet, 'prepare.json'), JSON.stringify(report, null, 2));
console.log(`${report.covered.length} samples ready; not built: ${report.notBuilt.join(' ') || '-'}; no package: ${report.noPackage.join(' ') || '-'}`);
