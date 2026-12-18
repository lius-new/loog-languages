; Supplement the pinned OCaml query with distinctions that matter when
; reading bindings, signatures and patterns.

["=" ":=" "+="] @operator
["|" "->" "?" "~"] @punctuation
(any_pattern) @punctuation

(boolean) @constant.builtin
(type_variable) @type
(module_type_name) @type

; A match or let pattern binds an ordinary value. A parameter pattern binds
; arguments, including nested tuples and type-constrained parameters.
(value_pattern) @variable
(parameter pattern: (value_pattern) @variable.parameter)
(parameter pattern: (_ (value_pattern) @variable.parameter))
(parameter pattern: (_ (_ (value_pattern) @variable.parameter)))
(parameter pattern: (_ (_ (_ (value_pattern) @variable.parameter))))
(parameter pattern: (_ (_ (_ (_ (value_pattern) @variable.parameter)))))
(label_name) @variable.parameter

; Value signatures can declare functions or non-function values.
(value_specification (value_name) @variable)
(value_specification (value_name) @function type: (function_type))
(value_specification (value_name) @function type: (parenthesized_type (function_type)))
(value_specification (value_name) @function type: (polymorphic_type type: (function_type)))

; Common functions from the implicit standard-library environment. The
; first-child anchor excludes unrelated module-qualified names.
((value_path . (value_name) @function.builtin)
  (#any-of? @function.builtin
    "raise" "raise_notrace" "failwith" "invalid_arg" "ignore" "ref" "incr" "decr"
    "float_of_int" "int_of_float" "float_of_string" "float_of_string_opt"
    "int_of_string" "int_of_string_opt" "string_of_int" "string_of_float"
    "bool_of_string" "bool_of_string_opt" "string_of_bool" "abs" "abs_float"
    "sqrt" "exp" "log" "log10" "sin" "cos" "tan" "min" "max" "fst" "snd"))

; A known standard-library comparison routine can occur as a value or as
; the target of a binding, not just as the head of an application.
((value_path (module_path . (module_name) @_module .) (value_name) @function)
  (#any-of? @_module "String" "Int" "Float" "Bool" "Char" "Bytes")
  (#eq? @function "compare"))
((let_binding pattern: (value_name) @function
   body: (value_path (module_path . (module_name) @_module .) (value_name) @_member))
  (#any-of? @_module "String" "Int" "Float" "Bool" "Char" "Bytes")
  (#eq? @_member "compare"))

((value_path (module_path . (module_name) @_module .) (value_name) @constant.builtin)
  (#eq? @_module "Float")
  (#any-of? @constant.builtin "pi" "infinity" "neg_infinity" "nan" "max_float" "min_float" "epsilon"))

((comment) @comment.documentation
  (#match? @comment.documentation "^\\(\\*\\*[^*]"))
