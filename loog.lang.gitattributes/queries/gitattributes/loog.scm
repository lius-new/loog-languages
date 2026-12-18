; Path patterns and their quoted forms are literal operands. Escapes and
; bracket expressions keep their special lexical roles within a path.
(comment) @comment
(pattern) @string
(quoted_pattern) @string
(quoted_pattern ["\""] @string)
(quoted_pattern_escape) @string.escape
(pattern_char_escaped) @string.escape
(bracket_char_escaped) @string.escape
(bracket_expr) @string.regex
(negation) @operator

; Set, unset, reset and assignment have different syntactic status from
; the attribute name and value. A driver name or encoding is a string.
(attribute) @attribute
(attribute_unset ["-" "!"] @operator)
(attribute_set_to "=" @operator)
(value) @string
((attribute_set_to (attribute) @_name (value) @constant.builtin)
  (#eq? @_name "text")
  (#eq? @constant.builtin "auto"))
((attribute_set_to (attribute) @_name (value) @constant.builtin)
  (#eq? @_name "eol")
  (#any-of? @constant.builtin "lf" "crlf"))
((attribute_set_to (attribute) @_name (value) @constant.builtin)
  (#eq? @_name "merge")
  (#any-of? @constant.builtin "union" "binary" "text"))
((attribute_set_to (attribute) @_name (value) @constant.builtin)
  (#any-of? @_name "linguist-generated" "linguist-vendored" "linguist-detectable" "linguist-documentation")
  (#any-of? @constant.builtin "true" "false"))

; A macro declaration begins with the special literal [attr]. Other bracket
; expressions remain glob classes. Its identifier is an attribute name.
((pattern . (bracket_expr) @keyword . (pattern_char)* @attribute) @_macro
  (#match? @_macro "^\\[attr\\][A-Za-z0-9_.-]+$")
  (#eq? @keyword "[attr]"))
