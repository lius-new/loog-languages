; Macro arguments may themselves contain Rust expressions, but mapping-style
; arguments that start with a key and a fat arrow are a macro DSL, not a valid
; Rust expression. Their existing token tree retains the punctuation and
; lexical roles without a failing expression reparse.
((macro_invocation
  (token_tree) @injection.content)
 (#not-match? @injection.content "^\\s*(?:\\(|\\[|\\{)\\s*(?:\"(?:\\\\.|[^\"\\\\])*\"|[A-Za-z_][A-Za-z0-9_]*|[0-9]+)\\s*=>")
 (#set! injection.language "rust")
 (#set! injection.include-children))

((macro_rule
  (token_tree) @injection.content)
 (#set! injection.language "rust")
 (#set! injection.include-children))
