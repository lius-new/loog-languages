# PowerShell Language

Syntax highlighting for PowerShell.

- Grammars: `powershell`
- File types: `ps1`, `psm1`, `psd1`
- License of the bundled grammar and queries: MIT

The grammar is a Tree-sitter parser compiled to WebAssembly from pinned sources;
`PROVENANCE.md` lists them and `licenses/` carries their licenses.

## Change how it is colored

Put your own `powershell/highlights.scm` in Loog's queries folder. Start the file with
`; extends` to add rules to the ones here; without it your file replaces them. Use
**Inspect Highlight at Cursor** to see which rule colors a place.

The parser is generated from the pinned upstream source plus the small local
grammar patch in patches/powershell-grammar.patch. It recognizes
case-insensitive numeric suffixes and switch modifiers and exposes string
escapes without changing literal interpolation.

After building with npm ci and node build.mjs, the generated upstream corpus
and Loog boundary tests can be run from the generated grammar directory:

```sh
cd .work/generated/powershell
node ../../../node_modules/tree-sitter-cli/cli.js test
```
