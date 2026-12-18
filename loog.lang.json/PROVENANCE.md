# json

- Grammar reference: tree-sitter-json 0.24.8; the complete package includes the corresponding WASM module.
- Upstream: https://github.com/tree-sitter/tree-sitter-json
- Upstream reference commit: `ee35a6ebefcef0c5c416c0d1ccec7370cfca5a24`
- License: MIT
- Query: queries/highlights.scm of the same upstream version.
- Modified: Yes: object keys use `@property`; the Unicode escape parser token
  includes up to four hexadecimal digits after the `\u` prefix.

The query uses the capture names, predicates and priority rule described in
`src/features/syntax/queries.rs`; injection queries follow
`src/features/syntax/injections.rs`. Update this file together with the upstream module
version/commit, and run the language fixtures and the query tests.

The checked-in WASM is rebuilt from the public pinned source archive, which has
SHA-256 `9e4a7391cc3a9f4b87b382956dd01bc1f99fb1afcdc86b2c152c8a1bd14444d5`.
The minimal grammar and corpus patch is `scripts/patches/json-unicode-escape.patch`
(SHA-256 `b785829125e138c7e7ecb2858d67546057a39e2c7665cdbb97c2141f2b30ab2b`).
After `npm ci`, run `node scripts/rebuild-grammar.mjs` with Tree-sitter CLI
0.27.1 on PATH, or pass the path to that version's `cli.js`. The script verifies
the archive and CLI version, applies the patch, runs `generate --abi 14`, runs
the upstream and added regression corpus, and builds WASM using WASI SDK 34.0.

The unmodified pinned source reproduced the original checked-in WASM exactly
(`39ab9c79dbf4687edc5fbba0bac149854b875f89143d3757bd9423dc200b455e`).
The rebuilt and tested WASM SHA-256 is
`cbdd494aa886801724f877f65f73f127dcf91f51bb364fec3dc85dc2e3298abd`.
Application packaging still copies the complete package as written.
