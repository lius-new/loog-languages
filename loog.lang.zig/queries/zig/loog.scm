; Supplements the Helix tree-sitter-zig highlights, which come first.
; Helix spells numbers, escapes, characters, doc comments and fields with
; capture names that Loog resolves to the coarse constant/variable/comment
; classes; here they get the precise ones. Later patterns win ties.

(integer) @number
(float) @number
(escape_sequence) @string.escape
(character) @string

((comment) @comment.documentation
  (#match? @comment.documentation "^//[/!]([^/]|$)"))

; @import and friends are builtin functions (Helix also tags them as imports).
(builtin_identifier) @function.builtin

; Fields.
(container_field
  name: (identifier) @property)

(field_initializer
  .
  (identifier) @property)

((field_expression
  (_)
  member: (identifier) @property)
  (#not-match? @property "^[A-Z]"))

((initializer_list
  (assignment_expression
    left: (field_expression
      .
      member: (identifier) @property)))
  (#not-match? @property "^[A-Z]"))

; Constants: lower-case names bound with `const`, and error names.
((variable_declaration
  "const"
  .
  (identifier) @constant)
  (#match? @constant "^[a-z_]"))

(error_set_declaration
  (identifier) @constant)

; Match arms and capture bars are operators.
"=>" @operator
(payload "|" @operator)

; Method calls stay method calls (the property rule above is later than Helix's).
(call_expression
  function: (field_expression
    member: (identifier) @function.method))

; Enum members, and union members that carry no type, are constants.
(enum_declaration
  (container_field
    name: (identifier) @constant))

(union_declaration
  (container_field
    !type
    name: (identifier) @constant))
