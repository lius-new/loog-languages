; Literal path fragments are strings, while path anchors and separators are
; punctuation. Wildcards and leading negation retain their operator role.
(comment) @comment
(pattern) @string
(directory_separator) @punctuation
(directory_separator_escaped) @string.escape
(pattern_char_escaped) @string.escape
(negation) @operator
[(wildcard_chars) (wildcard_chars_allow_slash) (wildcard_char_single)] @operator

; Character classes have punctuation boundaries, literal characters, ranges
; and negation. An escaped metacharacter remains a literal escape.
(bracket_expr ["[" "]"] @punctuation)
(bracket_range "-" @operator)
(bracket_negation) @operator
(bracket_char) @string
(bracket_char_escaped) @string.escape
(bracket_char_class ["[:" ":]"] @punctuation)
(bracket_char_class ["alnum" "alpha" "blank" "cntrl" "digit" "graph" "lower" "print" "punct" "space" "upper" "xdigit"] @constant.builtin)
