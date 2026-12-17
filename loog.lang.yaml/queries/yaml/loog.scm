; Supplements the upstream tree-sitter-yaml highlights (queries/yaml/highlights.scm),
; which is listed first so these patterns win ties. Added: anchors and aliases as one
; constant (upstream splits `&`/`*` from the name and draws the name as a type),
; escape sequences in double-quoted scalars, and timestamps as numbers (the grammar
; parses dates as plain strings and has no timestamp node in use).

["&" "*"] @constant
(anchor_name) @constant
(alias_name) @constant

(escape_sequence) @string.escape

((string_scalar) @number
  (#match? @number "^\\d{4}-\\d{2}-\\d{2}([Tt ]\\d{2}:\\d{2}(:\\d{2}(\\.\\d+)?)?\\s*(Z|z|[+-]\\d{2}(:?\\d{2})?)?)?$"))
