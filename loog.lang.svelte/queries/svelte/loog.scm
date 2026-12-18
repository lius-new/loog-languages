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

; Keep markup tag names, directive targets, and their structural delimiters
; distinct from the keywords and embedded expression text.
(tag_name) @tag
(tag_name (tag_namespace) @tag ":" @tag (tag_local_name) @tag)
(attribute_identifier) @attribute
(attribute "=" @operator)

[(block_open) (block_close) (block_sigil)] @punctuation
"as" @keyword

(each_block "(" @punctuation ")" @punctuation)
(each_block "," @punctuation)
