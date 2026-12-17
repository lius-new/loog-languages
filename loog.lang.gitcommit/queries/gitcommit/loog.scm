; Supplements the upstream tree-sitter-gitcommit highlights (queries/gitcommit/highlights.scm),
; which is listed first so these patterns win ties. The comment block git appends (branch
; line, "Changes to be committed:", file list) is split into titles, branches, change kinds
; and paths, which upstream colours individually; inside a comment they stay comment
; coloured. Trailer tokens are properties instead of types, and the `BREAKING CHANGE:`
; footer token is no longer drawn as a comment, which hid an important warning.

(generated_comment (_) @comment)

(trailer (token) @property)
(breaking_change (token) @property)
