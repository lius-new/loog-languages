# Loog language extensions

The syntax-highlighting extensions for Loog, one folder each (`loog.lang.<name>/`).

**Every folder is a complete project of its own.** It has its own `manifest.json`,
documents, `package.json`, `build.mjs` and release script, and shares no code with
any other folder. Nothing here is factored out on purpose: a folder can be copied
into a repository of its own and keeps working, and a change to one folder can never
change another.

## Work on one extension

```sh
cd loog.lang.rust
npm ci
node --test scripts/register.test.mjs
node build.mjs            # writes dist/loog.lang.rust-<version>-any.loogext
```

## Release one extension

Each extension has its own version and its own release. Raise `version` in the folder's
`manifest.json`, add an entry to its `CHANGELOG.md`, merge, then tag the commit with the
extension id, `-v` and the version:

```sh
git tag -a loog.lang.rust-v0.1.12 -m "loog.lang.rust 0.1.12"
git push origin loog.lang.rust-v0.1.12
```

The release workflow builds that folder, publishes the package as a GitHub release and
opens a pull request on the registry (`lius-new/loog-extensions`) that lists the version.
The registry checks the pull request; merging it publishes the new index. This needs the
repository secret `REGISTRY_TOKEN`, which may open pull requests on the registry.

## Move a folder out

Copy the folder to a new repository. Add `.github/workflows/` from any single-extension
project (for example `lius-new/loog-theme-aura`): its tag is then `v<version>` and the
folder's `scripts/register.mjs` must expect that, so change the one tag check at the
`options.tag` line of `scripts/register.mjs`.

## Continuous integration

`ci.yml` builds only the folders a change touches, each in its own job. A change to the
workflows, or a manual run, builds every folder.
