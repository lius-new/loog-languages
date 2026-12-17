; Loog supplement to the upstream tree-sitter-json5 highlights.scm.
; Written after it so these patterns win ties. Upstream paints every
; identifier and number as a constant, so member names, numbers and the
; Infinity/NaN literals were indistinguishable.

; Member names are properties, quoted or not.
(member name: (identifier) @property)
(member name: (string) @property)

; Numbers are numbers (upstream's constant.numeric collapses to constant).
(number) @number

; Infinity and NaN are lexed as numbers, with an optional sign.
((number) @constant.builtin
 (#match? @constant.builtin "^[+-]?(Infinity|NaN)$"))
