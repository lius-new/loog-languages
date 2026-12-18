; Loog supplement to the upstream tree-sitter-html highlights.scm.
; Written after it so these patterns win ties. Attribute assignments and
; declarations have their own roles, while entities remain distinguishable
; within text and quoted values.

; &amp; &#169; &#x1F600;
(entity) @string.escape

; The quotes belong to the string, not only the text between them.
(quoted_attribute_value) @string

; The complete doctype declaration is a language directive.
(doctype) @keyword
(doctype ">" @keyword)

; Separates the name and value of an attribute, including SVG/ARIA/data fields.
(attribute "=" @operator)
