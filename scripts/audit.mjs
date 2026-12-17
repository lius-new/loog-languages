// The whole comparison in one command: build the packages, lay out the samples,
// render and tokenise them with the Loog sheet probe, then diff the roles.
//   node scripts/audit.mjs [--skip-build] [--skip-probe] [--jobs N] [--only rust,go] [--work NAME]
// --work keeps the results in .work/NAME, so several runs can go side by side.
// Results are under .work/sheet: images/ (a PNG per language and highlighter),
// roles/ (spans as JSON) and report/ (summary.md and one file per language).
import {spawnSync} from 'node:child_process';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const loog = path.resolve(process.env.LOOG_REPO ?? path.join(root, '..', 'loog'));
const args = process.argv.slice(2);
const option = (name, fallback) => (args.includes(name) ? args[args.indexOf(name) + 1] : fallback);
const work = option('--work', 'sheet');
const only = option('--only', '');
const sheet = path.join(root, '.work', work);
const forward = ['--jobs', '--only'].flatMap(name => (args.includes(name) ? [name, option(name)] : []));
const shared = ['--work', work, ...(only ? ['--only', only] : [])];

function step(title, command, commandArgs, options = {}) {
  console.log(`\n== ${title}`);
  const result = spawnSync(command, commandArgs, {stdio: 'inherit', shell: true, ...options});
  if (result.status !== 0) {
    console.error(`${title} failed (${result.status})`);
    process.exit(result.status ?? 1);
  }
}

if (!args.includes('--skip-build')) {
  // A package that fails to build is reported but does not stop the comparison.
  console.log('\n== build packages');
  spawnSync('node', [path.join('scripts', 'build-all.mjs'), ...forward], {cwd: root, stdio: 'inherit', shell: true});
}
step('lay out samples', 'node', [path.join('scripts', 'prepare-sheet.mjs'), ...shared], {cwd: root});
if (!args.includes('--skip-probe')) {
  step('render and tokenise', 'cargo', ['test', '--bin', 'Loog', 'syntax_palette_sheets', '--', '--ignored', '--nocapture'], {
    cwd: loog,
    env: {
      ...process.env,
      LOOG_SHEET_OUT: path.join(sheet, 'images'),
      LOOG_SHEET_PACKS: path.join(sheet, 'packs'),
      LOOG_SHEET_SAMPLES: path.join(sheet, 'samples'),
      LOOG_SHEET_ROLES: path.join(sheet, 'roles'),
      LOOG_SHEET_BUILTIN: only || 'all',
    },
  });
}
step('diff roles', 'node', [path.join('scripts', 'diff-roles.mjs'), ...shared], {cwd: root});
