# Nginx Language

Syntax highlighting for Nginx.

- Grammars: `nginx`
- File types: `nginx`, `nginx.conf`
- License of the bundled grammar and queries: MIT

For other Nginx configuration files ending in `.conf`, choose Nginx from the syntax highlighting menu.

The Tree-sitter grammars are compiled to WebAssembly from pinned sources.
`PROVENANCE.md` lists the sources and `licenses/` carries their licenses.

## Nginx argument grammar

The pinned Nginx grammar owns directive and block structure. A small local `nginx_argument` grammar exposes option assignments, unquoted interpolated argument text, quoted variables and escapes inside already identified host ranges. `node build.mjs` generates its ABI 14 parser using the locked CLI, runs the local corpus, and packages both grammars.
