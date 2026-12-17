; Loog supplement to the upstream tree-sitter-python highlights.scm, loaded after it
; so equal ranges resolve to these patterns. It fixes roles the upstream query gets
; wrong or leaves out: method calls, class names vs constants, builtin types,
; self/cls, decorators, word operators, f-string parts, keyword arguments, modules.

; Capitalised names are classes; ALL_CAPS stay constants; a call of one is a constructor.
((identifier) @type
 (#match? @type "^[A-Z]"))
((identifier) @constant
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
((call function: (identifier) @constructor)
 (#match? @constructor "^[A-Z]"))
; Annotations are types even for one-letter names (`T`).
(type (identifier) @type)

; Builtin types, also when called (`int(x)`).
((identifier) @type.builtin
 (#any-of? @type.builtin "bool" "bytearray" "bytes" "complex" "dict" "float" "frozenset"
   "int" "list" "memoryview" "object" "set" "str" "tuple"))

; `obj.attr` is a property, `obj.CONST` a constant, `obj.method()` a method; the
; upstream query lets the property pattern win over the call.
(attribute attribute: (identifier) @property)
((attribute attribute: (identifier) @constant)
 (#match? @constant "^[A-Z][A-Z0-9_]*$"))
(call function: (attribute attribute: (identifier) @function.method))

; Keyword arguments and class-level fields.
(keyword_argument name: (identifier) @property)
(class_definition
  body: (block
    (expression_statement
      (assignment left: (identifier) @property))))

; Word operators are keywords.
["and" "in" "is" "not" "or" "is not" "not in"] @keyword

; Decorators: only `@name` is the attribute, the argument list is not.
(decorator (call arguments: (argument_list) @variable))
(decorator "@" @attribute)
(decorator (identifier) @attribute)
(decorator (attribute) @attribute)
(decorator (attribute object: (identifier) @attribute attribute: (identifier) @attribute))
(decorator (call function: (identifier) @attribute))
(decorator (call function: (attribute) @attribute))
(decorator (call function: (attribute object: (identifier) @attribute attribute: (identifier) @attribute)))

; Modules named in imports.
(import_statement name: (dotted_name (identifier) @module))
(import_statement name: (aliased_import name: (dotted_name (identifier) @module)))
(import_from_statement module_name: (dotted_name (identifier) @module))
(future_import_statement "__future__" @module)

; f-strings: the replacement field is code, not string; format spec and conversion
; are escapes.
(interpolation) @variable
(interpolation "{" @punctuation "}" @punctuation)
(format_specifier) @string.escape
(type_conversion) @string.escape

; Function and lambda parameters at their declaration (uses in the body would need scope analysis).
(parameters (identifier) @variable.parameter)
(parameters (typed_parameter (identifier) @variable.parameter))
(parameters (default_parameter name: (identifier) @variable.parameter))
(parameters (typed_default_parameter name: (identifier) @variable.parameter))
(parameters (list_splat_pattern (identifier) @variable.parameter))
(parameters (dictionary_splat_pattern (identifier) @variable.parameter))
(parameters (typed_parameter (list_splat_pattern (identifier) @variable.parameter)))
(parameters (typed_parameter (dictionary_splat_pattern (identifier) @variable.parameter)))
(lambda_parameters (identifier) @variable.parameter)
(lambda_parameters (default_parameter name: (identifier) @variable.parameter))
(lambda_parameters (list_splat_pattern (identifier) @variable.parameter))
(lambda_parameters (dictionary_splat_pattern (identifier) @variable.parameter))

; self and cls, last so they win over the call and constructor patterns.
((identifier) @variable.builtin
 (#any-of? @variable.builtin "self" "cls"))
