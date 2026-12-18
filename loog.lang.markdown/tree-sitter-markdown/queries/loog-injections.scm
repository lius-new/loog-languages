; Loog supplement to this folder's injections.scm: front matter is YAML or TOML.
; The YAML and TOML grammars come from loog.lang.yaml and loog.lang.toml.

((minus_metadata) @injection.content
  (#set! injection.language "yaml"))

((plus_metadata) @injection.content
  (#set! injection.language "toml"))

; The scanner returns whole markers, including spaces or list numbers.
; Share one lexical layer, preserving the host ranges and ordinary whitespace.
([
  (list_marker_plus)
  (list_marker_minus)
  (list_marker_star)
  (list_marker_dot)
  (list_marker_parenthesis)
  (block_quote_marker)
  (task_list_marker_checked)
  (task_list_marker_unchecked)
] @injection.content
  (#set! injection.language "markdown_marker")
  (#set! injection.include-children)
  (#set! injection.combined))

((block_continuation) @injection.content
  (#match? @injection.content ">")
  (#set! injection.language "markdown_marker")
  (#set! injection.include-children)
  (#set! injection.combined))