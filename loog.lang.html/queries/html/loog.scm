; Loog supplement to the upstream tree-sitter-html highlights.scm.
; Written after it so these patterns win ties. Upstream leaves character
; references and the quote marks of attribute values plain, and paints the
; whole <!DOCTYPE html> as one constant.

; &amp; &#169; &#x1F600;
(entity) @string.escape

; The quotes belong to the string, not only the text between them.
(quoted_attribute_value) @string

; <!DOCTYPE html>: the keyword and the brackets get their own classes.
(doctype "<!" @punctuation)
(doctype "doctype" @keyword)
(doctype ">" @punctuation)
