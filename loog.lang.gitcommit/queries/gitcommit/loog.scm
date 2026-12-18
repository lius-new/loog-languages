; Supplements the upstream tree-sitter-gitcommit highlights (queries/gitcommit/highlights.scm),
; which is listed first so these patterns win ties. The comment block git appends (branch
; line, "Changes to be committed:", file list) is split into titles, branches, change kinds
; and paths, which upstream colours individually; inside a comment they stay comment
; coloured. Trailer tokens are properties instead of types, and the `BREAKING CHANGE:`
; footer token is no longer drawn as a comment, which hid an important warning.

(generated_comment (_) @comment)

(trailer (token) @property)
(breaking_change (token) @property)

; Conventional subjects retain the structural prefix while plain prose is
; intentionally unstyled. A scope names the affected component of the project.
(prefix (scope) @module)
(prefix "!" @operator)

; The local grammar preserves the upstream subject/trailer nodes and exposes
; their useful internal ranges, without coloring the surrounding prose.
(trailer ":" @punctuation)
(breaking_change ":" @punctuation)
(merge_subject (merge_prefix) @keyword (merge_source) @string)
(merge_subject "into" @keyword (merge_target) @constant)
(bullet) @punctuation
(issue_reference) @constant
[(email) (url) (inline_code)] @string

; The patch following the scissors line is generated reference material. Its
; explicit headers and file mode use the same roles as a standalone diff.
(diff_header "diff" @keyword)
(index_header "index" @keyword)
(file_mode) @number
