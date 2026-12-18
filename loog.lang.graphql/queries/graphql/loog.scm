; Refine Helix's GraphQL captures into schema, operation and selection roles.

(int_value) @number
(float_value) @number
(null_value) @constant.builtin
(description (string_value) @string)
(escape_sequence) @string.escape

; GraphQL has five built-in scalar types. Custom scalars and type references
; retain the upstream type role.
((named_type (name) @type.builtin)
  (#any-of? @type.builtin "ID" "String" "Int" "Float" "Boolean"))

; Directive names are attributes; the punctuation and argument labels have
; their own roles.
(directive "@" @punctuation (name) @attribute)
(directive_definition "@" @punctuation (name) @attribute)

; Selection fields, including those with arguments, are response properties.
; Aliases and keys of input objects are also fields.
(field (name) @property)
(field (alias (name) @property))
(field_definition (name) @property)
(input_fields_definition (input_value_definition (name) @property))
(object_field (name) @property)

; Arguments are parameters, distinct from fields of input objects, and
; variables retain their parameter role wherever the operation uses them.
(arguments_definition (input_value_definition (name) @variable.parameter))
(argument (name) @variable.parameter)
(variable) @variable.parameter

; Enumerated values differ from GraphQL-defined directive locations.
(enum_value (name) @constant)
(directive_location (executable_directive_location) @constant.builtin)
(directive_location (type_system_directive_location) @constant.builtin)

; Named operations are callable entry points; fragment definitions and spreads
; represent reusable selection sets.
(operation_definition (name) @function)
(fragment_name (name) @function.macro)

; These tokens modify a type, combine alternatives/interfaces or expand a
; fragment. Commas are optional delimiters in GraphQL syntax.
["!" "|" "&" "..."] @operator
(comma) @punctuation
