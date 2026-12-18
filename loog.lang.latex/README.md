# LaTeX Language

Syntax highlighting for LaTeX.

- Grammars: `latex`, `latex_math` (internal math ranges)
- File types: `tex`, `sty`, `cls`
- License of the bundled grammar and queries: MIT AND MPL-2.0

The host grammar is a Tree-sitter parser compiled to WebAssembly from pinned sources;
`PROVENANCE.md` lists them and `licenses/` carries their licenses. The internal math grammar is built from local/latex-math.cjs; it tokenizes explicit math ranges identified by the host parser, while normal TeX text keeps its host grammar.

## Change how it is colored

Put your own `latex/highlights.scm` in Loog's queries folder. Start the file with
`; extends` to add rules to the ones here; without it your file replaces them. Use
**Inspect Highlight at Cursor** to see which rule colors a place.

After building, run the internal grammar corpus from its generated directory:

```sh
cd .work/generated/latex_math
node ../../../node_modules/tree-sitter-cli/cli.js test
```