// Builds every loog.lang.* folder (or the ones named), a few at a time, and reports.
//   node scripts/build-all.mjs [--jobs N] [--force] [--only rust,go]
// A folder whose inputs have not changed since its last good build is skipped.
// Output of each build goes to <folder>/dist/build.log; the summary goes to
// .work/build-report.json (ignored by git) and to the console.
import {spawn} from 'node:child_process';
import {createHash} from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const option = (name, fallback) => {
  const at = args.indexOf(name);
  return at < 0 ? fallback : args[at + 1];
};
const jobs = Number(option('--jobs', 4));
const force = args.includes('--force');
const only = option('--only', '')?.split(',').filter(Boolean).map(name => name.replace(/^loog\.lang\./, ''));

const folders = fs.readdirSync(root)
  .filter(name => name.startsWith('loog.lang.') && fs.statSync(path.join(root, name)).isDirectory())
  .filter(name => !only.length || only.includes(name.slice('loog.lang.'.length)))
  .sort();

const skipped = new Set(['node_modules', 'dist', '.work']);
function inputHash(folder) {
  const hash = createHash('sha256');
  const walk = directory => {
    for (const entry of fs.readdirSync(directory, {withFileTypes: true}).sort((a, b) => a.name.localeCompare(b.name))) {
      if (skipped.has(entry.name) || entry.name.endsWith('.wasm')) continue;
      const file = path.join(directory, entry.name);
      if (entry.isDirectory()) walk(file);
      else hash.update(path.relative(folder, file)).update(fs.readFileSync(file));
    }
  };
  walk(folder);
  return hash.digest('hex');
}

function run(command, commandArgs, cwd, log) {
  return new Promise(resolve => {
    const child = spawn(command, commandArgs, {cwd, shell: true, windowsHide: true});
    child.stdout.on('data', chunk => log.write(chunk));
    child.stderr.on('data', chunk => log.write(chunk));
    child.on('error', error => {
      log.write(`${error}\n`);
      resolve(1);
    });
    child.on('close', code => resolve(code ?? 1));
  });
}

async function build(name) {
  const folder = path.join(root, name);
  const dist = path.join(folder, 'dist');
  const stamp = path.join(dist, '.input-hash');
  const hash = inputHash(folder);
  const built = fs.existsSync(path.join(dist, 'package'));
  if (!force && built && fs.existsSync(stamp) && fs.readFileSync(stamp, 'utf8') === hash) {
    return {name, status: 'cached'};
  }
  fs.mkdirSync(dist, {recursive: true});
  const logPath = path.join(dist, 'build.log');
  const log = fs.createWriteStream(logPath);
  const started = Date.now();
  let step = 'npm ci';
  let code = fs.existsSync(path.join(folder, 'node_modules')) ? 0 : await run('npm', ['ci', '--no-audit', '--no-fund'], folder, log);
  if (code === 0) {
    step = 'node build.mjs';
    code = await run('node', ['build.mjs'], folder, log);
  }
  await new Promise(resolve => log.end(resolve));
  if (code === 0) {
    fs.writeFileSync(stamp, hash);
    return {name, status: 'built', seconds: Math.round((Date.now() - started) / 1000)};
  }
  const tail = fs.readFileSync(logPath, 'utf8').trim().split('\n').slice(-3).join(' | ').slice(0, 300);
  return {name, status: 'failed', step, log: logPath, tail};
}

const results = [];
let next = 0;
async function worker() {
  while (next < folders.length) {
    const name = folders[next++];
    const result = await build(name);
    results.push(result);
    console.log(`${result.status.padEnd(7)} ${name}${result.seconds ? ` (${result.seconds}s)` : ''}${result.tail ? `\n        ${result.step}: ${result.tail}` : ''}`);
  }
}
await Promise.all(Array.from({length: Math.max(1, jobs)}, worker));

results.sort((a, b) => a.name.localeCompare(b.name));
fs.mkdirSync(path.join(root, '.work'), {recursive: true});
fs.writeFileSync(path.join(root, '.work', 'build-report.json'), JSON.stringify(results, null, 2));
const count = status => results.filter(result => result.status === status).length;
console.log(`\n${results.length} folders: ${count('built')} built, ${count('cached')} cached, ${count('failed')} failed`);
process.exit(count('failed') ? 1 : 0);
