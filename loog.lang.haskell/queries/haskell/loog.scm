; Supplements the upstream tree-sitter-haskell highlights, which come first.
; Upstream's `(variable) @type` (removed by patches/haskell-highlights.patch)
; painted every variable and function as a type; this adds the Prelude's
; standard types, which the built-in highlighter treats as builtin types.

((name) @type.builtin
  (#any-of? @type.builtin
    "Int" "Integer" "Double" "Float" "Bool" "Char" "String" "Word" "Maybe" "Either" "IO"
    "Ordering" "Rational"))
