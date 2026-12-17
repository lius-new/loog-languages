; Supplements the upstream tree-sitter-go highlights, which come first.
; Upstream tags calls and declarations, but its generic (identifier) @variable
; and (field_identifier) @property patterns are written later and win ties, so
; those roles are restated here. Also adds modules, constants, predeclared
; types and type parameters.

(call_expression
  function: (identifier) @function)

(call_expression
  function: (identifier) @function.builtin
  (#match? @function.builtin "^(append|cap|clear|close|complex|copy|delete|imag|len|make|max|min|new|panic|print|println|real|recover)$"))

(call_expression
  function: (selector_expression
    field: (field_identifier) @function.method))

(function_declaration
  name: (identifier) @function)

(method_declaration
  name: (field_identifier) @function)

(method_elem
  name: (field_identifier) @function)

(const_spec
  name: (identifier) @constant)

(package_identifier) @module

(type_parameter_declaration
  name: (identifier) @type)

(keyed_element
  .
  (literal_element
    (identifier) @property))

((type_identifier) @type.builtin
  (#any-of? @type.builtin
    "any" "bool" "byte" "comparable" "complex64" "complex128" "error" "float32" "float64"
    "int" "int8" "int16" "int32" "int64" "rune" "string"
    "uint" "uint8" "uint16" "uint32" "uint64" "uintptr"))

; Parameters and receivers. Uses in the body are not marked: that needs scope analysis.
(parameter_declaration name: (identifier) @variable.parameter)
(variadic_parameter_declaration name: (identifier) @variable.parameter)
