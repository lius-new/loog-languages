# Markdown Language

Syntax highlighting for Markdown (block, inline, and internal marker WebAssembly grammars) and
the injection query that colours fenced code blocks in their own language. It
ships with Loog.

To change the colours, put a `highlights.scm` for the `markdown` or
`markdown_inline` grammar in your own queries folder; start it with `; extends` to
add to the rules here. Use **Inspect Highlight at Cursor** to see which rule
colours a place.

The internal marker grammar refines composite list and quote markers, task
checkboxes, autolinks, and footnote references already recognized by the original
Markdown parsers. It claims no document file types.

Build with:

```sh
npm ci
node build.mjs
```

After building, run the internal grammar corpus from its generated directory:

```sh
cd .work/generated/markdown_marker
node ../../../node_modules/tree-sitter-cli/cli.js test
```