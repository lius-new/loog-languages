; Loog supplement to the upstream highlights.scm, appended after it so these win ties.
; Upstream leaves numbers as a generic constant, paints whole directives as types,
; and gives field/argument names, enum values, operation names and null no role.

(int_value) @number
(float_value) @number
(null_value) @constant.builtin

; Built-in scalars.
((named_type
  (name) @type.builtin)
  (#any-of? @type.builtin "ID" "String" "Int" "Float" "Boolean"))

; Directives: `@key`, `@auth(...)`, and `directive @auth`.
(directive
  "@" @attribute
  (name) @attribute)

(directive_definition
  "@" @attribute
  (name) @attribute)

; Field definitions, arguments and input fields are properties; those with
; arguments are functions.
(field_definition
  (name) @property)

(field_definition
  (name) @function
  (arguments_definition))

(input_value_definition
  (name) @property)

(argument
  (name) @property)

(object_field
  (name) @property)

(field
  (alias
    (name) @property))

(field
  (name) @function
  (arguments))

; Enum values and directive locations are constants.
(enum_value
  (name) @constant)

(directive_location
  (executable_directive_location) @constant)

(directive_location
  (type_system_directive_location) @constant)

; Operation and fragment names.
(operation_definition
  (name) @function)

(fragment_name
  (name) @function)
