# Changelog

## 0.1.12

- Refined the highlighting queries so more token classes are captured. Embedded languages are injected in more places, including the language named by the lang attribute of a custom block, and the package recommends the language packages it commonly embeds. The build now applies the grammar and query patches the package carries; earlier builds silently skipped them.

## 0.1.11

- The extension now lives in the loog-languages repository, in its own folder, and is registered from there; what it contains did not change.

## 0.1.5

- Removed the upper bound from the supported Loog version range; the extension itself did not change.

## 0.1.4

- Redrew the extension icon as a picture; the extension itself did not change.

## 0.1.3

- Changed the extension category from Languages to Syntax Highlighting.

## 0.1.2

- The manifest names what the extension is for: `contributes.highlight` replaces `contributes.languages`. The grammar and queries are unchanged; this needs a Loog that reads the new name.

## 0.1.1

- The extension builds itself; nothing in what it contains changed.

## 0.1.0

- Built from the pinned sources listed in PROVENANCE.md.
