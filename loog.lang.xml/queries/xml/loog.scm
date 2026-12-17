; Loog supplement to the upstream xml highlights.scm (it comes first, this file wins ties).
; The upstream query leaves entity and character references, entity values and the
; remaining DTD and CDATA keywords uncoloured. (pi_target is not captured: this grammar
; splits a processing instruction into odd fragments, so colouring it makes things worse.)

(reference) @string.escape
(entity_value) @string

[
  "ENTITY" "ENTITIES" "NOTATION" "NDATA" "CDATA"
  "ID" "IDREF" "IDREFS" "NMTOKEN" "NMTOKENS"
] @keyword
