; Supplements the upstream tree-sitter-swift highlights, which come first.
; Upstream tags members as variable.member (plain variable in Loog), types
; generic parameters as variable.parameter, treats every call alike and
; misses a few keywords. Later patterns win ties.

; Members and fields are properties.
(class_body
  (property_declaration
    (pattern
      (simple_identifier) @property)))

(enum_class_body
  (property_declaration
    (pattern
      (simple_identifier) @property)))

(protocol_property_declaration
  (pattern
    (simple_identifier) @property))

(navigation_expression
  (navigation_suffix
    (simple_identifier) @property))

(value_argument
  name: (value_argument_label
    (simple_identifier) @property))

; Calls: a capitalised callee builds a value, a member call is a method call;
; a subscript like items[id] is not a call at all.
(call_expression
  .
  (navigation_expression
    (navigation_suffix
      (simple_identifier) @function.method)
    .))

((call_expression
  .
  (simple_identifier) @constructor)
  (#match? @constructor "^[A-Z]"))

(call_expression
  .
  (simple_identifier) @variable
  (call_suffix
    (value_arguments
      "[")))

; Enum cases are constants.
(enum_entry
  name: (simple_identifier) @constant)

; Imports name modules.
(import_declaration
  (identifier
    (simple_identifier) @module))

; Generic parameters and where-clause subjects are types.
(type_parameter
  (type_identifier) @type)

(inheritance_constraint
  (identifier
    (simple_identifier) @type))

(equality_constraint
  (identifier
    (simple_identifier) @type))

; String interpolation delimiters read like escapes.
(line_string_literal
  [
    "\\("
    ")"
  ] @string.escape)

(multi_line_string_literal
  [
    "\\("
    ")"
  ] @string.escape)

; Keywords upstream leaves plain; `_` is not a string.
[
  "actor"
  "associatedtype"
  "as"
  "as?"
  "as!"
] @keyword

(wildcard_pattern) @variable.builtin

; Implicit members (.headline, .invalid) and enum case labels.
(prefix_expression
  operation: "."
  target: (simple_identifier) @property)

(call_expression
  .
  (prefix_expression
    operation: "."
    target: (simple_identifier) @function.method))

(enum_type_parameters
  (simple_identifier) @property)
