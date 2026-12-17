; Supplements the upstream tree-sitter-ocaml highlights for interfaces, which
; come first. See ../ocaml/loog.scm: `=`, `|` and `->` are operators, `'a` is a
; type and `(** ... *)` is a doc comment.

["=" "|" "->"] @operator

(type_variable) @type

((comment) @comment.documentation
  (#match? @comment.documentation "^\\(\\*\\*[^*]"))
