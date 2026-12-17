; Loog supplement to the upstream tree-sitter-svelte / htmlx highlights.
; Written after them so these patterns win ties. Covers the markup grammar
; only; script, style and expressions are highlighted by injection.

; &hellip; (upstream spells it constant.character.escape, which collapses to constant)
(entity) @string.escape

; The quotes belong to the attribute value string.
(quoted_attribute_value) @string

; <!DOCTYPE html>: the keyword and the brackets get their own classes.
(doctype "<!" @punctuation)
(doctype "doctype" @keyword)
(doctype ">" @punctuation)
