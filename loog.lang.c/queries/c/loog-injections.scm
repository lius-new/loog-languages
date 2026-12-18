; The C grammar exposes replacement lists as one opaque preproc_arg token.
; Parse compound replacements as C fragments, preserving their real source
; ranges. Simple literals and name-only replacements need no extra parse.
; Standalone stringification and token-paste replacements cannot be parsed as
; ordinary C fragments, so they retain the host's uncolored token range.
([(preproc_def value: (preproc_arg) @injection.content)
  (preproc_function_def value: (preproc_arg) @injection.content)]
  (#not-match? @injection.content "^([A-Za-z_][A-Za-z0-9_]*|(0[xX][0-9a-fA-F]+|0[bB][01]+|[0-9][0-9.]*([eE][+-]?[0-9]+)?)[uUlLfF]*|\"[^\"\\\\]*\"|#[ \\t]*[A-Za-z_][A-Za-z0-9_]*|[A-Za-z_][A-Za-z0-9_]*([ \\t]*##[ \\t]*[A-Za-z_][A-Za-z0-9_]*)+)$")
  (#set! injection.language "c"))
