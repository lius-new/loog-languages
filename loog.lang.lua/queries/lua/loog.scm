; Loog supplement to the upstream tree-sitter-lua highlights.scm, loaded after it so
; equal ranges resolve to these patterns. The upstream query colours table braces as
; constructors and `...` as a constant, the shebang as a keyword, and reads every
; short ALL_CAPS name as a constant, including the module table `M`.

; Class-like names by convention: `Queue`, `Emitter` (not ALL_CAPS, not lower case).
((identifier) @type
 (#match? @type "^[A-Z][a-z][A-Za-z0-9]*$"))

; The conventional module table.
((identifier) @module
 (#eq? @module "M"))

; Table braces and `...` are punctuation.
(table_constructor ["{" "}"] @punctuation)
(vararg_expression) @punctuation

; `#!/usr/bin/env lua` is a comment.
(hash_bang_line) @comment
