; Loog supplement to the upstream tree-sitter-json highlights.scm.
; Written after it so this pattern wins the tie: upstream captures a key as
; @property and then the same string node as @string, so keys lost their class.
; Escape sequences inside a key stay string.escape (shorter range wins).

(pair key: (string) @property)
