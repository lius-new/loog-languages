; Supplements the upstream tree-sitter-gitignore highlights (queries/gitignore/highlights.scm),
; which is listed first so these patterns win ties. Upstream draws a whole pattern as one
; string. Here every complete path segment that is followed by a `/` (a directory) is a
; type, backslash escapes are marked, and [a-z] classes are regular-expression strings.
; The pattern text is a flat run of pattern_char nodes, so a segment is the run of
; adjacent pattern_char nodes before a directory_separator.

((pattern_char)+ @type . (directory_separator))

(pattern_char_escaped) @string.escape
(bracket_expr) @string.regex
