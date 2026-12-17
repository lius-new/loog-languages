; Supplements the upstream tree-sitter-ocaml highlights, which come first.
; Upstream files `=`, `|` and `->` as delimiters, calls `true` a plain
; constant, tags `'a` as a variable and leaves doc comments generic. Later
; patterns win ties.

["=" "|" "->" ":=" "+="] @operator

(boolean) @constant.builtin

(type_variable) @type

((comment) @comment.documentation
  (#match? @comment.documentation "^\\(\\*\\*[^*]"))
