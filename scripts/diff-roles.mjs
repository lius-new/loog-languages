// Compares, per language, what the built-in highlighter and the package give the
// same sample, from the JSON the sheet probe wrote (.work/sheet/roles/<language>.json).
//   node scripts/diff-roles.mjs
// Writes .work/sheet/report/<language>.md, summary.md and summary.json.
//
// Each run of characters that has the same pair (built-in class, package class) is one
// segment; whitespace does not split a segment. A segment whose pair differs is one of:
//   missing  the built-in colours it and the package leaves it plain
//   extra    the package colours it and the built-in leaves it plain
//   refined  both colour it, one class being a more specific form of the other
//   changed  both colour it, with unrelated classes
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const option = (name, fallback) => {
  const at = process.argv.indexOf(name);
  return at < 0 ? fallback : process.argv[at + 1];
};
const work = option('--work', 'sheet');
const only = option('--only', '').split(',').filter(Boolean);
const sheet = path.join(root, '.work', work);
const rolesDir = path.join(sheet, 'roles');
const reportDir = path.join(sheet, 'report');
fs.rmSync(reportDir, {recursive: true, force: true});
fs.mkdirSync(reportDir, {recursive: true});

const paint = (length, spans) => {
  const classes = new Array(length).fill(null);
  for (const [start, end, name] of spans) classes.fill(name, start, end); // later spans win
  // Every theme draws `variable` in the ordinary text colour (src/ui/theme.rs asserts it), so
  // it is not a visible difference from plain text and is compared as plain.
  return classes.map(name => (name === 'variable' ? null : name));
};
const family = name => name?.split('.')[0];
const kindOf = (f, p) => {
  if (f && !p) return 'missing';
  if (!f && p) return 'extra';
  return family(f) === family(p) && (f.startsWith(`${p}.`) || p.startsWith(`${f}.`)) ? 'refined' : 'changed';
};

function compare(record) {
  const {source} = record;
  const f = paint(source.length, record.fallback);
  const p = paint(source.length, record.plugin);
  const segments = [];
  let line = 1;
  let current = null;
  const flush = () => {
    if (current) segments.push(current);
    current = null;
  };
  for (let at = 0; at < source.length; at++) {
    const ch = source[at];
    if (ch === '\n') {
      flush();
      line++;
      continue;
    }
    if (/\s/.test(ch)) continue;
    if (current && current.f === f[at] && current.p === p[at]) current.end = at + 1;
    else {
      flush();
      current = {f: f[at], p: p[at], start: at, end: at + 1, line};
    }
  }
  flush();
  for (const s of segments) s.text = source.slice(s.start, s.end).slice(0, 40);
  return segments;
}

const summary = [];
const pairs = new Map();
for (const file of fs.readdirSync(rolesDir).filter(name => name.endsWith('.json')).sort()) {
  const record = JSON.parse(fs.readFileSync(path.join(rolesDir, file), 'utf8'));
  if (record.error) {
    summary.push({language: record.language, error: record.error});
    fs.writeFileSync(path.join(reportDir, `${record.language}.md`), `# ${record.language}\n\nThe package failed: ${record.error}\n`);
    continue;
  }
  const segments = compare(record);
  const differing = segments.filter(s => s.f !== s.p);
  const groups = new Map();
  for (const s of differing) {
    const key = `${s.f ?? '(plain)'} -> ${s.p ?? '(plain)'}`;
    const group = groups.get(key) ?? {key, kind: kindOf(s.f, s.p), count: 0, examples: []};
    group.count++;
    if (group.examples.length < 6) group.examples.push(`L${s.line} \`${s.text}\``);
    groups.set(key, group);
    pairs.set(key, (pairs.get(key) ?? 0) + 1);
  }
  const byKind = Object.fromEntries(['missing', 'extra', 'refined', 'changed'].map(kind =>
    [kind, [...groups.values()].filter(g => g.kind === kind).reduce((n, g) => n + g.count, 0)]));
  summary.push({language: record.language, grammar: record.grammar, segments: segments.length, differing: differing.length, ...byKind});

  const lines = [`# ${record.language} (grammar ${record.grammar})`, '',
    `${differing.length} of ${segments.length} segments differ: ${byKind.missing} missing, ${byKind.extra} extra, ${byKind.refined} refined, ${byKind.changed} changed.`, ''];
  for (const kind of ['missing', 'changed', 'extra', 'refined']) {
    const list = [...groups.values()].filter(g => g.kind === kind).sort((a, b) => b.count - a.count);
    if (!list.length) continue;
    lines.push(`## ${kind}`, '', '| built-in -> package | segments | examples |', '| --- | ---: | --- |');
    for (const g of list) lines.push(`| ${g.key} | ${g.count} | ${g.examples.join(', ')} |`);
    lines.push('');
  }
  fs.writeFileSync(path.join(reportDir, `${record.language}.md`), lines.join('\n'));
}

const ok = summary.filter(row => !row.error).sort((a, b) => b.differing / b.segments - a.differing / a.segments);
const table = ['# Built-in versus package highlighting', '',
  '| language | segments | differ | missing | changed | extra | refined |', '| --- | ---: | ---: | ---: | ---: | ---: | ---: |',
  ...ok.map(r => `| ${r.language} | ${r.segments} | ${((100 * r.differing) / r.segments).toFixed(1)}% | ${r.missing} | ${r.changed} | ${r.extra} | ${r.refined} |`)];
const failed = summary.filter(row => row.error);
if (failed.length) table.push('', 'Failed to load: ' + failed.map(r => `${r.language} (${r.error})`).join('; '));
const common = [...pairs.entries()].sort((a, b) => b[1] - a[1]).slice(0, 25);
table.push('', '## Most common differences over all languages', '', '| built-in -> package | segments |', '| --- | ---: |', ...common.map(([key, count]) => `| ${key} | ${count} |`));
fs.writeFileSync(path.join(reportDir, 'summary.md'), table.join('\n'));
fs.writeFileSync(path.join(reportDir, 'summary.json'), JSON.stringify({languages: summary, pairs: Object.fromEntries(pairs)}, null, 2));
console.log(table.join('\n'));
