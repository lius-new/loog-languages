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
    .)
  (call_suffix
    [
      (value_arguments "(")
      (lambda_literal)
    ]))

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

; Standard value and collection types are distinct from user declarations.
((type_identifier) @type.builtin
  (#any-of? @type.builtin
    "Any" "AnyObject" "Never" "Void" "Bool" "String" "Character"
    "Int" "Int8" "Int16" "Int32" "Int64"
    "UInt" "UInt8" "UInt16" "UInt32" "UInt64"
    "Float" "Double" "Float16" "Float80"
    "Array" "Dictionary" "Set" "Optional" "Result"))

; A declaration outside a type body is a standalone or local function.
(source_file
  (function_declaration name: (simple_identifier) @function))
(statements
  (function_declaration name: (simple_identifier) @function))

; Explicit external argument labels are distinct from the local parameter.
((parameter
  external_name: (simple_identifier) @property)
  (#not-eq? @property "_"))
(lambda_parameter
  name: (simple_identifier) @variable.parameter)
((simple_identifier) @variable.parameter
  (#match? @variable.parameter "^\\$[0-9]+$"))

; Named interpolation arguments use the same labels as ordinary calls.
(value_argument_label
  (simple_identifier) @property)

; Generic constructor expressions use a dedicated grammar node.
(constructor_expression
  constructed_type: (user_type
    (type_identifier) @constructor
    .
    (type_arguments)?))
; Enum patterns carry the case itself and separately bound payload patterns.
; A leading dot without a call denotes an implicit static member value.
(pattern
  "."
  .
  (simple_identifier) @constant)
(prefix_expression
  operation: "."
  target: (simple_identifier) @constant)
; An implicit member call can also be a static factory method.
(call_expression
  (prefix_expression
    operation: "."
    target: (simple_identifier) @function.method)
  (call_suffix
    [
      (value_arguments "(")
      (lambda_literal)
    ]))
((call_expression
  (prefix_expression
    operation: "."
    target: (simple_identifier) @constructor)
  (call_suffix (value_arguments "(")))
  (#eq? @constructor "init"))

; Metatype expressions and qualified type names.
((navigation_suffix
  (simple_identifier) @variable.builtin)
  (#eq? @variable.builtin "self"))
((navigation_expression
  target: (navigation_expression
    target: (simple_identifier) @_type
    suffix: (navigation_suffix (simple_identifier) @type))
  suffix: (navigation_suffix (simple_identifier) @_all_cases))
  (#eq? @_all_cases "allCases")
  (#match? @_type "^[A-Z]")
  (#match? @type "^[A-Z]"))
; The grammar represents bracketed type constructors as a call on a
; dictionary expression. Restrict the type interpretation to that empty call.
((call_expression
  (dictionary_literal
    key: (navigation_expression
      target: (simple_identifier) @_type
      suffix: (navigation_suffix (simple_identifier) @type)))
  (call_suffix (value_arguments "(" . ")")))
  (#match? @_type "^[A-Z]")
  (#match? @type "^[A-Z]"))
((call_expression
  (dictionary_literal value: (simple_identifier) @type.builtin)
  (call_suffix (value_arguments "(" . ")")))
  (#any-of? @type.builtin "Int" "UInt" "String" "Bool" "Double" "Float" "Character"))

; Standard-library global functions, path syntax and type punctuation.
((call_expression
  .
  (simple_identifier) @function.builtin
  (call_suffix (value_arguments "(")))
  (#any-of? @function.builtin "print" "debugPrint" "dump" "assert" "assertionFailure" "precondition" "preconditionFailure" "fatalError" "type" "min" "max" "stride" "zip" "swap"))
(key_path_expression "\\" @operator)
(type_parameters ["<" ">"] @punctuation)
(optional_type "?" @punctuation)
"->" @punctuation
(availability_condition
  (identifier (simple_identifier) @constant))

; Match a few unambiguous local references in a first expression. No earlier
; statement can introduce a shadowing local. Other references remain variables.
((function_declaration
  (parameter name: (simple_identifier) @_parameter)
  body: (function_body
    (statements . (control_transfer_statement result: (simple_identifier) @variable.parameter))))
  (#eq? @_parameter @variable.parameter))
((init_declaration
  (parameter name: (simple_identifier) @_parameter)
  body: (function_body
    (statements . (assignment result: (simple_identifier) @variable.parameter))))
  (#eq? @_parameter @variable.parameter))
((lambda_literal
  type: (lambda_function_type
    (lambda_function_type_parameters
      (lambda_parameter name: (simple_identifier) @_parameter)))
  (statements . (simple_identifier) @variable.parameter))
  (#eq? @_parameter @variable.parameter))
((lambda_literal
  type: (lambda_function_type
    (lambda_function_type_parameters
      (lambda_parameter name: (simple_identifier) @_parameter)))
  (statements . (additive_expression (simple_identifier) @variable.parameter)))
  (#eq? @_parameter @variable.parameter))
