; Supplements the upstream tree-sitter-gitattributes highlights
; (queries/gitattributes/highlights.scm), which is listed first so these patterns win
; ties. Upstream says "inherits: git-ignore" but this loader does not follow that, so
; comments and path patterns were left plain; they are restated here from the gitignore
; query. Attribute names are attributes (upstream: variable) and attribute values are
; constants such as `lf` or `true` (upstream: string). `[attr]name` macro definitions
; get a keyword and an attribute.

(comment) @comment

(pattern) @string
(quoted_pattern) @string
(quoted_pattern ["\""] @string)

[
  (wildcard_chars)
  (wildcard_chars_allow_slash)
  (wildcard_char_single)
] @operator
(negation) @operator

(pattern_char_escaped) @string.escape
(bracket_expr) @string.regex

(attribute) @attribute
(value) @constant

((pattern . (bracket_expr) @keyword . (pattern_char)* @attribute)
  (#match? @keyword "^\\[attr\\]$"))
