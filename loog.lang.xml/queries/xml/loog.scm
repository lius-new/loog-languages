; Loog supplement to the upstream xml highlights.scm (it comes first, this file wins ties).
; The upstream query leaves entity and character references, entity values and the
; remaining DTD and CDATA keywords uncoloured. The local parser patch also
; exposes complete processing-instruction targets and literal CDATA content.

(reference) @string.escape
(entity_value) @string

[
  "ENTITY" "ENTITIES" "NOTATION" "NDATA" "CDATA"
  "ID" "IDREF" "IDREFS" "NMTOKEN" "NMTOKENS"
] @keyword


; Exact XML declaration, DTD and literal-data roles.
"xml" @keyword
"=" @operator
(doctype) @tag
(element_name) @tag
(entity_name) @constant
(pi_target) @keyword
(pi_data) @string
(cdata) @string
(doctype_decl ["[" "]"] @punctuation)
["(" ")" "," "|" "?" "*" "+"] @punctuation
